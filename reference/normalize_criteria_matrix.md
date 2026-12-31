# Normalize criteria matrix to 0-1 scale

Normalize criteria matrix to 0-1 scale

## Usage

``` r
normalize_criteria_matrix(criteria_matrix, method = "min_max")
```

## Arguments

- criteria_matrix:

  Matrix of criteria scores (sites x criteria)

- method:

  Normalization method ("min_max", "z_score", "robust")

## Value

Normalized criteria matrix

## Examples

``` r
criteria <- cbind(similarity = c(0.9, 0.7, 0.8), spatial = c(0.4, 0.8, 0.6))
normalize_criteria_matrix(criteria)
#>      similarity spatial
#> [1,]        1.0     0.0
#> [2,]        0.0     1.0
#> [3,]        0.5     0.5
```
