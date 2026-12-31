# Compare predictive performance after ECSSR replacement

Fit the same regression procedure to the original, retained and adapted
designs. Evaluate all three on the same independent spatial holdout. Use
the original as a retrospective reference only when observations exist.

## Usage

``` r
validate_ecssr(
  design,
  observations,
  holdout,
  raster_data,
  min_separation = 0,
  predict_fun = NULL
)
```

## Arguments

- design:

  Output of
  [`ecssr_design()`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md).

- observations:

  Data frame of measurements with `site_id`, `x`, `y`, and numeric
  `response`. Omit sites without measurements. Each replacement requires
  its own measurement; the original response is never transferred.

- holdout:

  Data frame with the same columns for a spatial region set aside before
  planning. Neither its IDs nor its raster cells may occur in the
  original or candidate pool.

- raster_data:

  Same predictor raster used for the design.

- min_separation:

  Minimum distance in map units from each holdout point to the entire
  planning frame. Set this for the study's spatial scale.

- predict_fun:

  Optional function of `(train_x, train_y, test_x)` returning one finite
  prediction per test row. Predictors are numeric matrices. The default
  is ordinary least squares with an intercept. Fit any preprocessing
  only on the training rows.

## Value

List with `metrics` (sample sizes, status, RMSE, MAE, predictive
R-squared and environmental energy) and `predictions` by holdout ID.
Incomplete designs are marked `missing_observations` instead of silently
dropping rows. R-squared is undefined for a constant holdout response.

## Details

This function evaluates one fixed spatial split. For blocked
cross-validation, rebuild the design inside each training split before
calling this function. Do not tune weights on the evaluation blocks.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
                 ymin = 0, ymax = 10, crs = "EPSG:32618")
r <- terra::setValues(r, c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8))
sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)
design <- ecssr_design(sites[c(1, 2, 4, 5), ], c("b", "e"),
                       candidates = sites[c(3, 6, 7), ],
                       raster_data = r, buffer_distance = 22)

# Measurements at the visited sites and in a separate holdout area
measured <- transform(sites, response = c(3, 4, 3.5, 5, 3.8, 3.5, 4.2, 3.4, 4.6))
result <- validate_ecssr(design, measured[1:7, ], measured[8:9, ], r)
result$metrics
#>     design n  energy n_test status r2          mae         rmse
#> 1 original 4 0.00000      2     ok  1 0.000000e+00 0.000000e+00
#> 2 retained 2 0.11250      2     ok  1 0.000000e+00 0.000000e+00
#> 3  adapted 4 0.03125      2     ok  1 2.220446e-16 3.140185e-16
```
