# Calculate elevation-based constraint scores

Calculate elevation-based constraint scores

## Usage

``` r
calculate_elevation_constraint_score(
  candidate_sites,
  min_elevation = NULL,
  max_elevation = NULL,
  penalty_function = "linear"
)
```

## Arguments

- candidate_sites:

  Data frame with site coordinates and elevation

- min_elevation:

  Minimum acceptable elevation

- max_elevation:

  Maximum acceptable elevation

- penalty_function:

  Penalty function for out-of-range elevations

## Value

Vector of constraint scores
