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
