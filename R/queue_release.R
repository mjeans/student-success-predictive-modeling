# Input monitoring is part of the export boundary, not an optional report.
prepare_support_queue <- function(current, bundle) {
  ref <- bundle$preprocessor$monitoring_reference
  if (!identical(ref$numeric$feature, model_numeric_features) ||
      !identical(names(ref$grades), bundle$preprocessor$grade_levels)) {
    stop("Missing or incomplete training reference. Rebuild the model bundle.")
  }
  monitor <- monitor_scoring_inputs(current, ref)
  if (!identical(monitor$disposition, "within_monitoring_thresholds")) {
    return(list(monitor = monitor, scores = NULL))
  }
  if (!all(c("student_id", "school_id") %in% names(current)) ||
      anyNA(current[c("student_id", "school_id")]) ||
      any(!nzchar(trimws(current$student_id))) ||
      any(!nzchar(trimws(current$school_id))) || anyDuplicated(current$student_id)) {
    stop("Queue requires unique student identifiers and nonblank school identifiers.")
  }
  probability <- predict_bundle(bundle, current)
  stopifnot(length(probability) == nrow(current), all(is.finite(probability)),
            all(probability >= 0 & probability <= 1))
  scores <- data.frame(
    student_id = current$student_id, school_id = current$school_id,
    risk_probability = round(probability, 4), risk_band = risk_band(probability),
    support_queue = ifelse(probability >= bundle$threshold,
                           "review_for_support", "routine_monitoring")
  )
  list(monitor = monitor, scores = scores[order(scores$risk_probability, decreasing = TRUE), ])
}

export_support_queue <- function(input_path, bundle_path, output_path) {
  # A failed refresh must never leave yesterday's rows in the current file.
  empty <- data.frame(student_id = character(), school_id = character(),
                      risk_probability = numeric(), risk_band = character(),
                      support_queue = character())
  write.csv(empty, output_path, row.names = FALSE)
  data <- read.csv(input_path, na.strings = c("", "NA"), stringsAsFactors = FALSE)
  current <- temporal_split(data)$test
  # read.csv infers logical for a column containing only NA; keep a feed
  # outage distinct from a missing column or genuinely nonnumeric values.
  for (field in intersect(model_numeric_features, names(current))) {
    x <- current[[field]]
    if (is.logical(x) && all(is.na(x))) current[[field]] <- as.numeric(x)
  }
  result <- prepare_support_queue(current, readRDS(bundle_path))
  if (is.null(result$scores)) {
    flagged <- subset(result$monitor$numeric, status == "review")
    alerts <- c(if (nrow(flagged)) paste(flagged$feature, flagged$reasons),
                subset(result$monitor$grades, status == "review")$grade)
    stop("Queue held for human_review: ", paste(alerts, collapse = ", "))
  }
  write.csv(result$scores, output_path, row.names = FALSE)
  invisible(result$scores)
}
