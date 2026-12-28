# Multi-criteria selection of alternative sites

Multi-criteria selection of alternative sites

## Usage

``` r
multi_criteria_selection(
  similarity_scores,
  spatial_scores,
  accessibility_scores = NULL,
  weights = c(0.6, 0.3, 0.1),
  method = "weighted_sum"
)
```

## Arguments

- similarity_scores:

  Environmental similarity scores

- spatial_scores:

  Spatial optimization scores

- accessibility_scores:

  Accessibility constraint scores

- weights:

  Criteria weights (similarity, spatial, accessibility)

- method:

  Decision making method ("weighted_sum", "pareto")

## Value

List with ranked candidates and composite scores
