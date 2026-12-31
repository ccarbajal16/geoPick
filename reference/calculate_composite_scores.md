# Calculate composite scores combining multiple criteria

Calculate composite scores combining multiple criteria

## Usage

``` r
calculate_composite_scores(criteria_matrix, weights, method = "weighted_sum")
```

## Arguments

- criteria_matrix:

  Matrix of criteria scores (sites x criteria)

- weights:

  Vector of criteria weights

- method:

  Combination method

## Value

Vector of composite scores

## Examples

``` r
criteria <- cbind(similarity = c(0.9, 0.7, 0.8), spatial = c(0.4, 0.8, 0.6))
calculate_composite_scores(criteria, weights = c(0.6, 0.4))
#> [1] 0.6 0.4 0.5
```
