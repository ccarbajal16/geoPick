# Validation and Diagnostics

## Introduction

This vignette covers validation and diagnostic techniques for the
`geoPick` package. We’ll explore quality assessment methods, algorithm
validation, diagnostic tools, and best practices for ensuring reliable
results.

``` r

library(geoPick)
library(terra)
set.seed(789) # For reproducible results
```

## Quality Assessment Framework

### Understanding Quality Metrics

The package provides multiple quality assessment approaches:

1.  **Environmental Similarity**: How well alternatives match original
    sites
2.  **Spatial Distribution**: Quality of spatial arrangement
3.  **Multi-Criteria Performance**: Overall optimization effectiveness
4.  **Statistical Validation**: Confidence intervals and significance
    testing

### Creating Test Data

``` r

# Create comprehensive test dataset
test_sites <- data.frame(
    site_id = paste0("TEST_", 1:12),
    x = c(150, 220, 290, 360, 180, 250, 320, 390, 200, 270, 340, 410),
    y = c(180, 240, 300, 360, 420, 380, 320, 260, 450, 390, 330, 270),
    ecosystem = c(
        "forest", "grassland", "wetland", "forest", "grassland", "wetland",
        "forest", "grassland", "wetland", "forest", "grassland", "wetland"
    ),
    stringsAsFactors = FALSE
)

# Create environmental raster
raster_data <- create_synthetic_raster(
    extent = c(0, 500, 0, 500),
    n_layers = 6
)

cat("Test dataset created:\n")
#> Test dataset created:
cat("- Sites:", nrow(test_sites), "\n")
#> - Sites: 12
cat("- Environmental layers:", terra::nlyr(raster_data), "\n")
#> - Environmental layers: 6
print(head(test_sites))
#>   site_id   x   y ecosystem
#> 1  TEST_1 150 180    forest
#> 2  TEST_2 220 240 grassland
#> 3  TEST_3 290 300   wetland
#> 4  TEST_4 360 360    forest
#> 5  TEST_5 180 420 grassland
#> 6  TEST_6 250 380   wetland
```

## Basic Quality Assessment

### Running Optimization with Quality Focus

``` r

# Configure for quality assessment
config_quality <- create_optimization_config()
config_quality$similarity$method <- "mahalanobis"
config_quality$similarity$threshold <- 0.8
config_quality$spatial$optimization_method <- "genetic"
config_quality$spatial$max_iterations <- 400

# Run optimization
results <- optimize_alternative_sites(
    inaccessible_sites = test_sites,
    raster_data = raster_data,
    config = config_quality,
    buffer_distance = 100
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 12 
#> Start time: 2026-12-28 05:29:16 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 12 inaccessible sites
#> Buffer distance: 100 map units
#> Environmental layers: 6 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (12/12)  | Success:  50.0%  | Elapsed: 00:00 | ETA: 00:00 | Mem: 1798435756.8 MB  | Mem: 286.9 MB
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 12 
#> Completed: 12 
#> Successful: 6 
#> Failed: 6 
#> Success rate: 50.0% 
#> Total time: 00:00 
#> Avg time per site: 0.010 seconds 
#> Peak memory usage: 286.9 MB 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.16 seconds
#> Success rate: 50 %

cat("Optimization completed:\n")
#> Optimization completed:
cat("- Processing time:", round(results$processing_info$processing_time, 2), "seconds\n")
#> - Processing time: 0.16 seconds
cat("- Success rate:", round(results$quality_metrics$success_rate * 100, 1), "%\n")
#> - Success rate: 50 %
cat("- Alternatives found:", nrow(results$alternative_sites), "\n")
#> - Alternatives found: 6
```

### Basic Quality Metrics

``` r

# Examine basic quality metrics
quality <- results$quality_metrics

cat("BASIC QUALITY METRICS:\n")
#> BASIC QUALITY METRICS:
cat("Success Rate:", round(quality$success_rate * 100, 1), "%\n")
#> Success Rate: 50 %

if (!is.null(quality$similarity_stats)) {
    cat("\nSimilarity Statistics:\n")
    cat("- Mean:", round(quality$similarity_stats$mean, 3), "\n")
    cat("- Median:", round(quality$similarity_stats$median, 3), "\n")
    cat("- Standard Deviation:", round(quality$similarity_stats$sd, 3), "\n")
    cat(
        "- Range:", round(quality$similarity_stats$min, 3), "-",
        round(quality$similarity_stats$max, 3), "\n"
    )
}
#> 
#> Similarity Statistics:
#> - Mean: 0.838 
#> - Median: 0.835 
#> - Standard Deviation: 0.027 
#> - Range: 0.8 - 0.88

if (!is.null(quality$spatial_metrics)) {
    cat("\nSpatial Metrics:\n")
    cat("- Mean nearest neighbor:", round(quality$spatial_metrics$mean_nearest_neighbor, 2), "\n")
    cat("- Clustering index:", round(quality$spatial_metrics$clustering_index, 3), "\n")
}
#> 
#> Spatial Metrics:
#> - Mean nearest neighbor: 80.72 
#> - Clustering index: 2.347
```

## Comprehensive Similarity Analysis

### Detailed Similarity Statistics

``` r

# Calculate comprehensive similarity statistics
similarity_stats <- calculate_similarity_statistics(
    similarity_scores = results$alternative_sites$similarity_score,
    confidence_level = 0.95
)

cat("COMPREHENSIVE SIMILARITY ANALYSIS:\n")
#> COMPREHENSIVE SIMILARITY ANALYSIS:

# Basic statistics
basic <- similarity_stats$basic_stats
cat("\nDescriptive Statistics:\n")
#> 
#> Descriptive Statistics:
cat("- Count:", basic$count, "\n")
#> - Count: 6
cat("- Mean:", round(basic$mean, 3), "\n")
#> - Mean: 0.838
cat("- Median:", round(basic$median, 3), "\n")
#> - Median: 0.835
cat("- Standard Deviation:", round(basic$sd, 3), "\n")
#> - Standard Deviation: 0.027
cat("- Quartiles:", round(basic$q25, 3), "-", round(basic$q75, 3), "\n")
#> - Quartiles: 0.827 - 0.851

# Distribution characteristics
dist <- similarity_stats$distribution_stats
if (!is.null(dist) && !is.na(dist$skewness)) {
    cat("\nDistribution Characteristics:\n")
    cat("- Skewness:", round(dist$skewness, 3), "\n")
    cat("- Kurtosis:", round(dist$kurtosis, 3), "\n")
    cat("- Outliers:", dist$outlier_count, "\n")
}
#> 
#> Distribution Characteristics:
#> - Skewness: 0.169 
#> - Kurtosis: -1.062 
#> - Outliers: 0

# Confidence intervals
ci <- similarity_stats$confidence_intervals
cat("\nConfidence Intervals (95%):\n")
#> 
#> Confidence Intervals (95%):
cat("- Mean:", round(ci$mean_ci[1], 3), "-", round(ci$mean_ci[2], 3), "\n")
#> - Mean: 0.81 - 0.867
cat("- Median:", round(ci$median_ci[1], 3), "-", round(ci$median_ci[2], 3), "\n")
#> - Median: 0.813 - 0.86

# Quality assessment
qa <- similarity_stats$quality_assessment
cat("\nQuality Assessment:\n")
#> 
#> Quality Assessment:
cat("- Overall quality:", qa$overall_quality, "\n")
#> - Overall quality: good
cat("- Quality score:", qa$quality_score, "/5\n")
#> - Quality score: 4 /5
cat("- Mean score:", round(qa$mean_score, 3), "\n")
#> - Mean score: 0.838
```

### Quality Recommendations

``` r

# Display quality recommendations
if (!is.null(similarity_stats$quality_assessment$recommendations)) {
    cat("\nQuality Recommendations:\n")
    for (rec in similarity_stats$quality_assessment$recommendations) {
        cat("- ", rec, "\n")
    }
}
#> 
#> Quality Recommendations:
#> -  Consider stricter similarity thresholds 
#> -  Evaluate variable importance weights 
#> -  Review distance metric selection (Mahalanobis vs Euclidean vs Gower)
```

## Spatial Distribution Validation

### Comprehensive Spatial Analysis

``` r

# Evaluate spatial distribution quality
spatial_eval <- evaluate_spatial_distribution(
    alternative_sites = results$alternative_sites
)

cat("SPATIAL DISTRIBUTION ANALYSIS:\n")
#> SPATIAL DISTRIBUTION ANALYSIS:

# Pattern metrics
pattern <- spatial_eval$spatial_pattern_metrics
cat("\nSpatial Pattern Metrics:\n")
#> 
#> Spatial Pattern Metrics:
cat("- Mean nearest neighbor:", round(pattern$mean_nearest_neighbor, 2), "\n")
#> - Mean nearest neighbor: 80.72
cat("- Nearest neighbor index:", round(pattern$nearest_neighbor_index, 3), "\n")
#> - Nearest neighbor index: 2.347
cat("- Mean distance to centroid:", round(pattern$mean_distance_to_centroid, 2), "\n")
#> - Mean distance to centroid: 102.13
cat("- Spatial dispersion index:", round(pattern$spatial_dispersion_index, 3), "\n")
#> - Spatial dispersion index: 0.402
cat("- Convex hull area:", round(pattern$convex_hull_area, 2), "\n")
#> - Convex hull area: 28391.95

# Clustering analysis
clustering <- spatial_eval$clustering_analysis
if (!is.null(clustering) && !is.na(clustering$clustering_coefficient)) {
    cat("\nClustering Analysis:\n")
    cat("- Clustering coefficient:", round(clustering$clustering_coefficient, 3), "\n")
    cat("- Spatial autocorrelation:", round(clustering$spatial_autocorrelation, 3), "\n")
}
#> 
#> Clustering Analysis:
#> - Clustering coefficient: 0.514 
#> - Spatial autocorrelation: 0.033

# Interpret spatial pattern
nn_index <- pattern$nearest_neighbor_index
if (!is.na(nn_index)) {
    cat("\nSpatial Pattern Interpretation:\n")
    if (nn_index < 0.9) {
        cat("- Pattern: CLUSTERED (sites are closer together than expected)\n")
    } else if (nn_index > 1.1) {
        cat("- Pattern: DISPERSED (sites are more spread out than expected)\n")
    } else {
        cat("- Pattern: RANDOM (sites follow random spatial distribution)\n")
    }
}
#> 
#> Spatial Pattern Interpretation:
#> - Pattern: DISPERSED (sites are more spread out than expected)
```

### Spatial Quality Summary

``` r

# Summarize spatial quality
quality_summary <- spatial_eval$quality_summary
if (!is.null(quality_summary)) {
    cat("\nSpatial Quality Summary:\n")
    for (metric in names(quality_summary)) {
        cat("- ", metric, ":", quality_summary[[metric]], "\n")
    }
}
#> 
#> Spatial Quality Summary:
#> -  overall_quality : acceptable 
#> -  quality_score : 2 
#> -  quality_issues : Sites are overly dispersed 
#> -  spatial_pattern : regular
```

## Algorithm Validation

### Creating Benchmark Dataset

``` r

# Create benchmark dataset for validation
benchmark <- create_benchmark_dataset(
    n_sites = 10,
    raster_extent = c(0, 300, 0, 300),
    n_layers = 4
)
#> Creating benchmark dataset...
#> Sites: 10 
#> Environmental layers: 4 
#> Benchmark dataset created successfully!

cat("Benchmark dataset created:\n")
#> Benchmark dataset created:
cat("- Sites:", nrow(benchmark$inaccessible_sites), "\n")
#> - Sites: 10
cat("- Environmental layers:", terra::nlyr(benchmark$raster_data), "\n")
#> - Environmental layers: 4
cat("- Extent:", paste(benchmark$metadata$extent, collapse = ", "), "\n")
#> - Extent: 0, 300, 0, 300
```

### Algorithm Performance Validation

``` r

# Validate algorithm improvements
validation_results <- validate_algorithm_improvements(
    test_sites = benchmark$inaccessible_sites,
    raster_data = benchmark$raster_data,
    n_iterations = 3 # Reduced for vignette speed
)
#> === Algorithm Validation ===
#> Test sites: 10 
#> Validation iterations: 3 
#> Buffer distance: 250 map units
#> 
#> === Implementing Performance Optimizations ===
#> Switched to euclidean distance for better performance
#> Enabled parallel processing with 4GB memory limit
#> Enabled progress tracking
#> Enabled early termination for optimization algorithms
#> 
#> Performance optimizations implemented successfully!
#> 
#> Comparing configurations:
#> Baseline: euclidean similarity, weighted candidate ranking
#> Optimized: mahalanobis similarity, weighted candidate ranking
#> 
#> Validation iteration 1 of 3 
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 4 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (5/5)  | Success:  80.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 5 
#> Completed: 5 
#> Successful: 4 
#> Failed: 1 
#> Success rate: 80.0% 
#> Total time: 00:00 
#> Avg time per site: 0.005 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.03 seconds
#> Success rate: 80 %
#> 
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 4 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: mahalanobis 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (5/5)  | Success: 100.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 5 
#> Completed: 5 
#> Successful: 5 
#> Failed: 0 
#> Success rate: 100.0% 
#> Total time: 00:00 
#> Avg time per site: 0.007 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.04 seconds
#> Success rate: 100 %
#> 
#> Validation iteration 2 of 3 
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 4 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (5/5)  | Success: 100.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 5 
#> Completed: 5 
#> Successful: 5 
#> Failed: 0 
#> Success rate: 100.0% 
#> Total time: 00:00 
#> Avg time per site: 0.005 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.03 seconds
#> Success rate: 100 %
#> 
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 4 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: mahalanobis 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (5/5)  | Success:  80.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 5 
#> Completed: 5 
#> Successful: 4 
#> Failed: 1 
#> Success rate: 80.0% 
#> Total time: 00:00 
#> Avg time per site: 0.007 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.04 seconds
#> Success rate: 80 %
#> 
#> Validation iteration 3 of 3 
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 4 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: euclidean 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (5/5)  | Success: 100.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 5 
#> Completed: 5 
#> Successful: 5 
#> Failed: 0 
#> Success rate: 100.0% 
#> Total time: 00:00 
#> Avg time per site: 0.005 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.03 seconds
#> Success rate: 100 %
#> 
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 250 map units
#> Environmental layers: 4 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: mahalanobis 
#> Selection strategy: weighted_sum 
#> Similarity threshold: 0.8 
#> 
#>  [==================================================]  100.0% (5/5)  | Success: 100.0%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 5 
#> Completed: 5 
#> Successful: 5 
#> Failed: 0 
#> Success rate: 100.0% 
#> Total time: 00:00 
#> Avg time per site: 0.007 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.04 seconds
#> Success rate: 100 %
#> 
#> 
#> === Validation Summary ===
#> Performance Improvements:
#>   Processing time:  -24.2 % faster
#>   Speedup factor:  0.81 x
#>   Success rate:  0 % better
#> 
#> Quality Improvements:
#>   Similarity scores:  -0.4 % better
#>   Spatial scores:  0 % better
#>   Composite scores:  -0.3 % better
#> 
#> Overall Assessment:  limited_success

cat("ALGORITHM VALIDATION RESULTS:\n")
#> ALGORITHM VALIDATION RESULTS:

# Performance comparison
perf <- validation_results$analysis$performance_comparison
cat("\nPerformance Improvements:\n")
#> 
#> Performance Improvements:
cat("- Processing time improvement:", round(perf$processing_time$improvement_percent, 1), "%\n")
#> - Processing time improvement: -24.2 %
cat("- Speedup factor:", round(perf$processing_time$speedup_factor, 2), "x\n")
#> - Speedup factor: 0.81 x
cat("- Success rate improvement:", round(perf$success_rate$improvement_percent, 1), "%\n")
#> - Success rate improvement: 0 %

# Quality comparison
qual <- validation_results$analysis$quality_comparison
cat("\nQuality Improvements:\n")
#> 
#> Quality Improvements:
cat("- Similarity score improvement:", round(qual$similarity_scores$improvement_percent, 1), "%\n")
#> - Similarity score improvement: -0.4 %
cat("- Spatial score improvement:", round(qual$spatial_scores$improvement_percent, 1), "%\n")
#> - Spatial score improvement: 0 %
cat("- Composite score improvement:", round(qual$composite_scores$improvement_percent, 1), "%\n")
#> - Composite score improvement: -0.3 %

# Overall assessment
assessment <- validation_results$analysis$improvement_assessment
cat("\nOverall Assessment:", toupper(gsub("_", " ", assessment$overall_assessment)), "\n")
#> 
#> Overall Assessment: LIMITED SUCCESS
```

### Statistical Significance Testing

``` r

# Check statistical significance of improvements
sig_tests <- validation_results$analysis$significance_tests

cat("\nStatistical Significance Tests:\n")
#> 
#> Statistical Significance Tests:

if (!is.null(sig_tests$processing_time)) {
    p_val <- sig_tests$processing_time$p.value
    significance <- if (p_val < 0.001) "***" else if (p_val < 0.01) "**" else if (p_val < 0.05) "*" else "ns"
    cat("- Processing time improvement: p =", round(p_val, 4), significance, "\n")
}
#> - Processing time improvement: p = 0.9992 ns

if (!is.null(sig_tests$similarity_scores)) {
    p_val <- sig_tests$similarity_scores$p.value
    significance <- if (p_val < 0.001) "***" else if (p_val < 0.01) "**" else if (p_val < 0.05) "*" else "ns"
    cat("- Similarity improvement: p =", round(p_val, 4), significance, "\n")
}
#> - Similarity improvement: p = 0.6334 ns

if (!is.null(sig_tests$composite_scores)) {
    p_val <- sig_tests$composite_scores$p.value
    significance <- if (p_val < 0.001) "***" else if (p_val < 0.01) "**" else if (p_val < 0.05) "*" else "ns"
    cat("- Composite score improvement: p =", round(p_val, 4), significance, "\n")
}
#> - Composite score improvement: p = 0.6334 ns

cat("\nSignificance levels: *** p < 0.001, ** p < 0.01, * p < 0.05, ns = not significant\n")
#> 
#> Significance levels: *** p < 0.001, ** p < 0.01, * p < 0.05, ns = not significant
```

## Diagnostic Tools

### Failure Analysis

``` r

# Analyze failed sites
diagnostics <- results$diagnostics

if (!is.null(diagnostics$failed_sites) && nrow(diagnostics$failed_sites) > 0) {
    cat("FAILURE ANALYSIS:\n")
    cat("Failed sites:", nrow(diagnostics$failed_sites), "\n")

    # Analyze failure reasons
    failure_reasons <- table(diagnostics$failed_sites$failure_reason)
    cat("\nFailure reasons:\n")
    for (reason in names(failure_reasons)) {
        cat("- ", reason, ":", failure_reasons[reason], "\n")
    }
} else {
    cat("No site failures detected - excellent performance!\n")
}
#> FAILURE ANALYSIS:
#> Failed sites: 6 
#> 
#> Failure reasons:
#> -  No candidates meet similarity threshold : 6

# Algorithm parameters used
params <- diagnostics$algorithm_parameters
cat("\nAlgorithm Parameters Used:\n")
#> 
#> Algorithm Parameters Used:
cat("- Similarity method:", params$similarity_method, "\n")
#> - Similarity method: euclidean
cat("- Spatial method:", params$spatial_method, "\n")
#> - Spatial method: nearest_existing_distance
cat("- Selection strategy:", params$selection_strategy, "\n")
#> - Selection strategy: weighted_sum
cat("- Similarity threshold:", params$similarity_threshold, "\n")
#> - Similarity threshold: 0.8
```

### Performance Statistics

``` r

# Performance diagnostics
perf_stats <- diagnostics$performance_stats
cat("\nPerformance Statistics:\n")
#> 
#> Performance Statistics:
cat("- Error count:", perf_stats$n_errors, "\n")
#> - Error count: 0
cat("- Error rate:", round(perf_stats$error_rate * 100, 2), "%\n")
#> - Error rate: 0 %
cat("- Parallel processing used:", perf_stats$parallel_processing_used, "\n")
#> - Parallel processing used: FALSE
```

## Visualization for Validation

### Quality Distribution Plots

``` r

# Create comprehensive quality plots
par(mfrow = c(2, 2), mar = c(4, 4, 3, 2))

# Plot 1: Similarity score distribution
if (nrow(results$alternative_sites) > 0) {
    hist(results$alternative_sites$similarity_score,
        breaks = 8, col = "lightblue", border = "darkblue",
        xlab = "Similarity Score", ylab = "Frequency",
        main = "Similarity Score Distribution"
    )

    # Add quality thresholds
    abline(v = 0.8, col = "green", lwd = 2, lty = 2) # Good threshold
    abline(v = 0.6, col = "orange", lwd = 2, lty = 2) # Acceptable threshold
    abline(v = mean(results$alternative_sites$similarity_score), col = "red", lwd = 2)

    legend("topleft",
        legend = c("Mean", "Good (0.8)", "Acceptable (0.6)"),
        col = c("red", "green", "orange"),
        lty = c(1, 2, 2), lwd = 2, cex = 0.7
    )
}

# Plot 2: Spatial score distribution
if (nrow(results$alternative_sites) > 0) {
    hist(results$alternative_sites$spatial_score,
        breaks = 8, col = "lightgreen", border = "darkgreen",
        xlab = "Spatial Score", ylab = "Frequency",
        main = "Spatial Score Distribution"
    )
    abline(v = mean(results$alternative_sites$spatial_score), col = "red", lwd = 2)
}

# Plot 3: Composite score vs similarity
if (nrow(results$alternative_sites) > 0) {
    plot(results$alternative_sites$similarity_score,
        results$alternative_sites$composite_score,
        col = "blue", pch = 16, cex = 1.2,
        xlab = "Similarity Score", ylab = "Composite Score",
        main = "Composite vs Similarity"
    )

    # Add trend line
    if (nrow(results$alternative_sites) > 2) {
        lm_fit <- lm(composite_score ~ similarity_score, data = results$alternative_sites)
        abline(lm_fit, col = "red", lwd = 2)

        # Add R-squared
        r_squared <- summary(lm_fit)$r.squared
        text(min(results$alternative_sites$similarity_score),
            max(results$alternative_sites$composite_score),
            paste("R² =", round(r_squared, 3)),
            pos = 4, col = "red"
        )
    }
}

# Plot 4: Quality by original site
if (nrow(results$alternative_sites) > 0) {
    boxplot(results$alternative_sites$composite_score ~ results$alternative_sites$original_site_id,
        xlab = "Original Site ID", ylab = "Composite Score",
        main = "Quality by Original Site",
        col = "lightyellow"
    )
}
```

![Quality assessment visualizations showing similarity and spatial score
distributions](validation-and-diagnostics_files/figure-html/unnamed-chunk-14-1.png)

Quality assessment visualizations showing similarity and spatial score
distributions

``` r


par(mfrow = c(1, 1))
```

### Spatial Pattern Visualization

``` r

# Visualize spatial patterns
plot(test_sites$x, test_sites$y,
    col = "red", pch = 16, cex = 1.5,
    xlim = c(0, 500), ylim = c(0, 500),
    xlab = "X Coordinate", ylab = "Y Coordinate",
    main = "Spatial Pattern Analysis"
)

# Add alternative sites
if (nrow(results$alternative_sites) > 0) {
    points(results$alternative_sites$x, results$alternative_sites$y,
        col = "blue", pch = 17, cex = 1.5
    )

    # Connect original to alternative sites
    for (i in seq_len(nrow(results$alternative_sites))) {
        alt_site <- results$alternative_sites[i, ]
        orig_site <- test_sites[alt_site$original_site_id, ]
        lines(c(orig_site$x, alt_site$x), c(orig_site$y, alt_site$y),
            col = "gray", lty = 2
        )
    }

    # Add nearest neighbor connections for alternative sites
    if (nrow(results$alternative_sites) > 1) {
        alt_coords <- results$alternative_sites[, c("x", "y")]

        for (i in seq_len(nrow(alt_coords))) {
            # Find nearest neighbor
            distances <- sqrt((alt_coords$x[i] - alt_coords$x[-i])^2 +
                (alt_coords$y[i] - alt_coords$y[-i])^2)
            nn_idx <- which.min(distances)
            if (nn_idx >= i) nn_idx <- nn_idx + 1 # Adjust for removed self

            # Draw connection to nearest neighbor
            lines(c(alt_coords$x[i], alt_coords$x[nn_idx]),
                c(alt_coords$y[i], alt_coords$y[nn_idx]),
                col = "blue", lwd = 1, lty = 3
            )
        }
    }
}

legend("topright",
    legend = c("Inaccessible Sites", "Alternative Sites", "Connections", "Nearest Neighbors"),
    col = c("red", "blue", "gray", "blue"),
    pch = c(16, 17, NA, NA),
    lty = c(NA, NA, 2, 3),
    lwd = c(NA, NA, 1, 1)
)
```

![Spatial pattern analysis showing site locations and nearest neighbor
connections](validation-and-diagnostics_files/figure-html/unnamed-chunk-15-1.png)

Spatial pattern analysis showing site locations and nearest neighbor
connections

## Validation Reports

### Creating Performance Reports

``` r

# Generate comprehensive performance report
if (exists("validation_results")) {
    report <- generate_performance_comparison_report(validation_results)

    cat("PERFORMANCE COMPARISON REPORT GENERATED\n")
    cat("Report sections:\n")
    cat("- Executive Summary\n")
    cat("- Performance Metrics Comparison\n")
    cat("- Quality Metrics Comparison\n")
    cat("- Statistical Significance Analysis\n")
    cat("- Algorithm Configuration Comparison\n")
    cat("- Recommendations\n")

    # Show executive summary
    cat("\nExecutive Summary:\n")
    cat(validation_results$report$executive_summary, "\n")
}
#> === Generating Performance Comparison Report ===
#> Performance comparison report generated successfully!
#> PERFORMANCE COMPARISON REPORT GENERATED
#> Report sections:
#> - Executive Summary
#> - Performance Metrics Comparison
#> - Quality Metrics Comparison
#> - Statistical Significance Analysis
#> - Algorithm Configuration Comparison
#> - Recommendations
#> 
#> Executive Summary:
#> The optimization shows mixed results. Some improvements are observed, but the gains may not be sufficient to justify the added complexity in all use cases.
```

### Performance Metrics Table

``` r

# Create performance metrics table
if (exists("validation_results")) {
    metrics_table <- create_performance_metrics_table(validation_results)

    cat("PERFORMANCE METRICS TABLE:\n")
    print(metrics_table)
}
#> PERFORMANCE METRICS TABLE:
#>                      Metric Baseline Optimized Improvement
#> 1 Processing Time (seconds)    0.030     0.040     -24.2 %
#> 2          Success Rate (%)   93.300    93.300         0 %
#> 3          Similarity Score    0.876     0.873      -0.4 %
#> 4             Spatial Score    0.500     0.500         0 %
#> 5           Composite Score    0.776     0.774      -0.3 %
```

## Cross-Validation Techniques

### K-Fold Cross-Validation

``` r

# Implement k-fold cross-validation
perform_cross_validation <- function(sites, raster_data, k = 3, config = NULL) {
    if (is.null(config)) {
        config <- create_optimization_config()
    }

    n_sites <- nrow(sites)
    fold_size <- ceiling(n_sites / k)

    cv_results <- list()

    for (fold in 1:k) {
        cat("Cross-validation fold", fold, "of", k, "\n")

        # Create train/test split
        start_idx <- (fold - 1) * fold_size + 1
        end_idx <- min(fold * fold_size, n_sites)

        test_indices <- start_idx:end_idx
        train_indices <- setdiff(1:n_sites, test_indices)

        test_sites <- sites[test_indices, ]

        # Run optimization on test sites
        fold_result <- optimize_alternative_sites(
            inaccessible_sites = test_sites,
            raster_data = raster_data,
            config = config,
            buffer_distance = 80
        )

        cv_results[[fold]] <- list(
            fold = fold,
            n_test_sites = nrow(test_sites),
            success_rate = fold_result$quality_metrics$success_rate,
            mean_similarity = fold_result$quality_metrics$similarity_stats$mean,
            processing_time = fold_result$processing_info$processing_time
        )
    }

    return(cv_results)
}

# Perform cross-validation
cv_results <- perform_cross_validation(
    sites = test_sites[1:9, ], # Subset for demonstration
    raster_data = raster_data,
    k = 3
)
#> Cross-validation fold 1 of 3 
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 80 map units
#> Environmental layers: 6 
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
#> Avg time per site: 0.006 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.03 seconds
#> Success rate: 33.3 %
#> 
#> Cross-validation fold 2 of 3 
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 80 map units
#> Environmental layers: 6 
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
#> Avg time per site: 0.007 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.03 seconds
#> Success rate: 33.3 %
#> 
#> Cross-validation fold 3 of 3 
#> === Progress Tracking Initialized ===
#> Total sites to process: 3 
#> Start time: 2026-12-28 05:29:17 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 3 inaccessible sites
#> Buffer distance: 80 map units
#> Environmental layers: 6 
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
#> Avg time per site: 0.006 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.02 seconds
#> Success rate: 33.3 %

# Summarize cross-validation results
cv_summary <- do.call(rbind, lapply(cv_results, function(x) {
    data.frame(
        Fold = x$fold,
        N_Sites = x$n_test_sites,
        Success_Rate = round(x$success_rate * 100, 1),
        Mean_Similarity = round(x$mean_similarity, 3),
        Time_sec = round(x$processing_time, 2)
    )
}))

cat("CROSS-VALIDATION RESULTS:\n")
#> CROSS-VALIDATION RESULTS:
print(cv_summary)
#>   Fold N_Sites Success_Rate Mean_Similarity Time_sec
#> 1    1       3         33.3           0.805     0.03
#> 2    2       3         33.3           0.803     0.03
#> 3    3       3         33.3           0.855     0.02

# Calculate overall statistics
cat("\nOverall Cross-Validation Statistics:\n")
#> 
#> Overall Cross-Validation Statistics:
cat("- Mean success rate:", round(mean(cv_summary$Success_Rate), 1), "%\n")
#> - Mean success rate: 33.3 %
cat("- Mean similarity:", round(mean(cv_summary$Mean_Similarity), 3), "\n")
#> - Mean similarity: 0.821
cat("- Mean processing time:", round(mean(cv_summary$Time_sec), 2), "seconds\n")
#> - Mean processing time: 0.03 seconds
cat("- Success rate SD:", round(sd(cv_summary$Success_Rate), 1), "%\n")
#> - Success rate SD: 0 %
```

## Best Practices for Validation

### Validation Checklist

``` r

cat("VALIDATION AND DIAGNOSTICS CHECKLIST:\n")
#> VALIDATION AND DIAGNOSTICS CHECKLIST:

cat("\n1. QUALITY ASSESSMENT:\n")
#> 
#> 1. QUALITY ASSESSMENT:
cat("   □ Calculate comprehensive similarity statistics\n")
#>    □ Calculate comprehensive similarity statistics
cat("   □ Evaluate spatial distribution patterns\n")
#>    □ Evaluate spatial distribution patterns
cat("   □ Check confidence intervals\n")
#>    □ Check confidence intervals
cat("   □ Assess overall quality ratings\n")
#>    □ Assess overall quality ratings

cat("\n2. ALGORITHM VALIDATION:\n")
#> 
#> 2. ALGORITHM VALIDATION:
cat("   □ Compare against baseline methods\n")
#>    □ Compare against baseline methods
cat("   □ Perform statistical significance testing\n")
#>    □ Perform statistical significance testing
cat("   □ Use cross-validation techniques\n")
#>    □ Use cross-validation techniques
cat("   □ Test with multiple datasets\n")
#>    □ Test with multiple datasets

cat("\n3. DIAGNOSTIC ANALYSIS:\n")
#> 
#> 3. DIAGNOSTIC ANALYSIS:
cat("   □ Analyze failure patterns\n")
#>    □ Analyze failure patterns
cat("   □ Check parameter sensitivity\n")
#>    □ Check parameter sensitivity
cat("   □ Monitor performance metrics\n")
#>    □ Monitor performance metrics
cat("   □ Validate spatial patterns\n")
#>    □ Validate spatial patterns

cat("\n4. REPORTING:\n")
#> 
#> 4. REPORTING:
cat("   □ Generate comprehensive reports\n")
#>    □ Generate comprehensive reports
cat("   □ Create visualization summaries\n")
#>    □ Create visualization summaries
cat("   □ Document methodology\n")
#>    □ Document methodology
cat("   □ Provide recommendations\n")
#>    □ Provide recommendations

cat("\n5. ONGOING MONITORING:\n")
#> 
#> 5. ONGOING MONITORING:
cat("   □ Track performance over time\n")
#>    □ Track performance over time
cat("   □ Validate with field data when available\n")
#>    □ Validate with field data when available
cat("   □ Update parameters based on results\n")
#>    □ Update parameters based on results
cat("   □ Maintain quality standards\n")
#>    □ Maintain quality standards
```

### Interpretation Guidelines

``` r

cat("QUALITY INTERPRETATION GUIDELINES:\n")
#> QUALITY INTERPRETATION GUIDELINES:

cat("\nSimilarity Scores:\n")
#> 
#> Similarity Scores:
cat("- Excellent: > 0.9 (very high environmental match)\n")
#> - Excellent: > 0.9 (very high environmental match)
cat("- Good: 0.8 - 0.9 (high environmental match)\n")
#> - Good: 0.8 - 0.9 (high environmental match)
cat("- Acceptable: 0.6 - 0.8 (moderate environmental match)\n")
#> - Acceptable: 0.6 - 0.8 (moderate environmental match)
cat("- Poor: < 0.6 (low environmental match)\n")
#> - Poor: < 0.6 (low environmental match)

cat("\nSpatial Patterns:\n")
#> 
#> Spatial Patterns:
cat("- Clustered: NN index < 0.9 (sites too close together)\n")
#> - Clustered: NN index < 0.9 (sites too close together)
cat("- Random: NN index 0.9 - 1.1 (appropriate spacing)\n")
#> - Random: NN index 0.9 - 1.1 (appropriate spacing)
cat("- Dispersed: NN index > 1.1 (sites well spread out)\n")
#> - Dispersed: NN index > 1.1 (sites well spread out)

cat("\nSuccess Rates:\n")
#> 
#> Success Rates:
cat("- Excellent: > 90% (most sites have alternatives)\n")
#> - Excellent: > 90% (most sites have alternatives)
cat("- Good: 80-90% (high success rate)\n")
#> - Good: 80-90% (high success rate)
cat("- Acceptable: 60-80% (moderate success)\n")
#> - Acceptable: 60-80% (moderate success)
cat("- Poor: < 60% (many sites without alternatives)\n")
#> - Poor: < 60% (many sites without alternatives)

cat("\nProcessing Performance:\n")
#> 
#> Processing Performance:
cat("- Fast: < 1 minute for 10 sites\n")
#> - Fast: < 1 minute for 10 sites
cat("- Moderate: 1-5 minutes for 10 sites\n")
#> - Moderate: 1-5 minutes for 10 sites
cat("- Slow: > 5 minutes for 10 sites\n")
#> - Slow: > 5 minutes for 10 sites
```

## Conclusion

Validation and diagnostics are crucial for ensuring reliable alternative
site selection. Key principles:

1.  **Multi-faceted Assessment**: Evaluate environmental, spatial, and
    performance aspects
2.  **Statistical Rigor**: Use confidence intervals and significance
    testing
3.  **Cross-Validation**: Test robustness across different data subsets
4.  **Diagnostic Analysis**: Understand failure patterns and limitations
5.  **Continuous Monitoring**: Track quality over time and datasets

The `geoPick` package provides comprehensive tools for validation, but
the interpretation and application of results requires domain expertise
and careful consideration of study objectives.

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
