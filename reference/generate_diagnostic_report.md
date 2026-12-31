# Generate comprehensive diagnostic report

Summarizes a selection, its failures and its quality. Every diagnostic
is computed from the supplied objects; a check that cannot be computed
is reported as `"not_assessed"` or `NA`.

## Usage

``` r
generate_diagnostic_report(
  selection_results,
  original_sites = NULL,
  processing_info = NULL,
  include_visualizations = TRUE
)
```

## Arguments

- selection_results:

  Selection results object

- original_sites:

  Original inaccessible sites data

- processing_info:

  Processing information and parameters

- include_visualizations:

  Logical, whether to include visualization functions

## Value

A `diagnostic_report` object: a list with `summary`, `failure_analysis`,
`performance_metrics`, `quality_assessment`, `recommendations` and
`detailed_diagnostics`. In `detailed_diagnostics`, `data_quality_checks`
reports missing values and invalid coordinates (`"passed"`, `"failed"`
or `"not_assessed"`, with any `issues` found), and `statistical_tests`
holds a Shapiro-Wilk test of the similarity scores.
