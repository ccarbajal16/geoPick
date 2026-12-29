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
