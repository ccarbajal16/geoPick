# Create standardized output format with all quality metrics

This function creates a comprehensive, standardized output format that
includes all quality metrics, diagnostics, and metadata required for
integration with existing workflows.

## Usage

``` r
create_standardized_output(
  results,
  validation_results = NULL,
  output_format = "standard",
  include_metadata = TRUE
)
```

## Arguments

- results:

  selection_results object from optimization

- validation_results:

  validation_results object (optional)

- output_format:

  Character: "standard", "detailed", or "legacy"

- include_metadata:

  Logical: include processing metadata

## Value

List with standardized output format

## Examples

``` r
sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
r <- terra::rast(nrows = 20, ncols = 20, xmin = 0, xmax = 400,
                 ymin = 0, ymax = 400, crs = "EPSG:32618")
r <- terra::setValues(r, seq_len(terra::ncell(r)))
results <- suppressMessages(
  optimize_alternative_sites(sites, r, buffer_distance = 50)
)
create_standardized_output(results)
#> Creating standardized output format: standard
#> Standardized Alternative Sites Output
#> ====================================
#> Format: standard 
#> Version: 1.0 
#> Created: 2026-12-31 14:43:26 
#> 
#> Summary:
#> - Alternative sites: 3 
#> - Success rate: 100 %
#> - Processing time: 0.17 seconds
#> - Mean similarity: 0.861 
```
