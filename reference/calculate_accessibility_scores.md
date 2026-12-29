# Calculate accessibility scores based on user-defined constraints

Calculate accessibility scores based on user-defined constraints

## Usage

``` r
calculate_accessibility_scores(
  candidate_sites,
  accessibility_constraints = NULL,
  constraint_weights = NULL
)
```

## Arguments

- candidate_sites:

  Data frame with candidate site coordinates and attributes

- accessibility_constraints:

  List of soft scoring specifications. For `distance_to_road` supply
  `road_data` (projected `SpatVector` of lines or points in the
  candidates' CRS) and `max_distance` in metres. For
  `land_use_restriction` supply a `landuse` column or a single-layer
  `landuse_data` raster matching the coordinate system of the
  candidates. Use
  [`assess_accessibility()`](https://ccarbajal16.github.io/geoPick/reference/assess_accessibility.md)
  for mandatory exclusions.

- constraint_weights:

  Vector of weights for different constraint types

## Value

Vector of accessibility scores (0-1, higher is better)
