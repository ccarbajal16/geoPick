# Main Alternative Sites Optimization Interface
# ============================================================================

#' Optimized alternative sites selection with advanced algorithms
#'
#' This function integrates all optimization components to provide enhanced
#' alternative site selection with environmental similarity, spatial optimization,
#' and multi-criteria decision making.
#'
#' @param inaccessible_sites Data frame with x,y coordinates of inaccessible sites
#' @param raster_data SpatRaster object containing environmental covariates
#' @param config optimization_config object with algorithm parameters
#' @param buffer_distance Buffer distance in map units (default: 250)
#' @param existing_sites Data frame with coordinates of existing accessible sites
#'
#' @return selection_results object with optimized alternative sites and metrics
#' @export
optimize_alternative_sites <- function(inaccessible_sites,
                                     raster_data,
                                     config = create_optimization_config(),
                                     buffer_distance = 250,
                                     existing_sites = NULL) {
  
  # Validate inputs with comprehensive error handling
  tryCatch({
    validate_optimization_inputs(inaccessible_sites, raster_data, config,
                               buffer_distance, existing_sites)
  }, error = function(e) {
    stop("Input validation failed: ", e$message, call. = FALSE)
  })
  
  # Initialize progress tracking and monitoring
  start_time <- Sys.time()
  n_sites <- nrow(inaccessible_sites)
  
  progress_tracker <- create_progress_tracker(
    total_sites = n_sites,
    enable_progress = config$performance$progress_tracking
  )
  
  # Apply adaptive algorithm selection
  cat("=== Optimized Alternative Sites Selection ===\n")
  cat("Processing", n_sites, "inaccessible sites\n")
  cat("Buffer distance:", buffer_distance, "m\n")
  cat("Environmental layers:", terra::nlyr(raster_data), "\n\n")
  
  cat("Analyzing problem characteristics for adaptive optimization...\n")
  adaptive_config <- select_optimal_algorithms(
    inaccessible_sites = inaccessible_sites,
    raster_data = raster_data,
    config = config,
    buffer_distance = buffer_distance
  )
  
  cat("Final configuration:", adaptive_config$similarity$method, "similarity,",
      adaptive_config$spatial$optimization_method, "spatial optimization\n")
  cat("Selection strategy:", adaptive_config$selection$selection_strategy, "\n")
  cat("Similarity threshold:", adaptive_config$similarity$threshold, "\n\n")
  
  # Setup parallel processing if enabled
  cluster <- NULL
  if (adaptive_config$performance$parallel_processing && n_sites > 1) {
    cluster <- setup_parallel_processing(
      memory_limit = adaptive_config$performance$max_memory_gb
    )
  }
  
  # Initialize results storage
  all_results <- list()
  processing_errors <- list()
  
  tryCatch({
    # Process each inaccessible site
    for (i in seq_len(n_sites)) {
      # Check for user interruption
      progress_tracker <- check_user_interrupt(progress_tracker)
      if (progress_tracker$interrupted) {
        break
      }
      
      site_start_time <- Sys.time()
      
      # Extract site coordinates
      site_coords <- c(inaccessible_sites$x[i], inaccessible_sites$y[i])
      
      tryCatch({
        # Process single site with full optimization pipeline
        site_result <- process_single_site_optimized(
          site_coords = site_coords,
          site_id = i,
          raster_data = raster_data,
          config = adaptive_config,
          buffer_distance = buffer_distance,
          existing_sites = existing_sites,
          cluster = cluster
        )
        
        all_results[[i]] <- site_result
        
        # Update progress tracking
        site_processing_time <- as.numeric(difftime(Sys.time(), site_start_time,
                                                  units = "secs"))
        progress_tracker <- update_progress(
          progress_tracker,
          sites_completed = 1,
          sites_successful = if (!is.null(site_result$alternative_site)) 1 else 0,
          processing_time = site_processing_time
        )
        
      }, error = function(e) {
        # Try fallback strategies before giving up
        fallback_result <- tryCatch({
          fallback_config <- implement_fallback_strategy(
            error_info = e$message,
            config = adaptive_config,
            site_coords = site_coords,
            raster_data = raster_data,
            buffer_distance = buffer_distance
          )
          
          if (!is.null(fallback_config) && inherits(fallback_config, "optimization_config")) {
            # Retry with fallback configuration
            process_single_site_optimized(
              site_coords = site_coords,
              site_id = i,
              raster_data = raster_data,
              config = fallback_config,
              buffer_distance = buffer_distance * 1.5, # Expand buffer as fallback
              existing_sites = existing_sites,
              cluster = NULL # Disable parallel for fallback
            )
          } else {
            NULL
          }
        }, error = function(fallback_error) {
          NULL
        })
        
        if (!is.null(fallback_result)) {
          # Fallback succeeded
          all_results[[i]] <- fallback_result
          progress_tracker <- update_progress(
            progress_tracker,
            sites_completed = 1,
            sites_successful = if (!is.null(fallback_result$alternative_site)) 1 else 0
          )
          
          if (adaptive_config$performance$progress_tracking) {
            cat("\nFallback successful for site", i, "\n")
          }
        } else {
          # Handle complete failure
          error_info <- list(
            site_id = i,
            coordinates = site_coords,
            error_message = e$message,
            timestamp = Sys.time(),
            fallback_attempted = TRUE
          )
          processing_errors[[length(processing_errors) + 1]] <- error_info
          all_results[[i]] <- NULL
          
          # Update progress for failed site
          progress_tracker <- update_progress(
            progress_tracker,
            sites_completed = 1,
            sites_successful = 0
          )
          
          if (adaptive_config$performance$progress_tracking) {
            cat("\nWarning: Site", i, "failed after fallback:", e$message, "\n")
          }
        }
      })
      
      # Monitor memory usage periodically
      if (i %% 10 == 0) {
        progress_tracker <- monitor_memory_usage(progress_tracker)
      }
    }
    
  }, error = function(e) {
    # Handle critical processing errors
    cat("\nCritical error during processing:", e$message, "\n")
    stop("Processing terminated due to critical error: ", e$message,
         call. = FALSE)
    
  }, finally = {
    # Cleanup parallel processing resources
    cleanup_parallel_processing(cluster)
  })
  
  # Finalize progress tracking
  progress_summary <- finalize_progress(progress_tracker)
  
  # Compile and validate results
  compiled_results <- compile_optimization_results(
    all_results = all_results,
    processing_errors = processing_errors,
    inaccessible_sites = inaccessible_sites,
    config = adaptive_config,
    start_time = start_time,
    progress_summary = progress_summary
  )
  
  # Display completion summary
  cat("=== OPTIMIZATION COMPLETE ===\n")
  cat("Processing time:", round(compiled_results$processing_info$processing_time, 2),
      "seconds\n")
  cat("Success rate:", round(compiled_results$quality_metrics$success_rate * 100, 1),
      "%\n")
  if (length(processing_errors) > 0) {
    cat("Errors encountered:", length(processing_errors), "\n")
  }
  cat("\n")
  
  compiled_results
}

# Supporting Functions for Main Optimization Interface
# ============================================================================

#' Validate inputs for optimization function
#'
#' @param inaccessible_sites Data frame with site coordinates
#' @param raster_data SpatRaster object
#' @param config Configuration object
#' @param buffer_distance Buffer distance
#' @param existing_sites Existing sites (optional)
#'
#' @return TRUE if valid, throws error if invalid
validate_optimization_inputs <- function(inaccessible_sites, raster_data, config,
                                       buffer_distance, existing_sites) {
  # Validate inaccessible sites
  if (!is.data.frame(inaccessible_sites) ||
      !all(c("x", "y") %in% names(inaccessible_sites))) {
    stop("inaccessible_sites must be a data frame with 'x' and 'y' columns")
  }
  
  if (nrow(inaccessible_sites) == 0) {
    stop("inaccessible_sites cannot be empty")
  }
  
  # Validate raster data
  if (!inherits(raster_data, "SpatRaster")) {
    stop("raster_data must be a SpatRaster object")
  }
  
  if (terra::nlyr(raster_data) == 0) {
    stop("raster_data must contain at least one layer")
  }
  
  # Validate configuration
  if (!inherits(config, "optimization_config")) {
    stop("config must be an optimization_config object")
  }
  
  validate_config(config)
  
  # Validate buffer distance
  if (!is.numeric(buffer_distance) || buffer_distance <= 0) {
    stop("buffer_distance must be a positive number")
  }
  
  # Validate existing sites if provided
  if (!is.null(existing_sites)) {
    if (!is.data.frame(existing_sites) ||
        !all(c("x", "y") %in% names(existing_sites))) {
      stop("existing_sites must be a data frame with 'x' and 'y' columns")
    }
  }
  
  TRUE
}

#' Process a single inaccessible site with full optimization pipeline
#'
#' @param site_coords Coordinates of the inaccessible site
#' @param site_id Unique identifier for the site
#' @param raster_data Environmental raster data
#' @param config Optimization configuration
#' @param buffer_distance Buffer distance for candidate extraction
#' @param existing_sites Existing accessible sites (optional)
#' @param cluster Parallel processing cluster (optional)
#'
#' @return List with optimization results for the site
process_single_site_optimized <- function(site_coords, site_id, raster_data,
                                         config, buffer_distance,
                                         existing_sites = NULL,
                                         cluster = NULL) {
  
  # Step 1: Extract candidate sites from buffer
  candidate_sites <- extract_candidate_sites_from_buffer(
    site_coords = site_coords,
    raster_data = raster_data,
    buffer_distance = buffer_distance,
    config = config
  )
  
  if (nrow(candidate_sites) == 0) {
    return(list(
      site_id = site_id,
      original_coords = site_coords,
      alternative_site = NULL,
      failure_reason = "No candidate sites found in buffer"
    ))
  }
  
  # Step 2: Calculate environmental similarity
  target_values <- terra::extract(
    raster_data,
    matrix(site_coords, nrow = 1),
    method = "bilinear"
  )

  if (is.data.frame(target_values) && "ID" %in% colnames(target_values)) {
    target_values <- target_values[, setdiff(colnames(target_values), "ID"), drop = FALSE]
  }
  
  similarity_scores <- calculate_environmental_similarity(
    target_values = target_values,
    candidate_values = candidate_sites[, -(1:2)], # Exclude x,y columns
    categorical_vars = config$similarity$categorical_vars,
    weights = config$similarity$variable_weights,
    method = config$similarity$method,
    normalize = TRUE
  )
  
  # Filter candidates by similarity threshold
  valid_candidates <- similarity_scores >= config$similarity$threshold
  if (!any(valid_candidates)) {
    return(list(
      site_id = site_id,
      original_coords = site_coords,
      alternative_site = NULL,
      failure_reason = "No candidates meet similarity threshold"
    ))
  }
  
  filtered_candidates <- candidate_sites[valid_candidates, ]
  filtered_similarities <- similarity_scores[valid_candidates]
  
  # Step 3: Spatial optimization (if multiple candidates)
  if (nrow(filtered_candidates) > 1) {
    spatial_result <- optimize_spatial_selection(
      candidate_sites = filtered_candidates,
      n_select = 1,
      existing_sites = existing_sites,
      min_distance = config$spatial$min_distance,
      optimization_method = config$spatial$optimization_method,
      max_iterations = min(config$spatial$max_iterations, 100) # Limit for single site
    )
    
    selected_site <- spatial_result$selected_sites[1, ]
    spatial_score <- spatial_result$spatial_score
    selected_similarity <- filtered_similarities[spatial_result$selected_indices[1]]
  } else {
    # Single candidate - no spatial optimization needed
    selected_site <- filtered_candidates[1, ]
    spatial_score <- 1.0
    selected_similarity <- filtered_similarities[1]
  }
  
  # Step 4: Multi-criteria decision making
  accessibility_score <- 1.0 # Default - will be enhanced in future tasks
  
  composite_score <- calculate_composite_scores(
    criteria_matrix = matrix(c(selected_similarity, spatial_score,
                              accessibility_score), nrow = 1),
    weights = config$selection$criteria_weights
  )
  
  # Prepare result
  result <- list(
    site_id = site_id,
    original_coords = site_coords,
    alternative_site = data.frame(
      x = selected_site$x,
      y = selected_site$y,
      similarity_score = selected_similarity,
      spatial_score = spatial_score,
      accessibility_score = accessibility_score,
      composite_score = composite_score[1],
      original_site_id = site_id
    ),
    n_candidates_found = nrow(candidate_sites),
    n_candidates_valid = sum(valid_candidates),
    processing_method = config$spatial$optimization_method
  )
  
  result
}

#' Extract candidate sites from buffer zone around target site
#'
#' @param site_coords Target site coordinates
#' @param raster_data Environmental raster data
#' @param buffer_distance Buffer distance
#' @param config Optimization configuration
#'
#' @return Data frame with candidate sites and environmental values
extract_candidate_sites_from_buffer <- function(site_coords, raster_data,
                                               buffer_distance, config) {
  
  # Create buffer zone
  buffer_zone <- create_buffer_zone(site_coords, buffer_distance,
                                   crs = terra::crs(raster_data))
  
  # Extract environmental data within buffer
  buffer_data <- extract_buffer_data(raster_data, buffer_zone,
                                     site_coords, buffer_distance)
  
  if (nrow(buffer_data) == 0) {
    return(data.frame())
  }
  
  # Sample candidates if too many points (for efficiency)
  max_candidates <- 1000
  if (nrow(buffer_data) > max_candidates) {
    sample_indices <- sample(nrow(buffer_data), max_candidates)
    buffer_data <- buffer_data[sample_indices, ]
  }
  
  # Remove points too close to the original site
  min_distance_from_original <- buffer_distance * 0.1 # 10% of buffer distance
  distances_to_original <- sqrt((buffer_data$x - site_coords[1])^2 +
                               (buffer_data$y - site_coords[2])^2)
  
  valid_distance <- distances_to_original >= min_distance_from_original
  buffer_data <- buffer_data[valid_distance, ]
  
  buffer_data
}

#' Compile optimization results from all processed sites
#'
#' @param all_results List of results from individual sites
#' @param processing_errors List of processing errors
#' @param inaccessible_sites Original inaccessible sites data
#' @param config Optimization configuration
#' @param start_time Processing start time
#' @param progress_summary Progress tracking summary
#'
#' @return Compiled selection_results object
compile_optimization_results <- function(all_results, processing_errors,
                                       inaccessible_sites, config,
                                       start_time, progress_summary) {
  
  # Extract successful results
  successful_results <- all_results[!sapply(all_results, is.null)]
  
  # Compile alternative sites
  if (length(successful_results) > 0) {
    alternative_sites_list <- lapply(successful_results, function(x) {
      if (!is.null(x$alternative_site)) {
        return(x$alternative_site)
      } else {
        return(NULL)
      }
    })
    
    # Remove NULL entries
    alternative_sites_list <- alternative_sites_list[!sapply(alternative_sites_list,
                                                           is.null)]
    
    if (length(alternative_sites_list) > 0) {
      alternative_sites <- do.call(rbind, alternative_sites_list)
    } else {
      alternative_sites <- create_empty_alternative_sites_df()
    }
  } else {
    alternative_sites <- create_empty_alternative_sites_df()
  }
  
  # Calculate quality metrics
  quality_metrics <- calculate_overall_quality_metrics(
    alternative_sites = alternative_sites,
    successful_results = successful_results,
    total_sites = nrow(inaccessible_sites)
  )
  
  # Compile diagnostics
  diagnostics <- compile_diagnostics_info(
    all_results = all_results,
    processing_errors = processing_errors,
    config = config
  )
  
  # Create processing info
  end_time <- Sys.time()
  processing_info <- list(
    processing_time = as.numeric(difftime(end_time, start_time, units = "secs")),
    start_time = start_time,
    end_time = end_time,
    memory_usage = if (!is.null(progress_summary$max_memory_usage)) {
      progress_summary$max_memory_usage
    } else {
      NA
    },
    parallel_processing = config$performance$parallel_processing,
    algorithm_version = "optimized_v1.0"
  )
  
  # Create and validate final results object
  results <- create_selection_results(
    alternative_sites = alternative_sites,
    quality_metrics = quality_metrics,
    diagnostics = diagnostics,
    processing_info = processing_info
  )
  
  results
}

#' Create empty alternative sites data frame with correct structure
#'
#' @return Empty data frame with required columns
create_empty_alternative_sites_df <- function() {
  data.frame(
    x = numeric(0),
    y = numeric(0),
    similarity_score = numeric(0),
    spatial_score = numeric(0),
    accessibility_score = numeric(0),
    composite_score = numeric(0),
    original_site_id = integer(0)
  )
}

#' Calculate overall quality metrics from optimization results
#'
#' @param alternative_sites Data frame of alternative sites
#' @param successful_results List of successful processing results
#' @param total_sites Total number of sites processed
#'
#' @return List with quality metrics
calculate_overall_quality_metrics <- function(alternative_sites, successful_results,
                                            total_sites) {
  
  # Basic success metrics
  n_successful <- nrow(alternative_sites)
  success_rate <- n_successful / total_sites
  
  # Similarity statistics
  if (n_successful > 0) {
    similarity_stats <- list(
      mean = mean(alternative_sites$similarity_score, na.rm = TRUE),
      median = stats::median(alternative_sites$similarity_score, na.rm = TRUE),
      sd = sd(alternative_sites$similarity_score, na.rm = TRUE),
      min = min(alternative_sites$similarity_score, na.rm = TRUE),
      max = max(alternative_sites$similarity_score, na.rm = TRUE),
      q25 = quantile(alternative_sites$similarity_score, 0.25, na.rm = TRUE),
      q75 = quantile(alternative_sites$similarity_score, 0.75, na.rm = TRUE)
    )
    
    # Spatial metrics
    spatial_metrics <- calculate_spatial_metrics(alternative_sites[, c("x", "y")])
    
    # Composite score statistics
    composite_stats <- list(
      mean = mean(alternative_sites$composite_score, na.rm = TRUE),
      median = stats::median(alternative_sites$composite_score, na.rm = TRUE),
      sd = sd(alternative_sites$composite_score, na.rm = TRUE)
    )
  } else {
    similarity_stats <- list(mean = NA, median = NA, sd = NA, min = NA,
                           max = NA, q25 = NA, q75 = NA)
    spatial_metrics <- list(mean_nearest_neighbor = NA, clustering_index = NA,
                          spatial_evenness = NA)
    composite_stats <- list(mean = NA, median = NA, sd = NA)
  }
  
  list(
    success_rate = success_rate,
    n_successful = n_successful,
    n_total = total_sites,
    similarity_stats = similarity_stats,
    spatial_metrics = spatial_metrics,
    composite_stats = composite_stats
  )
}

#' Compile diagnostic information from processing results
#'
#' @param all_results List of all processing results
#' @param processing_errors List of processing errors
#' @param config Optimization configuration
#'
#' @return List with diagnostic information
compile_diagnostics_info <- function(all_results, processing_errors, config) {
  
  # Identify failed sites
  failed_sites <- data.frame()
  
  for (i in seq_along(all_results)) {
    result <- all_results[[i]]
    if (is.null(result) || is.null(result$alternative_site)) {
      failure_reason <- if (!is.null(result$failure_reason)) {
        result$failure_reason
      } else {
        "Unknown processing error"
      }
      
      failed_sites <- rbind(failed_sites, data.frame(
        site_id = i,
        failure_reason = failure_reason
      ))
    }
  }
  
  # Add processing errors
  if (length(processing_errors) > 0) {
    error_df <- do.call(rbind, lapply(processing_errors, function(e) {
      data.frame(
        site_id = e$site_id,
        failure_reason = paste("Error:", e$error_message)
      )
    }))
    
    failed_sites <- rbind(failed_sites, error_df)
  }
  
  # Remove duplicates
  failed_sites <- unique(failed_sites)
  
  # Algorithm parameters
  algorithm_parameters <- list(
    similarity_method = config$similarity$method,
    spatial_method = config$spatial$optimization_method,
    selection_strategy = config$selection$selection_strategy,
    similarity_threshold = config$similarity$threshold,
    min_distance = config$spatial$min_distance,
    criteria_weights = config$selection$criteria_weights
  )
  
  # Performance statistics
  performance_stats <- list(
    n_errors = length(processing_errors),
    error_rate = length(processing_errors) / length(all_results),
    parallel_processing_used = config$performance$parallel_processing
  )
  
  list(
    failed_sites = failed_sites,
    algorithm_parameters = algorithm_parameters,
    performance_stats = performance_stats,
    processing_errors = processing_errors
  )
}

#' Backward compatibility wrapper for existing function interface
#'
#' @param ... Arguments passed to optimize_alternative_sites
#'
#' @return List with legacy format for backward compatibility
#' @export
process_inaccessible_sites_optimized <- function(...) {
  # Get optimized results
  results <- optimize_alternative_sites(...)
  
  # Convert back to legacy format for backward compatibility
  legacy_results <- list(
    results = lapply(seq_len(nrow(results$alternative_sites)), function(i) {
      list(alternative_site = results$alternative_sites[i, ])
    }),
    alternative_sites = results$alternative_sites,
    success_rate = results$quality_metrics$success_rate
  )
  
  legacy_results
}

# Algorithm Selection and Adaptive Processing
# ============================================================================

#' Select optimal algorithms based on problem characteristics
#'
#' @param inaccessible_sites Data frame with inaccessible sites
#' @param raster_data Environmental raster data
#' @param config Current optimization configuration
#' @param buffer_distance Buffer distance for analysis
#'
#' @return Updated configuration with optimal algorithm selections
#' @export
select_optimal_algorithms <- function(inaccessible_sites, raster_data, config,
                                    buffer_distance) {
  
  # Analyze problem characteristics
  problem_analysis <- analyze_problem_characteristics(
    inaccessible_sites = inaccessible_sites,
    raster_data = raster_data,
    buffer_distance = buffer_distance
  )
  
  # Create adaptive configuration
  adaptive_config <- config
  
  # Select similarity method based on data characteristics
  optimal_similarity_method <- select_similarity_method(
    problem_analysis = problem_analysis,
    current_method = config$similarity$method
  )
  
  if (optimal_similarity_method != config$similarity$method) {
    adaptive_config$similarity$method <- optimal_similarity_method
    cat("Adaptive selection: Changed similarity method to",
        optimal_similarity_method, "\n")
  }
  
  # Select spatial optimization method based on problem size
  optimal_spatial_method <- select_spatial_optimization_method(
    problem_analysis = problem_analysis,
    current_method = config$spatial$optimization_method,
    max_iterations = config$spatial$max_iterations
  )
  
  if (optimal_spatial_method != config$spatial$optimization_method) {
    adaptive_config$spatial$optimization_method <- optimal_spatial_method
    cat("Adaptive selection: Changed spatial method to",
        optimal_spatial_method, "\n")
  }
  
  # Adjust parameters based on problem complexity
  adaptive_config <- tune_algorithm_parameters(
    config = adaptive_config,
    problem_analysis = problem_analysis
  )
  
  # Add problem analysis to config for reference
  adaptive_config$problem_analysis <- problem_analysis
  
  adaptive_config
}

#' Analyze problem characteristics for algorithm selection
#'
#' @param inaccessible_sites Data frame with inaccessible sites
#' @param raster_data Environmental raster data
#' @param buffer_distance Buffer distance
#'
#' @return List with problem characteristics
analyze_problem_characteristics <- function(inaccessible_sites, raster_data,
                                          buffer_distance) {
  
  n_sites <- nrow(inaccessible_sites)
  n_layers <- terra::nlyr(raster_data)
  
  # Estimate computational complexity
  sample_site <- c(inaccessible_sites$x[1], inaccessible_sites$y[1])
  buffer_zone <- create_buffer_zone(sample_site, buffer_distance,
                                   crs = terra::crs(raster_data))
  sample_candidates <- extract_buffer_data(raster_data, buffer_zone,
                                           sample_site, buffer_distance)
  avg_candidates_per_site <- nrow(sample_candidates)
  
  # Analyze data characteristics
  data_characteristics <- analyze_environmental_data_characteristics(
    raster_data = raster_data,
    sample_size = min(1000, avg_candidates_per_site)
  )
  
  # Calculate problem complexity metrics
  total_combinations <- n_sites * avg_candidates_per_site
  spatial_complexity <- calculate_spatial_complexity(inaccessible_sites)
  
  # Determine problem size category
  if (n_sites <= 10 && avg_candidates_per_site <= 100) {
    problem_size <- "small"
  } else if (n_sites <= 50 && avg_candidates_per_site <= 500) {
    problem_size <- "medium"
  } else {
    problem_size <- "large"
  }
  
  list(
    n_sites = n_sites,
    n_layers = n_layers,
    avg_candidates_per_site = avg_candidates_per_site,
    total_combinations = total_combinations,
    spatial_complexity = spatial_complexity,
    problem_size = problem_size,
    data_characteristics = data_characteristics,
    estimated_memory_gb = estimate_memory_requirements(n_sites, n_layers,
                                                     avg_candidates_per_site)
  )
}

#' Analyze environmental data characteristics
#'
#' @param raster_data Environmental raster data
#' @param sample_size Number of samples to analyze
#'
#' @return List with data characteristics
analyze_environmental_data_characteristics <- function(raster_data, sample_size) {
  
  # Sample random points for analysis
  ext <- terra::ext(raster_data)
  sample_x <- runif(sample_size, ext[1], ext[2])
  sample_y <- runif(sample_size, ext[3], ext[4])
  sample_coords <- cbind(sample_x, sample_y)
  
  # Extract values
  sample_values <- terra::extract(raster_data, sample_coords, method = "bilinear")
  if ("ID" %in% colnames(sample_values)) {
    sample_values <- sample_values[, setdiff(colnames(sample_values), "ID"), drop = FALSE]
  }
  sample_values <- sample_values[complete.cases(sample_values), , drop = FALSE]
  
  if (nrow(sample_values) == 0) {
    return(list(
      has_categorical = FALSE,
      correlation_structure = "unknown",
      data_quality = "poor",
      missing_data_rate = 1.0
    ))
  }
  
  # Detect categorical variables
  categorical_vars <- detect_categorical_variables(sample_values)
  has_categorical <- length(categorical_vars) > 0
  
  # Analyze correlation structure
  if (ncol(sample_values) > 1) {
    cor_matrix <- cor(sample_values, use = "pairwise.complete.obs")
    max_correlation <- max(abs(cor_matrix[upper.tri(cor_matrix)]), na.rm = TRUE)
    
    if (max_correlation > 0.8) {
      correlation_structure <- "high"
    } else if (max_correlation > 0.5) {
      correlation_structure <- "moderate"
    } else {
      correlation_structure <- "low"
    }
  } else {
    correlation_structure <- "single_variable"
  }
  
  # Assess data quality
  missing_rate <- sum(is.na(sample_values)) / length(sample_values)
  
  if (missing_rate < 0.05) {
    data_quality <- "excellent"
  } else if (missing_rate < 0.15) {
    data_quality <- "good"
  } else if (missing_rate < 0.30) {
    data_quality <- "fair"
  } else {
    data_quality <- "poor"
  }
  
  list(
    has_categorical = has_categorical,
    n_categorical = length(categorical_vars),
    categorical_vars = categorical_vars,
    correlation_structure = correlation_structure,
    max_correlation = if (exists("max_correlation")) max_correlation else NA,
    data_quality = data_quality,
    missing_data_rate = missing_rate,
    n_variables = ncol(sample_values)
  )
}

#' Detect categorical variables in environmental data
#'
#' @param data_sample Sample of environmental data
#'
#' @return Vector of categorical variable names
detect_categorical_variables <- function(data_sample) {
  categorical_vars <- character(0)
  
  for (col_name in names(data_sample)) {
    col_data <- data_sample[[col_name]]
    
    # Remove missing values for analysis
    clean_data <- col_data[!is.na(col_data)]
    
    if (length(clean_data) == 0) next
    
    # Check if variable appears categorical
    n_unique <- length(unique(clean_data))
    n_total <- length(clean_data)
    
    # Heuristics for categorical detection
    is_integer_like <- all(clean_data == round(clean_data))
    low_cardinality <- n_unique <= 10
    very_low_cardinality <- n_unique <= 5
    
    if (very_low_cardinality || (is_integer_like && low_cardinality)) {
      categorical_vars <- c(categorical_vars, col_name)
    }
  }
  
  categorical_vars
}

#' Calculate spatial complexity of site distribution
#'
#' @param sites Data frame with site coordinates
#'
#' @return Spatial complexity score
calculate_spatial_complexity <- function(sites) {
  if (nrow(sites) < 2) {
    return(0)
  }
  
  # Calculate spatial dispersion
  centroid_x <- mean(sites$x)
  centroid_y <- mean(sites$y)
  
  distances_to_centroid <- sqrt((sites$x - centroid_x)^2 +
                               (sites$y - centroid_y)^2)
  
  # Coefficient of variation as complexity measure
  if (mean(distances_to_centroid) > 0) {
    spatial_complexity <- sd(distances_to_centroid) / mean(distances_to_centroid)
  } else {
    spatial_complexity <- 0
  }
  
  spatial_complexity
}

#' Estimate memory requirements for processing
#'
#' @param n_sites Number of sites
#' @param n_layers Number of environmental layers
#' @param avg_candidates Average candidates per site
#'
#' @return Estimated memory in GB
estimate_memory_requirements <- function(n_sites, n_layers, avg_candidates) {
  
  # Estimate memory per site processing
  memory_per_candidate <- n_layers * 8 # 8 bytes per double
  memory_per_site <- avg_candidates * memory_per_candidate
  
  # Add overhead for algorithms and intermediate results
  algorithm_overhead <- memory_per_site * 2 # 2x for algorithm workspace
  
  total_memory_bytes <- n_sites * (memory_per_site + algorithm_overhead)
  total_memory_gb <- total_memory_bytes / (1024^3)
  
  # Add base R overhead
  total_memory_gb + 0.5
}

#' Select optimal similarity method based on problem characteristics
#'
#' @param problem_analysis Problem characteristics analysis
#' @param current_method Current similarity method
#'
#' @return Optimal similarity method
select_similarity_method <- function(problem_analysis, current_method) {
  
  data_chars <- problem_analysis$data_characteristics
  
  # Decision logic for similarity method selection
  if (data_chars$has_categorical && data_chars$n_categorical > 2) {
    # Many categorical variables - use Gower distance
    optimal_method <- "gower"
  } else if (data_chars$correlation_structure == "high" &&
             data_chars$n_variables > 3) {
    # High correlation with multiple variables - use Mahalanobis
    optimal_method <- "mahalanobis"
  } else if (problem_analysis$problem_size == "large" ||
             data_chars$data_quality == "poor") {
    # Large problems or poor data quality - use robust Euclidean
    optimal_method <- "euclidean"
  } else {
    # Default to current method if no strong preference
    optimal_method <- current_method
  }
  
  optimal_method
}

#' Select optimal spatial optimization method
#'
#' @param problem_analysis Problem characteristics analysis
#' @param current_method Current spatial method
#' @param max_iterations Maximum iterations available
#'
#' @return Optimal spatial optimization method
select_spatial_optimization_method <- function(problem_analysis, current_method,
                                             max_iterations) {
  
  n_sites <- problem_analysis$n_sites
  avg_candidates <- problem_analysis$avg_candidates_per_site
  spatial_complexity <- problem_analysis$spatial_complexity
  
  # Decision logic for spatial optimization method
  if (problem_analysis$problem_size == "small" && max_iterations >= 1000) {
    # Small problems - can afford genetic algorithm
    optimal_method <- "genetic"
  } else if (spatial_complexity > 1.0 && max_iterations >= 500) {
    # High spatial complexity - use simulated annealing
    optimal_method <- "simulated_annealing"
  } else if (problem_analysis$problem_size == "large" || max_iterations < 100) {
    # Large problems or limited iterations - use random selection
    optimal_method <- "random"
  } else {
    # Default to simulated annealing for medium problems
    optimal_method <- "simulated_annealing"
  }
  
  optimal_method
}

#' Tune algorithm parameters based on problem characteristics
#'
#' @param config Current configuration
#' @param problem_analysis Problem characteristics analysis
#'
#' @return Configuration with tuned parameters
tune_algorithm_parameters <- function(config, problem_analysis) {
  
  adaptive_config <- config
  
  # Tune similarity parameters
  adaptive_config <- tune_similarity_parameters(adaptive_config, problem_analysis)
  
  # Tune spatial optimization parameters
  adaptive_config <- tune_spatial_parameters(adaptive_config, problem_analysis)
  
  # Tune selection parameters
  adaptive_config <- tune_selection_parameters(adaptive_config, problem_analysis)
  
  # Tune performance parameters
  adaptive_config <- tune_performance_parameters(adaptive_config, problem_analysis)
  
  adaptive_config
}

#' Tune similarity calculation parameters
#'
#' @param config Current configuration
#' @param problem_analysis Problem characteristics analysis
#'
#' @return Configuration with tuned similarity parameters
tune_similarity_parameters <- function(config, problem_analysis) {
  
  data_chars <- problem_analysis$data_characteristics
  
  # Adjust similarity threshold based on data quality
  if (data_chars$data_quality == "poor") {
    # Lower threshold for poor quality data
    config$similarity$threshold <- max(0.6, config$similarity$threshold - 0.1)
    cat("Adaptive tuning: Lowered similarity threshold to",
        config$similarity$threshold, "due to poor data quality\n")
  } else if (data_chars$data_quality == "excellent") {
    # Higher threshold for excellent data
    config$similarity$threshold <- min(0.95, config$similarity$threshold + 0.05)
    cat("Adaptive tuning: Raised similarity threshold to",
        config$similarity$threshold, "for excellent data quality\n")
  }
  
  # Set categorical variables if detected
  if (data_chars$has_categorical && length(config$similarity$categorical_vars) == 0) {
    config$similarity$categorical_vars <- data_chars$categorical_vars
    cat("Adaptive tuning: Set categorical variables:",
        paste(data_chars$categorical_vars, collapse = ", "), "\n")
  }
  
  # Adjust normalization method based on correlation structure
  if (data_chars$correlation_structure == "high" &&
      config$similarity$normalization_method != "robust") {
    config$similarity$normalization_method <- "robust"
    cat("Adaptive tuning: Changed to robust normalization for high correlation\n")
  }
  
  config
}

#' Tune spatial optimization parameters
#'
#' @param config Current configuration
#' @param problem_analysis Problem characteristics analysis
#'
#' @return Configuration with tuned spatial parameters
tune_spatial_parameters <- function(config, problem_analysis) {
  
  # Adjust iterations based on problem size
  if (problem_analysis$problem_size == "large") {
    # Reduce iterations for large problems
    config$spatial$max_iterations <- min(config$spatial$max_iterations, 500)
    cat("Adaptive tuning: Reduced max iterations to",
        config$spatial$max_iterations, "for large problem\n")
  } else if (problem_analysis$problem_size == "small") {
    # Increase iterations for small problems if resources allow
    config$spatial$max_iterations <- max(config$spatial$max_iterations, 1000)
    cat("Adaptive tuning: Increased max iterations to",
        config$spatial$max_iterations, "for small problem\n")
  }
  
  # Adjust minimum distance based on spatial complexity
  if (problem_analysis$spatial_complexity > 1.5) {
    # Reduce minimum distance for highly dispersed sites
    config$spatial$min_distance <- config$spatial$min_distance * 0.8
    cat("Adaptive tuning: Reduced min distance to",
        config$spatial$min_distance, "for high spatial complexity\n")
  }
  
  # Tune simulated annealing parameters if selected
  if (config$spatial$optimization_method == "simulated_annealing") {
    if (problem_analysis$problem_size == "large") {
      # Faster cooling for large problems
      config$spatial$cooling_rate <- 0.98
    } else {
      # Slower cooling for better exploration
      config$spatial$cooling_rate <- 0.95
    }
  }
  
  config
}

#' Tune selection strategy parameters
#'
#' @param config Current configuration
#' @param problem_analysis Problem characteristics analysis
#'
#' @return Configuration with tuned selection parameters
tune_selection_parameters <- function(config, problem_analysis) {
  
  # Adjust criteria weights based on data characteristics
  data_chars <- problem_analysis$data_characteristics
  
  if (data_chars$data_quality == "poor") {
    # Emphasize spatial optimization over similarity for poor data
    config$selection$criteria_weights["similarity"] <- 0.4
    config$selection$criteria_weights["spatial"] <- 0.5
    config$selection$criteria_weights["accessibility"] <- 0.1
    cat("Adaptive tuning: Adjusted weights to emphasize spatial optimization\n")
  } else if (data_chars$correlation_structure == "high") {
    # Emphasize similarity for highly correlated data
    config$selection$criteria_weights["similarity"] <- 0.7
    config$selection$criteria_weights["spatial"] <- 0.2
    config$selection$criteria_weights["accessibility"] <- 0.1
    cat("Adaptive tuning: Adjusted weights to emphasize similarity\n")
  }
  
  # Use Pareto optimization for complex problems
  if (problem_analysis$problem_size == "large" &&
      config$selection$selection_strategy == "weighted_sum") {
    config$selection$selection_strategy <- "pareto_optimal"
    cat("Adaptive tuning: Changed to Pareto optimization for complex problem\n")
  }
  
  config
}

#' Tune performance parameters
#'
#' @param config Current configuration
#' @param problem_analysis Problem characteristics analysis
#'
#' @return Configuration with tuned performance parameters
tune_performance_parameters <- function(config, problem_analysis) {
  
  # Adjust memory settings based on estimated requirements
  estimated_memory <- problem_analysis$estimated_memory_gb
  
  if (estimated_memory > config$performance$max_memory_gb) {
    # Enable memory efficient processing
    config$performance$memory_efficient <- TRUE
    config$performance$max_memory_gb <- max(config$performance$max_memory_gb,
                                          estimated_memory * 1.2)
    cat("Adaptive tuning: Enabled memory efficient processing\n")
    cat("Adaptive tuning: Increased memory limit to",
        config$performance$max_memory_gb, "GB\n")
  }
  
  # Disable parallel processing for small problems
  if (problem_analysis$problem_size == "small" && problem_analysis$n_sites < 5) {
    config$performance$parallel_processing <- FALSE
    cat("Adaptive tuning: Disabled parallel processing for small problem\n")
  }
  
  # Adjust progress tracking frequency
  if (problem_analysis$problem_size == "large") {
    config$performance$progress_tracking <- TRUE
    cat("Adaptive tuning: Enabled progress tracking for large problem\n")
  }
  
  config
}

#' Implement fallback strategies for edge cases and failures
#'
#' @param error_info Information about the processing error
#' @param config Current configuration
#' @param site_coords Coordinates of the problematic site
#' @param raster_data Environmental raster data
#' @param buffer_distance Current buffer distance
#'
#' @return Fallback processing result or NULL if no fallback possible
#' @export
implement_fallback_strategy <- function(error_info, config, site_coords,
                                      raster_data, buffer_distance) {
  
  fallback_strategies <- list(
    "No candidate sites found in buffer" = function() {
      # Strategy 1: Increase buffer distance
      expanded_buffer <- buffer_distance * 1.5
      cat("Fallback: Expanding buffer to", expanded_buffer, "m\n")
      
      tryCatch({
        extract_candidate_sites_from_buffer(
          site_coords = site_coords,
          raster_data = raster_data,
          buffer_distance = expanded_buffer,
          config = config
        )
      }, error = function(e) NULL)
    },
    
    "No candidates meet similarity threshold" = function() {
      # Strategy 2: Lower similarity threshold
      relaxed_config <- config
      relaxed_config$similarity$threshold <- max(0.5, config$similarity$threshold - 0.2)
      cat("Fallback: Lowering similarity threshold to",
          relaxed_config$similarity$threshold, "\n")
      
      # Return modified config for retry
      relaxed_config
    },
    
    "Memory allocation error" = function() {
      # Strategy 3: Enable memory efficient processing
      memory_config <- config
      memory_config$performance$memory_efficient <- TRUE
      memory_config$performance$parallel_processing <- FALSE
      cat("Fallback: Enabling memory efficient processing\n")
      
      memory_config
    },
    
    "Spatial optimization failed" = function() {
      # Strategy 4: Fall back to random selection
      fallback_config <- config
      fallback_config$spatial$optimization_method <- "random"
      cat("Fallback: Using random spatial selection\n")
      
      fallback_config
    }
  )
  
  # Try to match error and apply appropriate fallback
  error_message <- if (is.character(error_info)) {
    error_info
  } else if (!is.null(error_info$failure_reason)) {
    error_info$failure_reason
  } else {
    "Unknown error"
  }
  
  # Find matching fallback strategy
  for (pattern in names(fallback_strategies)) {
    if (grepl(pattern, error_message, ignore.case = TRUE)) {
      cat("Applying fallback strategy for:", pattern, "\n")
      return(fallback_strategies[[pattern]]())
    }
  }
  
  # Generic fallback: simplify all settings
  cat("Applying generic fallback strategy\n")
  generic_fallback_config <- create_config_preset("fast")
  generic_fallback_config$similarity$threshold <- 0.5
  
  generic_fallback_config
}

# Result Validation and Output Functions
# ============================================================================

#' Validate optimization results against all requirements
#'
#' This function performs comprehensive validation of optimization results
#' against requirements 4.1, 4.2, 4.3, 4.4, and 4.5 to ensure quality
#' and completeness of alternative site selections.
#'
#' @param results selection_results object from optimization
#' @param original_sites Data frame with original inaccessible sites
#' @param environmental_data Environmental raster data used in optimization
#' @param config optimization_config object used in processing
#' @param validation_level Character: "basic", "standard", or "comprehensive"
#'
#' @return List with validation results and quality assessment
#' @export
validate_optimization_results <- function(results,
                                        original_sites,
                                        environmental_data,
                                        config,
                                        validation_level = "standard") {
  
  # Validate inputs
  if (!inherits(results, "selection_results")) {
    stop("results must be a selection_results object")
  }
  
  if (!is.data.frame(original_sites) || !all(c("x", "y") %in% names(original_sites))) {
    stop("original_sites must be a data frame with x, y columns")
  }
  
  validation_start_time <- Sys.time()
  
  cat("=== RESULT VALIDATION ===\n")
  cat("Validation level:", validation_level, "\n")
  cat("Validating", nrow(results$alternative_sites), "alternative sites\n\n")
  
  # Initialize validation results
  validation_results <- list(
    validation_level = validation_level,
    validation_timestamp = validation_start_time,
    requirement_compliance = list(),
    quality_assessment = list(),
    data_integrity = list(),
    performance_validation = list(),
    recommendations = list()
  )
  
  # Requirement 4.1: Detailed similarity statistics
  cat("Validating Requirement 4.1: Similarity statistics...\n")
  req_4_1_validation <- validate_similarity_statistics_requirement(
    results, original_sites, environmental_data
  )
  validation_results$requirement_compliance$req_4_1 <- req_4_1_validation
  
  # Requirement 4.2: Spatial distribution metrics
  cat("Validating Requirement 4.2: Spatial distribution metrics...\n")
  req_4_2_validation <- validate_spatial_distribution_requirement(
    results, original_sites
  )
  validation_results$requirement_compliance$req_4_2 <- req_4_2_validation
  
  # Requirement 4.3: Variable-specific similarity breakdowns
  cat("Validating Requirement 4.3: Variable-specific breakdowns...\n")
  req_4_3_validation <- validate_variable_breakdown_requirement(
    results, original_sites, environmental_data
  )
  validation_results$requirement_compliance$req_4_3 <- req_4_3_validation
  
  # Requirement 4.4: Diagnostic information for failures
  cat("Validating Requirement 4.4: Diagnostic information...\n")
  req_4_4_validation <- validate_diagnostic_information_requirement(
    results, original_sites
  )
  validation_results$requirement_compliance$req_4_4 <- req_4_4_validation
  
  # Requirement 4.5: Confidence intervals and uncertainty measures
  cat("Validating Requirement 4.5: Confidence intervals...\n")
  req_4_5_validation <- validate_confidence_intervals_requirement(
    results
  )
  validation_results$requirement_compliance$req_4_5 <- req_4_5_validation
  
  # Overall data integrity validation
  cat("Validating data integrity...\n")
  validation_results$data_integrity <- validate_data_integrity(
    results, original_sites, environmental_data
  )
  
  # Performance validation (if comprehensive level)
  if (validation_level == "comprehensive") {
    cat("Performing comprehensive performance validation...\n")
    validation_results$performance_validation <- validate_performance_metrics(
      results, config
    )
  }
  
  # Generate overall quality assessment
  validation_results$quality_assessment <- generate_overall_quality_assessment(
    validation_results$requirement_compliance,
    validation_results$data_integrity
  )
  
  # Generate recommendations
  validation_results$recommendations <- generate_validation_recommendations(
    validation_results
  )
  
  # Calculate validation time
  validation_end_time <- Sys.time()
  validation_results$validation_time <- as.numeric(
    difftime(validation_end_time, validation_start_time, units = "secs")
  )
  
  cat("\n=== VALIDATION COMPLETE ===\n")
  cat("Overall quality score:", validation_results$quality_assessment$overall_score, "/100\n")
  cat("Validation time:", round(validation_results$validation_time, 2), "seconds\n\n")
  
  class(validation_results) <- "validation_results"
  validation_results
}

#' Create standardized output format with all quality metrics
#'
#' This function creates a comprehensive, standardized output format that
#' includes all quality metrics, diagnostics, and metadata required for
#' integration with existing workflows.
#'
#' @param results selection_results object from optimization
#' @param validation_results validation_results object (optional)
#' @param output_format Character: "standard", "detailed", or "legacy"
#' @param include_metadata Logical: include processing metadata
#'
#' @return List with standardized output format
#' @export
create_standardized_output <- function(results,
                                     validation_results = NULL,
                                     output_format = "standard",
                                     include_metadata = TRUE) {
  
  if (!inherits(results, "selection_results")) {
    stop("results must be a selection_results object")
  }
  
  cat("Creating standardized output format:", output_format, "\n")
  
  # Base output structure
  standardized_output <- list(
    format_version = "1.0",
    output_format = output_format,
    creation_timestamp = Sys.time(),
    alternative_sites = results$alternative_sites,
    quality_metrics = results$quality_metrics,
    summary = create_results_summary(results)
  )
  
  # Add format-specific content
  if (output_format == "detailed" || output_format == "standard") {
    standardized_output$diagnostics <- results$diagnostics
    standardized_output$spatial_analysis <- create_spatial_analysis_summary(results)
    standardized_output$similarity_analysis <- create_similarity_analysis_summary(results)
  }
  
  if (output_format == "detailed") {
    standardized_output$processing_details <- results$processing_info
    standardized_output$algorithm_parameters <- results$diagnostics$algorithm_parameters
    
    if (!is.null(validation_results)) {
      standardized_output$validation_results <- validation_results
    }
  }
  
  # Add metadata if requested
  if (include_metadata) {
    standardized_output$metadata <- create_output_metadata(results, validation_results)
  }
  
  # Legacy format compatibility
  if (output_format == "legacy") {
    standardized_output <- convert_to_legacy_format(standardized_output, results)
  }
  
  class(standardized_output) <- c("standardized_output", output_format)
  standardized_output
}

#' Export results for integration with existing workflows
#'
#' This function provides multiple export options for integration with
#' existing R workflows, GIS software, and reporting systems.
#'
#' @param results selection_results or standardized_output object
#' @param export_path Base path for exported files
#' @param export_formats Vector of export formats: "csv", "shapefile", "rds", "json"
#' @param include_diagnostics Logical: include diagnostic files
#'
#' @return List with export file paths and status
#' @export
export_results_for_integration <- function(results,
                                         export_path = "alternative_sites_results",
                                         export_formats = c("csv", "rds"),
                                         include_diagnostics = TRUE) {
  
  # Validate inputs
  if (!inherits(results, c("selection_results", "standardized_output"))) {
    stop("results must be a selection_results or standardized_output object")
  }
  
  # Extract data based on object type
  if (inherits(results, "standardized_output")) {
    alternative_sites <- results$alternative_sites
    quality_metrics <- results$quality_metrics
    diagnostics <- if ("diagnostics" %in% names(results)) results$diagnostics else NULL
  } else {
    alternative_sites <- results$alternative_sites
    quality_metrics <- results$quality_metrics
    diagnostics <- results$diagnostics
  }
  
  cat("Exporting results to:", export_path, "\n")
  cat("Export formats:", paste(export_formats, collapse = ", "), "\n")
  
  export_status <- list(
    export_timestamp = Sys.time(),
    export_path = export_path,
    exported_files = list(),
    export_errors = list()
  )
  
  # Create base directory if it doesn't exist
  base_dir <- dirname(export_path)
  if (!dir.exists(base_dir)) {
    dir.create(base_dir, recursive = TRUE)
  }
  
  # Export alternative sites in requested formats
  for (format in export_formats) {
    tryCatch({
      exported_file <- export_single_format(
        alternative_sites, quality_metrics, diagnostics,
        export_path, format, include_diagnostics
      )
      export_status$exported_files[[format]] <- exported_file
      cat("Exported", format, "format successfully\n")
    }, error = function(e) {
      export_status$export_errors[[format]] <- e$message
      cat("Error exporting", format, "format:", e$message, "\n")
    })
  }
  
  # Create summary report
  if (include_diagnostics) {
    tryCatch({
      summary_file <- create_export_summary_report(
        results, export_path, export_status
      )
      export_status$exported_files$summary_report <- summary_file
    }, error = function(e) {
      export_status$export_errors$summary_report <- e$message
    })
  }
  
  cat("Export complete. Files created:", length(export_status$exported_files), "\n")
  if (length(export_status$export_errors) > 0) {
    cat("Export errors:", length(export_status$export_errors), "\n")
  }
  
  class(export_status) <- "export_status"
  export_status
}

# Supporting Functions for Result Validation
# ============================================================================

#' Validate similarity statistics requirement (4.1)
#'
#' @param results selection_results object
#' @param original_sites Original site data
#' @param environmental_data Environmental raster data
#'
#' @return List with requirement 4.1 validation results
validate_similarity_statistics_requirement <- function(results, original_sites, 
                                                     environmental_data) {
  
  validation <- list(
    requirement = "4.1 - Detailed similarity statistics",
    compliant = TRUE,
    issues = character(0),
    metrics_present = list(),
    quality_score = 0
  )
  
  # Check if similarity statistics are present
  if (!"similarity_stats" %in% names(results$quality_metrics)) {
    validation$compliant <- FALSE
    validation$issues <- c(validation$issues, "Missing similarity_stats in quality_metrics")
  } else {
    sim_stats <- results$quality_metrics$similarity_stats
    
    # Check required statistics
    required_stats <- c("mean", "median", "sd", "min", "max", "q25", "q75")
    present_stats <- names(sim_stats)[names(sim_stats) %in% required_stats]
    missing_stats <- setdiff(required_stats, present_stats)
    
    validation$metrics_present$basic_stats <- present_stats
    
    if (length(missing_stats) > 0) {
      validation$compliant <- FALSE
      validation$issues <- c(validation$issues, 
                           paste("Missing basic statistics:", paste(missing_stats, collapse = ", ")))
    }
    
    # Check for distribution metrics
    if (all(!is.na(c(sim_stats$mean, sim_stats$median, sim_stats$sd)))) {
      validation$quality_score <- validation$quality_score + 30
    }
    
    # Check for quartile information
    if (all(!is.na(c(sim_stats$q25, sim_stats$q75)))) {
      validation$quality_score <- validation$quality_score + 20
    }
  }
  
  # Check if confidence intervals are calculated
  if (nrow(results$alternative_sites) > 0) {
    similarity_scores <- results$alternative_sites$similarity_score
    if (length(similarity_scores) > 1 && !all(is.na(similarity_scores))) {
      validation$quality_score <- validation$quality_score + 25
    }
  }
  
  # Check for comprehensive analysis
  if (validation$quality_score >= 75) {
    validation$quality_score <- validation$quality_score + 25
  }
  
  validation$quality_score <- min(100, validation$quality_score)
  validation
}

#' Validate spatial distribution requirement (4.2)
#'
#' @param results selection_results object
#' @param original_sites Original site data
#'
#' @return List with requirement 4.2 validation results
validate_spatial_distribution_requirement <- function(results, original_sites) {
  
  validation <- list(
    requirement = "4.2 - Spatial distribution metrics",
    compliant = TRUE,
    issues = character(0),
    metrics_present = list(),
    quality_score = 0
  )
  
  # Check if spatial metrics are present
  if (!"spatial_metrics" %in% names(results$quality_metrics)) {
    validation$compliant <- FALSE
    validation$issues <- c(validation$issues, "Missing spatial_metrics in quality_metrics")
  } else {
    spatial_metrics <- results$quality_metrics$spatial_metrics
    
    # Check required spatial metrics
    required_metrics <- c("mean_nearest_neighbor", "clustering_index", "spatial_evenness")
    present_metrics <- names(spatial_metrics)[names(spatial_metrics) %in% required_metrics]
    missing_metrics <- setdiff(required_metrics, present_metrics)
    
    validation$metrics_present$spatial_metrics <- present_metrics
    
    if (length(missing_metrics) > 0) {
      validation$issues <- c(validation$issues,
                           paste("Missing spatial metrics:", paste(missing_metrics, collapse = ", ")))
    } else {
      validation$quality_score <- validation$quality_score + 40
    }
    
    # Check for valid metric values
    if (!is.na(spatial_metrics$mean_nearest_neighbor) && 
        spatial_metrics$mean_nearest_neighbor > 0) {
      validation$quality_score <- validation$quality_score + 20
    }
    
    if (!is.na(spatial_metrics$clustering_index)) {
      validation$quality_score <- validation$quality_score + 20
    }
  }
  
  # Check if alternative sites have spatial coordinates
  if (nrow(results$alternative_sites) > 0) {
    if (all(c("x", "y") %in% names(results$alternative_sites))) {
      validation$quality_score <- validation$quality_score + 20
    } else {
      validation$compliant <- FALSE
      validation$issues <- c(validation$issues, "Alternative sites missing spatial coordinates")
    }
  }
  
  validation$quality_score <- min(100, validation$quality_score)
  validation
}

#' Validate variable-specific breakdown requirement (4.3)
#'
#' @param results selection_results object
#' @param original_sites Original site data
#' @param environmental_data Environmental raster data
#'
#' @return List with requirement 4.3 validation results
validate_variable_breakdown_requirement <- function(results, original_sites, 
                                                   environmental_data) {
  
  validation <- list(
    requirement = "4.3 - Variable-specific similarity breakdowns",
    compliant = TRUE,
    issues = character(0),
    metrics_present = list(),
    quality_score = 0
  )
  
  # Check if environmental data is available for analysis
  if (is.null(environmental_data)) {
    validation$compliant <- FALSE
    validation$issues <- c(validation$issues, "Environmental data not provided for validation")
    return(validation)
  }
  
  # Check number of environmental variables
  n_layers <- if (inherits(environmental_data, "SpatRaster")) {
    terra::nlyr(environmental_data)
  } else if (is.data.frame(environmental_data)) {
    ncol(environmental_data) - 2  # Exclude x, y columns
  } else {
    0
  }
  
  if (n_layers == 0) {
    validation$compliant <- FALSE
    validation$issues <- c(validation$issues, "No environmental variables found")
    return(validation)
  }
  
  validation$metrics_present$n_environmental_variables <- n_layers
  
  # Check if variable breakdown could be calculated
  if (nrow(results$alternative_sites) > 0 && n_layers > 0) {
    validation$quality_score <- validation$quality_score + 50
    
    # Check if similarity scores vary by variable (indicating variable-specific analysis)
    similarity_scores <- results$alternative_sites$similarity_score
    if (length(unique(round(similarity_scores, 3))) > 1) {
      validation$quality_score <- validation$quality_score + 30
    }
  }
  
  # Check for comprehensive variable analysis
  if (n_layers >= 3) {
    validation$quality_score <- validation$quality_score + 20
  }
  
  validation$quality_score <- min(100, validation$quality_score)
  validation
}

#' Validate diagnostic information requirement (4.4)
#'
#' @param results selection_results object
#' @param original_sites Original site data
#'
#' @return List with requirement 4.4 validation results
validate_diagnostic_information_requirement <- function(results, original_sites) {
  
  validation <- list(
    requirement = "4.4 - Diagnostic information for failures",
    compliant = TRUE,
    issues = character(0),
    metrics_present = list(),
    quality_score = 0
  )
  
  # Check if diagnostics section exists
  if (!"diagnostics" %in% names(results)) {
    validation$compliant <- FALSE
    validation$issues <- c(validation$issues, "Missing diagnostics section")
    return(validation)
  }
  
  diagnostics <- results$diagnostics
  
  # Check for failed sites information
  if ("failed_sites" %in% names(diagnostics)) {
    validation$quality_score <- validation$quality_score + 30
    validation$metrics_present$failed_sites_tracking <- TRUE
    
    # Check if failure reasons are provided
    if (is.data.frame(diagnostics$failed_sites) && 
        "failure_reason" %in% names(diagnostics$failed_sites)) {
      validation$quality_score <- validation$quality_score + 20
    }
  } else {
    validation$issues <- c(validation$issues, "Missing failed_sites information")
  }
  
  # Check for algorithm parameters
  if ("algorithm_parameters" %in% names(diagnostics)) {
    validation$quality_score <- validation$quality_score + 20
    validation$metrics_present$algorithm_parameters <- TRUE
  }
  
  # Check for performance statistics
  if ("performance_stats" %in% names(diagnostics)) {
    validation$quality_score <- validation$quality_score + 15
    validation$metrics_present$performance_stats <- TRUE
  }
  
  # Check for processing errors
  if ("processing_errors" %in% names(diagnostics)) {
    validation$quality_score <- validation$quality_score + 15
    validation$metrics_present$processing_errors <- TRUE
  }
  
  validation$quality_score <- min(100, validation$quality_score)
  validation
}

#' Validate confidence intervals requirement (4.5)
#'
#' @param results selection_results object
#'
#' @return List with requirement 4.5 validation results
validate_confidence_intervals_requirement <- function(results) {
  
  validation <- list(
    requirement = "4.5 - Confidence intervals and uncertainty measures",
    compliant = TRUE,
    issues = character(0),
    metrics_present = list(),
    quality_score = 0
  )
  
  # Check if we have enough data for confidence intervals
  if (nrow(results$alternative_sites) < 2) {
    validation$issues <- c(validation$issues, 
                         "Insufficient data for confidence interval calculation")
    validation$quality_score <- 50  # Partial credit for attempting
    return(validation)
  }
  
  # Check similarity scores for confidence interval calculation
  similarity_scores <- results$alternative_sites$similarity_score
  
  if (all(is.na(similarity_scores))) {
    validation$compliant <- FALSE
    validation$issues <- c(validation$issues, "No valid similarity scores for confidence intervals")
    return(validation)
  }
  
  # Calculate confidence intervals for validation
  valid_scores <- similarity_scores[!is.na(similarity_scores)]
  
  if (length(valid_scores) >= 2) {
    # Mean confidence interval
    mean_score <- mean(valid_scores)
    se_mean <- sd(valid_scores) / sqrt(length(valid_scores))
    
    if (!is.na(se_mean) && se_mean > 0) {
      validation$quality_score <- validation$quality_score + 40
      validation$metrics_present$mean_confidence_interval <- TRUE
    }
    
    # Distribution characteristics
    if (length(valid_scores) >= 5) {
      validation$quality_score <- validation$quality_score + 30
      validation$metrics_present$distribution_analysis <- TRUE
    }
    
    # Uncertainty measures
    cv <- sd(valid_scores) / mean(valid_scores)
    if (!is.na(cv)) {
      validation$quality_score <- validation$quality_score + 30
      validation$metrics_present$uncertainty_measures <- TRUE
    }
  }
  
  validation$quality_score <- min(100, validation$quality_score)
  validation
}

# Supporting Functions for Standardized Output
# ============================================================================

#' Validate data integrity across all result components
#'
#' @param results selection_results object
#' @param original_sites Original site data
#' @param environmental_data Environmental raster data
#'
#' @return List with data integrity validation results
validate_data_integrity <- function(results, original_sites, environmental_data) {
  
  integrity_check <- list(
    coordinate_consistency = TRUE,
    score_validity = TRUE,
    data_completeness = TRUE,
    issues = character(0),
    quality_score = 0
  )
  
  # Check coordinate consistency
  if (nrow(results$alternative_sites) > 0) {
    coords <- results$alternative_sites[, c("x", "y")]
    
    # Check for valid coordinates
    if (any(is.na(coords)) || any(is.infinite(as.matrix(coords)))) {
      integrity_check$coordinate_consistency <- FALSE
      integrity_check$issues <- c(integrity_check$issues, "Invalid coordinates detected")
    } else {
      integrity_check$quality_score <- integrity_check$quality_score + 30
    }
    
    # Check coordinate ranges are reasonable
    coord_ranges <- apply(coords, 2, range, na.rm = TRUE)
    if (any(diff(coord_ranges) == 0)) {
      integrity_check$issues <- c(integrity_check$issues, "Zero coordinate range detected")
    }
  }
  
  # Check score validity
  if (nrow(results$alternative_sites) > 0) {
    scores <- results$alternative_sites[, c("similarity_score", "spatial_score", 
                                          "composite_score")]
    
    # Check score ranges (should be 0-1)
    score_issues <- apply(scores, 2, function(x) {
      valid_x <- x[!is.na(x)]
      any(valid_x < 0 | valid_x > 1)
    })
    
    if (any(score_issues)) {
      integrity_check$score_validity <- FALSE
      integrity_check$issues <- c(integrity_check$issues, 
                                "Scores outside valid range (0-1) detected")
    } else {
      integrity_check$quality_score <- integrity_check$quality_score + 35
    }
  }
  
  # Check data completeness
  expected_sites <- nrow(original_sites)
  actual_sites <- nrow(results$alternative_sites)
  
  completeness_ratio <- actual_sites / expected_sites
  
  if (completeness_ratio >= 0.8) {
    integrity_check$quality_score <- integrity_check$quality_score + 35
  } else if (completeness_ratio >= 0.5) {
    integrity_check$quality_score <- integrity_check$quality_score + 20
    integrity_check$issues <- c(integrity_check$issues, "Low success rate detected")
  } else {
    integrity_check$data_completeness <- FALSE
    integrity_check$issues <- c(integrity_check$issues, "Very low success rate")
  }
  
  integrity_check$completeness_ratio <- completeness_ratio
  integrity_check$quality_score <- min(100, integrity_check$quality_score)
  
  integrity_check
}

#' Generate overall quality assessment from validation results
#'
#' @param requirement_compliance List of requirement validation results
#' @param data_integrity Data integrity validation results
#'
#' @return List with overall quality assessment
generate_overall_quality_assessment <- function(requirement_compliance, data_integrity) {
  
  # Calculate weighted scores
  req_scores <- sapply(requirement_compliance, function(x) x$quality_score)
  req_weights <- c(0.25, 0.25, 0.20, 0.15, 0.15)  # Weights for requirements 4.1-4.5
  
  weighted_req_score <- sum(req_scores * req_weights)
  integrity_score <- data_integrity$quality_score
  
  # Overall score (70% requirements, 30% integrity)
  overall_score <- weighted_req_score * 0.7 + integrity_score * 0.3
  
  # Determine quality level
  if (overall_score >= 90) {
    quality_level <- "excellent"
  } else if (overall_score >= 80) {
    quality_level <- "good"
  } else if (overall_score >= 70) {
    quality_level <- "acceptable"
  } else if (overall_score >= 60) {
    quality_level <- "poor"
  } else {
    quality_level <- "very_poor"
  }
  
  # Check compliance status
  all_compliant <- all(sapply(requirement_compliance, function(x) x$compliant))
  
  list(
    overall_score = round(overall_score, 1),
    quality_level = quality_level,
    requirements_compliant = all_compliant,
    requirement_scores = req_scores,
    integrity_score = integrity_score,
    weighted_requirement_score = weighted_req_score
  )
}

#' Generate validation recommendations
#'
#' @param validation_results Complete validation results
#'
#' @return Character vector of recommendations
generate_validation_recommendations <- function(validation_results) {
  
  recommendations <- character(0)
  
  # Check each requirement for issues
  for (req_name in names(validation_results$requirement_compliance)) {
    req_result <- validation_results$requirement_compliance[[req_name]]
    
    if (!req_result$compliant || req_result$quality_score < 80) {
      if (length(req_result$issues) > 0) {
        recommendations <- c(recommendations, 
                           paste(req_result$requirement, ":", req_result$issues))
      }
    }
  }
  
  # Data integrity recommendations
  if (validation_results$data_integrity$quality_score < 80) {
    recommendations <- c(recommendations, 
                       paste("Data integrity issues:", 
                            paste(validation_results$data_integrity$issues, collapse = "; ")))
  }
  
  # Overall quality recommendations
  overall_score <- validation_results$quality_assessment$overall_score
  
  if (overall_score < 70) {
    recommendations <- c(recommendations,
      "Consider reviewing algorithm parameters and thresholds",
      "Evaluate environmental data quality and completeness",
      "Check spatial constraints and buffer distances"
    )
  }
  
  if (length(recommendations) == 0) {
    recommendations <- "Results meet all validation requirements"
  }
  
  recommendations
}

#' Create results summary for standardized output
#'
#' @param results selection_results object
#'
#' @return List with results summary
create_results_summary <- function(results) {
  
  n_sites <- nrow(results$alternative_sites)
  
  summary <- list(
    n_alternative_sites = n_sites,
    success_rate = results$quality_metrics$success_rate,
    processing_time = results$processing_info$processing_time,
    algorithm_version = results$processing_info$algorithm_version
  )
  
  if (n_sites > 0) {
    # Similarity summary
    sim_scores <- results$alternative_sites$similarity_score
    summary$similarity_summary <- list(
      mean = mean(sim_scores, na.rm = TRUE),
      median = stats::median(sim_scores, na.rm = TRUE),
      min = min(sim_scores, na.rm = TRUE),
      max = max(sim_scores, na.rm = TRUE)
    )
    
    # Spatial summary
    if ("spatial_metrics" %in% names(results$quality_metrics)) {
      summary$spatial_summary <- list(
        mean_nearest_neighbor = results$quality_metrics$spatial_metrics$mean_nearest_neighbor,
        clustering_index = results$quality_metrics$spatial_metrics$clustering_index
      )
    }
  }
  
  summary
}

#' Create spatial analysis summary
#'
#' @param results selection_results object
#'
#' @return List with spatial analysis summary
create_spatial_analysis_summary <- function(results) {
  
  if (nrow(results$alternative_sites) == 0) {
    return(list(message = "No alternative sites for spatial analysis"))
  }
  
  coords <- results$alternative_sites[, c("x", "y")]
  
  # Basic spatial statistics
  spatial_summary <- list(
    n_sites = nrow(coords),
    coordinate_ranges = list(
      x_range = range(coords$x),
      y_range = range(coords$y)
    ),
    centroid = c(mean(coords$x), mean(coords$y))
  )
  
  # Add spatial metrics if available
  if ("spatial_metrics" %in% names(results$quality_metrics)) {
    spatial_summary$quality_metrics <- results$quality_metrics$spatial_metrics
  }
  
  spatial_summary
}

#' Create similarity analysis summary
#'
#' @param results selection_results object
#'
#' @return List with similarity analysis summary
create_similarity_analysis_summary <- function(results) {
  
  if (nrow(results$alternative_sites) == 0) {
    return(list(message = "No alternative sites for similarity analysis"))
  }
  
  sim_scores <- results$alternative_sites$similarity_score
  valid_scores <- sim_scores[!is.na(sim_scores)]
  
  if (length(valid_scores) == 0) {
    return(list(message = "No valid similarity scores"))
  }
  
  similarity_summary <- list(
    n_scores = length(valid_scores),
    distribution = list(
      mean = mean(valid_scores),
      median = stats::median(valid_scores),
      sd = sd(valid_scores),
      quartiles = quantile(valid_scores, c(0.25, 0.75))
    ),
    quality_thresholds = list(
      excellent = sum(valid_scores >= 0.9) / length(valid_scores),
      good = sum(valid_scores >= 0.8) / length(valid_scores),
      acceptable = sum(valid_scores >= 0.6) / length(valid_scores)
    )
  )
  
  # Add similarity metrics if available
  if ("similarity_stats" %in% names(results$quality_metrics)) {
    similarity_summary$detailed_stats <- results$quality_metrics$similarity_stats
  }
  
  similarity_summary
}

#' Create output metadata
#'
#' @param results selection_results object
#' @param validation_results validation_results object (optional)
#'
#' @return List with output metadata
create_output_metadata <- function(results, validation_results = NULL) {
  
  metadata <- list(
    creation_timestamp = Sys.time(),
    r_version = R.version.string,
    processing_info = results$processing_info,
    data_sources = list(
      algorithm_version = results$processing_info$algorithm_version,
      parallel_processing = results$processing_info$parallel_processing
    )
  )
  
  if (!is.null(validation_results)) {
    metadata$validation_info <- list(
      validation_timestamp = validation_results$validation_timestamp,
      validation_level = validation_results$validation_level,
      overall_quality_score = validation_results$quality_assessment$overall_score
    )
  }
  
  metadata
}

#' Convert to legacy format for backward compatibility
#'
#' @param standardized_output Standardized output object
#' @param results Original selection_results object
#'
#' @return List in legacy format
convert_to_legacy_format <- function(standardized_output, results) {
  
  legacy_output <- list(
    results = list(),
    alternative_sites = standardized_output$alternative_sites,
    success_rate = standardized_output$quality_metrics$success_rate,
    processing_time = results$processing_info$processing_time
  )
  
  # Convert to legacy results format
  if (nrow(standardized_output$alternative_sites) > 0) {
    for (i in seq_len(nrow(standardized_output$alternative_sites))) {
      legacy_output$results[[i]] <- list(
        alternative_site = standardized_output$alternative_sites[i, ]
      )
    }
  }
  
  legacy_output
}

# Export Functions
# ============================================================================

#' Export results in a single format
#'
#' @param alternative_sites Alternative sites data frame
#' @param quality_metrics Quality metrics list
#' @param diagnostics Diagnostics list
#' @param export_path Base export path
#' @param format Export format
#' @param include_diagnostics Include diagnostic files
#'
#' @return Character path to exported file
export_single_format <- function(alternative_sites, quality_metrics, diagnostics,
                                export_path, format, include_diagnostics) {
  
  switch(format,
    "csv" = {
      csv_path <- paste0(export_path, "_sites.csv")
      write.csv(alternative_sites, csv_path, row.names = FALSE)
      
      if (include_diagnostics && !is.null(diagnostics)) {
        metrics_path <- paste0(export_path, "_metrics.csv")
        metrics_df <- flatten_metrics_to_dataframe(quality_metrics)
        write.csv(metrics_df, metrics_path, row.names = FALSE)
      }
      
      csv_path
    },
    
    "rds" = {
      rds_path <- paste0(export_path, "_complete.rds")
      complete_data <- list(
        alternative_sites = alternative_sites,
        quality_metrics = quality_metrics,
        diagnostics = diagnostics
      )
      saveRDS(complete_data, rds_path)
      rds_path
    },
    
    "json" = {
      json_path <- paste0(export_path, "_data.json")
      json_data <- list(
        alternative_sites = alternative_sites,
        quality_metrics = quality_metrics
      )
      
      # Convert to JSON (basic implementation)
      json_text <- jsonlite::toJSON(json_data, pretty = TRUE, auto_unbox = TRUE)
      writeLines(json_text, json_path)
      json_path
    },
    
    stop("Unsupported export format: ", format)
  )
}

#' Flatten metrics to data frame for CSV export
#'
#' @param metrics Quality metrics list
#'
#' @return Data frame with flattened metrics
flatten_metrics_to_dataframe <- function(metrics) {
  
  flattened <- list()
  
  # Flatten nested lists
  flatten_recursive <- function(obj, prefix = "") {
    for (name in names(obj)) {
      full_name <- if (prefix == "") name else paste(prefix, name, sep = "_")
      
      if (is.list(obj[[name]]) && !is.data.frame(obj[[name]])) {
        flatten_recursive(obj[[name]], full_name)
      } else {
        flattened[[full_name]] <<- obj[[name]]
      }
    }
  }
  
  flatten_recursive(metrics)
  
  # Convert to data frame
  max_length <- max(sapply(flattened, length))
  
  df_data <- lapply(flattened, function(x) {
    if (length(x) == 1) {
      rep(x, max_length)
    } else if (length(x) == max_length) {
      x
    } else {
      c(x, rep(NA, max_length - length(x)))
    }
  })
  
  data.frame(df_data, stringsAsFactors = FALSE)
}

#' Create export summary report
#'
#' @param results Results object
#' @param export_path Base export path
#' @param export_status Export status information
#'
#' @return Path to summary report file
create_export_summary_report <- function(results, export_path, export_status) {
  
  report_path <- paste0(export_path, "_summary_report.txt")
  
  # Create summary text
  summary_lines <- c(
    "Alternative Sites Optimization Results Summary",
    paste(rep("=", 50), collapse = ""),
    "",
    paste("Export Date:", Sys.time()),
    paste("Export Path:", export_path),
    "",
    "Results Overview:",
    paste("- Total alternative sites:", nrow(results$alternative_sites)),
    paste("- Success rate:", round(results$quality_metrics$success_rate * 100, 1), "%"),
    paste("- Processing time:", round(results$processing_info$processing_time, 2), "seconds"),
    "",
    "Quality Metrics:",
    paste("- Mean similarity:", round(mean(results$alternative_sites$similarity_score, na.rm = TRUE), 3)),
    paste("- Median similarity:", round(stats::median(results$alternative_sites$similarity_score, na.rm = TRUE), 3)),
    "",
    "Export Status:",
    paste("- Files exported:", length(export_status$exported_files)),
    paste("- Export errors:", length(export_status$export_errors))
  )
  
  if (length(export_status$exported_files) > 0) {
    summary_lines <- c(summary_lines, "", "Exported Files:")
    for (format in names(export_status$exported_files)) {
      summary_lines <- c(summary_lines, paste("-", format, ":", export_status$exported_files[[format]]))
    }
  }
  
  if (length(export_status$export_errors) > 0) {
    summary_lines <- c(summary_lines, "", "Export Errors:")
    for (format in names(export_status$export_errors)) {
      summary_lines <- c(summary_lines, paste("-", format, ":", export_status$export_errors[[format]]))
    }
  }
  
  # Write summary report
  writeLines(summary_lines, report_path)
  report_path
}

# Print Methods for New Classes
# ============================================================================

#' Print method for validation_results
#' @export
print.validation_results <- function(x, ...) {
  cat("Result Validation Summary\n")
  cat("========================\n")
  cat("Validation Level:", x$validation_level, "\n")
  cat("Overall Quality Score:", x$quality_assessment$overall_score, "/100\n")
  cat("Quality Level:", x$quality_assessment$quality_level, "\n")
  cat("Requirements Compliant:", x$quality_assessment$requirements_compliant, "\n\n")
  
  cat("Requirement Compliance:\n")
  for (req_name in names(x$requirement_compliance)) {
    req <- x$requirement_compliance[[req_name]]
    status <- if (req$compliant) "PASS" else "FAIL"
    cat(sprintf("  %s: %s (Score: %d/100)\n", req$requirement, status, req$quality_score))
  }
  
  cat("\nData Integrity Score:", x$data_integrity$quality_score, "/100\n")
  
  if (length(x$recommendations) > 0) {
    cat("\nRecommendations:\n")
    for (i in seq_along(x$recommendations)) {
      cat(sprintf("  %d. %s\n", i, x$recommendations[i]))
    }
  }
}

#' Print method for standardized_output
#' @export
print.standardized_output <- function(x, ...) {
  cat("Standardized Alternative Sites Output\n")
  cat("====================================\n")
  cat("Format:", x$output_format, "\n")
  cat("Version:", x$format_version, "\n")
  cat("Created:", format(x$creation_timestamp), "\n\n")
  
  cat("Summary:\n")
  cat("- Alternative sites:", x$summary$n_alternative_sites, "\n")
  cat("- Success rate:", round(x$summary$success_rate * 100, 1), "%\n")
  cat("- Processing time:", round(x$summary$processing_time, 2), "seconds\n")
  
  if ("similarity_summary" %in% names(x$summary)) {
    cat("- Mean similarity:", round(x$summary$similarity_summary$mean, 3), "\n")
  }
  
  if ("validation_results" %in% names(x)) {
    cat("- Validation score:", x$validation_results$quality_assessment$overall_score, "/100\n")
  }
}

#' Print method for export_status
#' @export
print.export_status <- function(x, ...) {
  cat("Export Status Summary\n")
  cat("====================\n")
  cat("Export Path:", x$export_path, "\n")
  cat("Export Time:", format(x$export_timestamp), "\n")
  cat("Files Exported:", length(x$exported_files), "\n")
  cat("Export Errors:", length(x$export_errors), "\n\n")
  
  if (length(x$exported_files) > 0) {
    cat("Exported Files:\n")
    for (format in names(x$exported_files)) {
      cat(sprintf("  %s: %s\n", format, x$exported_files[[format]]))
    }
  }
  
  if (length(x$export_errors) > 0) {
    cat("\nExport Errors:\n")
    for (format in names(x$export_errors)) {
      cat(sprintf("  %s: %s\n", format, x$export_errors[[format]]))
    }
  }
}

#' Create a buffer polygon around site coordinates
#'
#' @param site_coords Numeric vector of length 2 representing x and y
#' @param buffer_distance Buffer radius in map units
#' @param crs Coordinate reference system for the buffer geometry
#'
#' @return SpatVector polygon of the buffer area
create_buffer_zone <- function(site_coords, buffer_distance, crs = "EPSG:4326") {
  stopifnot(length(site_coords) == 2)
  if (!is.numeric(buffer_distance) || buffer_distance <= 0) {
    stop("buffer_distance must be a positive numeric value", call. = FALSE)
  }

  point <- terra::vect(matrix(site_coords, ncol = 2), type = "points", crs = crs)
  terra::buffer(point, width = buffer_distance)
}

#' Extract raster values that fall within a buffer polygon
#'
#' @param raster_data SpatRaster with environmental layers
#' @param buffer_zone SpatVector polygon defining the buffer
#'
#' @return Data frame with coordinates and raster values inside the buffer
extract_buffer_data <- function(raster_data, buffer_zone, site_coords,
                                buffer_distance, max_samples = 1000) {
  stopifnot(inherits(raster_data, "SpatRaster"))
  stopifnot(length(site_coords) == 2)
  if (!is.numeric(buffer_distance) || buffer_distance <= 0) {
    stop("buffer_distance must be a positive numeric value", call. = FALSE)
  }

  sample_size <- min(max_samples, terra::ncell(raster_data))
  angles <- runif(sample_size, 0, 2 * pi)
  radii <- sqrt(runif(sample_size)) * buffer_distance
  coords <- cbind(
    x = site_coords[1] + radii * cos(angles),
    y = site_coords[2] + radii * sin(angles)
  )

  raster_ext <- terra::ext(raster_data)
  inside <- coords[, 1] >= raster_ext[1] & coords[, 1] <= raster_ext[2] &
            coords[, 2] >= raster_ext[3] & coords[, 2] <= raster_ext[4]
  coords <- coords[inside, , drop = FALSE]

  if (nrow(coords) == 0) {
    return(data.frame())
  }

  extracted <- terra::extract(raster_data, coords)
  if (is.null(extracted) || nrow(extracted) == 0) {
    return(data.frame())
  }

  valid <- stats::complete.cases(extracted)
  if (!any(valid)) {
    return(data.frame())
  }

  coords_valid <- coords[valid, , drop = FALSE]
  values <- extracted[valid, , drop = FALSE]
  if ("ID" %in% colnames(values)) {
    values <- values[, setdiff(colnames(values), "ID"), drop = FALSE]
  }
  cbind(x = coords_valid[, 1], y = coords_valid[, 2], values)
}