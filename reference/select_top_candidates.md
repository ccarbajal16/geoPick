# Select top N candidates with optional diversity constraints

Select top N candidates with optional diversity constraints

## Usage

``` r
select_top_candidates(
  composite_scores,
  n_select = 1,
  diversity_threshold = NULL,
  diversity_matrix = NULL
)
```

## Arguments

- composite_scores:

  Vector of composite scores

- n_select:

  Number of candidates to select

- diversity_threshold:

  Minimum diversity score between selections

- diversity_matrix:

  Optional matrix of diversity scores between candidates

## Value

Indices of selected candidates

## Examples

``` r
select_top_candidates(c(0.7, 0.9, 0.8), n_select = 2)
#> [1] 2 3
```
