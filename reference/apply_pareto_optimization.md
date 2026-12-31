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

## Examples

``` r
criteria <- cbind(similarity = c(0.9, 0.7, 0.8), spatial = c(0.4, 0.8, 0.6))
apply_pareto_optimization(criteria)
#> [1] 1 2 3
```
