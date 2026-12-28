# Performance Testing Script
# ============================================================================

#' Test performance optimizations
test_that("Performance optimizations work correctly", {

  set.seed(123)
  test_sites <- data.frame(x = 200, y = 200)
  test_raster <- example_raster()

  # Test performance profiling
  expect_no_error({
    profiling_results <- profile_optimization_performance(
      inaccessible_sites = test_sites,
      raster_data = test_raster,
      buffer_distance = 50,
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

test_that("fast Euclidean scores match the unscaled reference calculation", {
  set.seed(123)
  target_values <- c(1.0, 2.0, 3.0, 4.0, 5.0)
  candidate_values <- matrix(rnorm(500 * 5), nrow = 500, ncol = 5)

  standard_scores <- calculate_environmental_similarity(
    target_values, candidate_values, method = "euclidean", normalize = FALSE
  )
  fast_scores <- calculate_environmental_similarity_fast(
    target_values, candidate_values, method = "euclidean_fast"
  )
  expect_equal(fast_scores, standard_scores)
})

#' Test memory usage optimization
test_that("Memory optimization strategies work", {

  mock_raster <- terra::rast(nrows = 1000, ncols = 1000, nlyrs = 10)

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
