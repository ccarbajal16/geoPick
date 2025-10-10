# Advanced Alternative Sites Optimization Example
# ============================================================================

# Load required libraries
library(geoPick)
library(terra)

# Set up for reproducibility
set.seed(456)

cat("=== Advanced Alternative Sites Optimization Example ===\n\n")

# This example demonstrates:
# 1. Working with mixed data types (continuous + categorical)
# 2. Variable weighting strategies
# 3. Spatial constraints with existing sites
# 4. Multi-criteria optimization with Pareto analysis
# 5. Comprehensive quality assessment
# 6. Performance optimization

# Step 1: Create complex example data
# -----------------------------------

cat("Step 1: Creating complex example dataset...\n")

# Create inaccessible sites with metadata
inaccessible_sites <- data.frame(
  site_id = paste0("SITE_", 1:12),
  x = c(120, 180, 240, 300, 360, 420, 150, 210, 270, 330, 390, 450),
  y = c(120, 180, 240, 300, 360, 420, 450, 390, 330, 270, 210, 150),
  priority = c("high", "medium", "high", "low", "medium", "high",
               "medium", "high", "low", "medium", "high", "low"),
  stringsAsFactors = FALSE
)

# Create existing accessible sites
existing_sites <- data.frame(
  site_id = paste0("EXIST_", 1:6),
  x = c(100, 200, 300, 400, 250, 350),
  y = c(100, 200, 300, 400, 150, 250)
)

cat("Created", nrow(inaccessible_sites), "inaccessible sites\n")
cat("Created", nrow(existing_sites), "existing accessible sites\n")

# Create complex environmental raster with mixed data types
raster_data <- create_synthetic_raster(
  extent = c(0, 500, 0, 500),
  n_layers = 8  # More environmental variables
)

cat("Created environmental raster with", raster_data$n_layers, "layers\n")

# Step 2: Advanced configuration with variable weighting
# ------------------------------------------------------

cat("\nStep 2: Setting up advanced configuration...\n")

# Create sophisticated configuration
config_advanced <- create_optimization_config()

# Configure similarity with variable weights
config_advanced$similarity$method <- "gower"  # Handles mixed data types
config_advanced$similarity$threshold <- 0.75
config_advanced$similarity$categorical_vars <- c("layer_7", "layer_8")  # Last 2 layers as categorical

# Set variable importance weights based on ecological knowledge
config_advanced$similarity$variable_weights <- c(
  layer_1 = 2.5,  # Temperature - very important
  layer_2 = 2.2,  # Precipitation - very important  
  layer_3 = 1.8,  # Elevation - important
  layer_4 = 1.5,  # Slope - moderately important
  layer_5 = 1.3,  # Aspect - moderately important
  layer_6 = 1.0,  # Soil pH - standard importance
  layer_7 = 1.4,  # Land cover - moderately important (categorical)
  layer_8 = 1.1   # Geology - standard importance (categorical)
)

# Configure spatial optimization with constraints
config_advanced$spatial$optimization_method <- "genetic"
config_advanced$spatial$max_iterations <- 800
config_advanced$spatial$min_distance <- 50  # Minimum 50 units between sites

# Configure multi-criteria selection with Pareto optimization
config_advanced$selection$selection_strategy <- "pareto_optimal"
config_advanced$selection$criteria_weights <- c(0.6, 0.35, 0.05)  # similarity, spatial, accessibility

# Enable performance optimizations
config_advanced$performance$parallel_processing <- TRUE
config_advanced$performance$progress_tracking <- TRUE

cat("Advanced configuration created:\n")
cat("- Similarity method:", config_advanced$similarity$method, "\n")
cat("- Categorical variables:", length(config_advanced$similarity$categorical_vars), "\n")
cat("- Variable weights: min =", min(config_advanced$similarity$variable_weights), 
    ", max =", max(config_advanced$similarity$variable_weights), "\n")
cat("- Spatial method:", config_advanced$spatial$optimization_method, "\n")
cat("- Selection strategy:", config_advanced$selection$selection_strategy, "\n")

# Step 3: Run optimization with existing sites context
# ----------------------------------------------------

cat("\nStep 3: Running advanced optimization...\n")

start_time <- Sys.time()

results_advanced <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  config = config_advanced,
  buffer_distance = 120,
  existing_sites = existing_sites
)

end_time <- Sys.time()
processing_time <- as.numeric(difftime(end_time, start_time, units = "secs"))

cat("Advanced optimization completed in", round(processing_time, 2), "seconds\n")
cat("Success rate:", round(results_advanced$quality_metrics$success_rate * 100, 1), "%\n")

# Step 4: Detailed quality assessment
# -----------------------------------

cat("\nStep 4: Comprehensive quality assessment...\n")

# Calculate detailed similarity statistics
similarity_stats <- calculate_similarity_statistics(
  similarity_scores = results_advanced$alternative_sites$similarity_score,
  confidence_level = 0.95
)

cat("Similarity Statistics:\n")
cat("- Mean:", round(similarity_stats$basic_stats$mean, 3), "\n")
cat("- Median:", round(similarity_stats$basic_stats$median, 3), "\n")
cat("- 95% CI:", round(similarity_stats$confidence_intervals$mean_ci[1], 3), "-",
    round(similarity_stats$confidence_intervals$mean_ci[2], 3), "\n")
cat("- Quality assessment:", similarity_stats$quality_assessment$overall_quality, "\n")

# Evaluate spatial distribution
spatial_eval <- evaluate_spatial_distribution(
  alternative_sites = results_advanced$alternative_sites,
  existing_sites = existing_sites
)

cat("\nSpatial Distribution Quality:\n")
cat("- Mean nearest neighbor:", round(spatial_eval$spatial_pattern_metrics$mean_nearest_neighbor, 2), "\n")
cat("- Clustering index:", round(spatial_eval$spatial_pattern_metrics$nearest_neighbor_index, 3), "\n")
cat("- Spatial evenness:", round(spatial_eval$spatial_pattern_metrics$spatial_dispersion_index, 3), "\n")

# Step 5: Multi-criteria analysis
# -------------------------------

cat("\nStep 5: Multi-criteria decision analysis...\n")

# Analyze the multi-criteria selection results
if (nrow(results_advanced$alternative_sites) > 0) {
  
  # Create detailed scoring breakdown
  alt_sites <- results_advanced$alternative_sites
  
  # Calculate criteria correlations
  criteria_matrix <- cbind(
    alt_sites$similarity_score,
    alt_sites$spatial_score,
    alt_sites$composite_score
  )
  
  criteria_cor <- cor(criteria_matrix, use = "complete.obs")
  colnames(criteria_cor) <- rownames(criteria_cor) <- c("Similarity", "Spatial", "Composite")
  
  cat("Criteria Correlations:\n")
  print(round(criteria_cor, 3))
  
  # Identify Pareto-optimal solutions
  pareto_indices <- apply_pareto_optimization(criteria_matrix[, 1:2])  # similarity vs spatial
  
  cat("\nPareto Analysis:\n")
  cat("- Total alternatives:", nrow(alt_sites), "\n")
  cat("- Pareto-optimal solutions:", length(pareto_indices), "\n")
  cat("- Pareto efficiency:", round(length(pareto_indices) / nrow(alt_sites) * 100, 1), "%\n")
  
  # Show top alternatives
  top_alternatives <- alt_sites[order(-alt_sites$composite_score), ][1:min(5, nrow(alt_sites)), ]
  cat("\nTop 5 Alternative Sites:\n")
  print(top_alternatives[, c("x", "y", "similarity_score", "spatial_score", "composite_score")])
}

# Step 6: Sensitivity analysis
# ----------------------------

cat("\nStep 6: Sensitivity analysis...\n")

# Test different similarity thresholds
thresholds <- c(0.6, 0.7, 0.8, 0.9)
sensitivity_results <- list()

for (i in seq_along(thresholds)) {
  cat("Testing threshold", thresholds[i], "...\n")
  
  config_test <- config_advanced
  config_test$similarity$threshold <- thresholds[i]
  config_test$spatial$max_iterations <- 200  # Reduce for speed
  
  test_result <- tryCatch({
    optimize_alternative_sites(
      inaccessible_sites = inaccessible_sites[1:6, ],  # Subset for speed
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
print(sensitivity_df)

# Step 7: Performance optimization demonstration
# ---------------------------------------------

cat("\nStep 7: Performance optimization...\n")

# Profile performance
profiling_results <- profile_optimization_performance(
  inaccessible_sites = inaccessible_sites[1:4, ],
  raster_data = raster_data,
  profile_iterations = 2
)

cat("Performance Profiling Results:\n")
cat("- Main function time:", round(profiling_results$main_function$mean_time, 2), "seconds\n")

if (!is.na(profiling_results$candidate_extraction$mean_time)) {
  cat("- Candidate extraction:", round(profiling_results$candidate_extraction$mean_time, 3), "seconds\n")
}

if (!is.na(profiling_results$similarity_calculation$mean_time)) {
  cat("- Similarity calculation:", round(profiling_results$similarity_calculation$mean_time, 3), "seconds\n")
}

# Apply performance optimizations
optimized_config <- implement_performance_optimizations(config_advanced)

cat("\nApplied performance optimizations:\n")
cat("- Parallel processing:", optimized_config$performance$parallel_processing, "\n")
cat("- Progress tracking:", optimized_config$performance$progress_tracking, "\n")

# Step 8: Advanced visualization and export
# -----------------------------------------

cat("\nStep 8: Creating advanced visualizations...\n")

# Create comprehensive plot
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
  alt_sites <- results_advanced$alternative_sites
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
  hist(results_advanced$alternative_sites$similarity_score,
       breaks = 10, col = "lightblue", border = "darkblue",
       xlab = "Similarity Score", ylab = "Frequency",
       main = "Similarity Score Distribution")
  abline(v = mean(results_advanced$alternative_sites$similarity_score), 
         col = "red", lwd = 2, lty = 2)
}

# Plot 3: Criteria trade-offs
if (nrow(results_advanced$alternative_sites) > 0) {
  alt_sites <- results_advanced$alternative_sites
  plot(alt_sites$similarity_score, alt_sites$spatial_score,
       col = "blue", pch = 16, cex = 1.2,
       xlab = "Similarity Score", ylab = "Spatial Score",
       main = "Criteria Trade-offs")
  
  # Highlight Pareto-optimal points
  if (exists("pareto_indices") && length(pareto_indices) > 0) {
    points(alt_sites$similarity_score[pareto_indices], 
           alt_sites$spatial_score[pareto_indices],
           col = "red", pch = 1, cex = 1.5, lwd = 2)
  }
}

# Plot 4: Sensitivity analysis
if (nrow(sensitivity_df) > 0) {
  plot(sensitivity_df$Threshold, sensitivity_df$Success_Rate,
       type = "b", col = "blue", pch = 16, lwd = 2,
       xlab = "Similarity Threshold", ylab = "Success Rate (%)",
       main = "Sensitivity Analysis")
  grid()
}

par(mfrow = c(1, 1))

# Step 9: Export comprehensive results
# -----------------------------------

cat("\nStep 9: Exporting comprehensive results...\n")

# Export alternative sites with detailed information
detailed_results <- results_advanced$alternative_sites
detailed_results$original_site_id_name <- inaccessible_sites$site_id[detailed_results$original_site_id]
detailed_results$original_priority <- inaccessible_sites$priority[detailed_results$original_site_id]

write.csv(detailed_results, "advanced_alternative_sites.csv", row.names = FALSE)

# Export quality assessment
quality_report <- data.frame(
  Metric = c("Success Rate", "Mean Similarity", "Median Similarity", 
             "Similarity SD", "Mean Spatial Score", "Spatial Clustering Index",
             "Processing Time", "Number of Alternatives"),
  Value = c(
    results_advanced$quality_metrics$success_rate,
    results_advanced$quality_metrics$similarity_stats$mean,
    results_advanced$quality_metrics$similarity_stats$median,
    results_advanced$quality_metrics$similarity_stats$sd,
    mean(results_advanced$alternative_sites$spatial_score, na.rm = TRUE),
    results_advanced$quality_metrics$spatial_metrics$clustering_index,
    results_advanced$processing_info$processing_time,
    nrow(results_advanced$alternative_sites)
  )
)

write.csv(quality_report, "advanced_quality_report.csv", row.names = FALSE)

# Export sensitivity analysis
write.csv(sensitivity_df, "sensitivity_analysis.csv", row.names = FALSE)

# Export configuration for reproducibility
config_summary <- data.frame(
  Parameter = c("Similarity Method", "Similarity Threshold", "Spatial Method",
                "Max Iterations", "Min Distance", "Selection Strategy"),
  Value = c(
    config_advanced$similarity$method,
    config_advanced$similarity$threshold,
    config_advanced$spatial$optimization_method,
    config_advanced$spatial$max_iterations,
    config_advanced$spatial$min_distance,
    config_advanced$selection$selection_strategy
  )
)

write.csv(config_summary, "advanced_configuration.csv", row.names = FALSE)

cat("Results exported to:\n")
cat("- advanced_alternative_sites.csv\n")
cat("- advanced_quality_report.csv\n")
cat("- sensitivity_analysis.csv\n")
cat("- advanced_configuration.csv\n")

# Step 10: Summary and advanced recommendations
# --------------------------------------------

cat("\n=== ADVANCED ANALYSIS SUMMARY ===\n")

success_rate <- results_advanced$quality_metrics$success_rate
mean_similarity <- results_advanced$quality_metrics$similarity_stats$mean
n_alternatives <- nrow(results_advanced$alternative_sites)

cat("Optimization Results:\n")
cat("- Processed", nrow(inaccessible_sites), "inaccessible sites\n")
cat("- Found", n_alternatives, "alternative sites\n")
cat("- Success rate:", round(success_rate * 100, 1), "%\n")
cat("- Mean similarity:", round(mean_similarity, 3), "\n")

# Advanced recommendations based on results
cat("\nAdvanced Recommendations:\n")

if (success_rate >= 0.9 && mean_similarity >= 0.8) {
  cat("✓ Excellent results! The optimization is performing optimally.\n")
} else if (success_rate >= 0.7 && mean_similarity >= 0.7) {
  cat("✓ Good results with room for improvement:\n")
  if (success_rate < 0.9) {
    cat("  - Consider increasing buffer distance or relaxing similarity threshold\n")
  }
  if (mean_similarity < 0.8) {
    cat("  - Review variable weights and environmental data quality\n")
  }
} else {
  cat("⚠ Results need improvement:\n")
  cat("  - Review environmental data coverage and quality\n")
  cat("  - Consider different similarity methods or distance metrics\n")
  cat("  - Increase buffer distances or relax constraints\n")
}

# Pareto efficiency assessment
if (exists("pareto_indices") && length(pareto_indices) > 0) {
  pareto_efficiency <- length(pareto_indices) / n_alternatives
  if (pareto_efficiency > 0.3) {
    cat("✓ Good Pareto efficiency (", round(pareto_efficiency * 100, 1), "%)\n")
  } else {
    cat("⚠ Low Pareto efficiency - consider adjusting criteria weights\n")
  }
}

# Performance assessment
if (processing_time < 60) {
  cat("✓ Good performance (", round(processing_time, 1), "s)\n")
} else {
  cat("⚠ Consider performance optimizations for faster processing\n")
}

cat("\n=== Advanced Example Complete ===\n")
cat("This example demonstrated:\n")
cat("1. Complex multi-variable environmental similarity\n")
cat("2. Advanced spatial optimization with constraints\n")
cat("3. Multi-criteria decision making with Pareto analysis\n")
cat("4. Comprehensive quality assessment and diagnostics\n")
cat("5. Sensitivity analysis and parameter tuning\n")
cat("6. Performance profiling and optimization\n")
cat("7. Advanced visualization and comprehensive reporting\n")
cat("\nFor specialized examples, see:\n")
cat("- performance_example.R (performance optimization focus)\n")
cat("- validation_example.R (algorithm validation)\n")