# Calculate Euclidean distance with normalization

Calculate Euclidean distance with normalization

## Usage

``` r
compute_euclidean_distance(target_values, candidate_values, normalized = FALSE)
```

## Arguments

- target_values:

  Target environmental values (numeric vector)

- candidate_values:

  Candidate environmental values (matrix or data.frame)

- normalized:

  Logical, whether data is already normalized

## Value

Numeric vector of Euclidean distances

## Examples

``` r
candidates <- data.frame(temp = c(15.2, 16.1, 14.8), precip = c(790, 820, 780))
compute_euclidean_distance(c(15, 800), as.matrix(candidates))
#> [1] 0.2935450 0.9828409 0.5231335
```
