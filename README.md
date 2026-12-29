
<!-- README.md is generated from README.Rmd. Please edit that file. -->

# geoPick <img src="man/figures/logo.png" align="right" height="139" alt="geoPick logo" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/ccarbajal16/geoPick/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ccarbajal16/geoPick/actions/workflows/R-CMD-check.yaml)
[![pkgdown](https://github.com/ccarbajal16/geoPick/actions/workflows/pkgdown.yaml/badge.svg)](https://ccarbajal16.github.io/geoPick/)
[![R \>=
4.0.0](https://img.shields.io/badge/R-%E2%89%A5%204.0.0-276DC3?logo=r&logoColor=white)](https://cran.r-project.org/)
[![GitHub
release](https://img.shields.io/github/v/release/ccarbajal16/geoPick)](https://github.com/ccarbajal16/geoPick/releases/latest)
[![License:
MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/ccarbajal16/geoPick/blob/main/LICENSE.md)
[![GitHub last
commit](https://img.shields.io/github/last-commit/ccarbajal16/geoPick)](https://github.com/ccarbajal16/geoPick/commits/main)
<!-- badges: end -->

**geoPick** finds nearby replacements for inaccessible environmental
sampling sites. Give it the original coordinates and a raster of
environmental variables. It returns a table of alternatives, scores for
each replacement, and a reason for each site it could not replace.

It supports two ways of working:

- **Replace individual sites** with `optimize_alternative_sites()`,
  which searches the raster around each inaccessible site.
- **Adapt an existing design and test it** with the experimental ECSSR
  workflow. `ecssr_design()` keeps reachable sites fixed and searches
  for replacements under field access rules. `validate_ecssr()` checks
  predictions on an independent spatial holdout.

## Installation

Use R 4.0 or later. We recommend [pak](https://pak.r-lib.org/), which
installs from GitHub and resolves all dependencies, including `terra`,
in one step:

``` r
# install.packages("pak")
pak::pak("ccarbajal16/geoPick")
```

To reproduce an analysis, install a tagged
[release](https://github.com/ccarbajal16/geoPick/releases) instead of
the development version:

``` r
pak::pak("ccarbajal16/geoPick@v1.1.0")
```

`remotes::install_github("ccarbajal16/geoPick")` also works. The
articles are available on the [package
website](https://ccarbajal16.github.io/geoPick/).

## Quick start

This example creates a small environmental gradient in memory. No files
or downloads are needed after installation.

``` r
library(geoPick)
library(terra)

sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
environmental <- rast(
  nrows = 20, ncols = 20, xmin = 0, xmax = 400, ymin = 0, ymax = 400,
  crs = "EPSG:32618"
)
values(environmental) <- seq_len(ncell(environmental))
names(environmental) <- "elevation"

config <- create_optimization_config(
  performance_config = list(parallel_processing = FALSE)
)
set.seed(42)
result <- optimize_alternative_sites(
  inaccessible_sites = sites,
  raster_data = environmental,
  config = config,
  buffer_distance = 50
)
```

``` r
result$quality_metrics$success_rate
#> [1] 1
round(result$alternative_sites[, c("original_site_id", "x", "y",
                                   "similarity_score", "composite_score")], 3)
#>   original_site_id       x       y similarity_score composite_score
#> 1                1 142.716 103.679            0.862           0.767
#> 2                2 158.058 185.011            0.862           0.767
#> 3                3 255.925 285.231            0.862           0.767
```

`original_site_id` is the **row number** in `sites`. To recover the
original coordinates even when some sites fail, use
`sites[result$alternative_sites$original_site_id, ]`. The search samples
candidate points, so set a seed to reproduce a run.

## Use your own data

- **Coordinates:** supply finite numeric `x` and `y` columns in the same
  projected coordinate system as your raster. Distances use coordinate
  units. For a search in metres, project both sites and raster to a
  suitable local CRS in metres first. Do not pass longitude and latitude
  with a metre radius.
- **Environmental layers:** use `terra::rast("path/to/layers.tif")` to
  read one or more layers. Check coverage and missing values around each
  site.
- **Existing sites:** pass a second `x`, `y` data frame as
  `existing_sites` to exclude candidates too close to those locations.
  This does not enforce separation between replacements chosen in
  independent searches.

``` r
config <- create_optimization_config(
  similarity_config = list(method = "euclidean", threshold = 0.7),
  spatial_config = list(min_distance = 20),
  performance_config = list(parallel_processing = FALSE)
)
existing <- data.frame(x = 110, y = 100)
set.seed(42)
result <- optimize_alternative_sites(
  sites, environmental, config, buffer_distance = 50, existing_sites = existing
)
```

## Check the results

``` r
result$diagnostics$algorithm_parameters
result$diagnostics$failed_sites
result$diagnostics$processing_errors
```

The optimizer can adapt the similarity method to the data. It keeps your
threshold, minimum distance, weights, and selection strategy. For each
original site it scores **all eligible sampled points** and takes the
highest weighted score. With `selection_strategy = "pareto_optimal"` it
first excludes points that another candidate matches or beats on every
criterion and beats on at least one. Ties go to the first sampled point.

The default weights are 60% environmental similarity, 30% spatial
separation, and 10% accessibility. For a nearest existing site at
distance `d` and search radius `r`, separation is `d / (d + r)`. Without
existing sites it is 0.5 for every point. Accessibility is fixed at 1,
so **verify access separately**. For joint selection of multiple points,
use `optimize_spatial_selection()`.

| If you see… | Check… |
|:---|:---|
| No candidate sites found in buffer | Coordinate system, raster extent, missing cells, and radius |
| No candidates meet similarity threshold | Environmental layers and the effective threshold |
| No candidates meet the minimum distance | Existing sites, `min_distance`, and search radius |
| A processing error | The original row number and message in `processing_errors` |

## ECSSR: from a sampling plan to a spatial prediction test

Replacing sites one at a time can shift the design away from the
environments it was meant to cover. The experimental ECSSR workflow
(Environmentally Constrained Sampling Site Replacement) adapts the
**whole design** instead. It then checks whether the adapted design
still supports good predictions. Supply a pre-screened pool of reserves
or ask geoPick to search nearby raster cells. Each replacement is used
at most once.

**Search under field constraints.** This example continues the quick
start. Only B needs a replacement. The example mask prohibits visits to
a strip through B, and the road is an illustrative line in the raster
CRS.

``` r
original <- transform(sites, site_id = c("A", "B", "C"))
road <- vect("LINESTRING (150 0, 150 400)", crs = crs(environmental))
rules <- list(
  exclusion_mask = abs(init(environmental, "x") - 200) < 20,
  roads = road, max_road_distance = 50
)
plan <- ecssr_design(
  original, "B", raster_data = environmental, buffer_distance = 80,
  min_distance = 40, min_similarity = 0.7, accessibility = rules
)
plan$adapted
#>     site_id   x   y
#> 1         A 100 100
#> 15 cell_209 170 190
#> 3         C 300 300
plan$assignments[, c("original_id", "replacement_id", "status", "reason")]
#>   original_id replacement_id   status reason
#> 1           B       cell_209 replaced   <NA>
```

`plan$screening` records the candidate locations and reasons for
exclusions. Mandatory limits still apply with a zero accessibility
weight. Road distance is **straight-line distance in metres**, not
walking distance. For a time budget use `travel_cost` (accumulated
minutes) and `max_cost`. See `?assess_accessibility` for slope limits,
exclusions and missing data. Check the proposed locations and
permissions before visiting them.

**Use existing reserves instead.** The workflow below takes a table you
have already screened. You can also apply `accessibility = rules` to
that table if it uses the same grid and coordinate system.

All tables need `site_id`, `x` and `y` in the CRS of the projected
raster. Candidates can carry an `accessibility` score from 0 to 1.
Observations and the holdout also need a numeric `response`.

**Step 1. Adapt the design**

``` r
library(geoPick)
library(terra)

design <- ecssr_design(
  original_sites = original_sites,
  inaccessible_ids = c("S05", "S12", "S18"),
  candidates = accessible_candidates,
  raster_data = environmental_raster,
  buffer_distance = 500,
  min_distance = 100,
  min_similarity = 0.75,
  weights = c(
    similarity = 0.40,
    spatial = 0.20,
    accessibility = 0.10,
    representativeness = 0.30
  )
)
```

**Step 2. Inspect the new design**

``` r
design$adapted      # complete design for field work
design$assignments  # which candidate replaces each original site
design$diagnostics  # environmental representativeness of each design

# Compare environmental coverage on the same reference grid of x, y locations.
coverage <- assess_feature_coverage(design, environmental_raster, domain)
coverage$summary
coverage$locations  # positive change means worse local coverage
```

**Step 3. Validate predictive performance**

Measure the response at every site in the adapted design. Responses are
never copied from the sites that were replaced. Then compare predictions
on a holdout region that was set aside before planning:

``` r
validation <- validate_ecssr(
  design = design,
  observations = field_observations,
  holdout = independent_validation_sites,
  raster_data = environmental_raster,
  min_separation = 250
)

validation$metrics      # RMSE, MAE and predictive R-squared by design
validation$predictions  # predictions for each holdout site
```

For a complete, reproducible run, see the [five-block soil pH
example](https://ccarbajal16.github.io/geoPick/articles/ecssr.html).

## Further reading

- [Getting
  started](https://ccarbajal16.github.io/geoPick/articles/geoPick-introduction.html)
- [Similarity and spatial
  selection](https://ccarbajal16.github.io/geoPick/articles/advanced-optimization.html)
- [Performance
  profiling](https://ccarbajal16.github.io/geoPick/articles/performance-optimization.html)
- [Validation and
  diagnostics](https://ccarbajal16.github.io/geoPick/articles/validation-and-diagnostics.html)
- [ECSSR: from a sampling plan to a spatial prediction
  test](https://ccarbajal16.github.io/geoPick/articles/ecssr.html)
- [Function
  reference](https://ccarbajal16.github.io/geoPick/reference/index.html)

## Development

From a local checkout, run `devtools::install_dev_deps()` once, then
`devtools::test()` and `devtools::check()`. See
[Contributing](CONTRIBUTING.md), the [Code of
Conduct](CODE_OF_CONDUCT.md), and the [changelog](NEWS.md).

Use `citation("geoPick")` for citation details. Released under the [MIT
license](LICENSE.md).
