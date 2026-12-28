# Memory-efficient candidate sampling for large datasets

Memory-efficient candidate sampling for large datasets

## Usage

``` r
sample_candidates_efficiently(
  candidate_sites,
  max_candidates = 1000,
  sampling_method = "spatial"
)
```

## Arguments

- candidate_sites:

  Large candidate sites data.frame

- max_candidates:

  Maximum candidates to consider

- sampling_method:

  Sampling method ("random", "spatial", "stratified")

## Value

Sampled candidate sites
