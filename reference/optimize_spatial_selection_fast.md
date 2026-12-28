# Fast spatial optimization for large candidate sets

Fast spatial optimization for large candidate sets

## Usage

``` r
optimize_spatial_selection_fast(
  candidate_sites,
  n_select,
  optimization_method = "auto",
  max_iterations = 1000,
  ...
)
```

## Arguments

- candidate_sites:

  Candidate sites data.frame

- n_select:

  Number of sites to select

- optimization_method:

  Optimization method

- max_iterations:

  Maximum iterations (will be reduced for large sets)

- ...:

  Additional parameters

## Value

Optimized selection results
