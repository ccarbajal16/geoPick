# Validation and Benchmarking Module
# ============================================================================

#' Validate optimized algorithm against current implementation
#'
#' @param test_sites Test inaccessible sites
#' @param raster_data Environmental raster data
#' @param buffer_distance Buffer distance for testing
#' @param n_iterations Number of validation iterations
#'
#' @return Comprehensive validation results
#' @export
validate_algorithm_improvements <- function(test_sites,
                                          raster_data,
                                          buffer_distance = 250,
                                          n_iterations = 5) {
  
  inform("=== Algorithm Validation ===\n")
  inform("Test sites:", nrow(test_sites), "\n")
  inform("Validation iterations:", n_iterations, "\n")
  inform("Buffer distance:", buffer_distance, "map units\n\n")
  
  # Initialize validation results
  validation_results <- list()
  
  # Create configurations for comparison
  baseline_config <- create_optimization_config()
  baseline_config$similarity$method <- "euclidean"
  baseline_config$spatial$optimization_method <- "random"
  baseline_config$spatial$max_iterations <- 100
  
  optimized_config <- implement_performance_optimizations(baseline_config)
  optimized_config$similarity$method <- "mahalanobis"
  optimized_config$spatial$optimization_method <- "simulated_annealing"
  
  inform("Comparing configurations:\n")
  inform("Baseline: euclidean similarity, weighted candidate ranking\n")
  inform("Optimized: mahalanobis similarity, weighted candidate ranking\n\n")
  
  # Run validation iterations
  baseline_results <- list()
  optimized_results <- list()
  
  for (i in seq_len(n_iterations)) {
    inform("Validation iteration", i, "of", n_iterations, "\n")
    
    # Test subset of sites for each iteration
    test_subset <- test_sites[sample(nrow(test_sites), 
                                   min(5, nrow(test_sites))), ]
    
    # Run baseline algorithm
    baseline_start <- Sys.time()
    baseline_result <- optimize_alternative_sites(
      inaccessible_sites = test_subset,
      raster_data = raster_data,
      config = baseline_config,
      buffer_distance = buffer_distance
    )
    baseline_time <- as.numeric(difftime(Sys.time(), baseline_start, units = "secs"))
    
    # Run optimized algorithm
    optimized_start <- Sys.time()
    optimized_result <- optimize_alternative_sites(
      inaccessible_sites = test_subset,
      raster_data = raster_data,
      config = optimized_config,
      buffer_distance = buffer_distance
    )
    optimized_time <- as.numeric(difftime(Sys.time(), optimized_start, units = "secs"))
    
    # Store results
    baseline_results[[i]] <- list(
      result = baseline_result,
      processing_time = baseline_time,
      n_sites = nrow(test_subset)
    )
    
    optimized_results[[i]] <- list(
      result = optimized_result,
      processing_time = optimized_time,
      n_sites = nrow(test_subset)
    )
  }
  
  # Analyze validation results
  validation_analysis <- analyze_validation_results(
    baseline_results, optimized_results
  )
  
  # Generate validation report
  validation_report <- generate_validation_report(validation_analysis)
  
  # Compile final results
  validation_results <- list(
    baseline_results = baseline_results,
    optimized_results = optimized_results,
    analysis = validation_analysis,
    report = validation_report,
    configurations = list(
      baseline = baseline_config,
      optimized = optimized_config
    )
  )
  
  # Print summary
  print_validation_summary(validation_analysis)
  
  validation_results
}

#' Analyze validation results comparing baseline vs optimized
#'
#' @param baseline_results Baseline algorithm results
#' @param optimized_results Optimized algorithm results
#'
#' @return Analysis of improvements
analyze_validation_results <- function(baseline_results, optimized_results) {
  
  n_iterations <- length(baseline_results)
  
  # Extract metrics from results
  baseline_metrics <- extract_validation_metrics(baseline_results)
  optimized_metrics <- extract_validation_metrics(optimized_results)
  
  # Performance comparison
  performance_comparison <- compare_performance_metrics(
    baseline_metrics, optimized_metrics
  )
  
  # Quality comparison
  quality_comparison <- compare_quality_metrics(
    baseline_metrics, optimized_metrics
  )
  
  # Statistical significance testing
  significance_tests <- perform_significance_tests(
    baseline_metrics, optimized_metrics
  )
  
  # Overall improvement assessment
  improvement_assessment <- assess_overall_improvements(
    performance_comparison, quality_comparison, significance_tests
  )
  
  list(
    performance_comparison = performance_comparison,
    quality_comparison = quality_comparison,
    significance_tests = significance_tests,
    improvement_assessment = improvement_assessment,
    baseline_metrics = baseline_metrics,
    optimized_metrics = optimized_metrics
  )
}

#' Extract validation metrics from algorithm results
#'
#' @param results List of algorithm results
#'
#' @return Extracted metrics
extract_validation_metrics <- function(results) {
  
  n_results <- length(results)
  
  # Initialize metric vectors
  processing_times <- numeric(n_results)
  success_rates <- numeric(n_results)
  mean_similarity_scores <- numeric(n_results)
  mean_spatial_scores <- numeric(n_results)
  mean_composite_scores <- numeric(n_results)
  
  for (i in seq_len(n_results)) {
    result <- results[[i]]
    
    processing_times[i] <- result$processing_time
    
    # Extract quality metrics
    if (!is.null(result$result$quality_metrics)) {
      success_rates[i] <- result$result$quality_metrics$success_rate
      
      if (!is.null(result$result$quality_metrics$similarity_stats)) {
        mean_similarity_scores[i] <- result$result$quality_metrics$similarity_stats$mean
      }
    }
    
    # Extract alternative sites metrics
    if (!is.null(result$result$alternative_sites) && 
        nrow(result$result$alternative_sites) > 0) {
      
      alt_sites <- result$result$alternative_sites
      
      if ("spatial_score" %in% names(alt_sites)) {
        mean_spatial_scores[i] <- mean(alt_sites$spatial_score, na.rm = TRUE)
      }
      
      if ("composite_score" %in% names(alt_sites)) {
        mean_composite_scores[i] <- mean(alt_sites$composite_score, na.rm = TRUE)
      }
    }
  }
  
  list(
    processing_times = processing_times,
    success_rates = success_rates,
    mean_similarity_scores = mean_similarity_scores,
    mean_spatial_scores = mean_spatial_scores,
    mean_composite_scores = mean_composite_scores
  )
}

#' Compare performance metrics between algorithms
#'
#' @param baseline_metrics Baseline metrics
#' @param optimized_metrics Optimized metrics
#'
#' @return Performance comparison
compare_performance_metrics <- function(baseline_metrics, optimized_metrics) {
  
  # Processing time comparison
  baseline_time_mean <- mean(baseline_metrics$processing_times, na.rm = TRUE)
  optimized_time_mean <- mean(optimized_metrics$processing_times, na.rm = TRUE)
  
  time_improvement <- (baseline_time_mean - optimized_time_mean) / baseline_time_mean
  speedup_factor <- baseline_time_mean / optimized_time_mean
  
  # Success rate comparison
  baseline_success_mean <- mean(baseline_metrics$success_rates, na.rm = TRUE)
  optimized_success_mean <- mean(optimized_metrics$success_rates, na.rm = TRUE)
  
  success_improvement <- optimized_success_mean - baseline_success_mean
  
  list(
    processing_time = list(
      baseline_mean = baseline_time_mean,
      optimized_mean = optimized_time_mean,
      improvement_percent = time_improvement * 100,
      speedup_factor = speedup_factor
    ),
    success_rate = list(
      baseline_mean = baseline_success_mean,
      optimized_mean = optimized_success_mean,
      improvement_absolute = success_improvement,
      improvement_percent = (success_improvement / baseline_success_mean) * 100
    )
  )
}

#' Compare quality metrics between algorithms
#'
#' @param baseline_metrics Baseline metrics
#' @param optimized_metrics Optimized metrics
#'
#' @return Quality comparison
compare_quality_metrics <- function(baseline_metrics, optimized_metrics) {
  
  # Similarity score comparison
  baseline_sim_mean <- mean(baseline_metrics$mean_similarity_scores, na.rm = TRUE)
  optimized_sim_mean <- mean(optimized_metrics$mean_similarity_scores, na.rm = TRUE)
  
  similarity_improvement <- optimized_sim_mean - baseline_sim_mean
  
  # Spatial score comparison
  baseline_spatial_mean <- mean(baseline_metrics$mean_spatial_scores, na.rm = TRUE)
  optimized_spatial_mean <- mean(optimized_metrics$mean_spatial_scores, na.rm = TRUE)
  
  spatial_improvement <- optimized_spatial_mean - baseline_spatial_mean
  
  # Composite score comparison
  baseline_composite_mean <- mean(baseline_metrics$mean_composite_scores, na.rm = TRUE)
  optimized_composite_mean <- mean(optimized_metrics$mean_composite_scores, na.rm = TRUE)
  
  composite_improvement <- optimized_composite_mean - baseline_composite_mean
  
  list(
    similarity_scores = list(
      baseline_mean = baseline_sim_mean,
      optimized_mean = optimized_sim_mean,
      improvement_absolute = similarity_improvement,
      improvement_percent = if (!is.na(baseline_sim_mean) && baseline_sim_mean > 0) {
        (similarity_improvement / baseline_sim_mean) * 100
      } else NA
    ),
    spatial_scores = list(
      baseline_mean = baseline_spatial_mean,
      optimized_mean = optimized_spatial_mean,
      improvement_absolute = spatial_improvement,
      improvement_percent = if (!is.na(baseline_spatial_mean) && baseline_spatial_mean > 0) {
        (spatial_improvement / baseline_spatial_mean) * 100
      } else NA
    ),
    composite_scores = list(
      baseline_mean = baseline_composite_mean,
      optimized_mean = optimized_composite_mean,
      improvement_absolute = composite_improvement,
      improvement_percent = if (!is.na(baseline_composite_mean) && baseline_composite_mean > 0) {
        (composite_improvement / baseline_composite_mean) * 100
      } else NA
    )
  )
}

#' Perform statistical significance tests
#'
#' @param baseline_metrics Baseline metrics
#' @param optimized_metrics Optimized metrics
#'
#' @return Statistical test results
perform_significance_tests <- function(baseline_metrics, optimized_metrics) {
  
  tests <- list()
  
  # Test processing time difference
  if (length(baseline_metrics$processing_times) > 1 && 
      length(optimized_metrics$processing_times) > 1) {
    
    time_test <- tryCatch({
      t.test(baseline_metrics$processing_times, 
             optimized_metrics$processing_times,
             alternative = "greater")  # Test if baseline is greater (slower)
    }, error = function(e) NULL)
    
    tests$processing_time <- time_test
  }
  
  # Test similarity score difference
  valid_baseline_sim <- baseline_metrics$mean_similarity_scores[
    !is.na(baseline_metrics$mean_similarity_scores)
  ]
  valid_optimized_sim <- optimized_metrics$mean_similarity_scores[
    !is.na(optimized_metrics$mean_similarity_scores)
  ]
  
  if (length(valid_baseline_sim) > 1 && length(valid_optimized_sim) > 1) {
    
    similarity_test <- tryCatch({
      t.test(valid_optimized_sim, valid_baseline_sim,
             alternative = "greater")  # Test if optimized is greater (better)
    }, error = function(e) NULL)
    
    tests$similarity_scores <- similarity_test
  }
  
  # Test composite score difference
  valid_baseline_comp <- baseline_metrics$mean_composite_scores[
    !is.na(baseline_metrics$mean_composite_scores)
  ]
  valid_optimized_comp <- optimized_metrics$mean_composite_scores[
    !is.na(optimized_metrics$mean_composite_scores)
  ]
  
  if (length(valid_baseline_comp) > 1 && length(valid_optimized_comp) > 1) {
    
    composite_test <- tryCatch({
      t.test(valid_optimized_comp, valid_baseline_comp,
             alternative = "greater")  # Test if optimized is greater (better)
    }, error = function(e) NULL)
    
    tests$composite_scores <- composite_test
  }
  
  tests
}

#' Assess overall improvements
#'
#' @param performance_comparison Performance comparison results
#' @param quality_comparison Quality comparison results
#' @param significance_tests Statistical test results
#'
#' @return Overall improvement assessment
assess_overall_improvements <- function(performance_comparison, 
                                      quality_comparison, 
                                      significance_tests) {
  
  improvements <- list()
  
  # Performance improvements
  if (performance_comparison$processing_time$improvement_percent > 10) {
    improvements$performance <- "significant_improvement"
  } else if (performance_comparison$processing_time$improvement_percent > 0) {
    improvements$performance <- "moderate_improvement"
  } else {
    improvements$performance <- "no_improvement"
  }
  
  # Quality improvements
  similarity_improvement <- quality_comparison$similarity_scores$improvement_percent
  composite_improvement <- quality_comparison$composite_scores$improvement_percent
  
  if (!is.na(similarity_improvement) && similarity_improvement > 5) {
    improvements$similarity_quality <- "significant_improvement"
  } else if (!is.na(similarity_improvement) && similarity_improvement > 0) {
    improvements$similarity_quality <- "moderate_improvement"
  } else {
    improvements$similarity_quality <- "no_improvement"
  }
  
  if (!is.na(composite_improvement) && composite_improvement > 5) {
    improvements$overall_quality <- "significant_improvement"
  } else if (!is.na(composite_improvement) && composite_improvement > 0) {
    improvements$overall_quality <- "moderate_improvement"
  } else {
    improvements$overall_quality <- "no_improvement"
  }
  
  # Statistical significance
  improvements$statistical_significance <- list()
  
  if (!is.null(significance_tests$processing_time) && 
      significance_tests$processing_time$p.value < 0.05) {
    improvements$statistical_significance$performance <- "significant"
  }
  
  if (!is.null(significance_tests$similarity_scores) && 
      significance_tests$similarity_scores$p.value < 0.05) {
    improvements$statistical_significance$similarity <- "significant"
  }
  
  if (!is.null(significance_tests$composite_scores) && 
      significance_tests$composite_scores$p.value < 0.05) {
    improvements$statistical_significance$composite <- "significant"
  }
  
  # Overall assessment
  significant_improvements <- sum(c(
    improvements$performance == "significant_improvement",
    improvements$similarity_quality == "significant_improvement",
    improvements$overall_quality == "significant_improvement"
  ))
  
  if (significant_improvements >= 2) {
    improvements$overall_assessment <- "highly_successful"
  } else if (significant_improvements >= 1) {
    improvements$overall_assessment <- "successful"
  } else {
    improvements$overall_assessment <- "limited_success"
  }
  
  improvements
}

#' Generate comprehensive validation report
#'
#' @param validation_analysis Validation analysis results
#'
#' @return Formatted validation report
generate_validation_report <- function(validation_analysis) {
  
  report <- list()
  
  # Executive summary
  report$executive_summary <- generate_executive_summary(validation_analysis)
  
  # Performance improvements
  report$performance_improvements <- generate_performance_report(
    validation_analysis$performance_comparison
  )
  
  # Quality improvements
  report$quality_improvements <- generate_quality_report(
    validation_analysis$quality_comparison
  )
  
  # Statistical analysis
  report$statistical_analysis <- generate_statistical_report(
    validation_analysis$significance_tests
  )
  
  # Recommendations
  report$recommendations <- generate_benchmark_recommendations(
    validation_analysis$improvement_assessment
  )
  
  report
}

#' Generate executive summary
#'
#' @param validation_analysis Validation analysis
#'
#' @return Executive summary text
generate_executive_summary <- function(validation_analysis) {
  
  assessment <- validation_analysis$improvement_assessment$overall_assessment
  
  summary <- switch(assessment,
    "highly_successful" = paste(
      "The optimized alternative sites algorithm demonstrates significant",
      "improvements across multiple metrics. The optimization successfully",
      "enhances both computational performance and solution quality."
    ),
    "successful" = paste(
      "The optimized algorithm shows meaningful improvements in key areas.",
      "While not all metrics show significant gains, the overall enhancement",
      "justifies the optimization effort."
    ),
    "limited_success" = paste(
      "The optimization shows mixed results. Some improvements are observed,",
      "but the gains may not be sufficient to justify the added complexity",
      "in all use cases."
    ),
    paste(
      "Validation results are available. Please review detailed metrics",
      "to assess the effectiveness of the optimization."
    )
  )
  
  summary
}

#' Print validation summary
#'
#' @param validation_analysis Validation analysis results
#' @return No return value, called to report the summary as messages
print_validation_summary <- function(validation_analysis) {
  
  inform("\n=== Validation Summary ===\n")
  
  # Performance improvements
  perf <- validation_analysis$performance_comparison
  inform("Performance Improvements:\n")
  inform("  Processing time: ", 
         round(perf$processing_time$improvement_percent, 1), "% faster\n")
  inform("  Speedup factor: ", 
         round(perf$processing_time$speedup_factor, 2), "x\n")
  inform("  Success rate: ", 
         round(perf$success_rate$improvement_percent, 1), "% better\n")
  
  # Quality improvements
  qual <- validation_analysis$quality_comparison
  inform("\nQuality Improvements:\n")
  inform("  Similarity scores: ", 
         round(qual$similarity_scores$improvement_percent, 1), "% better\n")
  inform("  Spatial scores: ", 
         round(qual$spatial_scores$improvement_percent, 1), "% better\n")
  inform("  Composite scores: ", 
         round(qual$composite_scores$improvement_percent, 1), "% better\n")
  
  # Overall assessment
  assessment <- validation_analysis$improvement_assessment
  inform("\nOverall Assessment: ", assessment$overall_assessment, "\n")
  
  inform("\n")
}

#' Create benchmark datasets for testing
#'
#' @param n_sites Number of test sites
#' @param raster_extent Raster extent for environmental data
#' @param n_layers Number of environmental layers
#'
#' @return Benchmark dataset
#' @export
create_benchmark_dataset <- function(n_sites = 20, 
                                   raster_extent = c(0, 100, 0, 100),
                                   n_layers = 5) {
  
  inform("Creating benchmark dataset...\n")
  inform("Sites:", n_sites, "\n")
  inform("Environmental layers:", n_layers, "\n")
  
  # Create test sites
  test_sites <- data.frame(
    x = runif(n_sites, raster_extent[1], raster_extent[2]),
    y = runif(n_sites, raster_extent[3], raster_extent[4])
  )
  
  # Create synthetic environmental raster data
  # This would normally be real raster data
  raster_data <- create_synthetic_raster(raster_extent, n_layers)
  
  # Create test configuration
  test_config <- create_optimization_config()
  
  benchmark_dataset <- list(
    inaccessible_sites = test_sites,
    raster_data = raster_data,
    config = test_config,
    metadata = list(
      n_sites = n_sites,
      n_layers = n_layers,
      extent = raster_extent,
      created = Sys.time()
    )
  )
  
  inform("Benchmark dataset created successfully!\n")
  
  benchmark_dataset
}

#' Create synthetic raster data for testing
#'
#' @param extent Synthetic extent in metres (xmin, xmax, ymin, ymax).
#' @param n_layers Number of layers
#'
#' @return A synthetic SpatRaster in EPSG:3857 with metre coordinates.
#' @examples
#' create_synthetic_raster(c(0, 1000, 0, 1000), n_layers = 2)
#' @export
create_synthetic_raster <- function(extent, n_layers) {
  stopifnot(length(extent) == 4, n_layers >= 1)

  base_raster <- terra::rast(
    nrows = 100,
    ncols = 100,
    xmin = extent[1],
    xmax = extent[2],
    ymin = extent[3],
    ymax = extent[4],
    crs = "EPSG:3857"
  )

  layers <- vector("list", n_layers)
  for (i in seq_len(n_layers)) {
    layer <- terra::setValues(base_raster, runif(terra::ncell(base_raster)))
    names(layer) <- paste0("layer_", i)
    layers[[i]] <- layer
  }

  do.call(c, layers)
}

# Helper functions for report generation
generate_performance_report <- function(performance_comparison) {
  paste(
    "Processing time improved by", 
    round(performance_comparison$processing_time$improvement_percent, 1),
    "% with a speedup factor of",
    round(performance_comparison$processing_time$speedup_factor, 2),
    ". Success rate improved by",
    round(performance_comparison$success_rate$improvement_percent, 1),
    "%."
  )
}

generate_quality_report <- function(quality_comparison) {
  paste(
    "Similarity scores improved by",
    round(quality_comparison$similarity_scores$improvement_percent, 1),
    "%. Composite scores improved by",
    round(quality_comparison$composite_scores$improvement_percent, 1),
    "%."
  )
}

generate_statistical_report <- function(significance_tests) {
  if (!length(significance_tests)) {
    return("No statistical tests were performed.")
  }
  significant_tests <- sum(vapply(significance_tests, function(test) {
    isTRUE(test$p.value < 0.05)
  }, logical(1)))
  
  paste(
    significant_tests, "out of", length(significance_tests),
    "statistical tests showed significant improvements (p < 0.05)."
  )
}

generate_benchmark_recommendations <- function(improvement_assessment) {
  recommendations <- character(0)
  
  if (improvement_assessment$overall_assessment == "highly_successful") {
    recommendations <- c(
      "Deploy optimized algorithm in production",
      "Monitor performance in real-world scenarios",
      "Consider further optimizations for edge cases"
    )
  } else if (improvement_assessment$overall_assessment == "successful") {
    recommendations <- c(
      "Deploy optimized algorithm with monitoring",
      "Identify specific use cases where improvements are most beneficial",
      "Continue validation with larger datasets"
    )
  } else {
    recommendations <- c(
      "Review optimization strategies",
      "Consider alternative approaches",
      "Validate with different types of datasets"
    )
  }
  
  recommendations
}