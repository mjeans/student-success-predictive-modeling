# Before scoring: validity is different from drift

The [executed monitoring report](../outputs/input-monitoring-report.md) demonstrates checks that can run before new outcomes arrive. Everything in this example is synthetic.

## Two different responses

- **Invalid representation blocks scoring.** Missing required fields, nonnumeric values, out-of-range rates, infinite values, fractional event counts, an empty cohort, and unknown/missing grade categories fail explicitly. Attendance is a proportion from 0 to 1, not a percentage from 0 to 100. Entirely missing training predictors cannot acquire a median.
- **Valid but shifted inputs trigger human review.** Training means/SDs, missingness rates and grade shares form a reference stored with the preprocessing bundle. Changed population composition or a missing feed can be syntactically valid. Warnings do not silently retrain, recalibrate or change the operating threshold.

The fixed example triggers are an absolute mean change above 0.5 training SD, missingness increasing by more than 0.10, or grade share shifting by more than 0.10. These illustrative tolerances must be agreed with a real data owner before operational use. They are not significance tests. Standardized means can miss changes in tails or multimodal distributions; a passed screen is not evidence of distributional equality.

Missing numeric inputs can still be imputed using training medians, but entirely missing scoring fields are prominently flagged for review. Categorical missingness is not imputed. A zero-variance reference changing to another value gets a specific warning rather than division by zero. Extra columns are permitted, but prediction remains restricted to the established formula; protected/audit fields and outcomes do not enter scoring.

## Queue release

The scoring script calls the [gate](../R/queue_release.R) before prediction, even if the separate monitoring report is never run. A schema error blocks the run. A drift alert raises `human_review` and stops the export. Both leave a header-only CSV in place of any prior cohort. A consumer must require a successful run **and** nonempty rows. An empty file does not mean zero students need support.

Resolve a source error before rerunning. For a genuine population shift, investigate eligibility and staffing, document the review and revalidate the policy before changing any threshold. The gate has no automatic override. Aggregate holdout diagnostics remain separate from releasing a row-level queue.

## Failure drills and reproduction

```bash
Rscript scripts/01_generate_data.R
Rscript scripts/02_train_models.R
Rscript scripts/03_evaluate_models.R
Rscript scripts/04_score_new_cohort.R
Rscript scripts/06_monitor_inputs.R
Rscript tests/test_input_monitoring.R
Rscript tests/test_benchmark.R
```

The drills test wrong attendance units, half a missing LMS feed and a complete LMS outage. An export test first generates a valid queue, then injects an all-missing CSV field and checks that the queue contains no stale scores. These tests use copies of synthetic inputs.

`make all` also runs a [frozen benchmark](../tests/test_benchmark.R) against newly generated results. It verifies model selection, threshold, Brier score and workload (absolute tolerance 1e-8), plus exact [subgroup denominators and suppression](../tests/reference_subgroups.csv). The reference is not regenerated during training. A difference calls for review of the inputs, model and environment before any intentional benchmark revision.

The monitoring code requires a newly built model bundle so its reference is fitted on training rows. Monitoring needs no outcome labels; later label-based monitoring must still evaluate calibration, ranking, subgroup performance, and support capacity. Drift alone is not concept drift, causality, proof of unfairness, or permission to deploy.
