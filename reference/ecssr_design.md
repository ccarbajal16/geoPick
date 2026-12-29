# Adapt a sampling design using environmental and spatial constraints

Experimental Environmentally Constrained Sampling Site Replacement
(ECSSR). Supply feasible alternatives or search locally under access
rules. Site IDs identify physical locations, not sampling assignments.
No response or other site-specific attribute is copied from a displaced
site.

## Usage

``` r
ecssr_design(
  original_sites,
  inaccessible_ids,
  candidates = NULL,
  raster_data,
  buffer_distance,
  min_distance = 0,
  min_similarity = 0,
  weights = c(similarity = 0.4, spatial = 0.2, accessibility = 0, representativeness =
    0.4),
  accessibility = NULL
)
```

## Arguments

- original_sites:

  Data frame with unique `site_id` and numeric `x`, `y`.

- inaccessible_ids:

  IDs in `original_sites` to replace.

- candidates:

  Data frame of accessible alternatives with distinct `site_id`, `x`,
  `y` and optional `accessibility` scores from 0 to 1. Without access
  rules, remove prohibited sites beforehand. When omitted, search raster
  cell centres within `buffer_distance` of lost sites, excluding cells
  occupied by any original site. Overlapping searches share one
  candidate per cell. Generated IDs use the raster cell number.

- raster_data:

  Projected
  [`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
  of continuous predictors. All coordinates must be in this CRS. Do not
  include the prediction target.

- buffer_distance:

  Maximum distance from the original, in map units.

- min_distance:

  Minimum distance to retained and previously selected sites.

- min_similarity:

  Minimum environmental similarity from 0 to 1.

- weights:

  Named nonnegative weights, normalized to sum to one. Set
  `representativeness` to zero for a matched local-only comparison.

- accessibility:

  Hard field access rules as in
  [`assess_accessibility()`](https://ccarbajal16.github.io/geoPick/reference/assess_accessibility.md).
  Required when `candidates` is omitted. These restrictions apply even
  when the accessibility weight is zero. Only feasible reserves enter
  the environmental scaling and ranking.

## Value

An `ecssr_design` list with `original`, `retained` and `adapted` site
tables, an `assignments` audit table, `diagnostics` with design sizes
and energy discrepancies (smaller is closer), and the candidate frame,
weights and raster metadata needed for comparison and validation. When
access rules are supplied, `screening` records all locations checked and
the first reason for each exclusion; `candidates` contains only those
that passed. Inspect `assignments` before fieldwork.

## Details

Each layer is range-scaled once over the original and candidate pool.
Environmental distance is the root mean squared difference across
layers. Similarity is one minus distance. Spatial separation is d/(d+r),
where d is distance to the nearest retained or selected site and r the
search radius (0.5 when there are no such sites). Missing accessibility
scores default to a constant 1 when the column is absent.

Representativeness is one minus half the empirical energy discrepancy
between the successfully displaced sites and their proposed
replacements. The discrepancy is twice the mean cross-set distance minus
the two mean within-set distances, including self-pairs. Retained sites
cancel for equal-sized designs. The reported `energy` instead compares
each actual design with the full original, including when replacements
are incomplete.

Sites with fewer initially eligible candidates are processed first; ties
follow original row order. Equal scores choose the first candidate row.
This is greedy, not a global optimum. It does not preserve survey
inclusion probabilities. Use pre-screened candidates and inspect
unresolved sites. The distribution term is a running average: its
sensitivity to one new point can diminish as more replacements are made.

## See also

[`validate_ecssr()`](https://ccarbajal16.github.io/geoPick/reference/validate_ecssr.md),
[`optimize_alternative_sites()`](https://ccarbajal16.github.io/geoPick/reference/optimize_alternative_sites.md)
