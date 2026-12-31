# Validate optimization results against all requirements

This function performs comprehensive validation of optimization results
against requirements 4.1, 4.2, 4.3, 4.4, and 4.5 to ensure quality and
completeness of alternative site selections.

## Usage

``` r
validate_optimization_results(
  results,
  original_sites,
  environmental_data,
  config,
  validation_level = "standard"
)
```

## Arguments

- results:

  selection_results object from optimization

- original_sites:

  Data frame with original inaccessible sites

- environmental_data:

  Environmental raster data used in optimization

- config:

  optimization_config object used in processing

- validation_level:

  Character: "basic", "standard", or "comprehensive"

## Value

List with validation results and quality assessment

## Examples

``` r
sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
r <- terra::rast(nrows = 20, ncols = 20, xmin = 0, xmax = 400,
                 ymin = 0, ymax = 400, crs = "EPSG:32618")
r <- terra::setValues(r, seq_len(terra::ncell(r)))
results <- suppressMessages(
  optimize_alternative_sites(sites, r, buffer_distance = 50)
)
validation <- suppressMessages(validate_optimization_results(
  results, sites, r, create_optimization_config()
))
validation
#> Result Validation Summary
#> ========================
#> Validation Level: standard 
#> Overall Quality Score: 85.7 /100
#> Quality Level: good 
#> Requirements Compliant: TRUE 
#> 
#> Requirement Compliance:
#>   4.1 - Detailed similarity statistics: PASS (Score: 100/100)
#>   4.2 - Spatial distribution metrics: PASS (Score: 100/100)
#>   4.3 - Variable-specific similarity breakdowns: PASS (Score: 50/100)
#>   4.4 - Diagnostic information for failures: PASS (Score: 100/100)
#>   4.5 - Confidence intervals and uncertainty measures: PASS (Score: 30/100)
#> 
#> Data Integrity Score: 100 /100
#> 
#> Recommendations:
#>   1. Results meet all validation requirements
```
