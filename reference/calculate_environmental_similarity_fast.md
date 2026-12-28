# Fast environmental similarity calculation for large datasets

Fast environmental similarity calculation for large datasets

## Usage

``` r
calculate_environmental_similarity_fast(
  target_values,
  candidate_values,
  method = "euclidean_fast",
  weights = NULL
)
```

## Arguments

- target_values:

  Target environmental values

- candidate_values:

  Candidate environmental values

- method:

  Distance metric ("euclidean_fast", "mahalanobis_fast")

- weights:

  Variable weights (optional)

## Value

Similarity scores
