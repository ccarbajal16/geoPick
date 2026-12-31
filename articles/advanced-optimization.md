# Advanced Optimization Techniques

## Introduction

This vignette covers advanced optimization techniques in the `geoPick`
package, including multi-criteria decision making, Pareto optimization,
sensitivity analysis, and handling complex environmental data types.

``` r

library(geoPick)
library(terra)
set.seed(123)  # For reproducible results
```

## Advanced Data Preparation

### Working with Mixed Data Types

Real environmental data often contains both continuous and categorical
variables:

``` r

# Create complex example data
inaccessible_sites <- data.frame(
  site_id = paste0("SITE_", 1:8),
  x = c(150, 220, 290, 360, 180, 250, 320, 390),
  y = c(180, 240, 300, 360, 420, 380, 320, 260),
  priority = c("high", "medium", "high", "low", "medium", "high", "low", "medium"),
  stringsAsFactors = FALSE
)

# Create environmental raster with mixed data types
raster_data <- create_synthetic_raster(
  extent = c(0, 500, 0, 500),
  n_layers = 8  # More environmental variables
)

print(inaccessible_sites)
#>   site_id   x   y priority
#> 1  SITE_1 150 180     high
#> 2  SITE_2 220 240   medium
#> 3  SITE_3 290 300     high
#> 4  SITE_4 360 360      low
#> 5  SITE_5 180 420   medium
#> 6  SITE_6 250 380     high
#> 7  SITE_7 320 320      low
#> 8  SITE_8 390 260   medium
```

### Variable Importance Weighting

Based on ecological knowledge, assign importance weights to
environmental variables:

``` r

# Define variable weights based on ecological importance
variable_weights <- c(
  layer_1 = 2.5,  # Temperature - critical for species distribution
  layer_2 = 2.2,  # Precipitation - critical for ecosystem function
  layer_3 = 1.8,  # Elevation - important for habitat classification
  layer_4 = 1.5,  # Slope - moderately important for accessibility
  layer_5 = 1.3,  # Aspect - moderately important for microclimate
  layer_6 = 1.0,  # Soil pH - standard importance
  layer_7 = 1.4,  # Land cover - moderately important (categorical)
  layer_8 = 1.1   # Geology - standard importance (categorical)
)

print(variable_weights)
#> layer_1 layer_2 layer_3 layer_4 layer_5 layer_6 layer_7 layer_8 
#>     2.5     2.2     1.8     1.5     1.3     1.0     1.4     1.1
```

## Multi-Criteria Optimization

### Configuring Advanced Similarity Metrics

``` r

# Configure for mixed data types with Gower distance
config_advanced <- create_optimization_config()

# Use Gower distance for mixed continuous/categorical data
config_advanced$similarity$method <- "gower"
config_advanced$similarity$threshold <- 0.75
config_advanced$similarity$categorical_vars <- c("layer_7", "layer_8")
config_advanced$similarity$variable_weights <- variable_weights

print("Advanced similarity configuration:")
#> [1] "Advanced similarity configuration:"
print(config_advanced$similarity)
#> $method
#> [1] "gower"
#> 
#> $categorical_vars
#> [1] "layer_7" "layer_8"
#> 
#> $variable_weights
#> layer_1 layer_2 layer_3 layer_4 layer_5 layer_6 layer_7 layer_8 
#>     2.5     2.2     1.8     1.5     1.3     1.0     1.4     1.1 
#> 
#> $threshold
#> [1] 0.75
#> 
#> $normalization_method
#> [1] "zscore"
```

### Spatial Optimization with Constraints

``` r

# Reject replacements within 40 map units of an existing accessible site.
config_advanced$spatial$min_distance <- 40

# Create existing accessible sites for spatial context
existing_sites <- data.frame(
  site_id = paste0("EXIST_", 1:4),
  x = c(100, 200, 350, 450),
  y = c(120, 280, 180, 340)
)

print("Existing accessible sites:")
#> [1] "Existing accessible sites:"
print(existing_sites)
#>   site_id   x   y
#> 1 EXIST_1 100 120
#> 2 EXIST_2 200 280
#> 3 EXIST_3 350 180
#> 4 EXIST_4 450 340
```

### Multi-Criteria Selection Strategy

``` r

# Configure Pareto optimization for conflicting objectives
config_advanced$selection$selection_strategy <- "pareto_optimal"
config_advanced$selection$criteria_weights <- c(0.6, 0.35, 0.05)  # similarity, spatial, accessibility

print("Selection strategy configuration:")
#> [1] "Selection strategy configuration:"
print(config_advanced$selection)
#> $criteria_weights
#> [1] 0.60 0.35 0.05
#> 
#> $selection_strategy
#> [1] "pareto_optimal"
#> 
#> $max_candidates
#> [1] 10
```

## Running Advanced Optimization

``` r

# Run advanced optimization
results_advanced <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  config = config_advanced,
  buffer_distance = 120,
  existing_sites = existing_sites
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 8 
#> Start time: 2026-12-31 05:49:34 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 8 inaccessible sites
#> Buffer distance: 120 map units
#> Environmental layers: 8 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: gower 
#> Selection strategy: pareto_optimal 
#> Similarity threshold: 0.75 
#> 
#>  [==================================================]  100.0% (8/8)  | Success:  12.5%  | Elapsed: 00:00 | ETA: 00:00
#> === PROCESSING COMPLETE ===
#> 
#> === PROCESSING SUMMARY ===
#> Total sites: 8 
#> Completed: 8 
#> Successful: 1 
#> Failed: 7 
#> Success rate: 12.5% 
#> Total time: 00:00 
#> Avg time per site: 0.024 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.24 seconds
#> Success rate: 12.5 %

cat("Advanced optimization completed!\n")
#> Advanced optimization completed!
cat("Processing time:", round(results_advanced$processing_info$processing_time, 2), "seconds\n")
#> Processing time: 0.24 seconds
cat("Success rate:", round(results_advanced$quality_metrics$success_rate * 100, 1), "%\n")
#> Success rate: 12.5 %
cat("Alternative sites found:", nrow(results_advanced$alternative_sites), "\n")
#> Alternative sites found: 1
```

## Analyzing Multi-Criteria Results

### Criteria Trade-offs

``` r

# Examine trade-offs between criteria
if (nrow(results_advanced$alternative_sites) > 0) {
  alt_sites <- results_advanced$alternative_sites
  
  # Calculate criteria correlations
  criteria_matrix <- cbind(
    alt_sites$similarity_score,
    alt_sites$spatial_score,
    alt_sites$composite_score
  )
  criteria_matrix <- criteria_matrix[stats::complete.cases(criteria_matrix), , drop = FALSE]
  
  if (nrow(criteria_matrix) > 1) {
    criteria_cor <- stats::cor(criteria_matrix, use = "complete.obs")
    colnames(criteria_cor) <- rownames(criteria_cor) <- c("Similarity", "Spatial", "Composite")
    
    cat("Criteria Correlations:\n")
    print(round(criteria_cor, 3))
  } else {
    cat("Insufficient non-missing data to compute criteria correlations.\n")
  }
}
#> Insufficient non-missing data to compute criteria correlations.
```

### Pareto Analysis

``` r

# Identify Pareto-optimal solutions
if (nrow(results_advanced$alternative_sites) > 0) {
  # Apply Pareto optimization to similarity vs spatial scores
  if (nrow(criteria_matrix) > 0) {
    pareto_indices <- apply_pareto_optimization(
      criteria_matrix[, 1:2, drop = FALSE],  # similarity vs spatial
      maximize = c(TRUE, TRUE)
    )
  
    cat("Pareto Analysis Results:\n")
    cat("- Total alternatives:", nrow(alt_sites), "\n")
    cat("- Pareto-optimal solutions:", length(pareto_indices), "\n")
    cat("- Pareto efficiency:", round(length(pareto_indices) / nrow(alt_sites) * 100, 1), "%\n")
    
    # Show Pareto-optimal alternatives
    if (length(pareto_indices) > 0) {
      pareto_sites <- alt_sites[pareto_indices, ]
      cat("\nPareto-optimal alternatives:\n")
      print(pareto_sites[, c("x", "y", "similarity_score", "spatial_score", "composite_score")])
    }
  } else {
    cat("Pareto analysis skipped due to insufficient complete data.\n")
  }
}
#> Pareto Analysis Results:
#> - Total alternatives: 1 
#> - Pareto-optimal solutions: 1 
#> - Pareto efficiency: 100 %
#> 
#> Pareto-optimal alternatives:
#>          x        y similarity_score spatial_score composite_score
#> 1 344.7591 251.8074        0.7508767     0.3749946       0.6317742
```

## Advanced Visualization

``` r

# Create comprehensive visualization
par(mfrow = c(2, 2), mar = c(4, 4, 3, 2))

# Plot 1: Site locations with quality coding
plot(inaccessible_sites$x, inaccessible_sites$y, 
     col = "red", pch = 16, cex = 1.5,
     xlim = c(0, 500), ylim = c(0, 500),
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Site Locations")

points(existing_sites$x, existing_sites$y, col = "green", pch = 15, cex = 1.2)

if (nrow(results_advanced$alternative_sites) > 0) {
  # Color alternative sites by composite score
  colors <- colorRampPalette(c("lightblue", "darkblue"))(10)
  score_bins <- cut(alt_sites$composite_score, breaks = 10)
  point_colors <- colors[as.numeric(score_bins)]
  
  points(alt_sites$x, alt_sites$y, col = point_colors, pch = 17, cex = 1.3)
}

legend("topright", 
       legend = c("Inaccessible", "Existing", "Alternative"),
       col = c("red", "green", "blue"),
       pch = c(16, 15, 17), cex = 0.7)

# Plot 2: Similarity score distribution
if (nrow(results_advanced$alternative_sites) > 0) {
  hist(alt_sites$similarity_score,
       breaks = 8, col = "lightblue", border = "darkblue",
       xlab = "Similarity Score", ylab = "Frequency",
       main = "Similarity Distribution")
  abline(v = mean(alt_sites$similarity_score), col = "red", lwd = 2, lty = 2)
}

# Plot 3: Criteria trade-offs with Pareto frontier
if (nrow(results_advanced$alternative_sites) > 0) {
  plot(alt_sites$similarity_score, alt_sites$spatial_score,
       col = "blue", pch = 16, cex = 1.2,
       xlab = "Similarity Score", ylab = "Spatial Score",
       main = "Criteria Trade-offs")
  
  # Highlight Pareto-optimal points
  if (exists("pareto_indices") && length(pareto_indices) > 0) {
    points(alt_sites$similarity_score[pareto_indices], 
           alt_sites$spatial_score[pareto_indices],
           col = "red", pch = 1, cex = 1.8, lwd = 2)
    legend("bottomright", legend = "Pareto Optimal", 
           col = "red", pch = 1, cex = 0.8)
  }
}

# Plot 4: Composite scores vs original site priority
if (nrow(results_advanced$alternative_sites) > 0) {
  # Get priority for each alternative based on original site
  alt_priorities <- inaccessible_sites$priority[alt_sites$original_site_id]
  
  boxplot(alt_sites$composite_score ~ alt_priorities,
          xlab = "Original Site Priority", ylab = "Composite Score",
          main = "Quality by Priority",
          col = c("lightcoral", "lightgreen", "lightblue"))
}
```

![Advanced visualization showing criteria trade-offs and Pareto
frontier](advanced-optimization_files/figure-html/unnamed-chunk-10-1.png)

Advanced visualization showing criteria trade-offs and Pareto frontier

``` r


par(mfrow = c(1, 1))
```

## Sensitivity Analysis

### Testing Different Similarity Thresholds

``` r

# Test sensitivity to similarity threshold
thresholds <- c(0.6, 0.7, 0.8, 0.9)
sensitivity_results <- list()

for (i in seq_along(thresholds)) {
  cat("Testing threshold", thresholds[i], "...\n")
  
  config_test <- config_advanced
  config_test$similarity$threshold <- thresholds[i]
  config_test$spatial$max_iterations <- 200  # Reduce for speed
  
  test_result <- tryCatch({
    optimize_alternative_sites(
      inaccessible_sites = inaccessible_sites[1:5, ],  # Subset for speed
      raster_data = raster_data,
      config = config_test,
      buffer_distance = 120,
      existing_sites = existing_sites
    )
  }, error = function(e) NULL)
  
  if (!is.null(test_result)) {
    sensitivity_results[[i]] <- list(
      threshold = thresholds[i],
      success_rate = test_result$quality_metrics$success_rate,
      mean_similarity = test_result$quality_metrics$similarity_stats$mean,
      n_alternatives = nrow(test_result$alternative_sites)
    )
  }
}
#> Testing threshold 0.6 ...
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-31 05:49:34 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 120 map units
#> Environmental layers: 8 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: gower 
#> Selection strategy: pareto_optimal 
#> Similarity threshold: 0.6 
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
#> Avg time per site: 0.026 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.16 seconds
#> Success rate: 100 %
#> 
#> Testing threshold 0.7 ...
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-31 05:49:34 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 120 map units
#> Environmental layers: 8 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: gower 
#> Selection strategy: pareto_optimal 
#> Similarity threshold: 0.7 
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
#> Avg time per site: 0.017 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.09 seconds
#> Success rate: 100 %
#> 
#> Testing threshold 0.8 ...
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-31 05:49:34 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 120 map units
#> Environmental layers: 8 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: gower 
#> Selection strategy: pareto_optimal 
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
#> Avg time per site: 0.012 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.08 seconds
#> Success rate: 0 %
#> 
#> Testing threshold 0.9 ...
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-31 05:49:35 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 120 map units
#> Environmental layers: 8 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: gower 
#> Selection strategy: pareto_optimal 
#> Similarity threshold: 0.9 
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
#> Avg time per site: 0.013 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.08 seconds
#> Success rate: 0 %

# Create sensitivity summary
sensitivity_df <- do.call(rbind, lapply(sensitivity_results, function(x) {
  data.frame(
    Threshold = x$threshold,
    Success_Rate = round(x$success_rate * 100, 1),
    Mean_Similarity = round(x$mean_similarity, 3),
    N_Alternatives = x$n_alternatives
  )
}))

cat("Sensitivity Analysis Results:\n")
#> Sensitivity Analysis Results:
print(sensitivity_df)
#>   Threshold Success_Rate Mean_Similarity N_Alternatives
#> 1       0.6          100           0.715              5
#> 2       0.7          100           0.727              5
#> 3       0.8            0              NA              0
#> 4       0.9            0              NA              0
```

``` r

# Visualize sensitivity analysis
if (nrow(sensitivity_df) > 0) {
  plot(sensitivity_df$Threshold, sensitivity_df$Success_Rate,
       type = "b", col = "blue", pch = 16, lwd = 2,
       xlab = "Similarity Threshold", ylab = "Success Rate (%)",
       main = "Sensitivity to Similarity Threshold")
  grid()
}
```

![Sensitivity analysis showing the effect of similarity threshold on
success
rate](advanced-optimization_files/figure-html/unnamed-chunk-12-1.png)

Sensitivity analysis showing the effect of similarity threshold on
success rate

## Algorithm Comparison

### Comparing Spatial Optimization Methods

[`optimize_alternative_sites()`](https://ccarbajal16.github.io/geoPick/reference/optimize_alternative_sites.md)
ranks eligible points for each original site independently. To choose a
**set** of sites together, compare the spatial optimizers on the same
candidate pool. Here the pool is a regular grid in the projected
coordinates of the example.

``` r

pool <- expand.grid(x = seq(50, 450, 50), y = seq(50, 450, 50))
spatial_methods <- c("random", "simulated_annealing", "genetic")
set.seed(42)
comparison_df <- do.call(rbind, lapply(spatial_methods, function(method) {
  selected <- optimize_spatial_selection(
    pool, n_select = 4, existing_sites = existing_sites,
    min_distance = 40, optimization_method = method, max_iterations = 50
  )
  data.frame(
    Method = method,
    Time_sec = round(selected$processing_time, 2),
    Spatial_Score = round(unname(selected$spatial_score), 3)
  )
}))

cat("Algorithm Comparison:\n")
#> Algorithm Comparison:
print(comparison_df)
#>                Method Time_sec Spatial_Score
#> 1              random     0.00         0.057
#> 2 simulated_annealing     0.02         0.549
#> 3             genetic     3.36         0.777
```

## Handling Complex Constraints

### Custom Accessibility Scoring

``` r

# Illustrative road in the same projected CRS as the candidate coordinates.
road <- terra::vect("LINESTRING (0 250, 500 250)", crs = terra::crs(raster_data))
accessibility_constraints <- list(
  list(
    type = "distance_to_road",
    road_data = road,
    max_distance = 1000,
    penalty_function = "linear"
  )
)

# Calculate accessibility scores (simplified example)
if (nrow(results_advanced$alternative_sites) > 0) {
  accessibility_scores <- calculate_accessibility_scores(
    candidate_sites = results_advanced$alternative_sites,
    accessibility_constraints = accessibility_constraints
  )
  
  cat("Accessibility scores calculated for", length(accessibility_scores), "sites\n")
  cat("Mean accessibility:", round(mean(accessibility_scores), 3), "\n")
}
#> Accessibility scores calculated for 1 sites
#> Mean accessibility: 0.998
```

These scores describe sites already selected. To **exclude** unsuitable
locations before ranking them, use
[`ecssr_design()`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md)
with access rules. See
[`vignette("ecssr", package = "geoPick")`](https://ccarbajal16.github.io/geoPick/articles/ecssr.md)
for a worked example.

### Multi-Objective Optimization with Constraints

``` r

# Configure optimization with accessibility constraints
config_constrained <- config_advanced
config_constrained$selection$criteria_weights <- c(0.6, 0.4, 0)

# Run constrained optimization
results_constrained <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites[1:5, ],  # Subset for demonstration
  raster_data = raster_data,
  config = config_constrained,
  buffer_distance = 100,
  existing_sites = existing_sites
)
#> === Progress Tracking Initialized ===
#> Total sites to process: 5 
#> Start time: 2026-12-31 05:49:38 
#> 
#> === Optimized Alternative Sites Selection ===
#> Processing 5 inaccessible sites
#> Buffer distance: 100 map units
#> Environmental layers: 8 
#> 
#> Analyzing problem characteristics for adaptive optimization...
#> Similarity method: gower 
#> Selection strategy: pareto_optimal 
#> Similarity threshold: 0.75 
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
#> Avg time per site: 0.012 seconds 
#> Status: COMPLETED
#> ========================
#> 
#> === OPTIMIZATION COMPLETE ===
#> Processing time: 0.07 seconds
#> Success rate: 0 %

cat("Constrained optimization completed!\n")
#> Constrained optimization completed!
cat("Success rate:", round(results_constrained$quality_metrics$success_rate * 100, 1), "%\n")
#> Success rate: 0 %
```

## Quality Assessment and Diagnostics

### Comprehensive Quality Analysis

``` r

if (nrow(results_advanced$alternative_sites) > 0) {
  # Calculate detailed similarity statistics
  similarity_stats <- calculate_similarity_statistics(
    similarity_scores = results_advanced$alternative_sites$similarity_score,
    confidence_level = 0.95
  )

  cat("Detailed Similarity Statistics:\n")
  cat("- Mean:", round(similarity_stats$basic_stats$mean, 3), "\n")
  cat("- 95% CI:", round(similarity_stats$confidence_intervals$mean_ci[1], 3), "-",
      round(similarity_stats$confidence_intervals$mean_ci[2], 3), "\n")
  cat("- Quality assessment:", similarity_stats$quality_assessment$overall_quality, "\n")

  # Print recommendations
  if (length(similarity_stats$quality_assessment$recommendations) > 0) {
    cat("\nRecommendations:\n")
    for (rec in similarity_stats$quality_assessment$recommendations) {
      cat("-", rec, "\n")
    }
  }
} else {
  cat("No alternative sites were generated; skipping similarity diagnostics.\n")
}
#> Detailed Similarity Statistics:
#> - Mean: 0.751 
#> - 95% CI: NA - NA 
#> - Quality assessment: acceptable 
#> 
#> Recommendations:
#> - Consider stricter similarity thresholds 
#> - Evaluate variable importance weights 
#> - Review distance metric selection (Mahalanobis vs Euclidean vs Gower)
```

### Spatial Distribution Analysis

``` r

if (nrow(results_advanced$alternative_sites) > 0) {
  # Comprehensive spatial evaluation
  spatial_eval <- evaluate_spatial_distribution(
    alternative_sites = results_advanced$alternative_sites,
    existing_sites = existing_sites
  )

  cat("Spatial Distribution Quality:\n")
  cat("- Mean nearest neighbor:", round(spatial_eval$spatial_pattern_metrics$mean_nearest_neighbor, 2), "\n")
  cat("- Clustering index:", round(spatial_eval$spatial_pattern_metrics$nearest_neighbor_index, 3), "\n")
  cat("- Spatial evenness:", round(spatial_eval$spatial_pattern_metrics$spatial_dispersion_index, 3), "\n")

  # Interpretation
  clustering_index <- spatial_eval$spatial_pattern_metrics$nearest_neighbor_index
  if (!is.na(clustering_index)) {
    if (clustering_index < 1) {
      cat("- Pattern: Clustered (index < 1)\n")
    } else if (clustering_index > 1) {
      cat("- Pattern: Dispersed (index > 1)\n")
    } else {
      cat("- Pattern: Random (index ≈ 1)\n")
    }
  }
} else {
  cat("Spatial diagnostics skipped because no alternative sites were produced.\n")
}
#> Spatial Distribution Quality:
#> - Mean nearest neighbor: NA 
#> - Clustering index: NA 
#> - Spatial evenness: NA
```

## Advanced Reporting

### Creating Detailed Scoring Breakdown

``` r

# Create detailed scoring breakdown for transparency
if (nrow(results_advanced$alternative_sites) > 0) {
  scoring_breakdown <- create_scoring_breakdown(
    criteria_matrix = cbind(
      results_advanced$alternative_sites$similarity_score,
      results_advanced$alternative_sites$spatial_score,
      results_advanced$alternative_sites$accessibility_score
    ),
    weights = config_advanced$selection$criteria_weights,
    criteria_names = c("Similarity", "Spatial", "Accessibility"),
    site_ids = paste0("ALT_", seq_len(nrow(results_advanced$alternative_sites)))
  )
  
  cat("Top 5 alternatives with detailed scoring:\n")
  print(head(scoring_breakdown, 5))
}
#> Top 5 alternatives with detailed scoring:
#>   site_id Similarity_raw Similarity_normalized Similarity_weighted Spatial_raw
#> 1   ALT_1      0.7508767             0.7508767            0.450526   0.3749946
#>   Spatial_normalized Spatial_weighted Accessibility_raw
#> 1          0.3749946        0.1312481                 1
#>   Accessibility_normalized Accessibility_weighted composite_score rank
#> 1                        1                   0.05       0.6317742    1
```

### Site Selection Explanation

``` r

# Generate explanation for top alternative
if (nrow(results_advanced$alternative_sites) > 0) {
  top_site_id <- scoring_breakdown$site_id[1]
  
  explanation <- explain_site_selection(
    breakdown_df = scoring_breakdown,
    site_id = top_site_id,
    criteria_names = c("Similarity", "Spatial", "Accessibility"),
    weights = config_advanced$selection$criteria_weights
  )
  
  cat("Explanation for top alternative:\n")
  cat(explanation)
}
#> Explanation for top alternative:
#> Site ALT_1 ranked #1 with composite score 0.632.
#> 
#> Criteria breakdown:
#> - Similarity (weight 0.6): raw=0.751, normalized=0.751, weighted=0.451
#> - Spatial (weight 0.35): raw=0.375, normalized=0.375, weighted=0.131
#> - Accessibility (weight 0.05): raw=1, normalized=1, weighted=0.05
```

## Best Practices for Advanced Optimization

### 1. Data Preparation

- Ensure environmental variables are properly scaled
- Handle missing values appropriately
- Consider variable correlations when choosing distance metrics

### 2. Configuration Strategy

- Start with default settings and iteratively refine
- Use domain knowledge to set variable weights
- Balance computational cost with solution quality

### 3. Validation and Testing

- Always validate results with independent data when possible
- Use sensitivity analysis to understand parameter effects
- Compare multiple algorithms to find the best approach

### 4. Interpretation

- Consider the ecological or practical meaning of similarity scores
- Evaluate spatial patterns in the context of your study objectives
- Use Pareto analysis to understand trade-offs between objectives

## Conclusion

Advanced optimization in the `geoPick` package provides powerful tools
for complex site selection problems. Key takeaways:

- **Multi-criteria optimization** helps balance competing objectives
- **Pareto analysis** reveals trade-offs and optimal solutions
- **Sensitivity analysis** ensures robust parameter selection
- **Custom constraints** allow incorporation of domain-specific
  requirements
- **Comprehensive diagnostics** provide transparency and validation

For performance optimization of these advanced techniques, see
[`vignette("performance-optimization")`](https://ccarbajal16.github.io/geoPick/articles/performance-optimization.md).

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
