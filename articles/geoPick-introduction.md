# Introduction to Alternative Sites Optimization

## Overview

The `geoPick` package provides advanced algorithms for optimizing
alternative sampling site selection when original locations become
inaccessible. This is a common challenge in environmental monitoring,
ecological research, and field studies where sites may become
unavailable due to access restrictions, environmental changes, or
logistical constraints.

## Key Features

- **Advanced Environmental Similarity**: Multiple distance metrics with
  support for mixed data types
- **Spatial Optimization**: Sophisticated algorithms for optimal spatial
  distribution
- **Multi-Criteria Decision Making**: Flexible weighting of multiple
  objectives
- **Performance Optimization**: Efficient algorithms for large datasets
- **Comprehensive Validation**: Built-in quality assessment and
  diagnostic tools

## Installation

``` r

# Install from CRAN (when available)
install.packages("geoPick")

# Or install development version from GitHub
devtools::install_github("ccarbajal16/geoPick")
```

``` r

library(geoPick)
library(terra)
```

## Basic Workflow

### Step 1: Prepare Your Data

The package requires two main inputs:

1.  **Inaccessible sites**: A data frame with x, y coordinates
2.  **Environmental raster data**: A SpatRaster object with
    environmental layers

``` r

# Create example inaccessible sites
inaccessible_sites <- data.frame(
  site_id = paste0("SITE_", 1:6),
  x = c(120, 180, 240, 300, 360, 420),
  y = c(150, 200, 250, 300, 350, 400)
)

print(inaccessible_sites)
#>   site_id   x   y
#> 1  SITE_1 120 150
#> 2  SITE_2 180 200
#> 3  SITE_3 240 250
#> 4  SITE_4 300 300
#> 5  SITE_5 360 350
#> 6  SITE_6 420 400
```

For this vignette, we’ll create synthetic environmental data. In
practice, you would load real raster data:

``` r

# Load real environmental data
raster_data <- rast("path/to/environmental_layers.tif")
```

``` r

# Create synthetic environmental data for demonstration
raster_data <- create_synthetic_raster(
  extent = c(0, 500, 0, 500),
  n_layers = 5
)

cat("Environmental raster created with", terra::nlyr(raster_data), "layers\n")
#> Environmental raster created with 5 layers
```

### Step 2: Basic Optimization

Run the optimization with default settings:

``` r

# Run basic optimization
results <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  buffer_distance = 75
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 6 
#> Start time: 2026-12-29 18:15:46 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 6 inaccessible sites
#> Buffer distance: 75 map units
#> Environmental layers: 5 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (6/6)  | Success:  33.3%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 6 
#> Completed: 6 
#> Successful: 2 
#> Failed: 4 
#> Success rate: 33.3% 
#> Total time: 00:00 
#> Avg time per site: 0.024 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.19 seconds
#> Success rate: 33.3 %

# View results summary
cat("Processing time:", round(results$processing_info$processing_time, 2), "seconds\n")
#> Processing time: 0.19 seconds
cat("Success rate:", round(results$quality_metrics$success_rate * 100, 1), "%\n")
#> Success rate: 33.3 %
cat("Alternative sites found:", nrow(results$alternative_sites), "\n")
#> Alternative sites found: 2
```

### Step 3: Examine Results

``` r

# View alternative sites
print(results$alternative_sites)
#>          x        y similarity_score spatial_score accessibility_score
#> 1 301.0375 238.1208        0.8035332           0.5                   1
#> 2 322.3419 381.3212        0.8072793           0.5                   1
#>   composite_score original_site_id
#> 1       0.7321199                4
#> 2       0.7343676                5
```

``` r

# Quality metrics
quality <- results$quality_metrics
cat("Mean similarity score:", round(quality$similarity_stats$mean, 3), "\n")
#> Mean similarity score: 0.805
cat("Similarity range:", round(quality$similarity_stats$min, 3), "-", 
    round(quality$similarity_stats$max, 3), "\n")
#> Similarity range: 0.804 - 0.807
```

### Step 4: Visualize Results

``` r

# Create basic visualization
plot(inaccessible_sites$x, inaccessible_sites$y, 
     col = "red", pch = 16, cex = 1.5,
     xlim = c(0, 500), ylim = c(0, 500),
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Alternative Sites Optimization Results")

# Add alternative sites
if (nrow(results$alternative_sites) > 0) {
  points(results$alternative_sites$x, results$alternative_sites$y,
         col = "blue", pch = 17, cex = 1.5)
  
  # Connect original to alternative sites
  for (i in seq_len(nrow(results$alternative_sites))) {
    alt_site <- results$alternative_sites[i, ]
    orig_site <- inaccessible_sites[alt_site$original_site_id, ]
    lines(c(orig_site$x, alt_site$x), c(orig_site$y, alt_site$y), 
          col = "gray", lty = 2)
  }
}

legend("topright", 
       legend = c("Inaccessible Sites", "Alternative Sites"),
       col = c("red", "blue"),
       pch = c(16, 17))
```

![Basic visualization of inaccessible sites (red circles) and their
alternative sites (blue
triangles)](geoPick-introduction_files/figure-html/unnamed-chunk-9-1.png)

Basic visualization of inaccessible sites (red circles) and their
alternative sites (blue triangles)

## Configuration Options

### Creating Custom Configurations

The package provides extensive configuration options through the
[`create_optimization_config()`](https://ccarbajal16.github.io/geoPick/reference/create_optimization_config.md)
function:

``` r

# Create custom configuration
config <- create_optimization_config()

# Customize similarity settings
config$similarity$method <- "mahalanobis"
config$similarity$threshold <- 0.8

# Customize spatial settings
config$spatial$optimization_method <- "simulated_annealing"
config$spatial$max_iterations <- 500

# Customize selection weights
config$selection$criteria_weights <- c(0.7, 0.3, 0.0)  # similarity, spatial, accessibility

print(config)
#> Optimization Configuration
#> ==========================
#> Similarity:
#>   Method: mahalanobis 
#>   Threshold: 0.8 
#>   Normalization: zscore 
#> Spatial:
#>   Algorithm: simulated_annealing 
#>   Min distance: 100 
#>   Max iterations: 500 
#> Selection:
#>   Strategy: weighted_sum 
#>   Criteria weights: =0.7, =0.3, =0 
#> Performance:
#>   Parallel processing: TRUE 
#>   Progress tracking: TRUE
```

### Running with Custom Configuration

``` r

# Run optimization with custom configuration
results_custom <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  config = config,
  buffer_distance = 100
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 6 
#> Start time: 2026-12-29 18:15:46 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 6 inaccessible sites
#> Buffer distance: 100 map units
#> Environmental layers: 5 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (6/6)  | Success:  66.7%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 6 
#> Completed: 6 
#> Successful: 4 
#> Failed: 2 
#> Success rate: 66.7% 
#> Total time: 00:00 
#> Avg time per site: 0.011 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.08 seconds
#> Success rate: 66.7 %

cat("Custom optimization completed!\n")
#> Custom optimization completed!
cat("Success rate:", round(results_custom$quality_metrics$success_rate * 100, 1), "%\n")
#> Success rate: 66.7 %
cat("Mean similarity:", round(results_custom$quality_metrics$similarity_stats$mean, 3), "\n")
#> Mean similarity: 0.853
```

## Similarity Methods

The package supports three main similarity methods:

### 1. Euclidean Distance

- Fastest method
- Good for normalized continuous variables
- Assumes variable independence

``` r

config_euclidean <- create_optimization_config()
config_euclidean$similarity$method <- "euclidean"
config_euclidean$similarity$normalize <- TRUE
```

### 2. Mahalanobis Distance

- Accounts for variable correlations
- Handles different variable scales
- Best for continuous variables with known relationships

``` r

config_mahalanobis <- create_optimization_config()
config_mahalanobis$similarity$method <- "mahalanobis"
config_mahalanobis$similarity$threshold <- 0.8
```

### 3. Gower Distance

- Handles mixed continuous and categorical data
- Appropriate scaling for each variable type
- Most flexible but slower

``` r

config_gower <- create_optimization_config()
config_gower$similarity$method <- "gower"
config_gower$similarity$categorical_vars <- c("layer_4", "layer_5")  # Example categorical variables
```

## Variable Weighting

You can emphasize more important environmental variables:

``` r

# Set variable importance weights
config$similarity$variable_weights <- c(
  layer_1 = 2.5,  # Temperature - very important
  layer_2 = 2.0,  # Precipitation - very important
  layer_3 = 1.5,  # Elevation - moderately important
  layer_4 = 1.2,  # Slope - less important
  layer_5 = 1.0   # Aspect - standard importance
)

# Run with weighted variables
results_weighted <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites[1:3, ],  # Subset for speed
  raster_data = raster_data,
  config = config,
  buffer_distance = 80
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-29 18:15:46 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 80 map units
#> Environmental layers: 5 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (3/3)  | Success:  33.3%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 1 
#> Failed: 2 
#> Success rate: 33.3% 
#> Total time: 00:00 
#> Avg time per site: 0.011 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.05 seconds
#> Success rate: 33.3 %
```

## Spatial Optimization

### Algorithm Options

The package provides several spatial optimization algorithms:

``` r

# Simulated Annealing (good for medium-large problems)
config_sa <- create_optimization_config()
config_sa$spatial$optimization_method <- "simulated_annealing"
config_sa$spatial$max_iterations <- 800

# Genetic Algorithm (good for small-medium problems)
config_ga <- create_optimization_config()
config_ga$spatial$optimization_method <- "genetic"
config_ga$spatial$max_iterations <- 200

# Automatic selection based on problem size
config_auto <- create_optimization_config()
config_auto$spatial$optimization_method <- "auto"
```

### Distance Constraints

You can enforce minimum distances between sites:

``` r

# Create existing accessible sites
existing_sites <- data.frame(
  x = c(100, 200, 400),
  y = c(100, 300, 200)
)

# Configure with distance constraints
config_constrained <- create_optimization_config()
config_constrained$spatial$min_distance <- 50  # Minimum 50 units between sites

# Run with existing sites and constraints
results_constrained <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites[1:4, ],
  raster_data = raster_data,
  config = config_constrained,
  buffer_distance = 90,
  existing_sites = existing_sites
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 4 
#> Start time: 2026-12-29 18:15:47 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 4 inaccessible sites
#> Buffer distance: 90 map units
#> Environmental layers: 5 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (4/4)  | Success:  25.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 4 
#> Completed: 4 
#> Successful: 1 
#> Failed: 3 
#> Success rate: 25.0% 
#> Total time: 00:00 
#> Avg time per site: 0.013 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.07 seconds
#> Success rate: 25 %
```

## Quality Assessment

### Similarity Statistics

``` r

# Calculate detailed similarity statistics
similarity_stats <- calculate_similarity_statistics(
  similarity_scores = results$alternative_sites$similarity_score
)

print(similarity_stats$basic_stats)
#> $count
#> [1] 2
#> 
#> $mean
#> [1] 0.8054063
#> 
#> $median
#> [1] 0.8054063
#> 
#> $sd
#> [1] 0.002648889
#> 
#> $min
#> [1] 0.8035332
#> 
#> $max
#> [1] 0.8072793
#> 
#> $q25
#>       25% 
#> 0.8044697 
#> 
#> $q75
#>       75% 
#> 0.8063428
print(similarity_stats$quality_assessment)
#> $overall_quality
#> [1] "good"
#> 
#> $quality_score
#> [1] 4
#> 
#> $mean_score
#> [1] 0.8054063
#> 
#> $excellent_proportion
#> [1] 0
#> 
#> $good_proportion
#> [1] 1
#> 
#> $acceptable_proportion
#> [1] 1
#> 
#> $recommendations
#> [1] "Consider stricter similarity thresholds"                             
#> [2] "Evaluate variable importance weights"                                
#> [3] "Review distance metric selection (Mahalanobis vs Euclidean vs Gower)"
```

### Spatial Distribution Quality

``` r

# Evaluate spatial distribution
spatial_eval <- evaluate_spatial_distribution(
  alternative_sites = results$alternative_sites
)

print(spatial_eval$spatial_pattern_metrics)
#> $mean_nearest_neighbor
#> [1] 144.7765
#> 
#> $nearest_neighbor_index
#> [1] NA
#> 
#> $mean_distance_to_centroid
#> [1] 72.38823
#> 
#> $spatial_dispersion_index
#> [1] 0
#> 
#> $convex_hull_area
#> [1] 0
#> 
#> $centroid
#> [1] 311.6897 309.7210
#> 
#> $n_sites
#> [1] 2
```

## Performance Considerations

### For Large Datasets

``` r

# Enable performance optimizations
config_performance <- implement_performance_optimizations()

# Enable parallel processing
config_performance$performance$parallel_processing <- TRUE

# Use faster algorithms for large datasets
config_performance$similarity$method <- "euclidean"
config_performance$spatial$optimization_method <- "random"
```

### Memory Management

``` r

# Optimize memory usage for large rasters
memory_strategy <- optimize_memory_usage(
  raster_data = raster_data,
  max_memory_gb = 4
)
```

## Common Use Cases

### 1. Environmental Monitoring

When monitoring stations become inaccessible, find alternatives that
maintain environmental representativeness:

``` r

# Configure for environmental similarity priority
env_config <- create_optimization_config()
env_config$similarity$method <- "mahalanobis"
env_config$similarity$threshold <- 0.85
env_config$selection$criteria_weights <- c(0.8, 0.2, 0.0)  # Emphasize similarity
```

### 2. Ecological Sampling

For ecological studies requiring good spatial coverage:

``` r

# Configure for spatial distribution priority
spatial_config <- create_optimization_config()
spatial_config$spatial$optimization_method <- "genetic"
spatial_config$spatial$min_distance <- 100
spatial_config$selection$criteria_weights <- c(0.5, 0.5, 0.0)  # Balance similarity and spatial
```

### 3. Field Survey Optimization

When accessibility is a major concern:

``` r

# Configure with accessibility constraints
access_config <- create_optimization_config()
access_config$selection$criteria_weights <- c(0.4, 0.3, 0.3)  # Include accessibility
# Add accessibility scoring based on your specific constraints
```

## Next Steps

This introduction covered the basic functionality of the `geoPick`
package. For more advanced topics, see:

- [`vignette("advanced-optimization")`](https://ccarbajal16.github.io/geoPick/articles/advanced-optimization.md):
  Advanced configuration and multi-criteria optimization
- [`vignette("performance-optimization")`](https://ccarbajal16.github.io/geoPick/articles/performance-optimization.md):
  Performance tuning for large datasets
- [`vignette("validation-and-diagnostics")`](https://ccarbajal16.github.io/geoPick/articles/validation-and-diagnostics.md):
  Quality assessment and validation techniques

## Getting Help

- Use `?function_name` for function documentation
- Check `vignette(package = "geoPick")` for all available vignettes
- Report issues at: <https://github.com/yourusername/geoPick/issues>

``` r

# Session information
sessionInfo()
#> R version 4.6.2 (2026-10-29)
#> Platform: x86_64-pc-linux-gnu
#> Running under: Ubuntu 26.04.1 LTS
#> 
#> Matrix products: default
#> BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3 
#> LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.32.so;  LAPACK version 3.12.0
#> 
#> locale:
#>  [1] LC_CTYPE=C.UTF-8       LC_NUMERIC=C           LC_TIME=C.UTF-8       
#>  [4] LC_COLLATE=C.UTF-8     LC_MONETARY=C.UTF-8    LC_MESSAGES=C.UTF-8   
#>  [7] LC_PAPER=C.UTF-8       LC_NAME=C              LC_ADDRESS=C          
#> [10] LC_TELEPHONE=C         LC_MEASUREMENT=C.UTF-8 LC_IDENTIFICATION=C   
#> 
#> time zone: UTC
#> tzcode source: system (glibc)
#> 
#> attached base packages:
#> [1] stats     graphics  grDevices utils     datasets  methods   base     
#> 
#> other attached packages:
#> [1] terra_1.9-67       geoPick_1.1.0.9000
#> 
#> loaded via a namespace (and not attached):
#>  [1] cli_3.6.6         knitr_1.53        rlang_1.3.0       xfun_0.64        
#>  [5] otel_0.3.0        textshaping_1.1.0 jsonlite_2.1.0    htmltools_0.5.9  
#>  [9] ragg_1.6.0        sass_0.5.0        rmarkdown_2.33    evaluate_1.0.5   
#> [13] jquerylib_0.1.4   fastmap_1.2.0     yaml_2.3.12       lifecycle_1.0.5  
#> [17] compiler_4.6.2    codetools_0.2-20  fs_2.1.0          Rcpp_1.1.2       
#> [21] systemfonts_1.3.6 digest_0.6.39     R6_2.6.1          bslib_0.12.0     
#> [25] tools_4.6.2       pkgdown_2.2.1     cachem_1.1.0      desc_1.4.3
```
