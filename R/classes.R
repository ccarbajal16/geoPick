# S3 Classes and Methods for Alternative Sites Optimization
# ============================================================================

# Site Data Class
# ============================================================================

#' Create site data object
#'
#' @param coordinates Data frame with x, y coordinates
#' @param environmental_values Data frame with environmental variable values
#' @param metadata List with additional metadata (crs, buffer_distance, etc.)
#'
#' @return site_data object
#' @examples
#' create_site_data(
#'   coordinates = data.frame(x = c(100, 200), y = c(150, 250)),
#'   environmental_values = data.frame(temp = c(15, 18), precip = c(790, 820))
#' )
#' @export
create_site_data <- function(coordinates, environmental_values, metadata = list()) {
  # Validate inputs
  if (!is.data.frame(coordinates) || !all(c("x", "y") %in% names(coordinates))) {
    stop("coordinates must be a data frame with 'x' and 'y' columns")
  }
  
  if (!is.data.frame(environmental_values)) {
    stop("environmental_values must be a data frame")
  }
  
  if (nrow(coordinates) != nrow(environmental_values)) {
    stop("coordinates and environmental_values must have the same number of rows")
  }
  
  # Create site_data object
  site_data <- list(
    coordinates = coordinates,
    environmental_values = environmental_values,
    metadata = metadata
  )
  
  class(site_data) <- "site_data"
  return(site_data)
}

#' Print method for site_data objects
#'
#' @param x site_data object
#' @param ... Additional arguments
#'
#' @return No return value, called to print a summary
#' @export
print.site_data <- function(x, ...) {
  cat("Site Data Object\n")
  cat("================\n")
  cat("Number of sites:", nrow(x$coordinates), "\n")
  cat("Environmental variables:", ncol(x$environmental_values), "\n")
  cat("Variable names:", paste(names(x$environmental_values), collapse = ", "), "\n")
  
  if (length(x$metadata) > 0) {
    cat("Metadata:\n")
    for (name in names(x$metadata)) {
      cat("  ", name, ":", x$metadata[[name]], "\n")
    }
  }
}

#' Summary method for site_data objects
#'
#' @param object site_data object
#' @param ... Additional arguments
#'
#' @return No return value, called to print a summary
#' @export
summary.site_data <- function(object, ...) {
  cat("Site Data Summary\n")
  cat("=================\n")
  cat("Coordinates:\n")
  print(summary(object$coordinates))
  cat("\nEnvironmental Variables:\n")
  print(summary(object$environmental_values))
}

# Selection Results Class
# ============================================================================

#' Create selection results object
#'
#' @param alternative_sites Data frame with selected alternative sites
#' @param quality_metrics List with quality assessment metrics
#' @param diagnostics List with diagnostic information
#' @param processing_info List with processing time and resource usage
#'
#' @return selection_results object
#' @export
create_selection_results <- function(alternative_sites, quality_metrics, diagnostics, processing_info) {
  # Validate inputs
  if (!is.data.frame(alternative_sites)) {
    stop("alternative_sites must be a data frame")
  }
  
  required_cols <- c("x", "y", "similarity_score", "composite_score")
  if (!all(required_cols %in% names(alternative_sites))) {
    stop(paste("alternative_sites must contain columns:", paste(required_cols, collapse = ", ")))
  }
  
  # Create selection_results object
  results <- list(
    alternative_sites = alternative_sites,
    quality_metrics = quality_metrics,
    diagnostics = diagnostics,
    processing_info = processing_info
  )
  
  class(results) <- "selection_results"
  return(results)
}

#' Print method for selection_results objects
#'
#' @param x selection_results object
#' @param ... Additional arguments
#'
#' @return No return value, called to print a summary
#' @export
print.selection_results <- function(x, ...) {
  cat("Alternative Sites Selection Results\n")
  cat("===================================\n")
  cat("Alternative sites found:", nrow(x$alternative_sites), "\n")
  
  if (!is.null(x$quality_metrics$success_rate)) {
    cat("Success rate:", round(x$quality_metrics$success_rate * 100, 1), "%\n")
  }
  
  if (!is.null(x$quality_metrics$similarity_stats)) {
    cat("Mean similarity score:", round(x$quality_metrics$similarity_stats$mean, 3), "\n")
  }
  
  if (!is.null(x$processing_info$processing_time)) {
    cat("Processing time:", round(x$processing_info$processing_time, 2), "seconds\n")
  }
}

#' Summary method for selection_results objects
#'
#' @param object selection_results object
#' @param ... Additional arguments
#'
#' @return No return value, called to print a summary
#' @export
summary.selection_results <- function(object, ...) {
  cat("Selection Results Summary\n")
  cat("=========================\n")
  
  cat("Alternative Sites:\n")
  print(summary(object$alternative_sites))
  
  cat("\nQuality Metrics:\n")
  if (!is.null(object$quality_metrics)) {
    str(object$quality_metrics, max.level = 2)
  }
  
  cat("\nDiagnostics:\n")
  if (!is.null(object$diagnostics)) {
    str(object$diagnostics, max.level = 2)
  }
}

# Configuration Class
# ============================================================================



#' Print method for optimization_config objects
#'
#' @param x optimization_config object
#' @param ... Additional arguments
#'
#' @return No return value, called to print a summary
#' @export
print.optimization_config <- function(x, ...) {
  cat("Optimization Configuration\n")
  cat("==========================\n")
  
  cat("Similarity:\n")
  cat("  Method:", x$similarity$method, "\n")
  cat("  Threshold:", x$similarity$threshold, "\n")
  cat("  Normalization:", x$similarity$normalization_method, "\n")
  
  cat("Spatial:\n")
  cat("  Algorithm:", x$spatial$optimization_method, "\n")
  cat("  Min distance:", x$spatial$min_distance, "\n")
  cat("  Max iterations:", x$spatial$max_iterations, "\n")
  
  cat("Selection:\n")
  cat("  Strategy:", x$selection$selection_strategy, "\n")
  cat("  Criteria weights:", paste(names(x$selection$criteria_weights), 
                                   round(x$selection$criteria_weights, 2), 
                                   sep = "=", collapse = ", "), "\n")
  
  cat("Performance:\n")
  cat("  Parallel processing:", x$performance$parallel_processing, "\n")
  cat("  Progress tracking:", x$performance$progress_tracking, "\n")
}

#' Validate optimization configuration
#'
#' @param config optimization_config object
#'
#' @return TRUE if valid, throws error if invalid
#' @export
validate.optimization_config <- function(config) {
  if (!inherits(config, "optimization_config")) {
    stop("Object must be of class 'optimization_config'")
  }
  
  # Validate similarity configuration
  valid_methods <- c("mahalanobis", "euclidean", "gower")
  if (!config$similarity$method %in% valid_methods) {
    stop("similarity$method must be one of: ", paste(valid_methods, collapse = ", "))
  }
  
  if (config$similarity$threshold < 0 || config$similarity$threshold > 1) {
    stop("similarity$threshold must be between 0 and 1")
  }
  
  # Validate spatial configuration
  valid_spatial_methods <- c("simulated_annealing", "genetic", "random")
  if (!config$spatial$optimization_method %in% valid_spatial_methods) {
    stop("spatial$optimization_method must be one of: ", paste(valid_spatial_methods, collapse = ", "))
  }
  
  if (config$spatial$min_distance < 0) {
    stop("spatial$min_distance must be non-negative")
  }
  
  # Validate selection configuration
  if (abs(sum(config$selection$criteria_weights) - 1.0) > 1e-6) {
    stop("selection$criteria_weights must sum to 1.0")
  }
  
  return(TRUE)
}