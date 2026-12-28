# Profile code performance and identify bottlenecks

Profile code performance and identify bottlenecks

## Usage

``` r
profile_optimization_performance(
  inaccessible_sites,
  raster_data,
  config = create_optimization_config(),
  buffer_distance = 250,
  profile_iterations = 5
)
```

## Arguments

- inaccessible_sites:

  Test data for profiling

- raster_data:

  Test raster data

- config:

  Optimization configuration

- buffer_distance:

  Buffer distance for testing

- profile_iterations:

  Number of iterations for profiling

## Value

List with profiling results and recommendations
