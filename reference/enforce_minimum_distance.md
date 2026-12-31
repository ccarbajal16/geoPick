# Enforce minimum distance constraints between sites

Enforce minimum distance constraints between sites

## Usage

``` r
enforce_minimum_distance(candidate_sites, selected_sites = NULL, min_distance)
```

## Arguments

- candidate_sites:

  Data.frame with candidate site coordinates

- selected_sites:

  Data.frame with already selected sites

- min_distance:

  Minimum allowed distance between sites

## Value

Logical vector indicating which candidates satisfy constraints

## Examples

``` r
sites <- data.frame(x = c(10, 40, 80, 60, 20), y = c(15, 70, 30, 90, 50))
selected <- data.frame(x = 15, y = 20)
enforce_minimum_distance(sites, selected, min_distance = 30)
#> [1] FALSE  TRUE  TRUE  TRUE  TRUE
```
