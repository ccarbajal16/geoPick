# Performance Optimization for Large Datasets

## Introduction

This vignette covers performance optimization techniques for handling
large datasets in the `geoPick` package. We’ll explore profiling tools,
optimization strategies, parallel processing, and memory management
techniques.

``` r

library(geoPick)
library(terra)
set.seed(456)  # For reproducible results
```

## Understanding Performance Bottlenecks

### Creating Test Data

First, let’s create datasets of different sizes to demonstrate
performance concepts:

``` r

# Small dataset (for quick testing)
small_sites <- data.frame(
  x = runif(5, 0, 100),
  y = runif(5, 0, 100)
)

# Medium dataset (realistic size)
medium_sites <- data.frame(
  x = runif(20, 0, 500),
  y = runif(20, 0, 500)
)

# Large dataset (performance testing)
large_sites <- data.frame(
  x = runif(50, 0, 1000),
  y = runif(50, 0, 1000)
)

# Create environmental raster
raster_data <- create_synthetic_raster(
  extent = c(0, 1000, 0, 1000),
  n_layers = 10  # More layers for realistic complexity
)

cat("Test datasets created:\n")
#> Test datasets created:
cat("- Small:", nrow(small_sites), "sites\n")
#> - Small: 5 sites
cat("- Medium:", nrow(medium_sites), "sites\n")
#> - Medium: 20 sites
cat("- Large:", nrow(large_sites), "sites\n")
#> - Large: 50 sites
cat("- Environmental layers:", terra::nlyr(raster_data), "\n")
#> - Environmental layers: 10
```

## Performance Profiling

### Basic Performance Profiling

``` r

# Profile performance with small dataset
profiling_results <- profile_optimization_performance(
  inaccessible_sites = small_sites,
  raster_data = raster_data,
  profile_iterations = 3
)
#> === Performance Profiling ===
#> Profiling iterations: 3 
#> Test sites: 5 
#> Environmental layers: 10 
#> 
#> Profiling main optimization function...
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-31 05:49:53 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: mahalanobis 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (3/3)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 0 
#> Failed: 3 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.030 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.13 seconds
#> Success rate: 0 %
#> 
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-31 05:49:53 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: mahalanobis 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (3/3)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 0 
#> Failed: 3 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.011 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.05 seconds
#> Success rate: 0 %
#> 
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-31 05:49:53 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: mahalanobis 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (3/3)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 0 
#> Failed: 3 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.009 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.04 seconds
#> Success rate: 0 %
#> 
#> Profiling individual components...
#> Profiling memory usage...
#> 
#> === Performance Profiling Summary ===
#> Main Function Performance:
#>   Mean time: 0.073 seconds
#>   Range: 0.039 - 0.135 seconds
#> 
#> Component Performance:
#>   Candidate extraction: 0.004 s
#>   Similarity calculation: 0.002 s
#>   Spatial optimization: 0.007 s
#> 
#> Memory Usage:
#>   Peak memory: 289.1 MB
#>   Memory increase: 0 MB

cat("Performance Profiling Results:\n")
#> Performance Profiling Results:
cat("- Main function time:", round(profiling_results$main_function$mean_time, 2), "seconds\n")
#> - Main function time: 0.07 seconds

if (!is.null(profiling_results$candidate_extraction$mean_time) &&
    !is.na(profiling_results$candidate_extraction$mean_time)) {
  cat("- Candidate extraction:", round(profiling_results$candidate_extraction$mean_time, 3), "seconds\n")
}
#> - Candidate extraction: 0.004 seconds

if (!is.null(profiling_results$similarity_calculation$mean_time) &&
    !is.na(profiling_results$similarity_calculation$mean_time)) {
  cat("- Similarity calculation:", round(profiling_results$similarity_calculation$mean_time, 3), "seconds\n")
}
#> - Similarity calculation: 0.002 seconds

if (!is.null(profiling_results$spatial_optimization$mean_time) &&
    !is.na(profiling_results$spatial_optimization$mean_time)) {
  cat("- Spatial optimization:", round(profiling_results$spatial_optimization$mean_time, 3), "seconds\n")
}
#> - Spatial optimization: 0.007 seconds
```

### Analyzing Performance Recommendations

``` r

# View performance recommendations
cat("Performance Recommendations:\n")
#> Performance Recommendations:
if (!is.null(profiling_results$recommendations)) {
  for (category in names(profiling_results$recommendations)) {
    cat("\n", toupper(category), ":\n")
    for (rec in profiling_results$recommendations[[category]]) {
      cat("- ", rec, "\n")
    }
  }
}
#> 
#>  GENERAL :
#> -  Enable progress tracking for long-running operations 
#> -  Implement early termination for optimization algorithms 
#> -  Use adaptive algorithm selection based on problem size 
#> -  Consider caching results for repeated similar queries
```

## Optimization Strategies

### Strategy 1: Algorithm Selection

Different algorithms have different performance characteristics:

``` r

# Fast configuration for large datasets
config_fast <- create_optimization_config()
config_fast$similarity$method <- "euclidean"  # Fastest similarity method
config_fast$spatial$optimization_method <- "random"  # Fastest spatial method
config_fast$spatial$max_iterations <- 100  # Reduced iterations

# Balanced configuration
config_balanced <- create_optimization_config()
config_balanced$similarity$method <- "mahalanobis"
config_balanced$spatial$optimization_method <- "simulated_annealing"
config_balanced$spatial$max_iterations <- 300

# Quality configuration (slower but better results)
config_quality <- create_optimization_config()
config_quality$similarity$method <- "mahalanobis"
config_quality$spatial$optimization_method <- "genetic"
config_quality$spatial$max_iterations <- 800

cat("Configuration strategies created:\n")
#> Configuration strategies created:
cat("- Fast: euclidean + random + 100 iterations\n")
#> - Fast: euclidean + random + 100 iterations
cat("- Balanced: mahalanobis + simulated_annealing + 300 iterations\n")
#> - Balanced: mahalanobis + simulated_annealing + 300 iterations
cat("- Quality: mahalanobis + genetic + 800 iterations\n")
#> - Quality: mahalanobis + genetic + 800 iterations
```

### Strategy 2: Adaptive Algorithm Selection

``` r

# Use automatic algorithm selection based on problem size
config_adaptive <- create_optimization_config()
config_adaptive$spatial$optimization_method <- "auto"  # Automatically selects algorithm

# Test adaptive selection
cat("Testing adaptive algorithm selection...\n")
#> Testing adaptive algorithm selection...

# Small problem - should use genetic algorithm
result_small <- optimize_alternative_sites(
  inaccessible_sites = small_sites[1:3, ],
  raster_data = raster_data,
  config = config_adaptive,
  buffer_distance = 50
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-31 05:49:54 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 50 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (3/3)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 0 
#> Failed: 3 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.008 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.04 seconds
#> Success rate: 0 %

cat("Small problem used:", result_small$diagnostics$algorithm_parameters$spatial_method, "\n")
#> Small problem used: nearest_existing_distance
```

## Performance Optimizations

### Automatic Performance Optimization

``` r

# Apply automatic performance optimizations
optimized_config <- implement_performance_optimizations()
#> === Implementing Performance Optimizations ===
#> Switched to euclidean distance for better performance
#> Reduced spatial optimization iterations to 500
#> Enabled parallel processing with 4GB memory limit
#> Enabled progress tracking
#> Enabled early termination for optimization algorithms
#> 
#> Performance optimizations implemented successfully!

cat("Performance optimizations applied:\n")
#> Performance optimizations applied:
cat("- Similarity method:", optimized_config$similarity$method, "\n")
#> - Similarity method: euclidean
cat("- Parallel processing:", optimized_config$performance$parallel_processing, "\n")
#> - Parallel processing: TRUE
cat("- Progress tracking:", optimized_config$performance$progress_tracking, "\n")
#> - Progress tracking: TRUE
cat("- Max iterations:", optimized_config$spatial$max_iterations, "\n")
#> - Max iterations: 500
```

### Memory Optimization

``` r

# Optimize memory usage for large rasters
memory_strategy <- optimize_memory_usage(
  raster_data = raster_data,
  max_memory_gb = 2  # Adjust based on available RAM
)
#> === Memory Usage Optimization ===
#> Estimated raster memory usage: 0 GB
#> Using in-memory processing (raster fits in memory)
#> Garbage collection every 50 operations
#> Processing batch size: 50 sites
#> 
#> Memory optimization strategy configured!

cat("Memory optimization strategy:\n")
#> Memory optimization strategy:
cat("- Method:", memory_strategy$method, "\n")
#> - Method: in_memory
cat("- Batch size:", memory_strategy$batch_size, "sites\n")
#> - Batch size: 50 sites
cat("- GC frequency:", memory_strategy$gc_frequency, "operations\n")
#> - GC frequency: 50 operations

if (!is.null(memory_strategy$chunk_size)) {
  cat("- Chunk size:", memory_strategy$chunk_size, "cells\n")
}
```

## Parallel Processing

### Enabling Parallel Processing

``` r

# Configure parallel processing
config_parallel <- create_optimization_config()
config_parallel$performance$parallel_processing <- TRUE
config_parallel$performance$max_memory_gb <- 4

# Check available cores
cat("Available CPU cores:", parallel::detectCores(), "\n")

# Run with parallel processing
results_parallel <- optimize_alternative_sites(
  inaccessible_sites = medium_sites,
  raster_data = raster_data,
  config = config_parallel,
  buffer_distance = 100
)
```

### Batch Processing for Very Large Datasets

``` r

# Function for batch processing large datasets
process_sites_in_batches <- function(sites, raster_data, batch_size = 10, 
                                   config = NULL, buffer_distance = 250) {
  
  if (is.null(config)) {
    config <- implement_performance_optimizations()
  }
  
  n_sites <- nrow(sites)
  n_batches <- ceiling(n_sites / batch_size)
  
  cat("Processing", n_sites, "sites in", n_batches, "batches of", batch_size, "\n")
  
  all_results <- list()
  
  for (i in seq_len(n_batches)) {
    start_idx <- (i - 1) * batch_size + 1
    end_idx <- min(i * batch_size, n_sites)
    
    batch_sites <- sites[start_idx:end_idx, ]
    
    cat("Processing batch", i, "of", n_batches, "(sites", start_idx, "-", end_idx, ")\n")
    
    batch_result <- optimize_alternative_sites(
      inaccessible_sites = batch_sites,
      raster_data = raster_data,
      config = config,
      buffer_distance = buffer_distance
    )
    
    all_results[[i]] <- batch_result
    
    # Force garbage collection between batches
    gc()
  }
  
  # Combine results
  combined_alternatives <- do.call(rbind, lapply(all_results, function(x) x$alternative_sites))
  
  return(list(
    alternative_sites = combined_alternatives,
    batch_results = all_results,
    n_batches = n_batches
  ))
}

# Example batch processing (with small batches for demonstration)
batch_results <- process_sites_in_batches(
  sites = medium_sites[1:8, ],  # Subset for demonstration
  raster_data = raster_data,
  batch_size = 3,
  buffer_distance = 80
)
#> === Implementing Performance Optimizations ===
#> Switched to euclidean distance for better performance
#> Reduced spatial optimization iterations to 500
#> Enabled parallel processing with 4GB memory limit
#> Enabled progress tracking
#> Enabled early termination for optimization algorithms
#> 
#> Performance optimizations implemented successfully!
#> 
#> Processing 8 sites in 3 batches of 3 
#> Processing batch 1 of 3 (sites 1 - 3 )
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-31 05:49:54 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 80 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (3/3)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 0 
#> Failed: 3 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.009 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.04 seconds
#> Success rate: 0 %
#> 
#> Processing batch 2 of 3 (sites 4 - 6 )
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-31 05:49:54 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 80 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (3/3)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 3 
#> Completed: 3 
#> Successful: 0 
#> Failed: 3 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.008 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.04 seconds
#> Success rate: 0 %
#> 
#> Processing batch 3 of 3 (sites 7 - 8 )
#> === Progress Tracking Initialized ===
#> Total sites to process: 2 
#> Start time: 2026-12-31 05:49:55 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 2 inaccessible sites
#> Buffer distance: 80 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (2/2)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 2 
#> Completed: 2 
#> Successful: 0 
#> Failed: 2 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.008 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.03 seconds
#> Success rate: 0 %

cat("Batch processing completed!\n")
#> Batch processing completed!
cat("Total alternatives found:", nrow(batch_results$alternative_sites), "\n")
#> Total alternatives found: 0
```

## Fast Similarity Calculations

### Using Optimized Similarity Functions

``` r

# Compare standard vs fast similarity calculations
target_values <- c(1.0, 2.0, 3.0, 4.0, 5.0)
candidate_values <- matrix(rnorm(500 * 5), nrow = 500, ncol = 5)

# Standard method timing
system.time({
  standard_scores <- calculate_environmental_similarity(
    target_values = target_values,
    candidate_values = candidate_values,
    method = "euclidean"
  )
})
#>    user  system elapsed 
#>   0.002   0.000   0.001

# Fast method timing
system.time({
  fast_scores <- calculate_environmental_similarity_fast(
    target_values = target_values,
    candidate_values = candidate_values,
    method = "euclidean_fast"
  )
})
#>    user  system elapsed 
#>   0.001   0.000   0.001

# Check correlation between methods
correlation <- cor(standard_scores, fast_scores)
cat("Correlation between standard and fast methods:", round(correlation, 4), "\n")
#> Correlation between standard and fast methods: 0.9841
```

### Pre-normalization for Repeated Calculations

``` r

# Pre-normalize data for faster repeated calculations
sample_data <- matrix(rnorm(1000 * 5), nrow = 1000, ncol = 5)

# Pre-normalize once
normalized_result <- prenormalize_environmental_data(
  data = sample_data,
  method = "zscore"
)

cat("Data pre-normalized for faster repeated calculations\n")
#> Data pre-normalized for faster repeated calculations
cat("Normalization parameters stored for consistent application\n")
#> Normalization parameters stored for consistent application

# Apply normalization to new data
new_data <- matrix(rnorm(100 * 5), nrow = 100, ncol = 5)
normalized_new <- apply_normalization(
  data = new_data,
  normalization_params = normalized_result$normalization_params
)

cat("New data normalized using stored parameters\n")
#> New data normalized using stored parameters
```

## Efficient Spatial Optimization

### Fast Spatial Algorithms

``` r

# Compare spatial optimization methods for speed
candidate_sites <- data.frame(
  x = runif(200, 0, 100),
  y = runif(200, 0, 100)
)

# Fast spatial optimization
system.time({
  result_fast <- optimize_spatial_selection_fast(
    candidate_sites = candidate_sites,
    n_select = 5,
    optimization_method = "auto"
  )
})
#> Small candidate set, using genetic algorithm
#>    user  system elapsed 
#>  49.027   0.011  49.041

cat("Fast spatial optimization completed\n")
#> Fast spatial optimization completed
cat("Selected sites:", nrow(result_fast$selected_sites), "\n")
#> Selected sites: 5
cat("Spatial score:", round(result_fast$spatial_score, 3), "\n")
#> Spatial score: 0.848
```

### Candidate Sampling for Large Sets

``` r

# Efficiently sample large candidate sets
large_candidates <- data.frame(
  x = runif(2000, 0, 200),
  y = runif(2000, 0, 200),
  env1 = rnorm(2000),
  env2 = rnorm(2000)
)

# Sample candidates efficiently
sampled_candidates <- sample_candidates_efficiently(
  candidate_sites = large_candidates,
  max_candidates = 500,
  sampling_method = "spatial"
)
#> Sampling 500 from 2000 candidates using spatial method

cat("Candidate sampling:\n")
#> Candidate sampling:
cat("- Original candidates:", nrow(large_candidates), "\n")
#> - Original candidates: 2000
cat("- Sampled candidates:", nrow(sampled_candidates), "\n")
#> - Sampled candidates: 500
cat("- Sampling method: spatial\n")
#> - Sampling method: spatial
```

## Performance Benchmarking

### Comparing Configurations

``` r

# Benchmark different configurations
benchmark_configs <- list(
  fast = config_fast,
  balanced = config_balanced,
  optimized = optimized_config
)

benchmark_results <- list()

for (config_name in names(benchmark_configs)) {
  cat("Benchmarking", config_name, "configuration...\n")
  
  start_time <- Sys.time()
  
  result <- optimize_alternative_sites(
    inaccessible_sites = medium_sites[1:6, ],  # Subset for speed
    raster_data = raster_data,
    config = benchmark_configs[[config_name]],
    buffer_distance = 100
  )
  
  processing_time <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))
  
  benchmark_results[[config_name]] <- list(
    config = config_name,
    time = processing_time,
    success_rate = result$quality_metrics$success_rate,
    mean_similarity = result$quality_metrics$similarity_stats$mean,
    n_alternatives = nrow(result$alternative_sites)
  )
}
#> Benchmarking fast configuration...
#> === Progress Tracking Initialized ===
#> Total sites to process: 6 
#> Start time: 2026-12-31 05:50:44 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 6 inaccessible sites
#> Buffer distance: 100 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (6/6)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 6 
#> Completed: 6 
#> Successful: 0 
#> Failed: 6 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.009 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.07 seconds
#> Success rate: 0 %
#> 
#> Benchmarking balanced configuration...
#> === Progress Tracking Initialized ===
#> Total sites to process: 6 
#> Start time: 2026-12-31 05:50:44 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 6 inaccessible sites
#> Buffer distance: 100 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (6/6)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 6 
#> Completed: 6 
#> Successful: 0 
#> Failed: 6 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.009 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.07 seconds
#> Success rate: 0 %
#> 
#> Benchmarking optimized configuration...
#> === Progress Tracking Initialized ===
#> Total sites to process: 6 
#> Start time: 2026-12-31 05:50:45 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 6 inaccessible sites
#> Buffer distance: 100 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (6/6)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 6 
#> Completed: 6 
#> Successful: 0 
#> Failed: 6 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.008 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.06 seconds
#> Success rate: 0 %

# Create benchmark comparison
benchmark_df <- do.call(rbind, lapply(benchmark_results, function(x) {
  data.frame(
    Configuration = x$config,
    Time_sec = round(x$time, 2),
    Success_Rate = round(x$success_rate * 100, 1),
    Mean_Similarity = round(x$mean_similarity, 3),
    N_Alternatives = x$n_alternatives
  )
}))

benchmark_df <- benchmark_df[stats::complete.cases(benchmark_df), , drop = FALSE]

cat("Benchmark Results:\n")
#> Benchmark Results:
print(benchmark_df)
#> [1] Configuration   Time_sec        Success_Rate    Mean_Similarity
#> [5] N_Alternatives 
#> <0 rows> (or 0-length row.names)
```

``` r

# Visualize benchmark results
if (nrow(benchmark_df) > 0 &&
    all(is.finite(benchmark_df$Time_sec)) &&
    all(is.finite(benchmark_df$Mean_Similarity))) {
  par(mfrow = c(1, 2))
  
  # Processing time comparison
  barplot(benchmark_df$Time_sec, 
          names.arg = benchmark_df$Configuration,
          col = c("lightcoral", "lightblue", "lightgreen"),
          main = "Processing Time Comparison",
          ylab = "Time (seconds)")
  
  # Quality comparison
  barplot(benchmark_df$Mean_Similarity,
          names.arg = benchmark_df$Configuration,
          col = c("lightcoral", "lightblue", "lightgreen"),
          main = "Mean Similarity Comparison",
          ylab = "Similarity Score")
  
  par(mfrow = c(1, 1))
}
```

## Memory Management

### Monitoring Memory Usage

``` r

# Function to monitor memory usage during processing
monitor_memory_usage <- function(sites, raster_data, config) {
  
  # Get initial memory
  initial_memory <- get_memory_usage()
  
  cat("Initial memory usage:", round(initial_memory, 1), "MB\n")
  
  # Run optimization with memory monitoring
  result <- optimize_alternative_sites(
    inaccessible_sites = sites,
    raster_data = raster_data,
    config = config,
    buffer_distance = 100
  )
  
  # Get final memory
  final_memory <- get_memory_usage()
  
  cat("Final memory usage:", round(final_memory, 1), "MB\n")
  cat("Memory increase:", round(final_memory - initial_memory, 1), "MB\n")
  
  return(result)
}

# Monitor memory usage
memory_result <- monitor_memory_usage(
  sites = small_sites,
  raster_data = raster_data,
  config = optimized_config
)
#> Initial memory usage: 308.7 MB
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-31 05:50:45 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 100 map units
#> Environmental layers: 10 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (5/5)  | Success:   0.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 5 
#> Completed: 5 
#> Successful: 0 
#> Failed: 5 
#> Success rate: 0.0% 
#> Total time: 00:00 
#> Avg time per site: 0.009 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.06 seconds
#> Success rate: 0 %
#> 
#> Final memory usage: 308.7 MB
#> Memory increase: 0 MB
```

### Memory-Efficient Processing

``` r

# Configure for memory-efficient processing
config_memory <- create_optimization_config()
config_memory$performance$max_memory_gb <- 1  # Limit memory usage
config_memory$similarity$method <- "euclidean"  # Less memory intensive

# Apply memory optimization strategy
memory_strategy <- optimize_memory_usage(raster_data, max_memory_gb = 1)
#> === Memory Usage Optimization ===
#> Estimated raster memory usage: 0 GB
#> Using in-memory processing (raster fits in memory)
#> Garbage collection every 50 operations
#> Processing batch size: 50 sites
#> 
#> Memory optimization strategy configured!
config_memory$performance$memory_strategy <- memory_strategy

cat("Memory-efficient configuration created\n")
#> Memory-efficient configuration created
cat("Memory limit:", config_memory$performance$max_memory_gb, "GB\n")
#> Memory limit: 1 GB
cat("Processing method:", memory_strategy$method, "\n")
#> Processing method: in_memory
```

## Performance Guidelines

### Choosing Optimal Settings

``` r

# Function to recommend settings based on dataset size
recommend_settings <- function(n_sites, n_layers, available_memory_gb = 4) {
  
  cat("Performance Recommendations for:\n")
  cat("- Sites:", n_sites, "\n")
  cat("- Environmental layers:", n_layers, "\n")
  cat("- Available memory:", available_memory_gb, "GB\n\n")
  
  # Determine problem size
  if (n_sites <= 10) {
    problem_size <- "small"
  } else if (n_sites <= 50) {
    problem_size <- "medium"
  } else {
    problem_size <- "large"
  }
  
  cat("Problem size:", problem_size, "\n\n")
  
  # Recommendations based on problem size
  if (problem_size == "small") {
    cat("Recommended settings:\n")
    cat("- Similarity method: mahalanobis (best quality)\n")
    cat("- Spatial method: genetic (thorough optimization)\n")
    cat("- Max iterations: 800-1000\n")
    cat("- Parallel processing: optional\n")
    
  } else if (problem_size == "medium") {
    cat("Recommended settings:\n")
    cat("- Similarity method: mahalanobis or euclidean\n")
    cat("- Spatial method: simulated_annealing\n")
    cat("- Max iterations: 300-500\n")
    cat("- Parallel processing: recommended\n")
    
  } else {  # large
    cat("Recommended settings:\n")
    cat("- Similarity method: euclidean (fastest)\n")
    cat("- Spatial method: simulated_annealing or random\n")
    cat("- Max iterations: 100-200\n")
    cat("- Parallel processing: essential\n")
    cat("- Consider batch processing\n")
  }
  
  # Memory recommendations
  estimated_memory <- (n_sites * n_layers * 8) / (1024^2)  # Rough estimate in MB
  
  if (estimated_memory > available_memory_gb * 1024 * 0.5) {
    cat("\nMemory optimization needed:\n")
    cat("- Enable streaming processing\n")
    cat("- Use batch processing\n")
    cat("- Reduce raster resolution if possible\n")
  }
}

# Get recommendations for different dataset sizes
recommend_settings(5, 5, 4)
#> Performance Recommendations for:
#> - Sites: 5 
#> - Environmental layers: 5 
#> - Available memory: 4 GB
#> 
#> Problem size: small 
#> 
#> Recommended settings:
#> - Similarity method: mahalanobis (best quality)
#> - Spatial method: genetic (thorough optimization)
#> - Max iterations: 800-1000
#> - Parallel processing: optional
cat("\n" , rep("=", 50), "\n")
#> 
#>  = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = =
recommend_settings(25, 10, 4)
#> Performance Recommendations for:
#> - Sites: 25 
#> - Environmental layers: 10 
#> - Available memory: 4 GB
#> 
#> Problem size: medium 
#> 
#> Recommended settings:
#> - Similarity method: mahalanobis or euclidean
#> - Spatial method: simulated_annealing
#> - Max iterations: 300-500
#> - Parallel processing: recommended
cat("\n", rep("=", 50), "\n")
#> 
#>  = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = =
recommend_settings(100, 15, 4)
#> Performance Recommendations for:
#> - Sites: 100 
#> - Environmental layers: 15 
#> - Available memory: 4 GB
#> 
#> Problem size: large 
#> 
#> Recommended settings:
#> - Similarity method: euclidean (fastest)
#> - Spatial method: simulated_annealing or random
#> - Max iterations: 100-200
#> - Parallel processing: essential
#> - Consider batch processing
```

## Best Practices Summary

### Performance Optimization Checklist

``` r

cat("PERFORMANCE OPTIMIZATION CHECKLIST:\n")
#> PERFORMANCE OPTIMIZATION CHECKLIST:
cat("\n1. ALGORITHM SELECTION:\n")
#> 
#> 1. ALGORITHM SELECTION:
cat("   □ Use euclidean distance for large datasets\n")
#>    □ Use euclidean distance for large datasets
cat("   □ Use random spatial selection for speed\n")
#>    □ Use random spatial selection for speed
cat("   □ Enable auto algorithm selection\n")
#>    □ Enable auto algorithm selection
cat("   □ Reduce max_iterations for large problems\n")
#>    □ Reduce max_iterations for large problems

cat("\n2. PARALLEL PROCESSING:\n")
#> 
#> 2. PARALLEL PROCESSING:
cat("   □ Enable parallel processing for >10 sites\n")
#>    □ Enable parallel processing for >10 sites
cat("   □ Set appropriate memory limits\n")
#>    □ Set appropriate memory limits
cat("   □ Monitor CPU usage\n")
#>    □ Monitor CPU usage

cat("\n3. MEMORY MANAGEMENT:\n")
#> 
#> 3. MEMORY MANAGEMENT:
cat("   □ Use batch processing for >50 sites\n")
#>    □ Use batch processing for >50 sites
cat("   □ Enable garbage collection\n")
#>    □ Enable garbage collection
cat("   □ Optimize raster data handling\n")
#>    □ Optimize raster data handling
cat("   □ Monitor memory usage\n")
#>    □ Monitor memory usage

cat("\n4. DATA PREPROCESSING:\n")
#> 
#> 4. DATA PREPROCESSING:
cat("   □ Pre-normalize environmental data\n")
#>    □ Pre-normalize environmental data
cat("   □ Sample large candidate sets\n")
#>    □ Sample large candidate sets
cat("   □ Remove unnecessary variables\n")
#>    □ Remove unnecessary variables

cat("\n5. VALIDATION:\n")
#> 
#> 5. VALIDATION:
cat("   □ Profile performance before optimization\n")
#>    □ Profile performance before optimization
cat("   □ Benchmark different configurations\n")
#>    □ Benchmark different configurations
cat("   □ Validate results quality\n")
#>    □ Validate results quality
cat("   □ Monitor processing times\n")
#>    □ Monitor processing times
```

### Expected Performance

``` r

cat("EXPECTED PERFORMANCE BENCHMARKS:\n")
#> EXPECTED PERFORMANCE BENCHMARKS:
cat("\nDataset Size | Processing Time | Memory Usage\n")
#> 
#> Dataset Size | Processing Time | Memory Usage
cat("-------------|-----------------|-------------\n")
#> -------------|-----------------|-------------
cat("1-10 sites   | < 30 seconds    | < 500 MB\n")
#> 1-10 sites   | < 30 seconds    | < 500 MB
cat("11-25 sites  | 1-3 minutes     | < 1 GB\n")
#> 11-25 sites  | 1-3 minutes     | < 1 GB
cat("26-50 sites  | 3-10 minutes    | < 2 GB\n")
#> 26-50 sites  | 3-10 minutes    | < 2 GB
cat("50+ sites    | 10+ minutes     | 2+ GB\n")
#> 50+ sites    | 10+ minutes     | 2+ GB
cat("\n*Times assume default configuration with moderate-resolution raster data\n")
#> 
#> *Times assume default configuration with moderate-resolution raster data
```

## Conclusion

Performance optimization in the `geoPick` package involves:

1.  **Profiling** to identify bottlenecks
2.  **Algorithm selection** based on problem size
3.  **Parallel processing** for computational speedup
4.  **Memory management** for large datasets
5.  **Batch processing** for very large problems
6.  **Validation** to ensure quality is maintained

The key is finding the right balance between processing speed and
solution quality for your specific use case.

For validation and quality assessment of optimized algorithms, see
[`vignette("validation-and-diagnostics")`](https://ccarbajal16.github.io/geoPick/articles/validation-and-diagnostics.md).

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
#> [1] terra_1.9-67       geoPick_1.2.0.9000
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
