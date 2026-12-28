# Calculate spatial fitness score for optimization

Calculate spatial fitness score for optimization

## Usage

``` r
calculate_spatial_fitness(
  sites,
  existing_sites = NULL,
  weights = c(clustering = 0.4, evenness = 0.3, existing_distance = 0.3)
)
```

## Arguments

- sites:

  Data.frame with x, y coordinates

- existing_sites:

  Existing accessible sites (optional)

- weights:

  Named vector of metric weights

## Value

Spatial fitness score (higher is better)
