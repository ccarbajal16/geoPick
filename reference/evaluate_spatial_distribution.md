# Evaluate spatial distribution quality of alternative sites

Evaluate spatial distribution quality of alternative sites

## Usage

``` r
evaluate_spatial_distribution(
  alternative_sites,
  original_sites = NULL,
  existing_sites = NULL,
  study_area_bounds = NULL
)
```

## Arguments

- alternative_sites:

  Data frame with alternative site coordinates

- original_sites:

  Data frame with original site coordinates (optional)

- existing_sites:

  Data frame with existing accessible sites (optional)

- study_area_bounds:

  List with study area boundaries (optional)

## Value

List with spatial distribution metrics

## Examples

``` r
sites <- data.frame(x = c(10, 40, 80, 60, 20), y = c(15, 70, 30, 90, 50))
evaluation <- evaluate_spatial_distribution(
  sites, study_area_bounds = list(xmin = 0, xmax = 100, ymin = 0, ymax = 100)
)
evaluation$spatial_pattern_metrics$nearest_neighbor_index
#> [1] 3.032941
evaluation$coverage_assessment$coverage_proportion
#> [1] 0.525
```
