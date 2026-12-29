# Screen replacement locations against field access rules

Hard limits are checked before environmental scoring. They apply to
potential replacements only, never to retained sites. Unknown access
values and missing predictor values are not considered feasible.

## Usage

``` r
assess_accessibility(candidates, raster_data, accessibility)
```

## Arguments

- candidates:

  Data frame with `site_id`, `x`, `y`, and optionally a numeric
  `accessibility` preference from 0 to 1. Supply coordinates in the
  projected CRS of `raster_data`.

- raster_data:

  Projected environmental `SpatRaster`. Keep predictor values at the
  original sites even where access is prohibited.

- accessibility:

  Named list with one or more of these rules:

  - `exclusion_mask`: one raster layer; 0 allows a visit, 1 excludes it.

  - `slope` and `max_slope`: slope raster and inclusive limit in the
    same units (for example, both in degrees).

  - `roads` and `max_road_distance`: projected `SpatVector` of roads
    (lines) or access points and maximum straight-line distance in
    metres. This does not measure path length or check for barriers.

  - `travel_cost` and `max_cost`: raster of accumulated travel cost from
    access points and inclusive budget in matching units (e.g. minutes).
    Use accumulated costs, not per-cell friction.

  Raster rules must have one layer on the predictor grid. Missing,
  infinite or negative costs and slopes exclude a site. All limits are
  inclusive. Deliberately exclude any evaluation region before planning.

## Value

A row per candidate with coordinates, measured access variables,
`feasible`, first exclusion `reason` and `accessibility` (missing if
excluded). Use
[`ecssr_design()`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md)
to filter before selecting replacements.

## Details

Among feasible sites the preference is the minimum of the supplied
preference (default 1) and `1 - value / limit` for each road distance or
travel budget. A zero limit accepts only zero, with preference 1. The
slope and mask are hard filters only. A zero preference is not a veto.
Screening cannot verify landowner permission or actual field conditions.
