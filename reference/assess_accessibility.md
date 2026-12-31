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

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
                 ymin = 0, ymax = 10, crs = "EPSG:32618")
r <- terra::setValues(r, c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8))
sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)

# Exclude one cell and all slopes above 20 degrees
mask <- terra::setValues(r, c(0, 1, rep(0, 7)))
slope <- terra::setValues(r, c(5, 8, 10, 25, 12, 6, 4, 30, 9))
assess_accessibility(sites, r, list(exclusion_mask = mask, slope = slope,
                                    max_slope = 20))
#>   site_id  x y exclusion_mask slope feasible               reason accessibility
#> 1       a  5 5              0     5     TRUE                 <NA>             1
#> 2       b 15 5              1     8    FALSE     Excluded by mask            NA
#> 3       c 25 5              0    10     TRUE                 <NA>             1
#> 4       d 35 5              0    25    FALSE Exceeded slope limit            NA
#> 5       e 45 5              0    12     TRUE                 <NA>             1
#> 6       f 55 5              0     6     TRUE                 <NA>             1
#> 7       g 65 5              0     4     TRUE                 <NA>             1
#> 8       h 75 5              0    30    FALSE Exceeded slope limit            NA
#> 9       i 85 5              0     9     TRUE                 <NA>             1
```
