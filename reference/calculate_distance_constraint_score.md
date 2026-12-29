# Calculate distance-based constraint scores

Calculate distance-based constraint scores

## Usage

``` r
calculate_distance_constraint_score(
  candidate_sites,
  road_data,
  max_distance,
  penalty_function = "linear"
)
```

## Arguments

- candidate_sites:

  Data frame with site coordinates

- road_data:

  Projected SpatVector of roads or access points

- max_distance:

  Maximum acceptable straight-line distance in metres

- penalty_function:

  Function to calculate penalty ("linear", "exponential", "step")

## Value

Vector of constraint scores
