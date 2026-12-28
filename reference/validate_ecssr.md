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
