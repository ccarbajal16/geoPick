# Data Documentation for geoPick package
# ============================================================================

#' Example Inaccessible Sites Dataset
#'
#' A dataset containing coordinates and metadata for 18 environmental monitoring
#' sites that have become inaccessible due to various reasons. This dataset
#' represents a realistic scenario where established monitoring sites can no
#' longer be accessed and alternative locations need to be found.
#'
#' @format A data frame with 18 rows and 7 variables:
#' \describe{
#'   \item{site_id}{Character. Unique site identifier (e.g., "FOR_001", "GRA_001")}
#'   \item{x}{Numeric. X coordinate in projected coordinate system}
#'   \item{y}{Numeric. Y coordinate in projected coordinate system}
#'   \item{ecosystem}{Character. Ecosystem type ("forest", "grassland", "wetland")}
#'   \item{elevation}{Numeric. Elevation in meters above sea level}
#'   \item{established}{Date. Date when the site was originally established}
#'   \item{priority}{Character. Site priority level ("high", "medium", "low")}
#'   \item{reason_inaccessible}{Character. Reason why site became inaccessible}
#' }
#'
#' @details
#' The dataset includes sites from three different ecosystem types:
#' \itemize{
#'   \item \strong{Forest sites} (8 sites): Located in forested areas with higher elevations
#'   \item \strong{Grassland sites} (6 sites): Located in grassland ecosystems at moderate elevations
#'   \item \strong{Wetland sites} (4 sites): Located in wetland areas at lower elevations
#' }
#'
#' Common reasons for inaccessibility include landowner denial, road closures,
#' safety concerns, budget cuts, land use changes, flooding, and access restrictions.
#' This reflects real-world challenges in environmental monitoring programs.
#'
#' @source Simulated data based on typical environmental monitoring networks
#'
#' @examples
#' data(inaccessible_sites)
#' 
#' # View the dataset structure
#' str(inaccessible_sites)
#' 
#' # Summary by ecosystem type
#' table(inaccessible_sites$ecosystem)
#' 
#' # Sites by priority level
#' table(inaccessible_sites$priority)
#' 
#' # Plot site locations
#' plot(inaccessible_sites$x, inaccessible_sites$y, 
#'      col = as.factor(inaccessible_sites$ecosystem),
#'      pch = 16, cex = 1.2,
#'      xlab = "X Coordinate", ylab = "Y Coordinate",
#'      main = "Inaccessible Sites by Ecosystem")
#' legend("topright", legend = unique(inaccessible_sites$ecosystem),
#'        col = 1:3, pch = 16)
"inaccessible_sites"

#' Example Accessible Sites Dataset
#'
#' A dataset containing coordinates and metadata for 12 environmental monitoring
#' sites that remain accessible. These sites can be used as spatial context
#' when optimizing alternative site selection to maintain good spatial coverage
#' and avoid clustering.
#'
#' @format A data frame with 12 rows and 6 variables:
#' \describe{
#'   \item{site_id}{Character. Unique site identifier (e.g., "ACC_001")}
#'   \item{x}{Numeric. X coordinate in projected coordinate system}
#'   \item{y}{Numeric. Y coordinate in projected coordinate system}
#'   \item{ecosystem}{Character. Ecosystem type ("forest", "grassland", "wetland")}
#'   \item{elevation}{Numeric. Elevation in meters above sea level}
#'   \item{established}{Date. Date when the site was originally established}
#'   \item{status}{Character. Site status (all "accessible")}
#' }
#'
#' @details
#' This dataset represents the remaining accessible portion of a monitoring
#' network. When optimizing alternative sites, these accessible sites should
#' be considered to:
#' \itemize{
#'   \item Maintain good spatial distribution across the study area
#'   \item Avoid clustering of sites in accessible areas
#'   \item Ensure minimum distance requirements are met
#'   \item Preserve the overall sampling design integrity
#' }
#'
#' @source Simulated data based on typical environmental monitoring networks
#'
#' @examples
#' data(accessible_sites)
#' data(inaccessible_sites)
#' 
#' # Compare accessible vs inaccessible sites
#' plot(accessible_sites$x, accessible_sites$y, 
#'      col = "green", pch = 15, cex = 1.2,
#'      xlim = range(c(accessible_sites$x, inaccessible_sites$x)),
#'      ylim = range(c(accessible_sites$y, inaccessible_sites$y)),
#'      xlab = "X Coordinate", ylab = "Y Coordinate",
#'      main = "Monitoring Network Status")
#' points(inaccessible_sites$x, inaccessible_sites$y, 
#'        col = "red", pch = 16, cex = 1.2)
#' legend("topright", 
#'        legend = c("Accessible", "Inaccessible"),
#'        col = c("green", "red"), pch = c(15, 16))
"accessible_sites"

#' Example Environmental Data
#'
#' A dataset containing environmental variables across a 120x120 grid covering
#' the study area. This dataset includes both continuous and categorical
#' environmental variables commonly used in ecological site selection and
#' environmental similarity assessments.
#'
#' @format A list with 8 components:
#' \describe{
#'   \item{temperature}{Numeric vector. Mean annual temperature in degrees Celsius}
#'   \item{precipitation}{Numeric vector. Annual precipitation in millimeters}
#'   \item{elevation}{Numeric vector. Elevation in meters above sea level}
#'   \item{slope}{Numeric vector. Slope in degrees}
#'   \item{soil_ph}{Numeric vector. Soil pH (0-14 scale)}
#'   \item{landcover}{Factor. Land cover type ("wetland", "grassland", "forest")}
#'   \item{x}{Numeric vector. X coordinates of grid points}
#'   \item{y}{Numeric vector. Y coordinates of grid points}
#' }
#'
#' @details
#' The environmental data represents realistic spatial patterns:
#' \itemize{
#'   \item \strong{Temperature}: Shows latitudinal gradients and elevation effects
#'   \item \strong{Precipitation}: Varies with topography and geographic position
#'   \item \strong{Elevation}: Realistic topographic variation across the landscape
#'   \item \strong{Slope}: Derived from elevation patterns, flatter in low areas
#'   \item \strong{Soil pH}: Correlated with elevation and ecosystem type
#'   \item \strong{Land cover}: Categorical variable based on elevation and moisture
#' }
#'
#' This dataset can be used with the Gower distance method to handle the mixed
#' continuous and categorical variables appropriately.
#'
#' @source Simulated data with realistic spatial autocorrelation patterns
#'
#' @examples
#' data(environmental_data)
#' 
#' # Check data structure
#' str(environmental_data)
#' 
#' # Summary statistics for continuous variables
#' summary(environmental_data$temperature)
#' summary(environmental_data$precipitation)
#' summary(environmental_data$elevation)
#' 
#' # Land cover distribution
#' table(environmental_data$landcover)
#' 
#' # Create a simple visualization
#' plot(environmental_data$x, environmental_data$y, 
#'      col = environmental_data$landcover, pch = ".",
#'      xlab = "X Coordinate", ylab = "Y Coordinate",
#'      main = "Land Cover Distribution")
#' legend("topright", legend = levels(environmental_data$landcover),
#'        col = 1:3, pch = 16)
"environmental_data"

#' Example Optimization Configuration
#'
#' A pre-configured optimization setup that demonstrates best practices for
#' alternative site selection. This configuration balances solution quality
#' with computational efficiency and can serve as a starting point for
#' customization.
#'
#' @format An optimization_config object (list) with 4 main components:
#' \describe{
#'   \item{similarity}{List with similarity calculation parameters}
#'   \item{spatial}{List with spatial optimization parameters}
#'   \item{selection}{List with multi-criteria selection parameters}
#'   \item{performance}{List with performance optimization parameters}
#' }
#'
#' @details
#' \strong{Similarity Configuration:}
#' \itemize{
#'   \item Method: Mahalanobis distance (accounts for variable correlations)
#'   \item Threshold: 0.8 (high similarity requirement)
#'   \item Variable weights: Emphasizes temperature and precipitation
#'   \item Handles categorical land cover variable
#' }
#'
#' \strong{Spatial Configuration:}
#' \itemize{
#'   \item Method: Simulated annealing (good for medium-sized problems)
#'   \item Minimum distance: 50 units between sites
#'   \item Maximum iterations: 500 (balanced speed vs quality)
#' }
#'
#' \strong{Selection Configuration:}
#' \itemize{
#'   \item Criteria weights: 60% similarity, 30% spatial, 10% accessibility
#'   \item Strategy: Weighted sum approach
#' }
#'
#' @source Default configuration based on best practices
#'
#' @examples
#' data(example_config)
#' 
#' # View configuration structure
#' str(example_config)
#' 
#' # Check similarity settings
#' example_config$similarity
#' 
#' # Modify for your needs
#' my_config <- example_config
#' my_config$similarity$threshold <- 0.7  # More relaxed threshold
#' my_config$spatial$min_distance <- 100  # Larger minimum distance
"example_config"

#' Test Sites Dataset
#'
#' A small subset of 5 inaccessible sites selected from different ecosystems
#' for quick testing and examples. This dataset is ideal for learning the
#' package functionality without long processing times.
#'
#' @format A data frame with 5 rows and 7 variables:
#' \describe{
#'   \item{site_id}{Character. Test site identifier ("TEST_01" to "TEST_05")}
#'   \item{x}{Numeric. X coordinate in projected coordinate system}
#'   \item{y}{Numeric. Y coordinate in projected coordinate system}
#'   \item{ecosystem}{Character. Ecosystem type ("forest", "grassland", "wetland")}
#'   \item{elevation}{Numeric. Elevation in meters above sea level}
#'   \item{established}{Date. Date when the site was originally established}
#'   \item{priority}{Character. Site priority level}
#'   \item{reason_inaccessible}{Character. Reason why site became inaccessible}
#' }
#'
#' @details
#' This dataset includes one site from each major ecosystem type plus additional
#' sites to demonstrate various scenarios. It's perfect for:
#' \itemize{
#'   \item Learning package functionality
#'   \item Quick testing of configurations
#'   \item Vignette examples
#'   \item Performance benchmarking
#' }
#'
#' @source Subset of the main inaccessible_sites dataset
#'
#' @examples
#' data(test_sites)
#' data(test_environmental_data)
#' 
#' # Build a raster from the gridded variables. The coordinates are synthetic,
#' # so any projected coordinate system serves.
#' grid <- as.data.frame(test_environmental_data)
#' grid <- grid[c("x", "y", "temperature", "precipitation", "elevation")]
#' r <- terra::rast(grid, type = "xyz", crs = "EPSG:32618")
#'
#' results <- suppressMessages(
#'   optimize_alternative_sites(test_sites, r, buffer_distance = 50)
#' )
#' print(results)
"test_sites"

#' Test Environmental Data
#'
#' A simplified environmental dataset with 3 variables on a 50x50 grid,
#' designed for quick testing and examples. This dataset provides faster
#' processing times while still demonstrating package functionality.
#'
#' @format A list with 5 components:
#' \describe{
#'   \item{temperature}{Numeric vector. Temperature values (simplified)}
#'   \item{precipitation}{Numeric vector. Precipitation values (simplified)}
#'   \item{elevation}{Numeric vector. Elevation values (simplified)}
#'   \item{x}{Numeric vector. X coordinates of grid points}
#'   \item{y}{Numeric vector. Y coordinates of grid points}
#' }
#'
#' @details
#' This simplified dataset is ideal for:
#' \itemize{
#'   \item Quick function testing
#'   \item Learning examples in vignettes
#'   \item Performance benchmarking
#'   \item Debugging and development
#' }
#'
#' The reduced complexity (3 variables, 2500 grid points) allows for fast
#' processing while still demonstrating all package capabilities.
#'
#' @source Simplified version of the main environmental_data
#'
#' @examples
#' data(test_environmental_data)
#' 
#' # Check data structure
#' str(test_environmental_data)
#' 
#' # Quick visualization
#' plot(test_environmental_data$x, test_environmental_data$y,
#'      col = cut(test_environmental_data$temperature, 5),
#'      pch = ".", main = "Temperature Distribution")
"test_environmental_data"