# Validate inputs for spatial optimization

Validate inputs for spatial optimization

## Usage

``` r
validate_spatial_inputs(
  candidate_sites,
  n_select,
  existing_sites,
  min_distance,
  optimization_method
)
```

## Arguments

- candidate_sites:

  Candidate sites data.frame

- n_select:

  Number of sites to select

- existing_sites:

  Existing sites (optional)

- min_distance:

  Minimum distance constraint

- optimization_method:

  Optimization method

## Value

No return value, called to stop on invalid inputs
