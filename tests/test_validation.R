# Validation Testing Script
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
source("R/validation.R")

#' Test benchmark dataset creation
test_that("Benchmark dataset creation works correctly", {
  
  # Create benchmark dataset
  benchmark <- create_benchmark_dataset(
    n_sites = 10,
    raster_extent = c(0, 50, 0, 50),
    n_layers = 3
  )
  
  # Check structure
  expect_true(is.list(benchmark))
  expect_true("inaccessible_sites" %in% names(benchmark))
  expect_true("raster_data" %in% names(benchmark))
  expect_true("config" %in% names(benchmark))
  expect_true("metadata" %in% names(benchmark))
  
  # Check sites
  expect_equal(nrow(benchmark$inaccessible_sites), 10)
  expect_true(all(c("x", "y") %in% names(benchmark$inaccessible_sites)))
  
  # Check raster data
  expect_true("mock_raster" %in% class(benchmark$raster_data))
  expect_equal(benchmark$raster_data$n_layers, 3)
  
  # Check metadata
  expect_equal(benchmark$metadata$n_sites, 10)
  expect_equal(benchmark$metadata$n_layers, 3)
})

#' Test validation metrics extraction
test_that("Validation metrics extraction works correctly", {
  
  # Create mock results
  mock_results <- list(
    list(
      result = list(
        quality_metrics = list(
          success_rate = 0.8,
          similarity_stats = list(mean = 0.75)
        ),
        alternative_sites = data.frame(
          x = c(1, 2),
          y = c(1, 2),
          similarity_score = c(0.8, 0.7),
          spatial_score = c(0.9, 0.8),
          composite_score = c(0.85, 0.75)
        )
      ),
      processing_time = 2.5,
      n_sites = 2
    ),
    list(
      result = list(
        quality_metrics = list(
          success_rate = 0.9,
          similarity_stats = list(mean = 0.80)
        ),
        alternative_sites = data.frame(
          x = c(3, 4),
          y = c(3, 4),
          similarity_score = c(0.85, 0.75),
          spatial_score = c(0.95, 0.85),
          composite_score = c(0.90, 0.80)
        )
      ),
      processing_time = 3.0,
      n_sites = 2
    )
  )
  
  # Extract metrics
  metrics <- extract_validation_metrics(mock_results)
  
  # Check extracted metrics
  expect_true(is.list(metrics))
  expect_equal(length(metrics$processing_times), 2)
  expect_equal(length(metrics$success_rates), 2)
  expect_equal(length(metrics$mean_similarity_scores), 2)
  
  expect_equal(metrics$processing_times, c(2.5, 3.0))
  expect_equal(metrics$success_rates, c(0.8, 0.9))
  expect_equal(metrics$mean_similarity_scores, c(0.75, 0.80))
})

#' Test performance comparison
test_that("Performance comparison works correctly", {
  
  # Create test metrics
  baseline_metrics <- list(
    processing_times = c(5.0, 6.0, 5.5),
    success_rates = c(0.7, 0.8, 0.75),
    mean_similarity_scores = c(0.6, 0.65, 0.62)
  )
  
  optimized_metrics <- list(
    processing_times = c(3.0, 3.5, 3.2),
    success_rates = c(0.85, 0.9, 0.88),
    mean_similarity_scores = c(0.75, 0.8, 0.77)
  )
  
  # Compare performance
  comparison <- compare_performance_metrics(baseline_metrics, optimized_metrics)
  
  # Check comparison structure
  expect_true(is.list(comparison))
  expect_true("processing_time" %in% names(comparison))
  expect_true("success_rate" %in% names(comparison))
  
  # Check processing time improvement
  expect_true(comparison$processing_time$improvement_percent > 0)
  expect_true(comparison$processing_time$speedup_factor > 1)
  
  # Check success rate improvement
  expect_true(comparison$success_rate$improvement_absolute > 0)
})

#' Test quality comparison
test_that("Quality comparison works correctly", {
  
  # Create test metrics
  baseline_metrics <- list(
    mean_similarity_scores = c(0.6, 0.65, 0.62),
    mean_spatial_scores = c(0.7, 0.75, 0.72),
    mean_composite_scores = c(0.65, 0.7, 0.67)
  )
  
  optimized_metrics <- list(
    mean_similarity_scores = c(0.75, 0.8, 0.77),
    mean_spatial_scores = c(0.85, 0.9, 0.87),
    mean_composite_scores = c(0.8, 0.85, 0.82)
  )
  
  # Compare quality
  comparison <- compare_quality_metrics(baseline_metrics, optimized_metrics)
  
  # Check comparison structure
  expect_true(is.list(comparison))
  expect_true("similarity_scores" %in% names(comparison))
  expect_true("spatial_scores" %in% names(comparison))
  expect_true("composite_scores" %in% names(comparison))
  
  # Check improvements
  expect_true(comparison$similarity_scores$improvement_absolute > 0)
  expect_true(comparison$spatial_scores$improvement_absolute > 0)
  expect_true(comparison$composite_scores$improvement_absolute > 0)
})

#' Test significance testing
test_that("Statistical significance testing works", {
  
  # Create test metrics with clear differences
  baseline_metrics <- list(
    processing_times = c(5.0, 5.2, 4.8, 5.1, 4.9),
    mean_similarity_scores = c(0.6, 0.62, 0.58, 0.61, 0.59),
    mean_composite_scores = c(0.65, 0.67, 0.63, 0.66, 0.64)
  )
  
  optimized_metrics <- list(
    processing_times = c(3.0, 3.2, 2.8, 3.1, 2.9),
    mean_similarity_scores = c(0.75, 0.77, 0.73, 0.76, 0.74),
    mean_composite_scores = c(0.8, 0.82, 0.78, 0.81, 0.79)
  )
  
  # Perform significance tests
  tests <- perform_significance_tests(baseline_metrics, optimized_metrics)
  
  # Check test structure
  expect_true(is.list(tests))
  
  # Check that tests were performed (should have p-values)
  if (!is.null(tests$processing_time)) {
    expect_true("p.value" %in% names(tests$processing_time))
  }
  
  if (!is.null(tests$similarity_scores)) {
    expect_true("p.value" %in% names(tests$similarity_scores))
  }
})

#' Test overall improvement assessment
test_that("Overall improvement assessment works correctly", {
  
  # Create test comparison results
  performance_comparison <- list(
    processing_time = list(
      improvement_percent = 40,  # Significant improvement
      speedup_factor = 1.67
    ),
    success_rate = list(
      improvement_percent = 15
    )
  )
  
  quality_comparison <- list(
    similarity_scores = list(
      improvement_percent = 20  # Significant improvement
    ),
    composite_scores = list(
      improvement_percent = 18  # Significant improvement
    )
  )
  
  significance_tests <- list(
    processing_time = list(p.value = 0.01),  # Significant
    similarity_scores = list(p.value = 0.03)  # Significant
  )
  
  # Assess improvements
  assessment <- assess_overall_improvements(
    performance_comparison, quality_comparison, significance_tests
  )
  
  # Check assessment structure
  expect_true(is.list(assessment))
  expect_true("performance" %in% names(assessment))
  expect_true("similarity_quality" %in% names(assessment))
  expect_true("overall_assessment" %in% names(assessment))
  
  # Check that significant improvements are detected
  expect_equal(assessment$performance, "significant_improvement")
  expect_equal(assessment$similarity_quality, "significant_improvement")
  expect_equal(assessment$overall_assessment, "highly_successful")
})

#' Test validation report generation
test_that("Validation report generation works", {
  
  # Create mock validation analysis
  validation_analysis <- list(
    performance_comparison = list(
      processing_time = list(
        improvement_percent = 30,
        speedup_factor = 1.43
      ),
      success_rate = list(
        improvement_percent = 10
      )
    ),
    quality_comparison = list(
      similarity_scores = list(
        improvement_percent = 15
      ),
      composite_scores = list(
        improvement_percent = 12
      )
    ),
    significance_tests = list(),
    improvement_assessment = list(
      overall_assessment = "successful"
    )
  )
  
  # Generate report
  report <- generate_validation_report(validation_analysis)
  
  # Check report structure
  expect_true(is.list(report))
  expect_true("executive_summary" %in% names(report))
  expect_true("performance_improvements" %in% names(report))
  expect_true("quality_improvements" %in% names(report))
  expect_true("recommendations" %in% names(report))
  
  # Check that report contains text
  expect_true(is.character(report$executive_summary))
  expect_true(nchar(report$executive_summary) > 0)
})

#' Integration test for full validation workflow
test_that("Full validation workflow works end-to-end", {
  
  # Create benchmark dataset
  benchmark <- create_benchmark_dataset(
    n_sites = 5,
    raster_extent = c(0, 20, 0, 20),
    n_layers = 2
  )
  
  # Mock the optimization functions to avoid long execution times
  # In real testing, this would use actual functions
  
  # Create mock validation results
  mock_baseline_results <- list(
    list(
      result = list(
        quality_metrics = list(
          success_rate = 0.8,
          similarity_stats = list(mean = 0.7)
        ),
        alternative_sites = data.frame(
          x = 1, y = 1, similarity_score = 0.7,
          spatial_score = 0.8, composite_score = 0.75
        )
      ),
      processing_time = 5.0,
      n_sites = 1
    )
  )
  
  mock_optimized_results <- list(
    list(
      result = list(
        quality_metrics = list(
          success_rate = 0.9,
          similarity_stats = list(mean = 0.8)
        ),
        alternative_sites = data.frame(
          x = 1, y = 1, similarity_score = 0.8,
          spatial_score = 0.9, composite_score = 0.85
        )
      ),
      processing_time = 3.0,
      n_sites = 1
    )
  )
  
  # Analyze results
  validation_analysis <- analyze_validation_results(
    mock_baseline_results, mock_optimized_results
  )
  
  # Check analysis results
  expect_true(is.list(validation_analysis))
  expect_true("improvement_assessment" %in% names(validation_analysis))
  
  # Generate report
  report <- generate_validation_report(validation_analysis)
  
  # Check report
  expect_true(is.list(report))
  expect_true(length(report) > 0)
})

# Run the tests
if (interactive()) {
  cat("Running validation tests...\n")
  test_file("tests/test_validation.R")
  cat("Validation tests completed!\n")
}