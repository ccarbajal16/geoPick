# Rank candidates by composite scores

Rank candidates by composite scores

## Usage

``` r
rank_candidates(composite_scores, tie_breaking = "random")
```

## Arguments

- composite_scores:

  Vector of composite scores

- tie_breaking:

  Method for handling ties ("random", "first", "average")

## Value

Vector of ranks (1 = best)

## Examples

``` r
rank_candidates(c(0.7, 0.9, 0.8), tie_breaking = "first")
#> [1] 3 1 2
```
