# Handle constraint violations with penalty functions

Handle constraint violations with penalty functions

## Usage

``` r
handle_constraint_violations(
  constraint_scores,
  violation_penalties = NULL,
  violation_threshold = 0.5
)
```

## Arguments

- constraint_scores:

  Matrix of constraint scores (sites x constraints)

- violation_penalties:

  Vector of penalty multipliers for violations

- violation_threshold:

  Threshold below which a constraint is considered violated

## Value

Adjusted constraint scores with penalties applied
