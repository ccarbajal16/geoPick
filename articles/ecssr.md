# ECSSR: from a sampling plan to a spatial prediction test

Does matching the **distribution** of displaced environments improve
predictions, compared with matching each lost site locally? These are
different objectives. This pilot measures both on the simulated
`environmental_data` grid, not on field observations.

Use
[`ecssr_design()`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md)
after choosing your original locations, whether by cLHS, GRTS or another
method. Give each physical location a distinct `site_id`, including
reserves. Supply only accessible candidates. The function never reads
the response. It returns the sites to visit in `adapted`, including the
unchanged sites, and the mapping in `assignments`. Check for unresolved
IDs before fieldwork. This does not reconstruct inclusion probabilities.

## Prepare a retrospective test

Here soil pH plays the role of a response measured **at each location**.
The simulator generates it from elevation plus noise. It is deliberately
absent from the predictor raster. This synthetic grid uses local metre
coordinates; for field data, transform coordinates rather than
relabelling their CRS.

``` r

library(geoPick)
grid <- as.data.frame(environmental_data)
variables <- c("temperature", "precipitation", "elevation", "slope")
env <- terra::rast(grid[c("x", "y", variables)], type = "xyz", crs = "EPSG:3857")

# A fixed lattice of 900 locations: 1 in 9 planned, the rest potential reserves.
ix <- match(grid$x, sort(unique(grid$x))) - 1L
iy <- match(grid$y, sort(unique(grid$y))) - 1L
on_grid <- ix %% 4 == 0 & iy %% 4 == 0
planned <- ix %% 12 == 0 & iy %% 12 == 0
locations <- data.frame(site_id = seq_len(nrow(grid)), x = grid$x, y = grid$y)
measured <- function(rows) {
  data.frame(locations[rows, ], response = grid$soil_ph[rows])
}
```

Divide the domain into five contiguous strips. Reserve a strip and a
30-metre gap **before** forming either the original design or the pool.
Simulate restricted access by excluding the steepest fifth of planned
sites in the training region and applying the same slope cutoff to
reserves. The gap is illustrative, not an estimate of spatial
dependence.

``` r

split_region <- function(block) {
  left <- (block - 1) * 120
  right <- block * 120
  test <- on_grid & grid$x >= left & grid$x < right
  train <- on_grid & (grid$x < left - 30 | grid$x >= right + 30)
  original <- which(train & planned)
  cutoff <- quantile(grid$slope[original], 0.8)
  lost <- original[grid$slope[original] > cutoff]
  pool <- which(train & !planned & grid$slope <= cutoff)
  list(original = original, lost = lost, pool = pool, test = which(test))
}

plan <- function(s, representation) {
  ecssr_design(
    original_sites = locations[s$original, ],
    inaccessible_ids = locations$site_id[s$lost],
    candidates = locations[s$pool, ],
    raster_data = env, buffer_distance = 80, min_distance = 15,
    min_similarity = 0.6,
    weights = c(similarity = 0.4, spatial = 0.2, accessibility = 0,
                representativeness = representation)
  )
}
s <- split_region(1)
design <- plan(s, 0.4)
head(design$assignments)
```

    ##   original_id step replacement_id eligible similarity   spatial accessibility
    ## 1          97    6            105       19  0.8165438 0.2013423             1
    ## 2        1477    3           2437       15  0.8418178 0.2013423             1
    ## 3        1489   10           1493       27  0.8919773 0.3351955             1
    ## 4        2929   11           3409       28  0.8557462 0.3351955             1
    ## 5        5857   12           5861       29  0.8467785 0.3351955             1
    ## 6        5869    9           6821       24  0.8251918 0.3604971             1
    ##   representativeness     score   status reason
    ## 1          0.9339388 0.7404615 replaced   <NA>
    ## 2          0.8991396 0.7366514 replaced   <NA>
    ## 3          0.9537448 0.8053279 replaced   <NA>
    ## 4          0.9558223 0.7916665 replaced   <NA>
    ## 5          0.9581961 0.7890289 replaced   <NA>
    ## 6          0.9495356 0.7819904 replaced   <NA>

``` r

subset(design$assignments, status == "unresolved", select = c(original_id, reason))
```

    ## [1] original_id reason     
    ## <0 rows> (or 0-length row.names)

``` r

design$diagnostics
```

    ##     design  n      energy
    ## 1 original 70 0.000000000
    ## 2 retained 56 0.009267480
    ## 3  adapted 70 0.003094592

The score combines local environmental similarity, separation, optional
accessibility and representativeness. The latter rewards a smaller
multivariate energy discrepancy between the environments lost so far and
those of the replacements. Sites with fewer options go first; prior
choices are not revisited. A zero weight disables that term without
changing the ratio of the other weights. All methods use the same pool
and constraints. See
[`?ecssr_design`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md)
for the scale and exact definitions.

## Compare predictions on a common holdout

For a real campaign, collect new measurements at the selected
coordinates. If a lost site was never observed, omit its row. The
original design then has status `missing_observations`, not an invented
benchmark. The retained and adapted designs can still be evaluated. A
missing replacement measurement prevents evaluation of the adapted
design.

``` r

evaluate <- function(s, design) {
  validate_ecssr(
    design, observations = measured(c(s$original, s$pool)),
    holdout = measured(s$test), raster_data = env, min_separation = 30
  )
}
evaluate(s, design)$metrics
```

    ##     design  n      energy n_test status        r2       mae      rmse
    ## 1 original 70 0.000000000    180     ok 0.2630226 0.2465582 0.3027153
    ## 2 retained 56 0.009267480    180     ok 0.2327659 0.2565275 0.3088668
    ## 3  adapted 70 0.003094592    180     ok 0.2615110 0.2481064 0.3030255

Rebuild both plans within **each** training region. Fit the same linear
regression in all cases and pool out-of-block errors by observation.
`local` is the matched comparison without the distribution term, not a
different optimizer. Compare energy within each block because the range
used for scaling comes from that training frame.

``` r

compare_block <- function(block) {
  s <- split_region(block)
  local <- evaluate(s, plan(s, 0))
  full <- evaluate(s, plan(s, 0.4))
  baseline <- subset(local$metrics, design == "adapted")
  baseline$design <- "local"
  results <- rbind(full$metrics, baseline)
  stopifnot(all(results$status == "ok"))
  data.frame(block = block, results, row.names = NULL)
}
folds <- do.call(rbind, lapply(1:5, compare_block))
summary_table <- do.call(rbind, lapply(split(folds, folds$design), function(d) {
  data.frame(
    mean_train_size = mean(d$n),
    mean_energy = mean(d$energy),
    rmse = sqrt(weighted.mean(d$rmse^2, d$n_test)),
    mae = weighted.mean(d$mae, d$n_test)
  )
}))
round(summary_table, 5)
```

    ##          mean_train_size mean_energy    rmse     mae
    ## adapted             72.0     0.00353 0.31010 0.24813
    ## local               72.0     0.00358 0.31083 0.24884
    ## original            72.0     0.00000 0.30640 0.24392
    ## retained            57.6     0.00927 0.31084 0.24885

``` r

paired <- merge(subset(folds, design == "adapted"), subset(folds, design == "local"),
                by = "block", suffixes = c("_ecssr", "_local"))
with(paired, data.frame(
  block, n_ecssr, n_local,
  delta_energy = energy_ecssr - energy_local,
  delta_rmse = rmse_ecssr - rmse_local
))
```

    ##   block n_ecssr n_local  delta_energy   delta_rmse
    ## 1     1      70      70 -2.330336e-04 -0.002337366
    ## 2     2      70      70  0.000000e+00  0.000000000
    ## 3     3      70      70 -2.929309e-05 -0.001358723
    ## 4     4      70      70  0.000000e+00  0.000000000
    ## 5     5      80      80  0.000000e+00  0.000000000

Negative differences favor ECSSR. In this example the distribution term
lowers RMSE in 2 of five blocks; 3 are tied.

Smaller energy means closer environmental distributions; it is not a
prediction metric. A reduction in energy without a reduction in holdout
RMSE is **not** evidence of better prediction. The five splits overlap
in training locations and are not independent replicates. Do not choose
the weights on these test outcomes. For field studies, predefine the
separation and validation area for the intended prediction task and keep
an independent test set if tuning the design. This pilot does not test
design-based inference or establish a generally superior replacement
policy.
