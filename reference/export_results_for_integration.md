# Export results for integration with existing workflows

This function provides multiple export options for integration with
existing R workflows, GIS software, and reporting systems.

## Usage

``` r
export_results_for_integration(
  results,
  export_path,
  export_formats = c("csv", "rds"),
  include_diagnostics = TRUE
)
```

## Arguments

- results:

  selection_results or standardized_output object

- export_path:

  Base path for exported files, such as `file.path(tempdir(), "sites")`.
  Suffixes and extensions are added to it.

- export_formats:

  Vector of export formats: "csv", "rds", "json"

- include_diagnostics:

  Logical: include diagnostic files

## Value

List with export file paths and status
