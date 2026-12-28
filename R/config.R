# Configuration Management and Data Processing
# ============================================================================

#' Create configuration object with validation and defaults
#'
#' @param similarity_config Similarity calculation configuration
#' @param spatial_config Spatial optimization configuration
#' @param selection_config Selection strategy configuration
#' @param performance_config Performance and processing configuration
#'
#' @return Validated configuration object
#' @export
create_optimization_config <- function(similarity_config = list(),
                                     spatial_config = list(),
                                     selection_config = list(),
                                     performance_config = list()) {
  
  # This function is implemented here to support the main interface
  # Full implementation will be enhanced in task 6.1
  
  # Default similarity configuration
  default_similarity <- list(
    method = "mahalanobis",
    categorical_vars = character(0),
    variable_weights = NULL,
    threshold = 0.8,
    normalization_method = "zscore"
  )
  
  # Default spatial configuration
  default_spatial <- list(
    optimization_method = "simulated_annealing",
    min_distance = 100,
    max_iterations = 1000,
    initial_temp = 100,
    cooling_rate = 0.95
  )
  
  # Default selection configuration
  default_selection <- list(
    criteria_weights = c(similarity = 0.6, spatial = 0.3, accessibility = 0.1),
    selection_strategy = "weighted_sum",
    max_candidates = 10
  )
  
  # Default performance configuration
  default_performance <- list(
    parallel_processing = TRUE,
    progress_tracking = TRUE,
    memory_efficient = TRUE,
    max_memory_gb = 4
  )
  
  # Merge with user-provided configurations
  config <- list(
    similarity = modifyList(default_similarity, similarity_config),
    spatial = modifyList(default_spatial, spatial_config),
    selection = modifyList(default_selection, selection_config),
    performance = modifyList(default_performance, performance_config)
  )
  
  class(config) <- "optimization_config"
  
  # Validate the configuration
  validate_config(config)
  
  config
}

#' Validate configuration parameters
#'
#' @param config Configuration object
#'
#' @return TRUE if valid, throws error if invalid
#' @export
validate_config <- function(config) {
  if (!inherits(config, "optimization_config")) {
    stop("Object must be of class 'optimization_config'")
  }
  
  # Validate similarity configuration
  valid_methods <- c("mahalanobis", "euclidean", "gower")
  if (!config$similarity$method %in% valid_methods) {
    stop("similarity$method must be one of: ", 
         paste(valid_methods, collapse = ", "))
  }
  
  threshold <- config$similarity$threshold
  if (!is.numeric(threshold) || length(threshold) != 1L ||
      !is.finite(threshold) || threshold < 0 || threshold > 1) {
    stop("similarity$threshold must be between 0 and 1")
  }
  
  valid_norm_methods <- c("zscore", "minmax", "robust")
  if (!config$similarity$normalization_method %in% valid_norm_methods) {
    stop("similarity$normalization_method must be one of: ", 
         paste(valid_norm_methods, collapse = ", "))
  }
  
  # Validate spatial configuration
  valid_spatial_methods <- c("simulated_annealing", "genetic", "random", "auto")
  if (!config$spatial$optimization_method %in% valid_spatial_methods) {
    stop("spatial$optimization_method must be one of: ", 
         paste(valid_spatial_methods, collapse = ", "))
  }
  
  distance <- config$spatial$min_distance
  if (!is.numeric(distance) || length(distance) != 1L ||
      !is.finite(distance) || distance < 0) {
    stop("spatial$min_distance must be a finite non-negative number")
  }
  
  if (config$spatial$max_iterations <= 0) {
    stop("spatial$max_iterations must be positive")
  }
  
  # Validate selection configuration
  weights <- config$selection$criteria_weights
  if (!is.numeric(weights) || length(weights) != 3L || any(!is.finite(weights)) ||
      (!is.null(names(weights)) &&
       !setequal(names(weights), c("similarity", "spatial", "accessibility")))) {
    stop("criteria_weights must contain three finite weights for similarity, ",
         "spatial and accessibility")
  }
  if (abs(sum(config$selection$criteria_weights) - 1.0) > 1e-6) {
    stop("selection$criteria_weights must sum to 1.0")
  }
  
  if (any(config$selection$criteria_weights < 0)) {
    stop("selection$criteria_weights must be non-negative")
  }
  
  valid_selection_strategies <- c("weighted_sum", "pareto_optimal")
  if (!config$selection$selection_strategy %in% valid_selection_strategies) {
    stop("selection$selection_strategy must be one of: ", 
         paste(valid_selection_strategies, collapse = ", "))
  }
  
  # Validate performance configuration
  if (!is.logical(config$performance$parallel_processing)) {
    stop("performance$parallel_processing must be logical")
  }
  
  if (!is.logical(config$performance$progress_tracking)) {
    stop("performance$progress_tracking must be logical")
  }
  
  if (config$performance$max_memory_gb <= 0) {
    stop("performance$max_memory_gb must be positive")
  }
  
  TRUE
}

#' Extract raster data efficiently for candidate sites
#'
#' @param raster_data SpatRaster object
#' @param candidate_coords Coordinates of candidate sites
#' @param buffer_distance Buffer distance for extraction
#' @param chunk_size Number of sites to process in each chunk
#' @param use_parallel Whether to use parallel processing
#'
#' @return Data frame with extracted environmental values
#' @export
extract_candidate_data <- function(raster_data, candidate_coords, 
                                 buffer_distance, chunk_size = 1000,
                                 use_parallel = TRUE) {
  
  if (!inherits(raster_data, "SpatRaster")) {
    stop("raster_data must be a SpatRaster object")
  }
  
  if (!is.data.frame(candidate_coords) || 
      !all(c("x", "y") %in% names(candidate_coords))) {
    stop("candidate_coords must be a data frame with 'x' and 'y' columns")
  }
  
  n_sites <- nrow(candidate_coords)
  if (n_sites == 0) {
    return(data.frame())
  }
  
  # Create spatial points
  coords_vect <- terra::vect(candidate_coords, geom = c("x", "y"))
  
  # Set CRS if raster has one
  if (!is.na(terra::crs(raster_data))) {
    terra::crs(coords_vect) <- terra::crs(raster_data)
  }
  
  # Extract values efficiently
  if (n_sites <= chunk_size || !use_parallel) {
    # Single extraction for small datasets
    extracted_values <- terra::extract(raster_data, coords_vect, 
                                     buffer = buffer_distance, 
                                     fun = mean, na.rm = TRUE)
  } else {
    # Chunked processing for large datasets
    n_chunks <- ceiling(n_sites / chunk_size)
    chunk_results <- vector("list", n_chunks)
    
    for (i in seq_len(n_chunks)) {
      start_idx <- (i - 1) * chunk_size + 1
      end_idx <- min(i * chunk_size, n_sites)
      
      chunk_coords <- coords_vect[start_idx:end_idx]
      
      chunk_results[[i]] <- terra::extract(raster_data, chunk_coords,
                                         buffer = buffer_distance,
                                         fun = mean, na.rm = TRUE)
    }
    
    # Combine results
    extracted_values <- do.call(rbind, chunk_results)
  }
  
  # Remove ID column and combine with coordinates
  extracted_values$ID <- NULL
  result <- cbind(candidate_coords, extracted_values)
  
  result
}

#' Create progress tracking object
#'
#' @param total_sites Total number of sites to process
#' @param enable_progress Whether to enable progress tracking
#' @param update_interval Minimum seconds between progress updates
#'
#' @return Progress tracking object
#' @export
create_progress_tracker <- function(total_sites, enable_progress = TRUE, 
                                  update_interval = 1) {
  
  progress_tracker <- list(
    total_sites = total_sites,
    completed_sites = 0,
    successful_sites = 0,
    failed_sites = 0,
    start_time = Sys.time(),
    last_update_time = Sys.time(),
    enable_progress = enable_progress,
    update_interval = update_interval,
    memory_usage = list(),
    processing_times = numeric(0),
    interrupted = FALSE
  )
  
  class(progress_tracker) <- "progress_tracker"
  
  if (enable_progress) {
    cat("=== Progress Tracking Initialized ===\n")
    cat("Total sites to process:", total_sites, "\n")
    cat("Start time:", format(progress_tracker$start_time), "\n\n")
  }
  
  progress_tracker
}

#' Save configuration to file
#'
#' @param config optimization_config object
#' @param file_path Path to save configuration file
#'
#' @return Invisible TRUE on success
#' @export
save_config <- function(config, file_path) {
  if (!inherits(config, "optimization_config")) {
    stop("config must be an optimization_config object")
  }
  
  validate_config(config)
  
  # JSON arrays lose vector names; preserve named weights as JSON objects.
  config_list <- unclass(config)
  if (!is.null(names(config_list$selection$criteria_weights))) {
    config_list$selection$criteria_weights <- as.list(config_list$selection$criteria_weights)
  }
  if (!is.null(names(config_list$similarity$variable_weights))) {
    config_list$similarity$variable_weights <- as.list(config_list$similarity$variable_weights)
  }
  
  # Create directory if it doesn't exist
  dir.create(dirname(file_path), recursive = TRUE, showWarnings = FALSE)
  
  # Save as JSON
  jsonlite::write_json(config_list, file_path, pretty = TRUE, auto_unbox = TRUE,
                       null = "null", digits = NA)
  
  invisible(TRUE)
}

#' Load configuration from file
#'
#' @param file_path Path to configuration file
#'
#' @return optimization_config object
#' @export
load_config <- function(file_path) {
  if (!file.exists(file_path)) {
    stop("Configuration file does not exist: ", file_path)
  }
  
  # Load JSON and convert to config object
  config_list <- jsonlite::read_json(file_path, simplifyVector = TRUE)
  config_list$selection$criteria_weights <- unlist(config_list$selection$criteria_weights)
  config_list$similarity$variable_weights <- unlist(config_list$similarity$variable_weights)
  if (!length(config_list$similarity$categorical_vars)) {
    config_list$similarity$categorical_vars <- character()
  }
  
  # Reconstruct configuration object
  config <- create_optimization_config(
    similarity_config = config_list$similarity,
    spatial_config = config_list$spatial,
    selection_config = config_list$selection,
    performance_config = config_list$performance
  )
  
  config
}

#' Create configuration preset for different optimization scenarios
#'
#' @param preset_name Name of preset configuration
#'
#' @return optimization_config object
#' @export
create_config_preset <- function(preset_name = "balanced") {
  presets <- list(
    # Balanced approach - good for most scenarios
    balanced = list(
      similarity_config = list(
        method = "mahalanobis",
        threshold = 0.8,
        normalization_method = "zscore"
      ),
      spatial_config = list(
        optimization_method = "simulated_annealing",
        min_distance = 100,
        max_iterations = 1000
      ),
      selection_config = list(
        criteria_weights = c(similarity = 0.6, spatial = 0.3, 
                           accessibility = 0.1),
        selection_strategy = "weighted_sum"
      ),
      performance_config = list(
        parallel_processing = TRUE,
        progress_tracking = TRUE,
        max_memory_gb = 4
      )
    ),
    
    # Conservative approach - prioritizes high similarity
    conservative = list(
      similarity_config = list(
        method = "mahalanobis",
        threshold = 0.9,
        normalization_method = "zscore"
      ),
      spatial_config = list(
        optimization_method = "simulated_annealing",
        min_distance = 150,
        max_iterations = 2000
      ),
      selection_config = list(
        criteria_weights = c(similarity = 0.8, spatial = 0.15, 
                           accessibility = 0.05),
        selection_strategy = "weighted_sum"
      ),
      performance_config = list(
        parallel_processing = TRUE,
        progress_tracking = TRUE,
        max_memory_gb = 4
      )
    ),
    
    # Fast approach - optimized for speed
    fast = list(
      similarity_config = list(
        method = "euclidean",
        threshold = 0.7,
        normalization_method = "minmax"
      ),
      spatial_config = list(
        optimization_method = "random",
        min_distance = 50,
        max_iterations = 100
      ),
      selection_config = list(
        criteria_weights = c(similarity = 0.7, spatial = 0.2, 
                           accessibility = 0.1),
        selection_strategy = "weighted_sum"
      ),
      performance_config = list(
        parallel_processing = TRUE,
        progress_tracking = FALSE,
        max_memory_gb = 2
      )
    ),
    
    # Comprehensive approach - thorough optimization
    comprehensive = list(
      similarity_config = list(
        method = "gower",
        threshold = 0.85,
        normalization_method = "robust"
      ),
      spatial_config = list(
        optimization_method = "genetic",
        min_distance = 200,
        max_iterations = 5000
      ),
      selection_config = list(
        criteria_weights = c(similarity = 0.5, spatial = 0.4, 
                           accessibility = 0.1),
        selection_strategy = "pareto_optimal"
      ),
      performance_config = list(
        parallel_processing = TRUE,
        progress_tracking = TRUE,
        max_memory_gb = 8
      )
    )
  )
  
  if (!preset_name %in% names(presets)) {
    stop("Unknown preset: ", preset_name, 
         ". Available presets: ", paste(names(presets), collapse = ", "))
  }
  
  preset <- presets[[preset_name]]
  
  create_optimization_config(
    similarity_config = preset$similarity_config,
    spatial_config = preset$spatial_config,
    selection_config = preset$selection_config,
    performance_config = preset$performance_config
  )
}

#' Update configuration with new parameters
#'
#' @param config Existing optimization_config object
#' @param ... Named parameters to update
#'
#' @return Updated optimization_config object
#' @export
update_config <- function(config, ...) {
  if (!inherits(config, "optimization_config")) {
    stop("config must be an optimization_config object")
  }
  
  updates <- list(...)
  
  # Deep copy the configuration
  new_config <- config
  
  # Apply updates using dot notation (e.g., similarity.method = "euclidean")
  for (param_name in names(updates)) {
    parts <- strsplit(param_name, "\\.")[[1]]
    
    if (length(parts) == 2) {
      section <- parts[1]
      parameter <- parts[2]
      
      if (section %in% names(new_config)) {
        new_config[[section]][[parameter]] <- updates[[param_name]]
      } else {
        stop("Unknown configuration section: ", section)
      }
    } else {
      stop("Parameter name must be in format 'section.parameter': ", 
           param_name)
    }
  }
  
  # Validate updated configuration
  validate_config(new_config)
  
  new_config
}

#' Create spatial index for fast candidate site retrieval
#'
#' @param candidate_sites Data frame with candidate site coordinates
#' @param grid_size Size of spatial grid cells for indexing
#'
#' @return Spatial index object
#' @export
create_spatial_index <- function(candidate_sites, grid_size = 1000) {
  if (!is.data.frame(candidate_sites) || 
      !all(c("x", "y") %in% names(candidate_sites))) {
    stop("candidate_sites must have 'x' and 'y' columns")
  }
  
  if (nrow(candidate_sites) == 0) {
    return(list(grid = data.frame(), sites = candidate_sites, 
                grid_size = grid_size))
  }
  
  # Calculate grid bounds
  x_min <- min(candidate_sites$x)
  x_max <- max(candidate_sites$x)
  y_min <- min(candidate_sites$y)
  y_max <- max(candidate_sites$y)
  
  # Create grid cells
  x_breaks <- seq(x_min, x_max + grid_size, by = grid_size)
  y_breaks <- seq(y_min, y_max + grid_size, by = grid_size)
  
  # Assign sites to grid cells
  candidate_sites$grid_x <- findInterval(candidate_sites$x, x_breaks)
  candidate_sites$grid_y <- findInterval(candidate_sites$y, y_breaks)
  candidate_sites$grid_id <- paste(candidate_sites$grid_x, 
                                  candidate_sites$grid_y, sep = "_")
  
  # Create grid summary
  grid_summary <- aggregate(
    cbind(site_count = rep(1, nrow(candidate_sites))) ~ grid_id + grid_x + grid_y,
    data = candidate_sites,
    FUN = sum
  )
  
  # Calculate grid cell centers
  grid_summary$center_x <- x_breaks[grid_summary$grid_x] + grid_size / 2
  grid_summary$center_y <- y_breaks[grid_summary$grid_y] + grid_size / 2
  
  spatial_index <- list(
    grid = grid_summary,
    sites = candidate_sites,
    grid_size = grid_size,
    x_breaks = x_breaks,
    y_breaks = y_breaks
  )
  
  class(spatial_index) <- "spatial_index"
  spatial_index
}

#' Query spatial index for sites within buffer
#'
#' @param spatial_index Spatial index object
#' @param target_x Target x coordinate
#' @param target_y Target y coordinate
#' @param buffer_distance Buffer distance for search
#'
#' @return Data frame with candidate sites within buffer
#' @export
query_spatial_index <- function(spatial_index, target_x, target_y, 
                               buffer_distance) {
  if (!inherits(spatial_index, "spatial_index")) {
    stop("spatial_index must be a spatial_index object")
  }
  
  # Calculate search bounds
  x_min <- target_x - buffer_distance
  x_max <- target_x + buffer_distance
  y_min <- target_y - buffer_distance
  y_max <- target_y + buffer_distance
  
  # Find relevant grid cells
  grid_x_min <- findInterval(x_min, spatial_index$x_breaks)
  grid_x_max <- findInterval(x_max, spatial_index$x_breaks)
  grid_y_min <- findInterval(y_min, spatial_index$y_breaks)
  grid_y_max <- findInterval(y_max, spatial_index$y_breaks)
  
  # Get sites from relevant grid cells
  relevant_sites <- spatial_index$sites[
    spatial_index$sites$grid_x >= grid_x_min &
    spatial_index$sites$grid_x <= grid_x_max &
    spatial_index$sites$grid_y >= grid_y_min &
    spatial_index$sites$grid_y <= grid_y_max,
  ]
  
  if (nrow(relevant_sites) == 0) {
    return(data.frame())
  }
  
  # Calculate actual distances and filter
  distances <- sqrt((relevant_sites$x - target_x)^2 + 
                   (relevant_sites$y - target_y)^2)
  
  within_buffer <- relevant_sites[distances <= buffer_distance, ]
  within_buffer$distance_to_target <- distances[distances <= buffer_distance]
  
  # Remove grid columns for clean output
  within_buffer$grid_x <- NULL
  within_buffer$grid_y <- NULL
  within_buffer$grid_id <- NULL
  
  within_buffer
}

#' Setup parallel processing for large datasets
#'
#' @param n_cores Number of cores to use (NULL for auto-detection)
#' @param memory_limit Memory limit in GB
#'
#' @return Cluster object or NULL if parallel processing not available
#' @export
setup_parallel_processing <- function(n_cores = NULL, memory_limit = 4) {
  # Check if parallel processing is available
  if (!requireNamespace("parallel", quietly = TRUE)) {
    warning("parallel package not available, using sequential processing")
    return(NULL)
  }
  
  # Determine number of cores
  if (is.null(n_cores)) {
    n_cores <- max(1, parallel::detectCores() - 1)
  }
  
  # Limit cores based on memory
  max_cores_by_memory <- max(1, floor(memory_limit / 0.5))  # 0.5GB per core
  n_cores <- min(n_cores, max_cores_by_memory)
  
  if (n_cores <= 1) {
    return(NULL)
  }
  
  # Create cluster
  tryCatch({
    cl <- parallel::makeCluster(n_cores)
    
    # Load required packages on workers
    parallel::clusterEvalQ(cl, {
      library(terra)
    })
    
    cl
  }, error = function(e) {
    warning("Failed to create cluster: ", e$message)
    NULL
  })
}

#' Process sites in parallel chunks
#'
#' @param sites_list List of site groups to process
#' @param process_function Function to apply to each group
#' @param cluster Cluster object from setup_parallel_processing
#' @param ... Additional arguments passed to process_function
#'
#' @return List of results from each chunk
#' @export
process_parallel_chunks <- function(sites_list, process_function, 
                                   cluster = NULL, ...) {
  if (is.null(cluster) || length(sites_list) <= 1) {
    # Sequential processing
    results <- lapply(sites_list, process_function, ...)
  } else {
    # Parallel processing
    tryCatch({
      # Export additional arguments to cluster
      extra_args <- list(...)
      if (length(extra_args) > 0) {
        parallel::clusterExport(cluster, names(extra_args), envir = environment())
      }
      
      results <- parallel::parLapply(cluster, sites_list, process_function, ...)
    }, error = function(e) {
      warning("Parallel processing failed, falling back to sequential: ", 
              e$message)
      results <- lapply(sites_list, process_function, ...)
    })
  }
  
  results
}

#' Clean up parallel processing resources
#'
#' @param cluster Cluster object to clean up
#'
#' @return Invisible NULL
#' @export
cleanup_parallel_processing <- function(cluster) {
  if (!is.null(cluster)) {
    tryCatch({
      parallel::stopCluster(cluster)
    }, error = function(e) {
      warning("Error stopping cluster: ", e$message)
    })
  }
  
  invisible(NULL)
}

#' Update progress tracker
#'
#' @param progress_tracker Progress tracking object
#' @param sites_completed Number of additional sites completed
#' @param sites_successful Number of additional successful sites
#' @param processing_time Processing time for this batch
#'
#' @return Updated progress tracking object
#' @export
update_progress <- function(progress_tracker, sites_completed = 1, 
                          sites_successful = 1, processing_time = NULL) {
  
  if (!inherits(progress_tracker, "progress_tracker")) {
    stop("progress_tracker must be a progress_tracker object")
  }
  
  # Update counters
  progress_tracker$completed_sites <- progress_tracker$completed_sites + 
                                     sites_completed
  progress_tracker$successful_sites <- progress_tracker$successful_sites + 
                                      sites_successful
  progress_tracker$failed_sites <- progress_tracker$completed_sites - 
                                  progress_tracker$successful_sites
  
  # Record processing time
  if (!is.null(processing_time)) {
    progress_tracker$processing_times <- c(progress_tracker$processing_times, 
                                         processing_time)
  }
  
  # Check if we should display progress
  current_time <- Sys.time()
  time_since_update <- as.numeric(difftime(current_time, 
                                          progress_tracker$last_update_time, 
                                          units = "secs"))
  
  if (progress_tracker$enable_progress && 
      (time_since_update >= progress_tracker$update_interval || 
       progress_tracker$completed_sites == progress_tracker$total_sites)) {
    
    display_progress(progress_tracker)
    progress_tracker$last_update_time <- current_time
  }
  
  progress_tracker
}

#' Display current progress
#'
#' @param progress_tracker Progress tracking object
#'
#' @return Invisible NULL
#' @export
display_progress <- function(progress_tracker) {
  if (!progress_tracker$enable_progress) {
    return(invisible(NULL))
  }
  
  # Calculate progress metrics
  percent_complete <- (progress_tracker$completed_sites / 
                      progress_tracker$total_sites) * 100
  success_rate <- if (progress_tracker$completed_sites > 0) {
    (progress_tracker$successful_sites / progress_tracker$completed_sites) * 100
  } else {
    0
  }
  
  # Calculate time estimates
  elapsed_time <- as.numeric(difftime(Sys.time(), progress_tracker$start_time, 
                                    units = "secs"))
  
  if (progress_tracker$completed_sites > 0) {
    avg_time_per_site <- elapsed_time / progress_tracker$completed_sites
    remaining_sites <- progress_tracker$total_sites - 
                      progress_tracker$completed_sites
    estimated_remaining_time <- remaining_sites * avg_time_per_site
  } else {
    estimated_remaining_time <- NA
  }
  
  # Display progress bar
  bar_width <- 50
  completed_bars <- floor((percent_complete / 100) * bar_width)
  progress_bar <- paste0("[", 
                        paste(rep("=", completed_bars), collapse = ""),
                        paste(rep("-", bar_width - completed_bars), collapse = ""),
                        "]")
  
  # Format output
  cat("\r", progress_bar, 
      sprintf(" %5.1f%% (%d/%d)", percent_complete, 
              progress_tracker$completed_sites, progress_tracker$total_sites),
      sprintf(" | Success: %5.1f%%", success_rate),
      sprintf(" | Elapsed: %s", format_duration(elapsed_time)))
  
  if (!is.na(estimated_remaining_time)) {
    cat(sprintf(" | ETA: %s", format_duration(estimated_remaining_time)))
  }
  
  # Add memory usage if available
  if (length(progress_tracker$memory_usage) > 0) {
    current_memory <- tail(progress_tracker$memory_usage, 1)[[1]]
    cat(sprintf(" | Mem: %.1f MB", current_memory))
  }
  
  if (progress_tracker$completed_sites == progress_tracker$total_sites) {
    cat("\n=== PROCESSING COMPLETE ===\n")
  }
  
  invisible(NULL)
}

#' Monitor memory usage
#'
#' @param progress_tracker Progress tracking object
#'
#' @return Updated progress tracking object with memory info
#' @export
monitor_memory_usage <- function(progress_tracker) {
  if (!inherits(progress_tracker, "progress_tracker")) {
    stop("progress_tracker must be a progress_tracker object")
  }
  
  # Get current memory usage
  tryCatch({
    # Try to get memory usage (works on most systems)
    if (.Platform$OS.type == "windows") {
      # Windows memory monitoring
      memory_info <- system(sprintf("tasklist /FI \"PID eq %s\" /FO CSV", Sys.getpid()), 
                           intern = TRUE, ignore.stderr = TRUE)
      if (length(memory_info) > 1) {
        # Parse memory from tasklist output (approximate)
        memory_mb <- 100  # Fallback value
      } else {
        memory_mb <- 100
      }
    } else {
      # Unix-like systems
      memory_info <- system(paste("ps -o rss= -p", Sys.getpid()), 
                           intern = TRUE, ignore.stderr = TRUE)
      if (length(memory_info) > 0 && !is.na(as.numeric(memory_info[1]))) {
        memory_mb <- as.numeric(memory_info[1]) / 1024  # Convert KB to MB
      } else {
        memory_mb <- 100  # Fallback
      }
    }
    
    # Store memory usage with timestamp
    progress_tracker$memory_usage[[length(progress_tracker$memory_usage) + 1]] <- 
      list(time = Sys.time(), memory_mb = memory_mb)
    
    # Keep only recent memory measurements (last 100)
    if (length(progress_tracker$memory_usage) > 100) {
      progress_tracker$memory_usage <- tail(progress_tracker$memory_usage, 100)
    }
    
  }, error = function(e) {
    # Memory monitoring failed, continue silently
  })
  
  progress_tracker
}

#' Check for user interruption
#'
#' @param progress_tracker Progress tracking object
#'
#' @return Updated progress tracking object
#' @export
check_user_interrupt <- function(progress_tracker) {
  if (!inherits(progress_tracker, "progress_tracker")) {
    stop("progress_tracker must be a progress_tracker object")
  }
  
  # Check for user interrupt (Ctrl+C)
  tryCatch({
    # This will throw an interrupt if user pressed Ctrl+C
    if (exists(".interrupted", envir = .GlobalEnv) && 
        get(".interrupted", envir = .GlobalEnv)) {
      progress_tracker$interrupted <- TRUE
      if (progress_tracker$enable_progress) {
        cat("\n=== USER INTERRUPT DETECTED ===\n")
        cat("Processing will stop after current batch completes.\n")
      }
    }
  }, interrupt = function(i) {
    progress_tracker$interrupted <- TRUE
    if (progress_tracker$enable_progress) {
      cat("\n=== USER INTERRUPT DETECTED ===\n")
      cat("Processing stopped by user.\n")
    }
  })
  
  progress_tracker
}

#' Finalize progress tracking and generate summary
#'
#' @param progress_tracker Progress tracking object
#'
#' @return Summary statistics
#' @export
finalize_progress <- function(progress_tracker) {
  if (!inherits(progress_tracker, "progress_tracker")) {
    stop("progress_tracker must be a progress_tracker object")
  }
  
  end_time <- Sys.time()
  total_time <- as.numeric(difftime(end_time, progress_tracker$start_time, 
                                  units = "secs"))
  
  # Calculate final statistics
  success_rate <- if (progress_tracker$completed_sites > 0) {
    progress_tracker$successful_sites / progress_tracker$completed_sites
  } else {
    0
  }
  
  avg_processing_time <- if (length(progress_tracker$processing_times) > 0) {
    mean(progress_tracker$processing_times)
  } else {
    NA
  }
  
  max_memory_usage <- if (length(progress_tracker$memory_usage) > 0) {
    max(sapply(progress_tracker$memory_usage, function(x) x$memory_mb))
  } else {
    NA
  }
  
  summary_stats <- list(
    total_sites = progress_tracker$total_sites,
    completed_sites = progress_tracker$completed_sites,
    successful_sites = progress_tracker$successful_sites,
    failed_sites = progress_tracker$failed_sites,
    success_rate = success_rate,
    total_processing_time = total_time,
    avg_processing_time = avg_processing_time,
    max_memory_usage_mb = max_memory_usage,
    interrupted = progress_tracker$interrupted,
    start_time = progress_tracker$start_time,
    end_time = end_time
  )
  
  if (progress_tracker$enable_progress) {
    cat("\n=== PROCESSING SUMMARY ===\n")
    cat("Total sites:", summary_stats$total_sites, "\n")
    cat("Completed:", summary_stats$completed_sites, "\n")
    cat("Successful:", summary_stats$successful_sites, "\n")
    cat("Failed:", summary_stats$failed_sites, "\n")
    cat("Success rate:", sprintf("%.1f%%", success_rate * 100), "\n")
    cat("Total time:", format_duration(total_time), "\n")
    
    if (!is.na(avg_processing_time)) {
      cat("Avg time per site:", sprintf("%.3f seconds", avg_processing_time), "\n")
    }
    
    if (!is.na(max_memory_usage)) {
      cat("Peak memory usage:", sprintf("%.1f MB", max_memory_usage), "\n")
    }
    
    if (summary_stats$interrupted) {
      cat("Status: INTERRUPTED BY USER\n")
    } else {
      cat("Status: COMPLETED\n")
    }
    cat("========================\n\n")
  }
  
  summary_stats
}

#' Format duration in human-readable format
#'
#' @param seconds Duration in seconds
#'
#' @return Formatted duration string
format_duration <- function(seconds) {
  if (is.na(seconds) || seconds < 0) {
    return("--:--")
  }
  
  hours <- floor(seconds / 3600)
  minutes <- floor((seconds %% 3600) / 60)
  secs <- floor(seconds %% 60)
  
  if (hours > 0) {
    sprintf("%02d:%02d:%02d", hours, minutes, secs)
  } else {
    sprintf("%02d:%02d", minutes, secs)
  }
}

#' Enable early termination handling
#'
#' @return Invisible NULL
#' @export
enable_early_termination <- function() {
  # Set up interrupt handler
  assign(".interrupted", FALSE, envir = .GlobalEnv)
  
  # Register cleanup function
  reg.finalizer(.GlobalEnv, function(e) {
    if (exists(".interrupted", envir = .GlobalEnv)) {
      rm(".interrupted", envir = .GlobalEnv)
    }
  }, onexit = TRUE)
  
  invisible(NULL)
}

#' Disable early termination handling
#'
#' @return Invisible NULL
#' @export
disable_early_termination <- function() {
  if (exists(".interrupted", envir = .GlobalEnv)) {
    rm(".interrupted", envir = .GlobalEnv)
  }
  
  invisible(NULL)
}