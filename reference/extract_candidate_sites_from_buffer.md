# Extract candidate sites from buffer zone around target site

Extract candidate sites from buffer zone around target site

## Usage

``` r
extract_candidate_sites_from_buffer(
  site_coords,
  raster_data,
  buffer_distance,
  config
)
```

## Arguments

- site_coords:

  Target site coordinates

- raster_data:

  Environmental raster data

- buffer_distance:

  Buffer distance

- config:

  Optimization configuration

## Value

Data frame with candidate sites and environmental values
