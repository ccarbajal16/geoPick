# Check the sites in a selection for missing values and invalid coordinates

Check the sites in a selection for missing values and invalid
coordinates

## Usage

``` r
perform_data_quality_checks(selection_results, original_sites)
```

## Arguments

- selection_results:

  Selection results object

- original_sites:

  Original sites data (optional)

## Value

List with `missing_values_check` and `coordinate_validity_check`
(`"passed"`, `"failed"` or `"not_assessed"`) and a character vector of
`issues`
