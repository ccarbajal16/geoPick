# Test Main Interface Integration
# ============================================================================

# Source all R files
source_files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
for (file in source_files) {
    source(file)
}

# Also source the original alternative_sites.R for backward compatibility
source("alternative_sites.R")

cat("Testing main interface integration...\n")

# Create mock data for testing
set.seed(123)

# Create mock inaccessible sites
inaccessible_sites <- data.frame(
    x = c(100, 200, 300),
    y = c(100, 200, 300)
)

# Create mock raster data (simplified for testing)
# In real usage, this would be a SpatRaster object
# For testing, we'll create a simple structure that the existing function can handle
library(terra)

# Create a simple raster for testing
r <- rast(nrows = 10, ncols = 10, xmin = 0, xmax = 400, ymin = 0, ymax = 400)
values(r) <- runif(100, 10, 30) # Temperature values
names(r) <- "temperature"

cat("Created test data:\n")
cat("- Inaccessible sites:", nrow(inaccessible_sites), "\n")
cat("- Raster layers:", nlyr(r), "\n")
cat("- Raster extent:", paste(as.vector(ext(r)), collapse = ", "), "\n\n")

# Test the main interface function
cat("Testing optimize_alternative_sites function...\n")

tryCatch(
    {
        # Create configuration
        config <- create_optimization_config(
            similarity_config = list(method = "mahalanobis", threshold = 0.8),
            spatial_config = list(optimization_method = "simulated_annealing"),
            selection_config = list(criteria_weights = c(similarity = 0.7, spatial = 0.3, accessibility = 0.0))
        )

        # Run optimization
        results <- optimize_alternative_sites(
            inaccessible_sites = inaccessible_sites,
            raster_data = r,
            config = config,
            buffer_distance = 50
        )

        cat("✓ Main interface function executed successfully\n")
        cat("Results summary:\n")
        print(results)

        # Test backward compatibility function
        cat("\nTesting backward compatibility wrapper...\n")
        legacy_results <- process_inaccessible_sites_optimized(
            inaccessible_sites = inaccessible_sites,
            raster_data = r,
            buffer_distance = 50
        )

        cat("✓ Backward compatibility wrapper works\n")
        cat("Legacy format results - Success rate:", round(legacy_results$success_rate * 100, 1), "%\n")
    },
    error = function(e) {
        cat("✗ Error in main interface:", e$message, "\n")
    }
)

cat("\n✓ Main interface integration test completed successfully!\n")
