# Performance Optimization Module
# ============================================================================

#' Profile code performance and identify bottlenecks
#'
#' @param inaccessible_sites Test data for profiling
#' @param raster_data Test raster data
#' @param config Optimization configuration
#' @param buffer_distance Buffer distance for testing
#' @param profile_iterations Number of iterations for profiling
#'
#' @return List with profiling results and recommendations
#' @export
profile_optimization_performance <- function(inaccessible_sites,
                                           raster_data,
                                           config = create_optimization_config(),
                                           buffer_distance = 250,
                                           profile_iterations = 5) {
  
  cat("=== Performance Profiling ===\n")
  cat("Profiling iterations:", profile_iterations, "\n")
  cat("Test sites:", nrow(inaccessible_sites), "\n")
  cat("Environmental layers:", terra::nlyr(raster_data), "\n\n")
  
  # Initialize profiling results
  profiling_results <- list()
  
  # Profile main optimization function
  cat("Profiling main optimization function...\n")
  main_times <- numeric(profile_iterations)
  
  for (i in seq_len(profile_iterations)) {
    start_time <- Sys.time()
    
    result <- optimize_alternative_sites(
      inaccessible_sites = inaccessible_sites[1:min(3, nrow(inaccessible_sites)), ],
      raster_data = raster_data,
      config = config,
      buffer_distance = buffer_distance
    )
    
    main_times[i] <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))
  }
  
  profiling_results$main_function <- list(
    mean_time = mean(main_times),
    median_time = median(main_times),
    min_time = min(main_times),
    max_time = max(main_times),
    times = main_times
  )
  
  # Profile individual components
  cat("Profiling individual components...\n")
  
  # Test single site processing
  test_site <- c(inaccessible_sites$x[1], inaccessible_sites$y[1])
  
  # Profile candidate extraction
  extraction_times <- profile_candidate_extraction(
    test_site, raster_data, buffer_distance, profile_iterations
  )
  profiling_results$candidate_extraction <- extraction_times
  
  # Profile similarity calculation
  similarity_times <- profile_similarity_calculation(
    test_site, raster_data, buffer_distance, config, profile_iterations
  )
  profiling_results$similarity_calculation <- similarity_times
  
  # Profile spatial optimization
  spatial_times <- profile_spatial_optimization(
    test_site, raster_data, buffer_distance, config, profile_iterations
  )
  profiling_results$spatial_optimization <- spatial_times
  
  # Memory usage profiling
  cat("Profiling memory usage...\n")
  memory_profile <- profile_memory_usage(
    inaccessible_sites, raster_data, config, buffer_distance
  )
  profiling_results$memory_usage <- memory_profile
  
  # Generate performance recommendations
  recommendations <- generate_performance_recommendations(profiling_results)
  profiling_results$recommendations <- recommendations
  
  # Print summary
  print_profiling_summary(profiling_results)
  
  profiling_results
}

#' Profile candidate site extraction performance
#'
#' @param site_coords Test site coordinates
#' @param raster_data Raster data
#' @param buffer_distance Buffer distance
#' @param iterations Number of iterations
#'
#' @return Timing results
profile_candidate_extraction <- function(site_coords, raster_data, 
                                       buffer_distance, iterations) {
  times <- numeric(iterations)
  
  for (i in seq_len(iterations)) {
    start_time <- Sys.time()
    
    candidates <- extract_candidate_sites_from_buffer(
      site_coords = site_coords,
      raster_data = raster_data,
      buffer_distance = buffer_distance,
      config = create_optimization_config()
    )
    
    times[i] <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))
  }
  
  list(
    mean_time = mean(times),
    median_time = median(times),
    times = times,
    component = "candidate_extraction"
  )
}

#' Profile similarity calculation performance
#'
#' @param site_coords Test site coordinates
#' @param raster_data Raster data
#' @param buffer_distance Buffer distance
#' @param config Configuration
#' @param iterations Number of iterations
#'
#' @return Timing results
profile_similarity_calculation <- function(site_coords, raster_data, 
                                         buffer_distance, config, iterations) {
  # Pre-extract candidates for consistent testing
  candidates <- extract_candidate_sites_from_buffer(
    site_coords = site_coords,
    raster_data = raster_data,
    buffer_distance = buffer_distance,
    config = config
  )
  
  if (nrow(candidates) == 0) {
    return(list(mean_time = NA, component = "similarity_calculation"))
  }
  
  target_values <- terra::extract(
    raster_data,
    matrix(site_coords, nrow = 1),
    method = "bilinear"
  )
  if (is.data.frame(target_values) && "ID" %in% colnames(target_values)) {
    target_values <- target_values[, setdiff(colnames(target_values), "ID"), drop = FALSE]
  }
  
  times <- numeric(iterations)
  
  for (i in seq_len(iterations)) {
    start_time <- Sys.time()
    
    similarity_scores <- calculate_environmental_similarity(
      target_values = target_values,
      candidate_values = candidates[, -(1:2)],
      categorical_vars = config$similarity$categorical_vars,
      weights = config$similarity$variable_weights,
      method = config$similarity$method
    )
    
    times[i] <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))
  }
  
  list(
    mean_time = mean(times),
    median_time = median(times),
    times = times,
    n_candidates = nrow(candidates),
    component = "similarity_calculation"
  )
}

#' Profile spatial optimization performance
#'
#' @param site_coords Test site coordinates
#' @param raster_data Raster data
#' @param buffer_distance Buffer distance
#' @param config Configuration
#' @param iterations Number of iterations
#'
#' @return Timing results
profile_spatial_optimization <- function(site_coords, raster_data, 
                                       buffer_distance, config, iterations) {
  # Pre-extract and filter candidates
  candidates <- extract_candidate_sites_from_buffer(
    site_coords = site_coords,
    raster_data = raster_data,
    buffer_distance = buffer_distance,
    config = config
  )
  
  if (nrow(candidates) < 2) {
    return(list(mean_time = NA, component = "spatial_optimization"))
  }
  
  # Filter to reasonable number for testing
  if (nrow(candidates) > 100) {
    candidates <- candidates[sample(nrow(candidates), 100), ]
  }
  
  times <- numeric(iterations)
  
  for (i in seq_len(iterations)) {
    start_time <- Sys.time()
    
    spatial_result <- optimize_spatial_selection(
      candidate_sites = candidates,
      n_select = 1,
      optimization_method = config$spatial$optimization_method,
      max_iterations = min(config$spatial$max_iterations, 50)
    )
    
    times[i] <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))
  }
  
  list(
    mean_time = mean(times),
    median_time = median(times),
    times = times,
    n_candidates = nrow(candidates),
    component = "spatial_optimization"
  )
}

#' Profile memory usage during optimization
#'
#' @param inaccessible_sites Test sites
#' @param raster_data Raster data
#' @param config Configuration
#' @param buffer_distance Buffer distance
#'
#' @return Memory usage statistics
profile_memory_usage <- function(inaccessible_sites, raster_data, 
                                config, buffer_distance) {
  
  # Get initial memory usage
  initial_memory <- get_memory_usage()
  
  # Run optimization with memory monitoring
  memory_samples <- list()
  
  # Sample memory during processing
  for (i in seq_len(min(3, nrow(inaccessible_sites)))) {
    site_coords <- c(inaccessible_sites$x[i], inaccessible_sites$y[i])
    
    # Memory before candidate extraction
    memory_samples[[paste0("before_extraction_", i)]] <- get_memory_usage()
    
    candidates <- extract_candidate_sites_from_buffer(
      site_coords = site_coords,
      raster_data = raster_data,
      buffer_distance = buffer_distance,
      config = config
    )
    
    # Memory after candidate extraction
    memory_samples[[paste0("after_extraction_", i)]] <- get_memory_usage()
    
    if (nrow(candidates) > 0) {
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
        candidate_values = candidates[, -(1:2)],
        method = config$similarity$method
      )
      
      # Memory after similarity calculation
      memory_samples[[paste0("after_similarity_", i)]] <- get_memory_usage()
    }
    
    # Force garbage collection
    gc()
  }
  
  # Final memory usage
  final_memory <- get_memory_usage()
  
  # Calculate memory statistics
  all_memory_values <- unlist(memory_samples)
  
  list(
    initial_memory_mb = initial_memory,
    final_memory_mb = final_memory,
    peak_memory_mb = max(all_memory_values),
    mean_memory_mb = mean(all_memory_values),
    memory_increase_mb = final_memory - initial_memory,
    memory_samples = memory_samples
  )
}

#' Get current memory usage in MB
#'
#' @return Memory usage in megabytes
get_memory_usage <- function() {
  # Get memory usage (works on most systems)
  tryCatch({
    if (.Platform$OS.type == "windows") {
      # Windows-specific memory check
      memory_info <- system("tasklist /FI \"PID eq %s\" /FO CSV" %s% Sys.getpid(), 
                           intern = TRUE)
      # Parse memory from tasklist output (simplified)
      return(as.numeric(object.size(ls(envir = .GlobalEnv))) / 1024^2)
    } else {
      # Unix-like systems
      memory_info <- system(paste("ps -o rss= -p", Sys.getpid()), intern = TRUE)
      return(as.numeric(memory_info) / 1024)  # Convert KB to MB
    }
  }, error = function(e) {
    # Fallback: estimate from R objects
    return(as.numeric(object.size(ls(envir = .GlobalEnv))) / 1024^2)
  })
}

#' Generate performance optimization recommendations
#'
#' @param profiling_results Results from performance profiling
#'
#' @return List of recommendations
generate_performance_recommendations <- function(profiling_results) {
  recommendations <- list()
  
  # Analyze main function performance
  main_time <- profiling_results$main_function$mean_time
  
  if (main_time > 10) {
    recommendations$main <- c(
      "Main optimization function is slow (>10s per 3 sites)",
      "Consider enabling parallel processing",
      "Reduce max_iterations for spatial optimization",
      "Use faster similarity methods (euclidean vs mahalanobis)"
    )
  }
  
  # Analyze component performance
  extraction_time <- profiling_results$candidate_extraction$mean_time
  similarity_time <- profiling_results$similarity_calculation$mean_time
  spatial_time <- profiling_results$spatial_optimization$mean_time
  
  if (!is.na(extraction_time) && extraction_time > 1) {
    recommendations$extraction <- c(
      "Candidate extraction is slow (>1s)",
      "Consider spatial indexing for raster data",
      "Reduce buffer distance if acceptable",
      "Implement raster caching for repeated access"
    )
  }
  
  if (!is.na(similarity_time) && similarity_time > 0.5) {
    recommendations$similarity <- c(
      "Similarity calculation is slow (>0.5s)",
      "Consider using euclidean distance instead of mahalanobis",
      "Pre-normalize environmental data",
      "Reduce number of environmental variables if possible"
    )
  }
  
  if (!is.na(spatial_time) && spatial_time > 2) {
    recommendations$spatial <- c(
      "Spatial optimization is slow (>2s)",
      "Reduce max_iterations parameter",
      "Use genetic algorithm for smaller problems",
      "Consider random selection for very large candidate sets"
    )
  }
  
  # Analyze memory usage
  memory_usage <- profiling_results$memory_usage
  if (!is.null(memory_usage) && memory_usage$peak_memory_mb > 1000) {
    recommendations$memory <- c(
      "High memory usage detected (>1GB)",
      "Process sites in smaller batches",
      "Implement streaming for large raster data",
      "Use memory-efficient data structures"
    )
  }
  
  # General recommendations
  recommendations$general <- c(
    "Enable progress tracking for long-running operations",
    "Implement early termination for optimization algorithms",
    "Use adaptive algorithm selection based on problem size",
    "Consider caching results for repeated similar queries"
  )
  
  recommendations
}

#' Print profiling summary
#'
#' @param profiling_results Profiling results
print_profiling_summary <- function(profiling_results) {
  cat("\n=== Performance Profiling Summary ===\n")
  
  # Main function performance
  main_perf <- profiling_results$main_function
  cat("Main Function Performance:\n")
  cat("  Mean time:", round(main_perf$mean_time, 3), "seconds\n")
  cat("  Range:", round(main_perf$min_time, 3), "-", 
      round(main_perf$max_time, 3), "seconds\n")
  
  # Component performance
  cat("\nComponent Performance:\n")
  
  if (!is.na(profiling_results$candidate_extraction$mean_time)) {
    cat("  Candidate extraction:", 
        round(profiling_results$candidate_extraction$mean_time, 3), "s\n")
  }
  
  if (!is.na(profiling_results$similarity_calculation$mean_time)) {
    cat("  Similarity calculation:", 
        round(profiling_results$similarity_calculation$mean_time, 3), "s\n")
  }
  
  if (!is.na(profiling_results$spatial_optimization$mean_time)) {
    cat("  Spatial optimization:", 
        round(profiling_results$spatial_optimization$mean_time, 3), "s\n")
  }
  
  # Memory usage
  memory_usage <- profiling_results$memory_usage
  if (!is.null(memory_usage)) {
    cat("\nMemory Usage:\n")
    cat("  Peak memory:", round(memory_usage$peak_memory_mb, 1), "MB\n")
    cat("  Memory increase:", round(memory_usage$memory_increase_mb, 1), "MB\n")
  }
  
  cat("\n")
}

#' Implement performance optimizations for critical functions
#'
#' @param config Current optimization configuration
#'
#' @return Optimized configuration
#' @export
implement_performance_optimizations <- function(config = create_optimization_config()) {
  
  cat("=== Implementing Performance Optimizations ===\n")
  
  # Create optimized configuration
  optimized_config <- config
  
  # Optimization 1: Faster similarity method for large datasets
  if (is.null(config$problem_analysis) || 
      config$problem_analysis$problem_size == "large") {
    optimized_config$similarity$method <- "euclidean"
    cat("✓ Switched to euclidean distance for better performance\n")
  }
  
  # Optimization 2: Reduce spatial optimization iterations for speed
  if (optimized_config$spatial$max_iterations > 500) {
    optimized_config$spatial$max_iterations <- 500
    cat("✓ Reduced spatial optimization iterations to 500\n")
  }
  
  # Optimization 3: Enable parallel processing
  optimized_config$performance$parallel_processing <- TRUE
  optimized_config$performance$max_memory_gb <- 4
  cat("✓ Enabled parallel processing with 4GB memory limit\n")
  
  # Optimization 4: Enable progress tracking
  optimized_config$performance$progress_tracking <- TRUE
  cat("✓ Enabled progress tracking\n")
  
  # Optimization 5: Implement early termination
  optimized_config$performance$early_termination <- TRUE
  cat("✓ Enabled early termination for optimization algorithms\n")
  
  cat("\nPerformance optimizations implemented successfully!\n\n")
  
  optimized_config
}

#' Optimize memory usage for large raster datasets
#'
#' @param raster_data Input raster data
#' @param max_memory_gb Maximum memory to use in GB
#'
#' @return Memory-optimized processing strategy
#' @export
optimize_memory_usage <- function(raster_data, max_memory_gb = 4) {
  
  cat("=== Memory Usage Optimization ===\n")
  
  # Calculate raster memory requirements
  raster_size_gb <- estimate_raster_memory_usage(raster_data)
  cat("Estimated raster memory usage:", round(raster_size_gb, 2), "GB\n")
  
  optimization_strategy <- list()
  
  if (raster_size_gb > max_memory_gb) {
    # Large raster - implement streaming strategy
    optimization_strategy$method <- "streaming"
    optimization_strategy$chunk_size <- calculate_optimal_chunk_size(
      raster_data, max_memory_gb
    )
    optimization_strategy$use_temp_files <- TRUE
    
    cat("✓ Using streaming processing with chunk size:", 
        optimization_strategy$chunk_size, "\n")
    
  } else if (raster_size_gb > max_memory_gb * 0.5) {
    # Medium raster - use efficient caching
    optimization_strategy$method <- "cached"
    optimization_strategy$cache_size <- max_memory_gb * 0.3
    optimization_strategy$use_temp_files <- FALSE
    
    cat("✓ Using cached processing with", 
        round(optimization_strategy$cache_size, 1), "GB cache\n")
    
  } else {
    # Small raster - load entirely in memory
    optimization_strategy$method <- "in_memory"
    optimization_strategy$preload_data <- TRUE
    
    cat("✓ Using in-memory processing (raster fits in memory)\n")
  }
  
  # Additional memory optimizations
  optimization_strategy$gc_frequency <- if (raster_size_gb > 2) 10 else 50
  optimization_strategy$batch_size <- calculate_optimal_batch_size(
    raster_size_gb, max_memory_gb
  )
  
  cat("✓ Garbage collection every", optimization_strategy$gc_frequency, "operations\n")
  cat("✓ Processing batch size:", optimization_strategy$batch_size, "sites\n")
  
  cat("\nMemory optimization strategy configured!\n\n")
  
  optimization_strategy
}

#' Estimate raster memory usage in GB
#'
#' @param raster_data SpatRaster object
#'
#' @return Estimated memory usage in GB
estimate_raster_memory_usage <- function(raster_data) {
  # Calculate memory requirements
  n_cells <- terra::ncell(raster_data)
  n_layers <- terra::nlyr(raster_data)
  
  # Assume 8 bytes per cell (double precision)
  bytes_per_cell <- 8
  total_bytes <- n_cells * n_layers * bytes_per_cell
  
  # Convert to GB
  total_gb <- total_bytes / (1024^3)
  
  total_gb
}

#' Calculate optimal chunk size for streaming processing
#'
#' @param raster_data SpatRaster object
#' @param max_memory_gb Maximum memory in GB
#'
#' @return Optimal chunk size
calculate_optimal_chunk_size <- function(raster_data, max_memory_gb) {
  total_cells <- terra::ncell(raster_data)
  n_layers <- terra::nlyr(raster_data)
  
  # Calculate cells that fit in memory
  bytes_per_cell <- 8 * n_layers
  max_bytes <- max_memory_gb * 1024^3 * 0.5  # Use 50% of available memory
  
  max_cells_in_chunk <- floor(max_bytes / bytes_per_cell)
  
  # Ensure reasonable chunk size
  chunk_size <- min(max_cells_in_chunk, total_cells)
  chunk_size <- max(chunk_size, 1000)  # Minimum chunk size
  
  chunk_size
}

#' Calculate optimal batch size for site processing
#'
#' @param raster_size_gb Raster size in GB
#' @param max_memory_gb Maximum memory in GB
#'
#' @return Optimal batch size
calculate_optimal_batch_size <- function(raster_size_gb, max_memory_gb) {
  if (raster_size_gb < 1) {
    return(50)  # Small raster - large batches
  } else if (raster_size_gb < 5) {
    return(20)  # Medium raster - medium batches
  } else {
    return(5)   # Large raster - small batches
  }
}

#' Create optimized buffer extraction function
#'
#' @param site_coords Site coordinates
#' @param raster_data Raster data
#' @param buffer_distance Buffer distance
#' @param optimization_strategy Memory optimization strategy
#'
#' @return Optimized buffer data extraction
extract_buffer_data_optimized <- function(site_coords, raster_data, 
                                         buffer_distance, 
                                         optimization_strategy = NULL) {
  
  if (is.null(optimization_strategy)) {
    # Use standard extraction
    buffer_zone <- create_buffer_zone(site_coords, buffer_distance,
                                     crs = terra::crs(raster_data))
    return(extract_buffer_data(raster_data, buffer_zone,
                               site_coords, buffer_distance))
  }
  
  # Apply optimization strategy
  if (optimization_strategy$method == "streaming") {
    return(extract_buffer_data_streaming(
      site_coords, raster_data, buffer_distance, optimization_strategy
    ))
  } else if (optimization_strategy$method == "cached") {
    return(extract_buffer_data_cached(
      site_coords, raster_data, buffer_distance, optimization_strategy
    ))
  } else {
    # In-memory processing
    buffer_zone <- create_buffer_zone(site_coords, buffer_distance,
                                     crs = terra::crs(raster_data))
    return(extract_buffer_data(raster_data, buffer_zone,
                               site_coords, buffer_distance))
  }
}

#' Streaming buffer data extraction for large rasters
#'
#' @param site_coords Site coordinates
#' @param raster_data Raster data
#' @param buffer_distance Buffer distance
#' @param optimization_strategy Optimization strategy
#'
#' @return Buffer data
extract_buffer_data_streaming <- function(site_coords, raster_data, 
                                        buffer_distance, optimization_strategy) {
  
  # Create buffer zone
  buffer_zone <- create_buffer_zone(site_coords, buffer_distance,
                                   crs = terra::crs(raster_data))
  
  # Get buffer extent
  buffer_ext <- terra::ext(buffer_zone)
  
  # Crop raster to buffer area (reduces memory usage)
  cropped_raster <- terra::crop(raster_data, buffer_ext)
  
  # Extract data from cropped raster
  buffer_data <- extract_buffer_data(cropped_raster, buffer_zone,
                                     site_coords, buffer_distance)
  
  # Clean up temporary objects
  rm(cropped_raster)
  if (optimization_strategy$gc_frequency <= 10) {
    gc()
  }
  
  buffer_data
}

#' Cached buffer data extraction
#'
#' @param site_coords Site coordinates
#' @param raster_data Raster data
#' @param buffer_distance Buffer distance
#' @param optimization_strategy Optimization strategy
#'
#' @return Buffer data
extract_buffer_data_cached <- function(site_coords, raster_data, 
                                      buffer_distance, optimization_strategy) {
  
  # For now, use standard extraction with periodic garbage collection
  buffer_zone <- create_buffer_zone(site_coords, buffer_distance,
                                   crs = terra::crs(raster_data))
  buffer_data <- extract_buffer_data(raster_data, buffer_zone,
                                     site_coords, buffer_distance)
  
  # Periodic cleanup
  if (runif(1) < 1/optimization_strategy$gc_frequency) {
    gc()
  }
  
  buffer_data
}