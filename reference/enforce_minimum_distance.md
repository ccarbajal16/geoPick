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
