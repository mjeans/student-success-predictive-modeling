# Frozen aggregate references, independent of the tables rebuilt by make all.
bundle <- readRDS("artifacts/model_bundle.rds")
metrics <- read.csv("outputs/test_metrics.csv")
validation <- read.csv("outputs/validation_model_comparison.csv")
scores <- read.csv("outputs/scored_holdout_cohort.csv")
close_to <- function(x, reference) {
  length(x) == 1L && is.finite(x) && abs(x - reference) <= 1e-8
}
stopifnot(
  bundle$selected_model == "logistic_regression",
  validation$model[1] == bundle$selected_model,
  nrow(metrics) == 1L, metrics$model == bundle$selected_model,
  close_to(bundle$capacity_rate, 0.15),
  close_to(validation$flagged_rate[1], 0.15),
  close_to(bundle$threshold, 0.420902260233304),
  close_to(validation$threshold[1], bundle$threshold),
  close_to(metrics$threshold, bundle$threshold),
  close_to(metrics$brier_score, 0.14121972994274),
  close_to(metrics$flagged_rate, 0.176),
  nrow(scores) == 2000L, !anyDuplicated(scores$student_id),
  sum(scores$support_queue == "review_for_support") == 352L
)

reference <- read.csv("tests/reference_subgroups.csv")
observed <- read.csv("outputs/subgroup_metrics.csv")
canonical <- function(x) {
  x <- x[order(x$group_variable, x$group), names(reference)]
  rownames(x) <- NULL
  x
}
stopifnot(identical(canonical(observed), canonical(reference)))
cat("Locked validation, holdout workload and subgroup denominators match.\n")
