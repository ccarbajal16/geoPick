# Extract raster values that fall within a buffer polygon

Extract raster values that fall within a buffer polygon

## Usage

``` r
extract_buffer_data(
  raster_data,
  buffer_zone,
  site_coords,
  buffer_distance,
  max_samples = 1000
)
```

## Arguments

- raster_data:

  SpatRaster with environmental layers

- buffer_zone:

  SpatVector polygon defining the buffer

- site_coords:

  Numeric x and y coordinates of the search center.

- buffer_distance:

  Search radius in projected map units.

- max_samples:

  Maximum number of candidate points to sample.

## Value

Data frame with coordinates and raster values inside the buffer
