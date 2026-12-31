# Basic Usage Example for geoPick package
# =================================================

# This script demonstrates basic usage of the geoPick package
# with the included example datasets

library(geoPick)

# Load example datasets
cat("=== Loading Example Datasets ===\n")
load_example_datasets()

# View the datasets
cat("\n=== Dataset Overview ===\n")
cat("Inaccessible sites:\n")
print(head(inaccessible_sites))

cat("\nAccessible sites:\n")
print(head(accessible_sites))

cat("\nEnvironmental data structure:\n")
str(environmental_data)

# Basic optimization with default settings
cat("\n=== Basic Optimization ===\n")
cat("Running optimization with default settings...\n")

# Build a raster from the gridded variables. The coordinates are synthetic,
# so any projected coordinate system serves.
grid <- as.data.frame(test_environmental_data)
grid <- grid[c("x", "y", "temperature", "precipitation", "elevation")]
test_raster <- terra::rast(grid, type = "xyz", crs = "EPSG:32618")

# Use test sites for faster execution
results_basic <- optimize_alternative_sites(
  inaccessible_sites = test_sites,
  raster_data = test_raster,
  buffer_distance = 75
)

cat("Basic optimization completed!\n")
cat("Processing time:", round(results_basic$processing_info$processing_time, 2), "seconds\n")
cat("Success rate:", round(results_basic$quality_metrics$success_rate * 100, 1), "%\n")
cat("Alternative sites found:", nrow(results_basic$alternative_sites), "\n")

# View results
cat("\n=== Results ===\n")
if (nrow(results_basic$alternative_sites) > 0) {
  print(results_basic$alternative_sites)
} else {
  cat("No alternative sites found. Try increasing buffer_distance or lowering similarity threshold.\n")
}

# Custom configuration example
cat("\n=== Custom Configuration ===\n")
cat("Creating custom configuration...\n")

# Create custom configuration
config_custom <- create_optimization_config()
config_custom$similarity$method <- "euclidean"  # Faster method
config_custom$similarity$threshold <- 0.7       # More relaxed threshold
config_custom$spatial$optimization_method <- "random"  # Fastest spatial method

cat("Custom configuration:\n")
cat("- Similarity method:", config_custom$similarity$method, "\n")
cat("- Similarity threshold:", config_custom$similarity$threshold, "\n")
cat("- Spatial method:", config_custom$spatial$optimization_method, "\n")

# Run with custom configuration
results_custom <- optimize_alternative_sites(
  inaccessible_sites = test_sites,
  raster_data = test_raster,
  config = config_custom,
  buffer_distance = 100
)

cat("\nCustom optimization completed!\n")
cat("Processing time:", round(results_custom$processing_info$processing_time, 2), "seconds\n")
cat("Success rate:", round(results_custom$quality_metrics$success_rate * 100, 1), "%\n")

# Compare results
cat("\n=== Comparison ===\n")
comparison <- data.frame(
  Configuration = c("Default", "Custom"),
  Success_Rate = c(
    round(results_basic$quality_metrics$success_rate * 100, 1),
    round(results_custom$quality_metrics$success_rate * 100, 1)
  ),
  Processing_Time = c(
    round(results_basic$processing_info$processing_time, 2),
    round(results_custom$processing_info$processing_time, 2)
  ),
  Sites_Found = c(
    nrow(results_basic$alternative_sites),
    nrow(results_custom$alternative_sites)
  )
)

print(comparison)

# Simple visualization
cat("\n=== Visualization ===\n")
cat("Creating simple plot...\n")

# Plot original and alternative sites
plot(test_sites$x, test_sites$y, 
     col = "red", pch = 16, cex = 1.5,
     xlim = c(0, 600), ylim = c(0, 600),
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Alternative Sites Optimization Results")

# Add alternative sites if found
if (nrow(results_custom$alternative_sites) > 0) {
  points(results_custom$alternative_sites$x, results_custom$alternative_sites$y,
         col = "blue", pch = 17, cex = 1.5)
  
  # Connect original to alternative sites
  for (i in seq_len(nrow(results_custom$alternative_sites))) {
    alt_site <- results_custom$alternative_sites[i, ]
    orig_site <- test_sites[alt_site$original_site_id, ]
    lines(c(orig_site$x, alt_site$x), c(orig_site$y, alt_site$y), 
          col = "gray", lty = 2)
  }
}

legend("topright", 
       legend = c("Inaccessible Sites", "Alternative Sites"),
       col = c("red", "blue"),
       pch = c(16, 17))

cat("\n=== Example Complete ===\n")
cat("This example demonstrated:\n")
cat("1. Loading example datasets\n")
cat("2. Basic optimization with default settings\n")
cat("3. Custom configuration setup\n")
cat("4. Results comparison\n")
cat("5. Simple visualization\n")
cat("\nFor more advanced examples, see the package vignettes:\n")
cat("- vignette('geoPick-introduction')\n")
cat("- vignette('advanced-optimization')\n")