# Apply Pareto optimization for conflicting objectives

Apply Pareto optimization for conflicting objectives

## Usage

``` r
apply_pareto_optimization(
  criteria_matrix,
  maximize = rep(TRUE, ncol(criteria_matrix))
)
```

## Arguments

- criteria_matrix:

  Matrix of criteria scores

- maximize:

  Vector indicating which criteria to maximize

## Value

Pareto-optimal solution indices
