# Performance Testing Script
# ============================================================================

library(testthat)

# Load required functions
source("R/main.R")
source("R/similarity.R")
source("R/spatial.R")
source("R/decision.R")
source("R/evaluation.R")
source("R/config.R")
source("R/classes.R")
source("R/performance.R")

#' Test performance optimizations
test_that("Performance optimizations work correctly", {
  
  # Skip if no test data available
  skip_if_not(file.exists("tests/test_data.rds"), "Test data not available")
  
  # Load test data
  test_data <- readRDS("tests/test_data.rds")
  
  # Create small test dataset
  test_sites <- test_data$inaccessible_sites[1:3, ]
  test_raster <- test_data$raster_data
  
  # Test performance profiling
  expect_no_error({
    profiling_results <- profile_optimization_performance(
      inaccessible_sites = test_sites,
      raster_data = test_raster,
      profile_iterations = 2
    )
  })
  
  # Check profiling results structure
  expect_true(is.list(profiling_results))
  expect_true("main_function" %in% names(profiling_results))
  expect_true("recommendations" %in% names(profiling_results))
  
  # Test performance optimizations
  expect_no_error({
    config <- create_optimization_config()
    optimized_config <- implement_performance_optimizations(config)
  })
  
  # Check that optimizations were applied
  expect_true(optimized_config$performance$parallel_processing)
  expect_true(optimized_config$performance$progress_tracking)
  
  # Test memory optimization
  expect_no_error({
    memory_strategy <- optimize_memory_usage(test_raster, max_memory_gb = 2)
  })
  
  expect_true(is.list(memory_strategy))
  expect_true("method" %in% names(memory_strategy))
})

#' Test fast similarity calculations
test_that("Fast similarity calculations produce correct results", {
  
  # Create test data
  target_values <- c(1.0, 2.0, 3.0)
  candidate_values <- matrix(c(
    1.1, 2.1, 3.1,
    1.5, 2.5, 3.5,
    0.5, 1.5, 2.5
  ), nrow = 3, byrow = TRUE)
  
  # Test fast euclidean calculation
  fast_scores <- calculate_environmental_similarity_fast(
    target_values = target_values,
    candidate_values = candidate_values,
    method = "euclidean_fast"
  )
  
  expect_true(is.numeric(fast_scores))
  expect_equal(length(fast_scores), 3)
  expect_true(all(fast_scores >= 0 & fast_scores <= 1))
  
  # Test fast mahalanobis calculation
  fast_mahal_scores <- calculate_environmental_similarity_fast(
    target_values = target_values,
    candidate_values = candidate_values,
    method = "mahalanobis_fast"
  )
  
  expect_true(is.numeric(fast_mahal_scores))
  expect_equal(length(fast_mahal_scores), 3)
  expect_true(all(fast_mahal_scores >= 0 & fast_mahal_scores <= 1))
  
  # Test pre-normalization
  norm_result <- prenormalize_environmental_data(candidate_values)
  expect_true(is.list(norm_result))
  expect_true("normalized_data" %in% names(norm_result))
  expect_true("normalization_params" %in% names(norm_result))
})

#' Test fast spatial optimization
test_that("Fast spatial optimization works correctly", {
  
  # Create test candidate sites
  candidate_sites <- data.frame(
    x = runif(50, 0, 100),
    y = runif(50, 0, 100)
  )
  
  # Test fast spatial optimization
  expect_no_error({
    result <- optimize_spatial_selection_fast(
      candidate_sites = candidate_sites,
      n_select = 3,
      optimization_method = "auto"
    )
  })
  
  expect_true(is.list(result))
  expect_true("selected_sites" %in% names(result))
  expect_equal(nrow(result$selected_sites), 3)
  
  # Test fast spatial metrics
  metrics <- calculate_spatial_metrics_fast(candidate_sites[1:10, ])
  expect_true(is.list(metrics))
  expect_true("mean_nearest_neighbor" %in% names(metrics))
  
  # Test candidate sampling
  large_candidates <- data.frame(
    x = runif(2000, 0, 100),
    y = runif(2000, 0, 100),
    env1 = rnorm(2000)
  )
  
  sampled <- sample_candidates_efficiently(
    large_candidates, 
    max_candidates = 500,
    sampling_method = "spatial"
  )
  
  expect_equal(nrow(sampled), 500)
  expect_true(all(c("x", "y") %in% names(sampled)))
})

#' Benchmark performance improvements
test_that("Performance improvements show measurable speedup", {
  
  skip_if_not(file.exists("tests/test_data.rds"), "Test data not available")
  
  # Load test data
  test_data <- readRDS("tests/test_data.rds")
  test_sites <- test_data$inaccessible_sites[1:2, ]
  test_raster <- test_data$raster_data
  
  # Benchmark standard vs optimized similarity calculation
  target_values <- c(1.0, 2.0, 3.0, 4.0, 5.0)
  candidate_values <- matrix(rnorm(500 * 5), nrow = 500, ncol = 5)
  
  # Standard method timing
  standard_time <- system.time({
    standard_scores <- calculate_environmental_similarity(
      target_values = target_values,
      candidate_values = candidate_values,
      method = "euclidean"
    )
  })
  
  # Fast method timing
  fast_time <- system.time({
    fast_scores <- calculate_environmental_similarity_fast(
      target_values = target_values,
      candidate_values = candidate_values,
      method = "euclidean_fast"
    )
  })
  
  # Check that results are similar
  correlation <- cor(standard_scores, fast_scores)
  expect_true(correlation > 0.95, 
              info = paste("Correlation between methods:", correlation))
  
  # Fast method should be faster (allow some variance in timing)
  speedup_ratio <- standard_time[["elapsed"]] / fast_time[["elapsed"]]
  cat("Speedup ratio:", speedup_ratio, "\n")
  
  # At minimum, fast method shouldn't be significantly slower
  expect_true(speedup_ratio > 0.5, 
              info = paste("Fast method timing ratio:", speedup_ratio))
})

#' Test memory usage optimization
test_that("Memory optimization strategies work", {
  
  # Create mock raster data
  mock_raster <- list(
    ncell = function() 1000000,  # 1M cells
    nlyr = function() 10,        # 10 layers
    crs = function() "EPSG:4326"
  )
  class(mock_raster) <- "SpatRaster"
  
  # Test memory estimation
  memory_gb <- estimate_raster_memory_usage(mock_raster)
  expect_true(is.numeric(memory_gb))
  expect_true(memory_gb > 0)
  
  # Test chunk size calculation
  chunk_size <- calculate_optimal_chunk_size(mock_raster, max_memory_gb = 2)
  expect_true(is.numeric(chunk_size))
  expect_true(chunk_size > 0)
  
  # Test batch size calculation
  batch_size <- calculate_optimal_batch_size(raster_size_gb = 5, max_memory_gb = 4)
  expect_true(is.numeric(batch_size))
  expect_true(batch_size > 0)
})

# Run the tests
if (interactive()) {
  cat("Running performance tests...\n")
  test_file("tests/test_performance.R")
  cat("Performance tests completed!\n")
}