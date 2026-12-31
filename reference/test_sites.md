# Test Sites Dataset

A small subset of 5 inaccessible sites selected from different
ecosystems for quick testing and examples. This dataset is ideal for
learning the package functionality without long processing times.

## Usage

``` r
test_sites
```

## Format

A data frame with 5 rows and 7 variables:

- site_id:

  Character. Test site identifier ("TEST_01" to "TEST_05")

- x:

  Numeric. X coordinate in projected coordinate system

- y:

  Numeric. Y coordinate in projected coordinate system

- ecosystem:

  Character. Ecosystem type ("forest", "grassland", "wetland")

- elevation:

  Numeric. Elevation in meters above sea level

- established:

  Date. Date when the site was originally established

- priority:

  Character. Site priority level

- reason_inaccessible:

  Character. Reason why site became inaccessible

## Source

Subset of the main inaccessible_sites dataset

## Details

This dataset includes one site from each major ecosystem type plus
additional sites to demonstrate various scenarios. It's perfect for:

- Learning package functionality

- Quick testing of configurations

- Vignette examples

- Performance benchmarking

## Examples

``` r
data(test_sites)
data(test_environmental_data)

# Build a raster from the gridded variables. The coordinates are synthetic,
# so any projected coordinate system serves.
grid <- as.data.frame(test_environmental_data)
grid <- grid[c("x", "y", "temperature", "precipitation", "elevation")]
r <- terra::rast(grid, type = "xyz", crs = "EPSG:32618")

results <- suppressMessages(
  optimize_alternative_sites(test_sites, r, buffer_distance = 50)
)
print(results)
#> Alternative Sites Selection Results
#> ===================================
#> Alternative sites found: 5 
#> Success rate: 100 %
#> Mean similarity score: 0.89 
#> Processing time: 0.09 seconds
```
