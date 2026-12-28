# Calculate slope-based constraint scores

Calculate slope-based constraint scores

## Usage

``` r
calculate_slope_constraint_score(
  candidate_sites,
  max_slope,
  penalty_function = "linear"
)
```

## Arguments

- candidate_sites:

  Data frame with site coordinates and slope

- max_slope:

  Maximum acceptable slope (degrees or percent)

- penalty_function:

  Penalty function for excessive slopes

## Value

Vector of constraint scores
