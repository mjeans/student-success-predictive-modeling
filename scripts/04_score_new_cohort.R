source("R/preprocessing.R")
source("R/modeling.R")
source("R/reporting.R")
source("R/queue_release.R")

scores <- export_support_queue(
  "data/synthetic_student_success.csv",
  "artifacts/model_bundle.rds",
  "outputs/scored_holdout_cohort.csv"
)

cat(sprintf(
  "Scored %s records; %s entered the support-review queue.\n",
  nrow(scores),
  sum(scores$support_queue == "review_for_support")
))
