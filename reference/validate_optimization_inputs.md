# Validate inputs for optimization function

Validate inputs for optimization function

## Usage

``` r
validate_optimization_inputs(
  inaccessible_sites,
  raster_data,
  config,
  buffer_distance,
  existing_sites
)
```

## Arguments

- inaccessible_sites:

  Data frame with site coordinates

- raster_data:

  SpatRaster object

- config:

  Configuration object

- buffer_distance:

  Buffer distance

- existing_sites:

  Existing sites (optional)

## Value

TRUE if valid, throws error if invalid
