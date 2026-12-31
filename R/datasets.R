# Dataset Creation Functions for geoPick package
# ============================================================================

#' Create Example Inaccessible Sites Dataset
#'
#' Creates a realistic dataset of environmental monitoring sites that have
#' become inaccessible for various reasons. This function generates the
#' inaccessible_sites dataset used in examples and vignettes.
#'
#' @return A data frame with 18 inaccessible sites across 3 ecosystem types
#' @export
#' @examples
#' # Create the dataset
#' sites <- create_inaccessible_sites_data()
#' head(sites)
#' 
#' # View by ecosystem
#' table(sites$ecosystem)
create_inaccessible_sites_data <- function() {
  # Forest sites
  forest_sites <- data.frame(
    site_id = paste0("FOR_", sprintf("%03d", 1:8)),
    x = c(150, 180, 220, 250, 280, 320, 350, 380),
    y = c(200, 240, 180, 220, 260, 200, 240, 180),
    ecosystem = "forest",
    elevation = c(450, 520, 380, 490, 560, 420, 510, 390),
    established = as.Date(c("2010-05-15", "2010-06-20", "2011-03-10", "2011-04-25",
                           "2012-07-08", "2012-08-15", "2013-05-30", "2013-06-12")),
    priority = c("high", "high", "medium", "high", "medium", "high", "medium", "low"),
    reason_inaccessible = c("landowner_denial", "road_closure", "safety_concerns", "landowner_denial",
                           "road_closure", "safety_concerns", "landowner_denial", "budget_cuts"),
    stringsAsFactors = FALSE
  )
  
  # Grassland sites
  grassland_sites <- data.frame(
    site_id = paste0("GRA_", sprintf("%03d", 1:6)),
    x = c(400, 450, 500, 420, 470, 520),
    y = c(300, 340, 380, 420, 460, 500),
    ecosystem = "grassland",
    elevation = c(280, 320, 350, 300, 340, 370),
    established = as.Date(c("2011-04-20", "2011-05-15", "2012-03-25", 
                           "2012-04-30", "2013-06-10", "2013-07-20")),
    priority = c("medium", "high", "medium", "low", "medium", "high"),
    reason_inaccessible = c("land_use_change", "safety_concerns", "landowner_denial", "budget_cuts",
                           "land_use_change", "safety_concerns"),
    stringsAsFactors = FALSE
  )
  
  # Wetland sites
  wetland_sites <- data.frame(
    site_id = paste0("WET_", sprintf("%03d", 1:4)),
    x = c(100, 150, 200, 250),
    y = c(450, 480, 510, 540),
    ecosystem = "wetland",
    elevation = c(180, 200, 190, 210),
    established = as.Date(c("2010-08-15", "2011-09-20", "2012-07-10", "2013-08-25")),
    priority = c("high", "high", "medium", "high"),
    reason_inaccessible = c("flooding", "access_restrictions", "flooding", "safety_concerns"),
    stringsAsFactors = FALSE
  )
  
  # Combine all sites
  rbind(forest_sites, grassland_sites, wetland_sites)
}

#' Create Example Accessible Sites Dataset
#'
#' Creates a dataset of environmental monitoring sites that remain accessible.
#' These can be used as spatial context in optimization.
#'
#' @return A data frame with 12 accessible sites
#' @export
#' @examples
#' # Create the dataset
#' sites <- create_accessible_sites_data()
#' head(sites)
create_accessible_sites_data <- function() {
  data.frame(
    site_id = paste0("ACC_", sprintf("%03d", 1:12)),
    x = c(120, 200, 280, 360, 440, 520, 180, 260, 340, 420, 500, 300),
    y = c(150, 250, 350, 450, 350, 250, 400, 300, 200, 100, 150, 500),
    ecosystem = c("forest", "forest", "grassland", "grassland", "grassland", 
                 "forest", "wetland", "forest", "grassland", "forest", 
                 "grassland", "wetland"),
    elevation = c(420, 480, 320, 380, 340, 290, 220, 450, 310, 380, 330, 200),
    established = as.Date(c("2008-05-15", "2008-06-20", "2009-03-10", "2009-04-25",
                           "2010-07-08", "2010-08-15", "2011-05-30", "2011-06-12",
                           "2012-04-20", "2012-05-15", "2013-03-25", "2013-04-30")),
    status = "accessible",
    stringsAsFactors = FALSE
  )
}

#' Create Example Environmental Data
#'
#' Creates a realistic environmental dataset with spatial patterns across
#' a 120x120 grid. Includes both continuous and categorical variables.
#'
#' @param seed Random seed for reproducible data generation, or `NULL` to use
#'   the current random number state
#' @return A list with environmental variables and coordinates
#' @export
#' @examples
#' # Create the dataset
#' env_data <- create_environmental_data(seed = 12345)
#' str(env_data)
#' 
#' # Summary of variables
#' summary(env_data$temperature)
#' table(env_data$landcover)
create_environmental_data <- function(seed = 12345) {
  if (!is.null(seed)) set.seed(seed)
  
  # Create coordinate grid
  x_coords <- seq(0, 600, length.out = 120)
  y_coords <- seq(0, 600, length.out = 120)
  coords_grid <- expand.grid(x = x_coords, y = y_coords)
  
  # Generate environmental variables with spatial patterns
  temperature <- 15 + 
    -0.006 * (coords_grid$y - 300)^2 / 100 +
    -0.004 * pmax(0, (coords_grid$y - 200)) +
    rnorm(nrow(coords_grid), 0, 1.5)
  
  precipitation <- 800 + 
    0.3 * coords_grid$y +
    0.2 * sin(coords_grid$x * pi / 300) * 100 +
    rnorm(nrow(coords_grid), 0, 50)
  
  elevation <- 200 + 
    150 * sin(coords_grid$x * pi / 400) * cos(coords_grid$y * pi / 500) +
    100 * sin(coords_grid$x * pi / 200) +
    rnorm(nrow(coords_grid), 0, 30)
  
  slope <- abs(rnorm(nrow(coords_grid), 8, 4))
  slope[elevation < 250] <- slope[elevation < 250] * 0.5
  
  soil_ph <- 6.5 + 
    0.5 * (elevation - 300) / 200 +
    rnorm(nrow(coords_grid), 0, 0.3)
  
  # Land cover (categorical)
  landcover_numeric <- ifelse(elevation < 220, 1,
                      ifelse(elevation < 350, 2, 3))
  boundary_noise <- runif(nrow(coords_grid)) < 0.1
  landcover_numeric[boundary_noise] <- sample(1:3, sum(boundary_noise), replace = TRUE)
  landcover <- factor(landcover_numeric, 
                     levels = 1:3, 
                     labels = c("wetland", "grassland", "forest"))
  
  list(
    temperature = temperature,
    precipitation = precipitation,
    elevation = elevation,
    slope = slope,
    soil_ph = soil_ph,
    landcover = landcover,
    x = coords_grid$x,
    y = coords_grid$y
  )
}

#' Create Test Environmental Data
#'
#' Creates a simplified environmental dataset for quick testing and examples.
#' Uses a smaller 50x50 grid with 3 variables for faster processing.
#'
#' @param seed Random seed for reproducible data generation, or `NULL` to use
#'   the current random number state
#' @return A list with simplified environmental variables and coordinates
#' @export
#' @examples
#' # Create test dataset
#' test_env <- create_test_environmental_data(seed = 12345)
#' str(test_env)
create_test_environmental_data <- function(seed = 12345) {
  if (!is.null(seed)) set.seed(seed)
  
  test_coords <- expand.grid(
    x = seq(50, 550, length.out = 50),
    y = seq(50, 550, length.out = 50)
  )
  
  list(
    temperature = 15 + rnorm(nrow(test_coords), 0, 2),
    precipitation = 800 + rnorm(nrow(test_coords), 0, 100),
    elevation = 300 + rnorm(nrow(test_coords), 0, 100),
    x = test_coords$x,
    y = test_coords$y
  )
}

#' Create Test Sites Dataset
#'
#' Creates a small subset of 5 inaccessible sites for quick testing and examples.
#'
#' @return A data frame with 5 test sites
#' @export
#' @examples
#' # Create test sites
#' test_sites <- create_test_sites_data()
#' print(test_sites)
create_test_sites_data <- function() {
  inaccessible_sites <- create_inaccessible_sites_data()
  test_subset <- inaccessible_sites[c(1, 5, 9, 13, 16), ]
  test_subset$site_id <- paste0("TEST_", sprintf("%02d", 1:5))
  test_subset
}

#' Load Example Datasets
#'
#' Convenience function to create all example datasets at once. After
#' `library(geoPick)`, the same datasets are also available by name.
#'
#' @param env Environment to load the datasets into. By default, a new
#'   environment, so nothing in your workspace changes.
#' @return The environment holding the datasets, invisibly
#' @export
#' @examples
#' # Load all example datasets
#' datasets <- load_example_datasets()
#' ls(datasets)
#' head(datasets$test_sites)
load_example_datasets <- function(env = new.env(parent = emptyenv())) {
  
  inform("Loading example datasets...\n")
  
  # Create and assign datasets
  assign("inaccessible_sites", create_inaccessible_sites_data(), envir = env)
  assign("accessible_sites", create_accessible_sites_data(), envir = env)
  assign("environmental_data", create_environmental_data(), envir = env)
  assign("test_sites", create_test_sites_data(), envir = env)
  assign("test_environmental_data", create_test_environmental_data(), envir = env)
  
  # Create example configuration
  example_config <- create_optimization_config()
  example_config$similarity$categorical_vars <- "landcover"
  example_config$similarity$variable_weights <- c(
    temperature = 2.5, precipitation = 2.2, elevation = 1.8,
    slope = 1.3, soil_ph = 1.0, landcover = 1.5
  )
  assign("example_config", example_config, envir = env)
  
  inform("Loaded datasets:\n")
  inform("- inaccessible_sites (18 sites)\n")
  inform("- accessible_sites (12 sites)\n") 
  inform("- environmental_data (6 variables, 120x120 grid)\n")
  inform("- test_sites (5 sites for quick testing)\n")
  inform("- test_environmental_data (3 variables, 50x50 grid)\n")
  inform("- example_config (optimization configuration)\n")
  
  invisible(env)
}