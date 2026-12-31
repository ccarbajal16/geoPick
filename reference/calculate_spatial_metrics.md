# Calculate spatial distribution quality metrics

Calculate spatial distribution quality metrics

## Usage

``` r
calculate_spatial_metrics(sites, existing_sites = NULL)
```

## Arguments

- sites:

  Spatial coordinates of sites (data.frame with x, y columns)

- existing_sites:

  Existing accessible sites (optional)

## Value

List of spatial quality metrics

## Examples

``` r
sites <- data.frame(x = c(10, 40, 80, 60, 20), y = c(15, 70, 30, 90, 50))
calculate_spatial_metrics(sites)
#> $mean_nearest_neighbor
#> [1] 35.56438
#> 
#> $clustering_index
#> [1] 3.032941
#> 
#> $spatial_evenness
#> [1] 0.3446247
#> 
#> $mean_distance_to_existing
#> [1] NA
#> 
#> $n_sites
#> [1] 5
#> 
```
