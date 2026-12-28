# Calculate land use constraint scores

Calculate land use constraint scores

## Usage

``` r
calculate_landuse_constraint_score(
  candidate_sites,
  allowed_landuse,
  landuse_data = NULL,
  penalty_function = "step"
)
```

## Arguments

- candidate_sites:

  Data frame with site coordinates

- allowed_landuse:

  Vector of allowed land use codes

- landuse_data:

  Spatial data with land use information

- penalty_function:

  Penalty for non-allowed land uses

## Value

Vector of constraint scores
