# Basic Alternative Sites Optimization Example
# ============================================================================

# Load required libraries
library(geoPick)
library(terra)

# Set up example for reproducibility
set.seed(123)

cat("=== Basic Alternative Sites Optimization Example ===\n\n")

# Step 1: Create example data
# ---------------------------

cat("Step 1: Creating example data...\n")

# Create inaccessible sites
inaccessible_sites <- data.frame(
  site_id = 1:8,
  x = c(150, 250, 350, 450, 200, 300, 400, 180),
  y = c(150, 200, 250, 300, 350, 400, 180, 280)
)

cat("Inaccessible sites created:", nrow(inaccessible_sites), "sites\n")
print(inaccessible_sites)

# Create synthetic environmental raster data
# In practice, you would load real raster data with:
# raster_data <- rast("path/to/environmental_layers.tif")

raster_data <- create_synthetic_raster(
  extent = c(0, 500, 0, 500),
  n_layers = 5
)

cat("\nEnvironmental raster created with", raster_data$n_layers, "layers\n")
cat("Raster extent:", paste(raster_data$extent, collapse = ", "), "\n")

# Step 2: Basic optimization with default settings
# ------------------------------------------------

cat("\nStep 2: Running basic optimization...\n")

# Use default configuration
results_basic <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  buffer_distance = 75  # 75 units around each site
)

cat("Basic optimization completed!\n")
cat("Processing time:", round(results_basic$processing_info$processing_time, 2), "seconds\n")
cat("Success rate:", round(results_basic$quality_metrics$success_rate * 100, 1), "%\n")

# View results
cat("\nAlternative sites found:\n")
print(results_basic$alternative_sites)

# Step 3: Examine quality metrics
# -------------------------------

cat("\nStep 3: Quality assessment...\n")

# Overall quality metrics
quality <- results_basic$quality_metrics
cat("Mean similarity score:", round(quality$similarity_stats$mean, 3), "\n")
cat("Similarity range:", round(quality$similarity_stats$min, 3), "-", 
    round(quality$similarity_stats$max, 3), "\n")

# Spatial metrics
spatial <- quality$spatial_metrics
cat("Mean nearest neighbor distance:", round(spatial$mean_nearest_neighbor, 2), "\n")
cat("Spatial clustering index:", round(spatial$clustering_index, 3), "\n")

# Step 4: Custom configuration example
# ------------------------------------

cat("\nStep 4: Custom configuration example...\n")

# Create custom configuration
config_custom <- create_optimization_config()

# Customize similarity settings
config_custom$similarity$method <- "mahalanobis"
config_custom$similarity$threshold <- 0.8

# Customize spatial settings
config_custom$spatial$optimization_method <- "simulated_annealing"
config_custom$spatial$max_iterations <- 300

# Customize selection weights (similarity, spatial, accessibility)
config_custom$selection$criteria_weights <- c(0.7, 0.3, 0.0)

cat("Custom configuration created:\n")
cat("- Similarity method:", config_custom$similarity$method, "\n")
cat("- Similarity threshold:", config_custom$similarity$threshold, "\n")
cat("- Spatial method:", config_custom$spatial$optimization_method, "\n")
cat("- Criteria weights:", paste(config_custom$selection$criteria_weights, collapse = ", "), "\n")

# Run with custom configuration
results_custom <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  config = config_custom,
  buffer_distance = 100
)

cat("\nCustom optimization completed!\n")
cat("Processing time:", round(results_custom$processing_info$processing_time, 2), "seconds\n")
cat("Success rate:", round(results_custom$quality_metrics$success_rate * 100, 1), "%\n")

# Step 5: Compare results
# -----------------------

cat("\nStep 5: Comparing basic vs custom results...\n")

# Create comparison table
comparison <- data.frame(
  Metric = c("Success Rate (%)", "Mean Similarity", "Mean Spatial Score", 
             "Processing Time (s)"),
  Basic = c(
    round(results_basic$quality_metrics$success_rate * 100, 1),
    round(results_basic$quality_metrics$similarity_stats$mean, 3),
    round(results_basic$quality_metrics$spatial_metrics$clustering_index, 3),
    round(results_basic$processing_info$processing_time, 2)
  ),
  Custom = c(
    round(results_custom$quality_metrics$success_rate * 100, 1),
    round(results_custom$quality_metrics$similarity_stats$mean, 3),
    round(results_custom$quality_metrics$spatial_metrics$clustering_index, 3),
    round(results_custom$processing_info$processing_time, 2)
  )
)

print(comparison)

# Step 6: Visualize results (basic plotting)
# ------------------------------------------

cat("\nStep 6: Creating basic visualization...\n")

# Simple plot of sites
plot(inaccessible_sites$x, inaccessible_sites$y, 
     col = "red", pch = 16, cex = 1.2,
     xlim = c(0, 500), ylim = c(0, 500),
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Alternative Sites Optimization Results")

# Add alternative sites
if (nrow(results_custom$alternative_sites) > 0) {
  points(results_custom$alternative_sites$x, results_custom$alternative_sites$y,
         col = "blue", pch = 17, cex = 1.2)
  
  # Add lines connecting original to alternative sites
  for (i in seq_len(nrow(results_custom$alternative_sites))) {
    alt_site <- results_custom$alternative_sites[i, ]
    orig_site <- inaccessible_sites[alt_site$original_site_id, ]
    lines(c(orig_site$x, alt_site$x), c(orig_site$y, alt_site$y), 
          col = "gray", lty = 2)
  }
}

# Add legend
legend("topright", 
       legend = c("Inaccessible Sites", "Alternative Sites"),
       col = c("red", "blue"),
       pch = c(16, 17),
       cex = 0.8)

cat("Visualization created!\n")

# Step 7: Save results
# --------------------

cat("\nStep 7: Saving results...\n")

# Save alternative sites to CSV
write.csv(results_custom$alternative_sites, 
          "alternative_sites_results.csv", 
          row.names = FALSE)

# Save quality metrics
quality_summary <- data.frame(
  metric = c("success_rate", "mean_similarity", "median_similarity", 
             "mean_spatial_score", "processing_time"),
  value = c(
    results_custom$quality_metrics$success_rate,
    results_custom$quality_metrics$similarity_stats$mean,
    results_custom$quality_metrics$similarity_stats$median,
    results_custom$quality_metrics$spatial_metrics$clustering_index,
    results_custom$processing_info$processing_time
  )
)

write.csv(quality_summary, "quality_metrics.csv", row.names = FALSE)

cat("Results saved to:\n")
cat("- alternative_sites_results.csv\n")
cat("- quality_metrics.csv\n")

# Step 8: Summary and recommendations
# -----------------------------------

cat("\n=== SUMMARY ===\n")
cat("Successfully optimized alternative sites for", nrow(inaccessible_sites), "inaccessible locations\n")
cat("Found alternatives for", nrow(results_custom$alternative_sites), "sites\n")
cat("Overall success rate:", round(results_custom$quality_metrics$success_rate * 100, 1), "%\n")

# Generate recommendations based on results
if (results_custom$quality_metrics$success_rate < 0.8) {
  cat("\nRECOMMENDATIONS:\n")
  cat("- Consider increasing buffer distance for more candidate sites\n")
  cat("- Try lowering similarity threshold (currently", config_custom$similarity$threshold, ")\n")
  cat("- Check environmental data quality and coverage\n")
} else {
  cat("\nExcellent results! The optimization successfully found high-quality alternatives.\n")
}

if (results_custom$quality_metrics$similarity_stats$mean < 0.7) {
  cat("- Similarity scores are moderate. Consider:\n")
  cat("  * Reviewing environmental variable selection\n")
  cat("  * Adjusting variable weights based on importance\n")
  cat("  * Using different similarity metrics\n")
}

cat("\n=== Example Complete ===\n")
cat("This example demonstrated:\n")
cat("1. Basic alternative sites optimization\n")
cat("2. Custom configuration setup\n")
cat("3. Results comparison and evaluation\n")
cat("4. Basic visualization\n")
cat("5. Results export\n")
cat("\nFor more advanced examples, see:\n")
cat("- advanced_example.R\n")
cat("- performance_example.R\n")
cat("- validation_example.R\n")