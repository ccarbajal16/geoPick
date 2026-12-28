# Calculate accessibility scores based on user-defined constraints

Calculate accessibility scores based on user-defined constraints

## Usage

``` r
calculate_accessibility_scores(
  candidate_sites,
  accessibility_constraints = NULL,
  constraint_weights = NULL
)
```

## Arguments

- candidate_sites:

  Data frame with candidate site coordinates and attributes

- accessibility_constraints:

  List of accessibility constraint specifications

- constraint_weights:

  Vector of weights for different constraint types

## Value

Vector of accessibility scores (0-1, higher is better)
