# Extract raster data efficiently for candidate sites

Extract raster data efficiently for candidate sites

## Usage

``` r
extract_candidate_data(
  raster_data,
  candidate_coords,
  buffer_distance,
  chunk_size = 1000,
  use_parallel = TRUE
)
```

## Arguments

- raster_data:

  SpatRaster object

- candidate_coords:

  Coordinates of candidate sites

- buffer_distance:

  Buffer distance for extraction

- chunk_size:

  Number of sites to process in each chunk

- use_parallel:

  Whether to use parallel processing

## Value

Data frame with extracted environmental values
