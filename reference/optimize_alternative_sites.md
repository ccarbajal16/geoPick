# Optimize Alternative Site Selection

Main function for optimizing alternative site selection with advanced
algorithms. Integrates environmental similarity, spatial optimization,
and multi-criteria decision making to find high-quality replacement
sites for inaccessible locations.

## Usage

``` r
optimize_alternative_sites(
  inaccessible_sites,
  raster_data,
  config = create_optimization_config(),
  buffer_distance = 250,
  existing_sites = NULL
)
```

## Arguments

- inaccessible_sites:

  Data frame with x,y coordinates of inaccessible sites. Must contain
  columns named 'x' and 'y' with numeric coordinates.

- raster_data:

  SpatRaster object containing environmental covariates. Use one or more
  layers in the same projected coordinate system as the sites.

- config:

  optimization_config object with algorithm parameters. Created using
  [`create_optimization_config`](https://ccarbajal16.github.io/geoPick/reference/create_optimization_config.md).

- buffer_distance:

  Buffer distance in map units around each inaccessible site where
  alternative sites will be searched. Default is 250 units.

- existing_sites:

  Optional data frame with coordinates of existing accessible sites.
  Used for spatial optimization to maintain good distribution patterns.

## Value

A `selection_results` object containing:

- alternative_sites:

  Data frame with selected alternative sites and their scores

- quality_metrics:

  Comprehensive quality assessment metrics

- diagnostics:

  Diagnostic information and failure analysis

- processing_info:

  Processing time and algorithm information

## Details

This function implements a comprehensive workflow for alternative site
selection:

1\. **Candidate Extraction**: Identifies potential alternative sites
within buffer zones around inaccessible locations 2. **Environmental
Similarity**: Calculates similarity between inaccessible and candidate
sites using advanced distance metrics 3. **Separation**: Excludes
candidates closer than `min_distance` to an existing site. For nearest
existing distance d and search radius r, the spatial score is d/(d+r),
or 0.5 if no existing sites are supplied. 4. **Scoring**: Returns the
highest weighted score among eligible points, optionally restricting the
choice to the Pareto frontier. Ties go to the first sampled point. The
default accessibility score is 1; verify access separately before
fieldwork.

Each original site is processed independently. Use
[`optimize_spatial_selection`](https://ccarbajal16.github.io/geoPick/reference/optimize_spatial_selection.md)
for joint selection of multiple sites.

## See also

[`create_optimization_config`](https://ccarbajal16.github.io/geoPick/reference/create_optimization_config.md)
for configuration options,
[`calculate_environmental_similarity`](https://ccarbajal16.github.io/geoPick/reference/calculate_environmental_similarity.md)
for similarity methods,
[`optimize_spatial_selection`](https://ccarbajal16.github.io/geoPick/reference/optimize_spatial_selection.md)
for spatial optimization,
[`evaluate_spatial_distribution`](https://ccarbajal16.github.io/geoPick/reference/evaluate_spatial_distribution.md)
for quality assessment

## Author

Carlos Carbajal

## Examples

``` r
sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
r <- terra::rast(nrows = 20, ncols = 20, xmin = 0, xmax = 400,
                 ymin = 0, ymax = 400, crs = "EPSG:32618")
r <- terra::setValues(r, seq_len(terra::ncell(r)))
config <- create_optimization_config(
  performance_config = list(parallel_processing = FALSE)
)
set.seed(42)
results <- optimize_alternative_sites(sites, r, config, buffer_distance = 50)
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-28 04:05:27 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 50 map units
#> Environmental layers: 1 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: mahalanobis 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#> 
 [==================================================]  100.0% (3/3)  | Success: 100.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 3 
#> Failed: 0 
#> Success rate: 100.0% 
#> Total time: 00:00 
#> Avg time per site: 0.040 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.17 seconds
#> Success rate: 100 %
#> 
results$alternative_sites
#>          x        y similarity_score spatial_score accessibility_score
#> 1 142.7155 103.6793        0.8619872           0.5                   1
#> 2 158.0581 185.0108        0.8619872           0.5                   1
#> 3 255.9247 285.2312        0.8619872           0.5                   1
#>   composite_score original_site_id
#> 1       0.7671923                1
#> 2       0.7671923                2
#> 3       0.7671923                3
results$diagnostics$failed_sites
#> [1] site_id        failure_reason
#> <0 rows> (or 0-length row.names)
```
