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

## Examples

``` r
sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
r <- terra::rast(nrows = 20, ncols = 20, xmin = 0, xmax = 400,
                 ymin = 0, ymax = 400, crs = "EPSG:32618")
r <- terra::setValues(r, seq_len(terra::ncell(r)))
results <- suppressMessages(
  optimize_alternative_sites(sites, r, buffer_distance = 50)
)
status <- export_results_for_integration(
  results, file.path(tempdir(), "geoPick_sites"), export_formats = "csv"
)
#> Exporting results to: /tmp/Rtmpkjp5UI/geoPick_sites
#> Export formats: csv
#> Exported csv format successfully
#> Export complete. Files created: 2
unlink(unlist(status$exported_files))
```
