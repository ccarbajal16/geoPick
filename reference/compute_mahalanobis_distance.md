# Calculate Mahalanobis distance

Calculate Mahalanobis distance

## Usage

``` r
compute_mahalanobis_distance(
  target_values,
  candidate_values,
  covariance_matrix
)
```

## Arguments

- target_values:

  Target environmental values (numeric vector)

- candidate_values:

  Candidate environmental values (matrix or data.frame)

- covariance_matrix:

  Covariance matrix for distance calculation

## Value

Numeric vector of Mahalanobis distances

## Examples

``` r
candidates <- data.frame(temp = c(15.2, 16.1, 14.8), precip = c(790, 820, 780))
compute_mahalanobis_distance(c(15, 800), candidates,
                             covariance_matrix = diag(c(0.5, 400)))
#> [1] 0.5744563 1.8493242 1.0392305
```
