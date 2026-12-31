# Performance Comparison Reports Module
# ============================================================================

#' Generate comprehensive performance comparison report
#'
#' @param validation_results Results from validate_algorithm_improvements
#' @param output_file Optional file path to save report
#'
#' @return Formatted report as character vector
#' @export
generate_performance_comparison_report <- function(validation_results, 
                                                 output_file = NULL) {
  
  inform("=== Generating Performance Comparison Report ===\n")
  
  # Initialize report
  report_lines <- character(0)
  
  # Report header
  report_lines <- c(report_lines,
    "# Alternative Sites Optimization - Performance Comparison Report",
    "",
    paste("Generated:", Sys.time()),
    "",
    "## Executive Summary",
    ""
  )
  
  # Add executive summary
  if (!is.null(validation_results$report$executive_summary)) {
    report_lines <- c(report_lines,
      validation_results$report$executive_summary,
      ""
    )
  }
  
  # Performance metrics section
  report_lines <- c(report_lines,
    "## Performance Metrics Comparison",
    ""
  )
  
  perf <- validation_results$analysis$performance_comparison
  
  report_lines <- c(report_lines,
    "### Processing Time",
    paste("- Baseline mean time:", round(perf$processing_time$baseline_mean, 2), "seconds"),
    paste("- Optimized mean time:", round(perf$processing_time$optimized_mean, 2), "seconds"),
    paste("- Improvement:", round(perf$processing_time$improvement_percent, 1), "%"),
    paste("- Speedup factor:", round(perf$processing_time$speedup_factor, 2), "x"),
    "",
    "### Success Rate",
    paste("- Baseline success rate:", round(perf$success_rate$baseline_mean * 100, 1), "%"),
    paste("- Optimized success rate:", round(perf$success_rate$optimized_mean * 100, 1), "%"),
    paste("- Improvement:", round(perf$success_rate$improvement_percent, 1), "%"),
    ""
  )
  
  # Quality metrics section
  report_lines <- c(report_lines,
    "## Quality Metrics Comparison",
    ""
  )
  
  qual <- validation_results$analysis$quality_comparison
  
  report_lines <- c(report_lines,
    "### Environmental Similarity",
    paste("- Baseline mean similarity:", round(qual$similarity_scores$baseline_mean, 3)),
    paste("- Optimized mean similarity:", round(qual$similarity_scores$optimized_mean, 3)),
    paste("- Improvement:", round(qual$similarity_scores$improvement_percent, 1), "%"),
    "",
    "### Spatial Distribution Quality",
    paste("- Baseline mean spatial score:", round(qual$spatial_scores$baseline_mean, 3)),
    paste("- Optimized mean spatial score:", round(qual$spatial_scores$optimized_mean, 3)),
    paste("- Improvement:", round(qual$spatial_scores$improvement_percent, 1), "%"),
    "",
    "### Composite Scores",
    paste("- Baseline mean composite:", round(qual$composite_scores$baseline_mean, 3)),
    paste("- Optimized mean composite:", round(qual$composite_scores$optimized_mean, 3)),
    paste("- Improvement:", round(qual$composite_scores$improvement_percent, 1), "%"),
    ""
  )
  
  # Statistical significance section
  report_lines <- c(report_lines,
    "## Statistical Significance",
    ""
  )
  
  sig_tests <- validation_results$analysis$significance_tests
  
  if (!is.null(sig_tests$processing_time)) {
    p_val <- sig_tests$processing_time$p.value
    significance <- if (p_val < 0.001) "***" else if (p_val < 0.01) "**" else if (p_val < 0.05) "*" else "ns"
    report_lines <- c(report_lines,
      paste("- Processing time improvement: p =", round(p_val, 4), significance)
    )
  }
  
  if (!is.null(sig_tests$similarity_scores)) {
    p_val <- sig_tests$similarity_scores$p.value
    significance <- if (p_val < 0.001) "***" else if (p_val < 0.01) "**" else if (p_val < 0.05) "*" else "ns"
    report_lines <- c(report_lines,
      paste("- Similarity score improvement: p =", round(p_val, 4), significance)
    )
  }
  
  if (!is.null(sig_tests$composite_scores)) {
    p_val <- sig_tests$composite_scores$p.value
    significance <- if (p_val < 0.001) "***" else if (p_val < 0.01) "**" else if (p_val < 0.05) "*" else "ns"
    report_lines <- c(report_lines,
      paste("- Composite score improvement: p =", round(p_val, 4), significance)
    )
  }
  
  report_lines <- c(report_lines,
    "",
    "Significance levels: *** p < 0.001, ** p < 0.01, * p < 0.05, ns = not significant",
    ""
  )
  
  # Configuration comparison
  report_lines <- c(report_lines,
    "## Algorithm Configuration Comparison",
    "",
    "### Baseline Configuration",
    paste("- Similarity method:", validation_results$configurations$baseline$similarity$method),
    paste("- Spatial optimization:", validation_results$configurations$baseline$spatial$optimization_method),
    paste("- Max iterations:", validation_results$configurations$baseline$spatial$max_iterations),
    "",
    "### Optimized Configuration", 
    paste("- Similarity method:", validation_results$configurations$optimized$similarity$method),
    paste("- Spatial optimization:", validation_results$configurations$optimized$spatial$optimization_method),
    paste("- Max iterations:", validation_results$configurations$optimized$spatial$max_iterations),
    paste("- Parallel processing:", validation_results$configurations$optimized$performance$parallel_processing),
    ""
  )
  
  # Recommendations section
  report_lines <- c(report_lines,
    "## Recommendations",
    ""
  )
  
  if (!is.null(validation_results$report$recommendations)) {
    for (rec in validation_results$report$recommendations) {
      report_lines <- c(report_lines, paste("- ", rec))
    }
  }
  
  report_lines <- c(report_lines, "")
  
  # Detailed results section
  report_lines <- c(report_lines,
    "## Detailed Results",
    "",
    "### Baseline Algorithm Results"
  )
  
  # Add baseline results summary
  baseline_summary <- summarize_algorithm_results(validation_results$baseline_results)
  report_lines <- c(report_lines, baseline_summary, "")
  
  report_lines <- c(report_lines,
    "### Optimized Algorithm Results"
  )
  
  # Add optimized results summary
  optimized_summary <- summarize_algorithm_results(validation_results$optimized_results)
  report_lines <- c(report_lines, optimized_summary, "")
  
  # Conclusion
  assessment <- validation_results$analysis$improvement_assessment$overall_assessment
  
  conclusion <- switch(assessment,
    "highly_successful" = paste(
      "The optimization demonstrates significant improvements across multiple",
      "dimensions. The enhanced algorithm is recommended for production use."
    ),
    "successful" = paste(
      "The optimization shows meaningful improvements. Deployment is recommended",
      "with continued monitoring and validation."
    ),
    "limited_success" = paste(
      "The optimization shows mixed results. Further analysis is recommended",
      "to determine optimal use cases."
    ),
    "Results are available for review and interpretation."
  )
  
  report_lines <- c(report_lines,
    "## Conclusion",
    "",
    conclusion,
    ""
  )
  
  # Save report if output file specified
  if (!is.null(output_file)) {
    writeLines(report_lines, output_file)
    inform("Report saved to:", output_file, "\n")
  }
  
  inform("Performance comparison report generated successfully!\n")
  
  # Return report as character vector
  report_lines
}

#' Summarize algorithm results for reporting
#'
#' @param algorithm_results List of algorithm results
#'
#' @return Summary text
summarize_algorithm_results <- function(algorithm_results) {
  
  n_iterations <- length(algorithm_results)
  
  # Extract metrics
  processing_times <- sapply(algorithm_results, function(x) x$processing_time)
  success_rates <- sapply(algorithm_results, function(x) {
    if (!is.null(x$result$quality_metrics$success_rate)) {
      x$result$quality_metrics$success_rate
    } else NA
  })
  
  similarity_scores <- sapply(algorithm_results, function(x) {
    if (!is.null(x$result$quality_metrics$similarity_stats$mean)) {
      x$result$quality_metrics$similarity_stats$mean
    } else NA
  })
  
  # Generate summary
  summary_lines <- c(
    paste("- Iterations:", n_iterations),
    paste("- Mean processing time:", round(mean(processing_times, na.rm = TRUE), 2), "seconds"),
    paste("- Processing time range:", round(min(processing_times, na.rm = TRUE), 2), "-", 
          round(max(processing_times, na.rm = TRUE), 2), "seconds"),
    paste("- Mean success rate:", round(mean(success_rates, na.rm = TRUE) * 100, 1), "%"),
    paste("- Mean similarity score:", round(mean(similarity_scores, na.rm = TRUE), 3))
  )
  
  summary_lines
}

#' Create performance visualization data
#'
#' @param validation_results Validation results
#'
#' @return Data for creating performance plots
#' @export
create_performance_visualization_data <- function(validation_results) {
  
  # Extract baseline metrics
  baseline_metrics <- validation_results$analysis$baseline_metrics
  optimized_metrics <- validation_results$analysis$optimized_metrics
  
  # Create comparison data frame
  comparison_data <- data.frame(
    metric = rep(c("Processing Time", "Success Rate", "Similarity Score", "Composite Score"), 2),
    algorithm = rep(c("Baseline", "Optimized"), each = 4),
    value = c(
      mean(baseline_metrics$processing_times, na.rm = TRUE),
      mean(baseline_metrics$success_rates, na.rm = TRUE),
      mean(baseline_metrics$mean_similarity_scores, na.rm = TRUE),
      mean(baseline_metrics$mean_composite_scores, na.rm = TRUE),
      mean(optimized_metrics$processing_times, na.rm = TRUE),
      mean(optimized_metrics$success_rates, na.rm = TRUE),
      mean(optimized_metrics$mean_similarity_scores, na.rm = TRUE),
      mean(optimized_metrics$mean_composite_scores, na.rm = TRUE)
    )
  )
  
  # Create time series data
  n_iterations <- length(baseline_metrics$processing_times)
  
  time_series_data <- data.frame(
    iteration = rep(1:n_iterations, 2),
    algorithm = rep(c("Baseline", "Optimized"), each = n_iterations),
    processing_time = c(baseline_metrics$processing_times, 
                       optimized_metrics$processing_times),
    success_rate = c(baseline_metrics$success_rates,
                    optimized_metrics$success_rates),
    similarity_score = c(baseline_metrics$mean_similarity_scores,
                        optimized_metrics$mean_similarity_scores)
  )
  
  # Create improvement summary
  perf_comp <- validation_results$analysis$performance_comparison
  qual_comp <- validation_results$analysis$quality_comparison
  
  improvement_data <- data.frame(
    metric = c("Processing Time", "Success Rate", "Similarity Score", "Composite Score"),
    improvement_percent = c(
      perf_comp$processing_time$improvement_percent,
      perf_comp$success_rate$improvement_percent,
      qual_comp$similarity_scores$improvement_percent,
      qual_comp$composite_scores$improvement_percent
    ),
    baseline_value = c(
      perf_comp$processing_time$baseline_mean,
      perf_comp$success_rate$baseline_mean,
      qual_comp$similarity_scores$baseline_mean,
      qual_comp$composite_scores$baseline_mean
    ),
    optimized_value = c(
      perf_comp$processing_time$optimized_mean,
      perf_comp$success_rate$optimized_mean,
      qual_comp$similarity_scores$optimized_mean,
      qual_comp$composite_scores$optimized_mean
    )
  )
  
  list(
    comparison_data = comparison_data,
    time_series_data = time_series_data,
    improvement_data = improvement_data
  )
}

#' Generate performance metrics table
#'
#' @param validation_results Validation results
#'
#' @return Formatted table as data frame
#' @export
create_performance_metrics_table <- function(validation_results) {
  
  perf <- validation_results$analysis$performance_comparison
  qual <- validation_results$analysis$quality_comparison
  
  # Create metrics table
  metrics_table <- data.frame(
    Metric = c(
      "Processing Time (seconds)",
      "Success Rate (%)",
      "Similarity Score",
      "Spatial Score", 
      "Composite Score"
    ),
    Baseline = c(
      round(perf$processing_time$baseline_mean, 2),
      round(perf$success_rate$baseline_mean * 100, 1),
      round(qual$similarity_scores$baseline_mean, 3),
      round(qual$spatial_scores$baseline_mean, 3),
      round(qual$composite_scores$baseline_mean, 3)
    ),
    Optimized = c(
      round(perf$processing_time$optimized_mean, 2),
      round(perf$success_rate$optimized_mean * 100, 1),
      round(qual$similarity_scores$optimized_mean, 3),
      round(qual$spatial_scores$optimized_mean, 3),
      round(qual$composite_scores$optimized_mean, 3)
    ),
    Improvement = c(
      paste(round(perf$processing_time$improvement_percent, 1), "%"),
      paste(round(perf$success_rate$improvement_percent, 1), "%"),
      paste(round(qual$similarity_scores$improvement_percent, 1), "%"),
      paste(round(qual$spatial_scores$improvement_percent, 1), "%"),
      paste(round(qual$composite_scores$improvement_percent, 1), "%")
    ),
    stringsAsFactors = FALSE
  )
  
  metrics_table
}

#' Print performance comparison summary
#'
#' @param validation_results Validation results
#' @return No return value, called to print the summary
#' @export
print_performance_summary <- function(validation_results) {
  
  cat("\n=== PERFORMANCE COMPARISON SUMMARY ===\n")
  
  # Overall assessment
  assessment <- validation_results$analysis$improvement_assessment$overall_assessment
  cat("Overall Assessment:", toupper(gsub("_", " ", assessment)), "\n\n")
  
  # Key improvements
  perf <- validation_results$analysis$performance_comparison
  qual <- validation_results$analysis$quality_comparison
  
  cat("Key Improvements:\n")
  cat("  Processing Speed:", round(perf$processing_time$improvement_percent, 1), "% faster\n")
  cat("  Success Rate:", round(perf$success_rate$improvement_percent, 1), "% better\n")
  cat("  Similarity Quality:", round(qual$similarity_scores$improvement_percent, 1), "% better\n")
  cat("  Overall Quality:", round(qual$composite_scores$improvement_percent, 1), "% better\n")
  
  # Statistical significance
  sig_tests <- validation_results$analysis$significance_tests
  significant_count <- sum(sapply(sig_tests, function(test) {
    !is.null(test) && test$p.value < 0.05
  }))
  
  cat("\nStatistical Significance:\n")
  cat("  ", significant_count, "out of", length(sig_tests), "tests significant (p < 0.05)\n")
  
  # Recommendations
  if (!is.null(validation_results$report$recommendations)) {
    cat("\nRecommendations:\n")
    for (rec in validation_results$report$recommendations[1:3]) {  # Show first 3
      cat("  -", rec, "\n")
    }
  }
  
  cat("\n")
}

#' Export validation results to CSV
#'
#' @param validation_results Validation results
#' @param output_dir Directory to save CSV files, created if needed
#'
#' @return No return value, called to write the CSV files
#' @export
export_validation_results_csv <- function(validation_results, output_dir) {
  
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # Export performance metrics table
  metrics_table <- create_performance_metrics_table(validation_results)
  write.csv(metrics_table, 
           file.path(output_dir, "performance_metrics.csv"), 
           row.names = FALSE)
  
  # Export detailed results
  baseline_metrics <- validation_results$analysis$baseline_metrics
  optimized_metrics <- validation_results$analysis$optimized_metrics
  
  detailed_results <- data.frame(
    iteration = seq_along(baseline_metrics$processing_times),
    baseline_time = baseline_metrics$processing_times,
    optimized_time = optimized_metrics$processing_times,
    baseline_success = baseline_metrics$success_rates,
    optimized_success = optimized_metrics$success_rates,
    baseline_similarity = baseline_metrics$mean_similarity_scores,
    optimized_similarity = optimized_metrics$mean_similarity_scores,
    baseline_composite = baseline_metrics$mean_composite_scores,
    optimized_composite = optimized_metrics$mean_composite_scores
  )
  
  write.csv(detailed_results,
           file.path(output_dir, "detailed_results.csv"),
           row.names = FALSE)
  
  # Export visualization data
  viz_data <- create_performance_visualization_data(validation_results)
  
  write.csv(viz_data$comparison_data,
           file.path(output_dir, "comparison_data.csv"),
           row.names = FALSE)
  
  write.csv(viz_data$improvement_data,
           file.path(output_dir, "improvement_data.csv"),
           row.names = FALSE)
  
  inform("Validation results exported to CSV files in:", output_dir, "\n")
}