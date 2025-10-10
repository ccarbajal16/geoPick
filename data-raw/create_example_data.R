# Script to create example datasets for the geoPick package
# This script creates realistic example data that users can use to learn the package

library(usethis)
library(terra)
set.seed(12345) # For reproducible data generation

# 1. Create example inaccessible sites
# ====================================

# Simulate a realistic environmental monitoring network
# Sites are distributed across different ecosystems with some spatial structure

# Create sites in different ecological zones
forest_sites <- data.frame(
    site_id = paste0("FOR_", sprintf("%03d", 1:8)),
    x = c(150, 180, 220, 250, 280, 320, 350, 380),
    y = c(200, 240, 180, 220, 260, 200, 240, 180),
    ecosystem = "forest",
    elevation = c(450, 520, 380, 490, 560, 420, 510, 390),
    established = as.Date(c(
        "2010-05-15", "2010-06-20", "2011-03-10", "2011-04-25",
        "2012-07-08", "2012-08-15", "2013-05-30", "2013-06-12"
    )),
    priority = c("high", "high", "medium", "high", "medium", "high", "medium", "low"),
    stringsAsFactors = FALSE
)

grassland_sites <- data.frame(
    site_id = paste0("GRA_", sprintf("%03d", 1:6)),
    x = c(400, 450, 500, 420, 470, 520),
    y = c(300, 340, 380, 420, 460, 500),
    ecosystem = "grassland",
    elevation = c(280, 320, 350, 300, 340, 370),
    established = as.Date(c(
        "2011-04-20", "2011-05-15", "2012-03-25",
        "2012-04-30", "2013-06-10", "2013-07-20"
    )),
    priority = c("medium", "high", "medium", "low", "medium", "high"),
    stringsAsFactors = FALSE
)

wetland_sites <- data.frame(
    site_id = paste0("WET_", sprintf("%03d", 1:4)),
    x = c(100, 150, 200, 250),
    y = c(450, 480, 510, 540),
    ecosystem = "wetland",
    elevation = c(180, 200, 190, 210),
    established = as.Date(c("2010-08-15", "2011-09-20", "2012-07-10", "2013-08-25")),
    priority = c("high", "high", "medium", "high"),
    stringsAsFactors = FALSE
)

# Combine all sites
inaccessible_sites <- rbind(forest_sites, grassland_sites, wetland_sites)

# Add some realistic metadata
inaccessible_sites$reason_inaccessible <- c(
    # Forest sites
    "landowner_denial", "road_closure", "safety_concerns", "landowner_denial",
    "road_closure", "safety_concerns", "landowner_denial", "budget_cuts",
    # Grassland sites
    "land_use_change", "safety_concerns", "landowner_denial", "budget_cuts",
    "land_use_change", "safety_concerns",
    # Wetland sites
    "flooding", "access_restrictions", "flooding", "safety_concerns"
)

cat("Created inaccessible_sites dataset with", nrow(inaccessible_sites), "sites\n")

# 2. Create example accessible sites (for spatial context)
# =======================================================

accessible_sites <- data.frame(
    site_id = paste0("ACC_", sprintf("%03d", 1:12)),
    x = c(120, 200, 280, 360, 440, 520, 180, 260, 340, 420, 500, 300),
    y = c(150, 250, 350, 450, 350, 250, 400, 300, 200, 100, 150, 500),
    ecosystem = c(
        "forest", "forest", "grassland", "grassland", "grassland",
        "forest", "wetland", "forest", "grassland", "forest",
        "grassland", "wetland"
    ),
    elevation = c(420, 480, 320, 380, 340, 290, 220, 450, 310, 380, 330, 200),
    established = as.Date(c(
        "2008-05-15", "2008-06-20", "2009-03-10", "2009-04-25",
        "2010-07-08", "2010-08-15", "2011-05-30", "2011-06-12",
        "2012-04-20", "2012-05-15", "2013-03-25", "2013-04-30"
    )),
    status = "accessible",
    stringsAsFactors = FALSE
)

cat("Created accessible_sites dataset with", nrow(accessible_sites), "sites\n")

# 3. Create example environmental data
# ===================================

# Create a realistic environmental raster stack
# This simulates environmental layers commonly used in ecological studies

# Define study area extent
extent_coords <- c(0, 600, 0, 600) # xmin, xmax, ymin, ymax

# Create coordinate matrices for raster creation
x_coords <- seq(extent_coords[1], extent_coords[2], length.out = 120)
y_coords <- seq(extent_coords[3], extent_coords[4], length.out = 120)
coords_grid <- expand.grid(x = x_coords, y = y_coords)

# Generate realistic environmental variables with spatial autocorrelation

# Temperature (°C) - varies with elevation and latitude
temperature <- 15 +
    -0.006 * (coords_grid$y - 300)^2 / 100 + # Latitudinal gradient
    -0.004 * pmax(0, (coords_grid$y - 200)) + # Elevation effect (simplified)
    rnorm(nrow(coords_grid), 0, 1.5) # Random variation

# Precipitation (mm) - varies with topography
precipitation <- 800 +
    0.3 * coords_grid$y + # North-south gradient
    0.2 * sin(coords_grid$x * pi / 300) * 100 + # Topographic effect
    rnorm(nrow(coords_grid), 0, 50)

# Elevation (m) - realistic topography
elevation <- 200 +
    150 * sin(coords_grid$x * pi / 400) * cos(coords_grid$y * pi / 500) +
    100 * sin(coords_grid$x * pi / 200) +
    rnorm(nrow(coords_grid), 0, 30)

# Slope (degrees) - derived from elevation
slope <- abs(rnorm(nrow(coords_grid), 8, 4))
slope[elevation < 250] <- slope[elevation < 250] * 0.5 # Flatter in low areas

# Soil pH - varies with ecosystem type
soil_ph <- 6.5 +
    0.5 * (elevation - 300) / 200 + # pH increases with elevation
    rnorm(nrow(coords_grid), 0, 0.3)

# Land cover (categorical) - based on elevation and moisture
landcover_numeric <- ifelse(elevation < 220, 1, # Wetland
    ifelse(elevation < 350, 2, # Grassland
        3
    )
) # Forest
# Add some noise to boundaries
boundary_noise <- runif(nrow(coords_grid)) < 0.1
landcover_numeric[boundary_noise] <- sample(1:3, sum(boundary_noise), replace = TRUE)

# Convert to meaningful labels
landcover <- factor(landcover_numeric,
    levels = 1:3,
    labels = c("wetland", "grassland", "forest")
)

# Create the environmental data as a list (simulating raster layers)
environmental_data <- list(
    temperature = temperature,
    precipitation = precipitation,
    elevation = elevation,
    slope = slope,
    soil_ph = soil_ph,
    landcover = landcover,
    x = coords_grid$x,
    y = coords_grid$y
)

cat("Created environmental_data with", length(environmental_data) - 2, "environmental layers\n")

# 4. Create example optimization configuration
# ===========================================

example_config <- list(
    similarity = list(
        method = "mahalanobis",
        threshold = 0.8,
        categorical_vars = "landcover",
        variable_weights = c(
            temperature = 2.5,
            precipitation = 2.2,
            elevation = 1.8,
            slope = 1.3,
            soil_ph = 1.0,
            landcover = 1.5
        ),
        normalize = TRUE,
        missing_method = "pairwise"
    ),
    spatial = list(
        optimization_method = "simulated_annealing",
        min_distance = 50,
        max_iterations = 500,
        early_termination = TRUE
    ),
    selection = list(
        criteria_weights = c(0.6, 0.3, 0.1), # similarity, spatial, accessibility
        selection_strategy = "weighted_sum",
        tie_breaking = "random"
    ),
    performance = list(
        parallel_processing = FALSE, # Keep simple for examples
        progress_tracking = TRUE,
        max_memory_gb = 2,
        early_termination = TRUE
    )
)

class(example_config) <- "optimization_config"

cat("Created example_config optimization configuration\n")

# 5. Create small test dataset for quick examples
# ==============================================

# Subset for quick testing and examples
test_sites <- inaccessible_sites[c(1, 5, 9, 13, 16), ] # 5 sites from different ecosystems
test_sites$site_id <- paste0("TEST_", sprintf("%02d", 1:5))

# Create smaller environmental grid for testing
test_coords <- expand.grid(
    x = seq(50, 550, length.out = 50),
    y = seq(50, 550, length.out = 50)
)

# Simplified environmental data for testing
test_environmental_data <- list(
    temperature = 15 + rnorm(nrow(test_coords), 0, 2),
    precipitation = 800 + rnorm(nrow(test_coords), 0, 100),
    elevation = 300 + rnorm(nrow(test_coords), 0, 100),
    x = test_coords$x,
    y = test_coords$y
)

cat("Created test_sites dataset with", nrow(test_sites), "sites\n")
cat("Created test_environmental_data for quick examples\n")

# 6. Save all datasets
# ===================

# Save as .rda files for the package
usethis::use_data(inaccessible_sites, overwrite = TRUE)
usethis::use_data(accessible_sites, overwrite = TRUE)
usethis::use_data(environmental_data, overwrite = TRUE)
usethis::use_data(example_config, overwrite = TRUE)
usethis::use_data(test_sites, overwrite = TRUE)
usethis::use_data(test_environmental_data, overwrite = TRUE)

cat("\n=== Data Creation Complete ===\n")
cat("Created 6 datasets:\n")
cat("1. inaccessible_sites - 18 sites across 3 ecosystems\n")
cat("2. accessible_sites - 12 accessible reference sites\n")
cat("3. environmental_data - 6 environmental layers (120x120 grid)\n")
cat("4. example_config - example optimization configuration\n")
cat("5. test_sites - 5 sites for quick testing\n")
cat("6. test_environmental_data - simplified environmental data\n")
cat("\nAll datasets saved to data/ folder\n")
