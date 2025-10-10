# Dataset Exploration Example for geoPick package
# ========================================================

# This script demonstrates how to explore and understand the example datasets
# included with the geoPick package

library(geoPick)

# Load all example datasets
cat("=== Loading and Exploring Example Datasets ===\n")
load_example_datasets()

# 1. Explore Inaccessible Sites
# ==============================

cat("\n1. INACCESSIBLE SITES DATASET\n")
cat("==============================\n")

cat("Dataset structure:\n")
str(inaccessible_sites)

cat("\nDataset summary:\n")
summary(inaccessible_sites)

cat("\nSites by ecosystem type:\n")
ecosystem_table <- table(inaccessible_sites$ecosystem)
print(ecosystem_table)

cat("\nSites by priority level:\n")
priority_table <- table(inaccessible_sites$priority)
print(priority_table)

cat("\nReasons for inaccessibility:\n")
reason_table <- table(inaccessible_sites$reason_inaccessible)
print(reason_table)

cat("\nElevation by ecosystem:\n")
elevation_by_ecosystem <- aggregate(elevation ~ ecosystem, 
                                   data = inaccessible_sites, 
                                   FUN = function(x) c(mean = mean(x), 
                                                      min = min(x), 
                                                      max = max(x)))
print(elevation_by_ecosystem)

# 2. Explore Accessible Sites
# ============================

cat("\n2. ACCESSIBLE SITES DATASET\n")
cat("============================\n")

cat("Dataset structure:\n")
str(accessible_sites)

cat("\nSites by ecosystem type:\n")
accessible_ecosystem_table <- table(accessible_sites$ecosystem)
print(accessible_ecosystem_table)

cat("\nComparison of accessible vs inaccessible sites:\n")
comparison_table <- data.frame(
  Ecosystem = names(ecosystem_table),
  Inaccessible = as.numeric(ecosystem_table),
  Accessible = as.numeric(accessible_ecosystem_table[names(ecosystem_table)]),
  Total = as.numeric(ecosystem_table) + as.numeric(accessible_ecosystem_table[names(ecosystem_table)])
)
comparison_table$Percent_Inaccessible <- round(
  comparison_table$Inaccessible / comparison_table$Total * 100, 1
)
print(comparison_table)

# 3. Explore Environmental Data
# ==============================

cat("\n3. ENVIRONMENTAL DATA\n")
cat("=====================\n")

cat("Environmental data structure:\n")
str(environmental_data)

cat("\nSummary statistics for continuous variables:\n")
continuous_vars <- c("temperature", "precipitation", "elevation", "slope", "soil_ph")
for (var in continuous_vars) {
  cat("\n", var, ":\n")
  print(summary(environmental_data[[var]]))
}

cat("\nLand cover distribution:\n")
landcover_table <- table(environmental_data$landcover)
print(landcover_table)
cat("Proportions:\n")
print(round(prop.table(landcover_table) * 100, 1))

# Calculate correlations between continuous variables
cat("\nCorrelations between environmental variables:\n")
env_matrix <- data.frame(
  temperature = environmental_data$temperature,
  precipitation = environmental_data$precipitation,
  elevation = environmental_data$elevation,
  slope = environmental_data$slope,
  soil_ph = environmental_data$soil_ph
)
correlation_matrix <- cor(env_matrix, use = "complete.obs")
print(round(correlation_matrix, 3))

# 4. Spatial Patterns
# ===================

cat("\n4. SPATIAL PATTERNS\n")
cat("===================\n")

# Calculate spatial extent
x_range <- range(c(inaccessible_sites$x, accessible_sites$x))
y_range <- range(c(inaccessible_sites$y, accessible_sites$y))

cat("Spatial extent:\n")
cat("X range:", x_range[1], "to", x_range[2], "\n")
cat("Y range:", y_range[1], "to", y_range[2], "\n")

# Calculate distances between sites
inaccessible_coords <- as.matrix(inaccessible_sites[, c("x", "y")])
distances <- dist(inaccessible_coords)

cat("\nDistances between inaccessible sites:\n")
cat("Mean distance:", round(mean(distances), 2), "\n")
cat("Min distance:", round(min(distances), 2), "\n")
cat("Max distance:", round(max(distances), 2), "\n")

# 5. Test Datasets
# ================

cat("\n5. TEST DATASETS\n")
cat("================\n")

cat("Test sites (subset for quick examples):\n")
print(test_sites)

cat("\nTest environmental data structure:\n")
str(test_environmental_data)

cat("Grid size: ", length(unique(test_environmental_data$x)), "x", 
    length(unique(test_environmental_data$y)), "\n")

# 6. Example Configuration
# ========================

cat("\n6. EXAMPLE CONFIGURATION\n")
cat("=========================\n")

cat("Example configuration structure:\n")
str(example_config)

cat("\nSimilarity settings:\n")
print(example_config$similarity)

cat("\nSpatial settings:\n")
print(example_config$spatial)

cat("\nSelection settings:\n")
print(example_config$selection)

# 7. Data Quality Checks
# =======================

cat("\n7. DATA QUALITY CHECKS\n")
cat("======================\n")

# Check for missing values
cat("Missing values in inaccessible_sites:\n")
missing_inaccessible <- sapply(inaccessible_sites, function(x) sum(is.na(x)))
print(missing_inaccessible[missing_inaccessible > 0])

cat("\nMissing values in environmental_data:\n")
missing_environmental <- sapply(environmental_data, function(x) sum(is.na(x)))
print(missing_environmental[missing_environmental > 0])

# Check coordinate validity
cat("\nCoordinate validity checks:\n")
cat("All inaccessible sites have valid coordinates:", 
    all(!is.na(inaccessible_sites$x) & !is.na(inaccessible_sites$y)), "\n")
cat("All accessible sites have valid coordinates:", 
    all(!is.na(accessible_sites$x) & !is.na(accessible_sites$y)), "\n")

# Check if sites fall within environmental data extent
env_x_range <- range(environmental_data$x)
env_y_range <- range(environmental_data$y)

sites_in_extent <- all(
  inaccessible_sites$x >= env_x_range[1] & inaccessible_sites$x <= env_x_range[2] &
  inaccessible_sites$y >= env_y_range[1] & inaccessible_sites$y <= env_y_range[2]
)

cat("All inaccessible sites within environmental data extent:", sites_in_extent, "\n")

# 8. Visualization
# ================

cat("\n8. CREATING VISUALIZATIONS\n")
cat("==========================\n")

# Create comprehensive visualization
par(mfrow = c(2, 2), mar = c(4, 4, 3, 2))

# Plot 1: Site locations by ecosystem
plot(inaccessible_sites$x, inaccessible_sites$y, 
     col = as.numeric(as.factor(inaccessible_sites$ecosystem)) + 1,
     pch = 16, cex = 1.2,
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Inaccessible Sites by Ecosystem")
points(accessible_sites$x, accessible_sites$y,
       col = as.numeric(as.factor(accessible_sites$ecosystem)) + 1,
       pch = 15, cex = 1.0)
legend("topright", 
       legend = c("Forest", "Grassland", "Wetland", "Accessible"),
       col = c(2, 3, 4, 1), pch = c(16, 16, 16, 15), cex = 0.8)

# Plot 2: Elevation distribution
hist(inaccessible_sites$elevation, 
     breaks = 10, col = "lightblue", border = "darkblue",
     xlab = "Elevation (m)", ylab = "Frequency",
     main = "Elevation Distribution")

# Plot 3: Environmental data sample (temperature)
sample_indices <- sample(length(environmental_data$temperature), 5000)
plot(environmental_data$x[sample_indices], environmental_data$y[sample_indices],
     col = cut(environmental_data$temperature[sample_indices], 10),
     pch = ".", cex = 2,
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Temperature Distribution")

# Plot 4: Priority vs Elevation
boxplot(elevation ~ priority, data = inaccessible_sites,
        col = c("lightcoral", "lightblue", "lightgreen"),
        xlab = "Priority Level", ylab = "Elevation (m)",
        main = "Elevation by Priority")

par(mfrow = c(1, 1))

cat("\n=== Dataset Exploration Complete ===\n")
cat("Key findings:\n")
cat("- ", nrow(inaccessible_sites), " inaccessible sites across 3 ecosystems\n")
cat("- ", nrow(accessible_sites), " accessible sites for spatial context\n")
cat("- Environmental data covers ", length(environmental_data$x), " grid points\n")
cat("- ", length(continuous_vars), " continuous and 1 categorical environmental variable\n")
cat("- Elevation ranges from ", round(min(inaccessible_sites$elevation)), 
    " to ", round(max(inaccessible_sites$elevation)), " meters\n")
cat("- Main inaccessibility reasons: landowner issues, safety, infrastructure\n")
cat("\nThese datasets provide realistic examples for learning and testing\n")
cat("the geoPick package functionality.\n")
