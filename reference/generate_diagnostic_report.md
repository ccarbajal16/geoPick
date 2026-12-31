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

## Examples

``` r
sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
r <- terra::rast(nrows = 20, ncols = 20, xmin = 0, xmax = 400,
                 ymin = 0, ymax = 400, crs = "EPSG:32618")
r <- terra::setValues(r, seq_len(terra::ncell(r)))
results <- suppressMessages(
  optimize_alternative_sites(sites, r, buffer_distance = 50)
)
generate_diagnostic_report(results, sites)
#> Diagnostic Report
#> =================
#> Summary:
#>   Original sites: 3 
#>   Alternative sites found: 3 
#>   Success rate: 100 %
#>   Mean similarity: 0.86 
#> 
#> Overall Quality: excellent 
#> 
#> Generated: 2026-12-31 06:52:46 
```
