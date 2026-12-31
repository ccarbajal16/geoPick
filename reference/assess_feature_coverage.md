# Measure changes in environmental coverage after site replacement

Compare the original, retained and adapted ECSSR designs at identical
reference locations. This diagnostic never selects or moves sites.

## Usage

``` r
assess_feature_coverage(design, raster_data, domain)
```

## Arguments

- design:

  Output of
  [`ecssr_design()`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md).

- raster_data:

  Same continuous predictor raster used in `design`.

- domain:

  Data frame of unique `x`, `y` reference coordinates in the raster CRS.
  Use a representative grid or a fixed sample of the prediction domain,
  not just the feasible reserves. Rows have equal weight.

## Value

`summary` gives the mean, 95th percentile and maximum gap plus the
average positive increase from the original (losses are not cancelled by
gains elsewhere). `locations` gives per-location gaps and the signed
adapted-minus-original `change`. Empty designs have missing gaps.
`predictors` lists the nonconstant layers used.

## Details

Each continuous predictor is scaled by its range over the supplied
domain. Constant domain predictors are omitted. The coverage gap is the
smallest root mean squared difference in scaled predictors to a site in
the design. Lower is better. This is not a probability of extrapolation
or a predictive error estimate. Keep the domain fixed across
comparisons. When tuning replacements, do not use a held-out validation
region.

## See also

[`validate_ecssr()`](https://ccarbajal16.github.io/geoPick/reference/validate_ecssr.md)

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
                 ymin = 0, ymax = 10, crs = "EPSG:32618")
r <- terra::setValues(r, c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8))
sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)
design <- ecssr_design(sites[c(1, 2, 4, 5), ], c("b", "e"),
                       candidates = sites[c(3, 6, 7), ],
                       raster_data = r, buffer_distance = 22)
coverage <- assess_feature_coverage(design, r, domain = sites[c("x", "y")])
coverage$summary
#>     design n  mean_loss max_gap p95_gap   mean_gap
#> 1 original 4 0.00000000     0.2    0.20 0.08888889
#> 2 retained 2 0.15555556     0.5    0.46 0.24444444
#> 3  adapted 4 0.02777778     0.2    0.18 0.05555556
```
