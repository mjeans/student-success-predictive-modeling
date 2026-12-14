# Generated outputs

Running `make all` writes the following files here:

- `validation_model_comparison.csv` — candidate-model validation metrics
- `test_metrics.csv` — selected-model temporal holdout metrics
- `subgroup_metrics.csv` — audit metrics with minimum-cell suppression
- `threshold_analysis.csv` — workload and classification tradeoffs
- `scored_holdout_cohort.csv` — local example queue; header only when a refresh is blocked
- [Input monitoring and failure drills](input-monitoring-report.md) — aggregate gate results

Only aggregate results are published. Row-level scores are ignored by Git. Continuous integration regenerates the queue and checks [the frozen benchmark](../tests/test_benchmark.R) without committing any student-level rows.
