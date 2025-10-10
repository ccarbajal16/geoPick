# Performance Evaluation and Diagnostics Module
# ============================================================================

#' Calculate comprehensive similarity statistics
#'
#' @param similarity_scores Numeric vector of similarity scores (0-1 scale)
#' @param original_sites Data frame with original site coordinates and values
#' @param alternative_sites Data frame with alternative site coordinates and values
#' @param environmental_data Environmental raster data or data frame
#' @param confidence_level Confidence level for intervals (default 0.95)
#'
#' @return List with comprehensive similarity statistics
#' @export
calculate_similarity_statistics <- function(similarity_scores,
                                          original_sites = NULL,
                                          alternative_sites = NULL,
                                          environmental_data = NULL,
                                          confidence_level = 0.95) {
  # Validate inputs
  if (!is.numeric(similarity_scores)) {
    stop("similarity_scores must be numeric")
  }
  
  if (any(similarity_scores < 0 | similarity_scores > 1, na.rm = TRUE)) {
    warning("Some similarity scores are outside 0-1 range")
  }
  
  # Remove missing values for calculations
  valid_scores <- similarity_scores[!is.na(similarity_scores)]
  
  if (length(valid_scores) == 0) {
    warning("No valid similarity scores found")
    return(list(
      basic_stats = list(
        count = 0,
        mean = NA,
        median = NA,
        sd = NA,
        min = NA,
        max = NA,
        q25 = NA,
        q75 = NA
      ),
      distribution_stats = list(),
      confidence_intervals = list(),
      variable_breakdown = list()
    ))
  }
  
  # Basic descriptive statistics
  basic_stats <- list(
    count = length(valid_scores),
    mean = mean(valid_scores),
    median = stats::median(valid_scores),
    sd = sd(valid_scores),
    min = min(valid_scores),
    max = max(valid_scores),
    q25 = quantile(valid_scores, 0.25),
    q75 = quantile(valid_scores, 0.75)
  )
  
  # Distribution characteristics
  distribution_stats <- calculate_distribution_metrics(valid_scores)
  
  # Confidence intervals
  confidence_intervals <- calculate_confidence_intervals(
    valid_scores, 
    confidence_level
  )
  
  # Variable-specific breakdown if data provided
  variable_breakdown <- list()
  if (!is.null(original_sites) && !is.null(alternative_sites) && 
      !is.null(environmental_data)) {
    variable_breakdown <- calculate_variable_similarity_breakdown(
      original_sites,
      alternative_sites,
      environmental_data
    )
  }
  
  # Compile results
  similarity_stats <- list(
    basic_stats = basic_stats,
    distribution_stats = distribution_stats,
    confidence_intervals = confidence_intervals,
    variable_breakdown = variable_breakdown,
    quality_assessment = assess_similarity_quality(valid_scores)
  )
  
  class(similarity_stats) <- "similarity_statistics"
  similarity_stats
}

#' Calculate distribution metrics for similarity scores
#'
#' @param scores Numeric vector of valid similarity scores
#'
#' @return List with distribution metrics
calculate_distribution_metrics <- function(scores) {
  if (length(scores) < 2) {
    return(list(
      skewness = NA,
      kurtosis = NA,
      normality_test = NA,
      outlier_count = 0,
      outlier_indices = integer(0)
    ))
  }
  
  # Calculate skewness (measure of asymmetry)
  skewness <- calculate_skewness(scores)
  
  # Calculate kurtosis (measure of tail heaviness)
  kurtosis <- calculate_kurtosis(scores)
  
  # Test for normality (Shapiro-Wilk if n <= 5000, otherwise Anderson-Darling)
  normality_test <- test_normality(scores)
  
  # Identify outliers using IQR method
  outliers <- identify_outliers(scores)
  
  list(
    skewness = skewness,
    kurtosis = kurtosis,
    normality_test = normality_test,
    outlier_count = length(outliers$indices),
    outlier_indices = outliers$indices,
    outlier_values = outliers$values
  )
}

#' Calculate confidence intervals for similarity assessments
#'
#' @param scores Numeric vector of similarity scores
#' @param confidence_level Confidence level (default 0.95)
#'
#' @return List with confidence intervals
calculate_confidence_intervals <- function(scores, confidence_level = 0.95) {
  if (length(scores) < 2) {
    return(list(
      mean_ci = c(NA, NA),
      median_ci = c(NA, NA),
      proportion_high_ci = c(NA, NA)
    ))
  }
  
  alpha <- 1 - confidence_level
  
  # Confidence interval for mean (t-distribution)
  mean_score <- mean(scores)
  se_mean <- sd(scores) / sqrt(length(scores))
  t_critical <- qt(1 - alpha/2, df = length(scores) - 1)
  mean_ci <- c(
    mean_score - t_critical * se_mean,
    mean_score + t_critical * se_mean
  )
  
  # Confidence interval for median (bootstrap method)
  median_ci <- bootstrap_median_ci(scores, confidence_level)
  
  # Confidence interval for proportion of high-quality matches (>0.8)
  high_quality_threshold <- 0.8
  proportion_high <- mean(scores > high_quality_threshold)
  n <- length(scores)
  
  if (n > 0 && proportion_high > 0 && proportion_high < 1) {
    # Wilson score interval for proportion
    z_critical <- qnorm(1 - alpha/2)
    p_hat <- proportion_high
    
    denominator <- 1 + z_critical^2 / n
    center <- (p_hat + z_critical^2 / (2 * n)) / denominator
    margin <- z_critical * sqrt(p_hat * (1 - p_hat) / n + z_critical^2 / (4 * n^2)) / denominator
    
    proportion_high_ci <- c(
      max(0, center - margin),
      min(1, center + margin)
    )
  } else {
    proportion_high_ci <- c(proportion_high, proportion_high)
  }
  
  list(
    mean_ci = mean_ci,
    median_ci = median_ci,
    proportion_high_ci = proportion_high_ci,
    confidence_level = confidence_level
  )
}

#' Calculate variable-specific similarity breakdown
#'
#' @param original_sites Data frame with original site data
#' @param alternative_sites Data frame with alternative site data
#' @param environmental_data Environmental data
#'
#' @return List with variable-specific similarity metrics
calculate_variable_similarity_breakdown <- function(original_sites,
                                                   alternative_sites,
                                                   environmental_data) {
  # Extract environmental variable names
  if (is.data.frame(environmental_data)) {
    env_vars <- names(environmental_data)
  } else if ("environmental_values" %in% names(original_sites)) {
    env_vars <- names(original_sites$environmental_values)
  } else {
    warning("Cannot determine environmental variables")
    return(list())
  }
  
  variable_stats <- list()
  
  for (var in env_vars) {
    # Extract variable values for original and alternative sites
    if (is.data.frame(environmental_data)) {
      original_values <- environmental_data[[var]][seq_len(nrow(original_sites))]
      alt_values <- environmental_data[[var]][(nrow(original_sites) + 1):nrow(environmental_data)]
    } else {
      original_values <- original_sites$environmental_values[[var]]
      alt_values <- alternative_sites$environmental_values[[var]]
    }
    
    # Calculate variable-specific similarity metrics
    var_stats <- calculate_single_variable_similarity(
      original_values,
      alt_values,
      var_name = var
    )
    
    variable_stats[[var]] <- var_stats
  }
  
  variable_stats
}

#' Calculate similarity metrics for a single environmental variable
#'
#' @param original_values Values from original sites
#' @param alternative_values Values from alternative sites
#' @param var_name Variable name for labeling
#'
#' @return List with single variable similarity metrics
calculate_single_variable_similarity <- function(original_values,
                                               alternative_values,
                                               var_name = "variable") {
  # Remove missing values
  orig_clean <- original_values[!is.na(original_values)]
  alt_clean <- alternative_values[!is.na(alternative_values)]
  
  if (length(orig_clean) == 0 || length(alt_clean) == 0) {
    return(list(
      variable = var_name,
      mean_difference = NA,
      range_overlap = NA,
      distribution_similarity = NA,
      correlation = NA
    ))
  }
  
  # Mean difference (normalized by original range)
  orig_range <- diff(range(orig_clean))
  if (orig_range == 0) orig_range <- 1
  
  mean_diff <- abs(mean(orig_clean) - mean(alt_clean)) / orig_range
  
  # Range overlap calculation
  orig_min <- min(orig_clean)
  orig_max <- max(orig_clean)
  alt_min <- min(alt_clean)
  alt_max <- max(alt_clean)
  
  overlap_min <- max(orig_min, alt_min)
  overlap_max <- min(orig_max, alt_max)
  
  if (overlap_max > overlap_min) {
    overlap_length <- overlap_max - overlap_min
    total_range <- max(orig_max, alt_max) - min(orig_min, alt_min)
    range_overlap <- overlap_length / total_range
  } else {
    range_overlap <- 0
  }
  
  # Distribution similarity (Kolmogorov-Smirnov test)
  if (length(orig_clean) > 1 && length(alt_clean) > 1) {
    ks_test <- ks.test(orig_clean, alt_clean)
    distribution_similarity <- 1 - ks_test$statistic  # Convert to similarity
  } else {
    distribution_similarity <- NA
  }
  
  # Correlation (if paired data available)
  if (length(orig_clean) == length(alt_clean)) {
    correlation <- cor(orig_clean, alt_clean, use = "complete.obs")
  } else {
    correlation <- NA
  }
  
  list(
    variable = var_name,
    mean_difference = mean_diff,
    range_overlap = range_overlap,
    distribution_similarity = as.numeric(distribution_similarity),
    correlation = correlation,
    original_stats = list(
      mean = mean(orig_clean),
      sd = sd(orig_clean),
      range = range(orig_clean)
    ),
    alternative_stats = list(
      mean = mean(alt_clean),
      sd = sd(alt_clean),
      range = range(alt_clean)
    )
  )
}

#' Assess overall similarity quality
#'
#' @param scores Numeric vector of similarity scores
#'
#' @return List with quality assessment
assess_similarity_quality <- function(scores) {
  if (length(scores) == 0) {
    return(list(
      overall_quality = "insufficient_data",
      quality_score = NA,
      recommendations = "No valid similarity scores available"
    ))
  }
  
  mean_score <- mean(scores)
  
  # Quality thresholds
  excellent_threshold <- 0.9
  good_threshold <- 0.8
  acceptable_threshold <- 0.6
  
  # Calculate quality metrics
  excellent_count <- sum(scores >= excellent_threshold)
  good_count <- sum(scores >= good_threshold)
  acceptable_count <- sum(scores >= acceptable_threshold)
  
  excellent_prop <- excellent_count / length(scores)
  good_prop <- good_count / length(scores)
  acceptable_prop <- acceptable_count / length(scores)
  
  # Determine overall quality
  if (mean_score >= excellent_threshold && excellent_prop >= 0.8) {
    overall_quality <- "excellent"
    quality_score <- 5
  } else if (mean_score >= good_threshold && good_prop >= 0.7) {
    overall_quality <- "good"
    quality_score <- 4
  } else if (mean_score >= acceptable_threshold && acceptable_prop >= 0.6) {
    overall_quality <- "acceptable"
    quality_score <- 3
  } else if (mean_score >= 0.4) {
    overall_quality <- "poor"
    quality_score <- 2
  } else {
    overall_quality <- "very_poor"
    quality_score <- 1
  }
  
  # Generate recommendations
  recommendations <- generate_similarity_recommendations(
    mean_score, excellent_prop, good_prop, acceptable_prop
  )
  
  list(
    overall_quality = overall_quality,
    quality_score = quality_score,
    mean_score = mean_score,
    excellent_proportion = excellent_prop,
    good_proportion = good_prop,
    acceptable_proportion = acceptable_prop,
    recommendations = recommendations
  )
}

#' Generate recommendations for improving similarity
#'
#' @param mean_score Mean similarity score
#' @param excellent_prop Proportion of excellent scores
#' @param good_prop Proportion of good scores
#' @param acceptable_prop Proportion of acceptable scores
#'
#' @return Character vector of recommendations
generate_similarity_recommendations <- function(mean_score, excellent_prop, 
                                              good_prop, acceptable_prop) {
  recommendations <- character(0)
  
  if (mean_score < 0.6) {
    recommendations <- c(recommendations,
      "Consider expanding buffer distances to increase candidate pool",
      "Review environmental variable selection and weighting",
      "Check for data quality issues in environmental layers"
    )
  }
  
  if (excellent_prop < 0.3) {
    recommendations <- c(recommendations,
      "Consider stricter similarity thresholds",
      "Evaluate variable importance weights",
      "Review distance metric selection (Mahalanobis vs Euclidean vs Gower)"
    )
  }
  
  if (acceptable_prop < 0.5) {
    recommendations <- c(recommendations,
      "Consider relaxing spatial constraints",
      "Increase search radius for candidate sites",
      "Review missing value handling strategy"
    )
  }
  
  if (length(recommendations) == 0) {
    recommendations <- "Similarity quality is satisfactory"
  }
  
  recommendations
}

# Helper functions for statistical calculations
# ============================================================================

#' Calculate skewness of a numeric vector
#'
#' @param x Numeric vector
#'
#' @return Skewness value
calculate_skewness <- function(x) {
  if (length(x) < 3) return(NA)
  
  n <- length(x)
  mean_x <- mean(x)
  sd_x <- sd(x)
  
  if (sd_x == 0) return(0)
  
  skew <- sum((x - mean_x)^3) / ((n - 1) * sd_x^3)
  skew
}

#' Calculate kurtosis of a numeric vector
#'
#' @param x Numeric vector
#'
#' @return Kurtosis value (excess kurtosis)
calculate_kurtosis <- function(x) {
  if (length(x) < 4) return(NA)
  
  n <- length(x)
  mean_x <- mean(x)
  sd_x <- sd(x)
  
  if (sd_x == 0) return(0)
  
  kurt <- sum((x - mean_x)^4) / ((n - 1) * sd_x^4) - 3
  kurt
}

#' Test for normality of similarity scores
#'
#' @param x Numeric vector
#'
#' @return List with test results
test_normality <- function(x) {
  if (length(x) < 3) {
    return(list(
      test = "insufficient_data",
      p_value = NA,
      is_normal = NA
    ))
  }
  
  if (length(x) <= 5000) {
    # Use Shapiro-Wilk test for smaller samples
    test_result <- shapiro.test(x)
    test_name <- "shapiro_wilk"
  } else {
    # Use Anderson-Darling test for larger samples
    # Note: This would require the nortest package
    # For now, use a simple approach
    test_result <- list(
      statistic = NA,
      p.value = NA
    )
    test_name <- "large_sample_approximation"
    warning("Large sample size: normality test approximated")
  }
  
  list(
    test = test_name,
    statistic = test_result$statistic,
    p_value = test_result$p.value,
    is_normal = if (!is.na(test_result$p.value)) test_result$p.value > 0.05 else NA
  )
}

#' Identify outliers using IQR method
#'
#' @param x Numeric vector
#'
#' @return List with outlier indices and values
identify_outliers <- function(x) {
  if (length(x) < 4) {
    return(list(
      indices = integer(0),
      values = numeric(0)
    ))
  }
  
  q1 <- quantile(x, 0.25)
  q3 <- quantile(x, 0.75)
  iqr <- q3 - q1
  
  lower_bound <- q1 - 1.5 * iqr
  upper_bound <- q3 + 1.5 * iqr
  
  outlier_indices <- which(x < lower_bound | x > upper_bound)
  outlier_values <- x[outlier_indices]
  
  list(
    indices = outlier_indices,
    values = outlier_values,
    bounds = c(lower_bound, upper_bound)
  )
}

#' Bootstrap confidence interval for median
#'
#' @param x Numeric vector
#' @param confidence_level Confidence level
#' @param n_bootstrap Number of bootstrap samples
#'
#' @return Confidence interval for median
bootstrap_median_ci <- function(x, confidence_level = 0.95, n_bootstrap = 1000) {
  if (length(x) < 2) {
    return(c(NA, NA))
  }
  
  alpha <- 1 - confidence_level
  
  # Generate bootstrap samples
  bootstrap_medians <- replicate(n_bootstrap, {
    sample_indices <- sample(length(x), replace = TRUE)
    stats::median(x[sample_indices])
  })
  
  # Calculate percentile confidence interval
  ci_lower <- quantile(bootstrap_medians, alpha/2)
  ci_upper <- quantile(bootstrap_medians, 1 - alpha/2)
  
  c(ci_lower, ci_upper)
}

# Print method for similarity_statistics
#' @export
print.similarity_statistics <- function(x, ...) {
  cat("Similarity Statistics Summary\n")
  cat("=============================\n")
  
  cat("Basic Statistics:\n")
  cat("  Count:", x$basic_stats$count, "\n")
  cat("  Mean:", round(x$basic_stats$mean, 3), "\n")
  cat("  Median:", round(x$basic_stats$median, 3), "\n")
  cat("  SD:", round(x$basic_stats$sd, 3), "\n")
  cat("  Range:", round(x$basic_stats$min, 3), "-", round(x$basic_stats$max, 3), "\n")
  
  cat("\nQuality Assessment:\n")
  cat("  Overall Quality:", x$quality_assessment$overall_quality, "\n")
  cat("  Quality Score:", x$quality_assessment$quality_score, "/5\n")
  
  if (length(x$variable_breakdown) > 0) {
    cat("\nVariable Breakdown Available for", length(x$variable_breakdown), "variables\n")
  }
  
  cat("\nConfidence Intervals (", x$confidence_intervals$confidence_level * 100, "%):\n", sep = "")
  cat("  Mean:", round(x$confidence_intervals$mean_ci[1], 3), "-", 
      round(x$confidence_intervals$mean_ci[2], 3), "\n")
}

# Spatial Distribution Evaluation Functions
# ============================================================================

#' Evaluate spatial distribution quality of alternative sites
#'
#' @param alternative_sites Data frame with alternative site coordinates
#' @param original_sites Data frame with original site coordinates (optional)
#' @param existing_sites Data frame with existing accessible sites (optional)
#' @param study_area_bounds List with study area boundaries (optional)
#'
#' @return List with spatial distribution metrics
#' @export
evaluate_spatial_distribution <- function(alternative_sites,
                                         original_sites = NULL,
                                         existing_sites = NULL,
                                         study_area_bounds = NULL) {
  # Validate inputs
  if (!is.data.frame(alternative_sites) || 
      !all(c("x", "y") %in% names(alternative_sites))) {
    stop("alternative_sites must be a data frame with 'x' and 'y' columns")
  }
  
  if (nrow(alternative_sites) == 0) {
    warning("No alternative sites provided")
    return(list(
      spatial_pattern_metrics = list(),
      clustering_analysis = list(),
      distribution_comparison = list(),
      coverage_assessment = list()
    ))
  }
  
  # Extract coordinates
  alt_coords <- alternative_sites[, c("x", "y")]
  
  # Calculate spatial pattern metrics
  spatial_metrics <- calculate_spatial_pattern_metrics(alt_coords)
  
  # Perform clustering analysis
  clustering_analysis <- analyze_spatial_clustering(alt_coords)
  
  # Compare with original distribution if available
  distribution_comparison <- list()
  if (!is.null(original_sites)) {
    distribution_comparison <- compare_spatial_distributions(
      alt_coords,
      original_sites[, c("x", "y")]
    )
  }
  
  # Assess coverage if study area provided
  coverage_assessment <- list()
  if (!is.null(study_area_bounds)) {
    coverage_assessment <- assess_spatial_coverage(
      alt_coords,
      study_area_bounds
    )
  }
  
  # Compile results
  spatial_evaluation <- list(
    spatial_pattern_metrics = spatial_metrics,
    clustering_analysis = clustering_analysis,
    distribution_comparison = distribution_comparison,
    coverage_assessment = coverage_assessment,
    quality_summary = summarize_spatial_quality(
      spatial_metrics, 
      clustering_analysis,
      distribution_comparison
    )
  )
  
  class(spatial_evaluation) <- "spatial_evaluation"
  spatial_evaluation
}

#' Calculate spatial pattern quality metrics
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return List with spatial pattern metrics
calculate_spatial_pattern_metrics <- function(coordinates) {
  if (nrow(coordinates) < 2) {
    return(list(
      mean_nearest_neighbor = NA,
      nearest_neighbor_index = NA,
      mean_distance_to_centroid = NA,
      spatial_dispersion_index = NA,
      convex_hull_area = NA
    ))
  }
  
  # Calculate nearest neighbor distances
  nn_distances <- calculate_nearest_neighbor_distances(coordinates)
  mean_nn_distance <- mean(nn_distances)
  
  # Calculate nearest neighbor index (observed vs expected under CSR)
  nn_index <- calculate_nearest_neighbor_index(coordinates, nn_distances)
  
  # Calculate distances to centroid
  centroid <- c(mean(coordinates$x), mean(coordinates$y))
  distances_to_centroid <- sqrt(
    (coordinates$x - centroid[1])^2 + 
    (coordinates$y - centroid[2])^2
  )
  mean_distance_to_centroid <- mean(distances_to_centroid)
  
  # Calculate spatial dispersion index
  dispersion_index <- calculate_spatial_dispersion_index(coordinates)
  
  # Calculate convex hull area
  hull_area <- calculate_convex_hull_area(coordinates)
  
  list(
    mean_nearest_neighbor = mean_nn_distance,
    nearest_neighbor_index = nn_index,
    mean_distance_to_centroid = mean_distance_to_centroid,
    spatial_dispersion_index = dispersion_index,
    convex_hull_area = hull_area,
    centroid = centroid,
    n_sites = nrow(coordinates)
  )
}

#' Analyze spatial clustering patterns
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return List with clustering analysis results
analyze_spatial_clustering <- function(coordinates) {
  if (nrow(coordinates) < 3) {
    return(list(
      clustering_coefficient = NA,
      spatial_autocorrelation = NA,
      cluster_detection = list(),
      regularity_assessment = NA
    ))
  }
  
  # Calculate clustering coefficient
  clustering_coeff <- calculate_clustering_coefficient(coordinates)
  
  # Calculate spatial autocorrelation (Moran's I approximation)
  spatial_autocorr <- calculate_spatial_autocorrelation(coordinates)
  
  # Detect clusters using density-based approach
  cluster_detection <- detect_spatial_clusters(coordinates)
  
  # Assess regularity vs randomness vs clustering
  regularity_assessment <- assess_spatial_regularity(coordinates)
  
  list(
    clustering_coefficient = clustering_coeff,
    spatial_autocorrelation = spatial_autocorr,
    cluster_detection = cluster_detection,
    regularity_assessment = regularity_assessment
  )
}

#' Compare spatial distributions between alternative and original sites
#'
#' @param alternative_coords Alternative site coordinates
#' @param original_coords Original site coordinates
#'
#' @return List with distribution comparison metrics
compare_spatial_distributions <- function(alternative_coords, original_coords) {
  # Calculate metrics for both distributions
  alt_metrics <- calculate_spatial_pattern_metrics(alternative_coords)
  orig_metrics <- calculate_spatial_pattern_metrics(original_coords)
  
  # Compare key metrics
  nn_ratio <- alt_metrics$mean_nearest_neighbor / orig_metrics$mean_nearest_neighbor
  centroid_distance <- sqrt(
    sum((alt_metrics$centroid - orig_metrics$centroid)^2)
  )
  
  # Compare convex hull areas
  area_ratio <- alt_metrics$convex_hull_area / orig_metrics$convex_hull_area
  
  # Compare spatial dispersion
  dispersion_ratio <- alt_metrics$spatial_dispersion_index / 
                     orig_metrics$spatial_dispersion_index
  
  # Overall similarity assessment
  similarity_score <- calculate_distribution_similarity_score(
    alt_metrics, orig_metrics
  )
  
  list(
    nearest_neighbor_ratio = nn_ratio,
    centroid_shift_distance = centroid_distance,
    area_ratio = area_ratio,
    dispersion_ratio = dispersion_ratio,
    similarity_score = similarity_score,
    alternative_metrics = alt_metrics,
    original_metrics = orig_metrics
  )
}

#' Assess spatial coverage of study area
#'
#' @param coordinates Site coordinates
#' @param study_bounds Study area boundaries
#'
#' @return List with coverage assessment
assess_spatial_coverage <- function(coordinates, study_bounds) {
  # Calculate coverage metrics based on study area
  # This is a simplified implementation
  
  if (is.null(study_bounds$xmin) || is.null(study_bounds$xmax) ||
      is.null(study_bounds$ymin) || is.null(study_bounds$ymax)) {
    warning("Study bounds must include xmin, xmax, ymin, ymax")
    return(list(coverage_proportion = NA))
  }
  
  # Calculate bounding box of sites
  site_xmin <- min(coordinates$x)
  site_xmax <- max(coordinates$x)
  site_ymin <- min(coordinates$y)
  site_ymax <- max(coordinates$y)
  
  # Calculate coverage as proportion of study area covered
  study_width <- study_bounds$xmax - study_bounds$xmin
  study_height <- study_bounds$ymax - study_bounds$ymin
  study_area <- study_width * study_height
  
  site_width <- site_xmax - site_xmin
  site_height <- site_ymax - site_ymin
  site_area <- site_width * site_height
  
  coverage_proportion <- min(1.0, site_area / study_area)
  
  # Check if sites are within study bounds
  sites_in_bounds <- all(
    coordinates$x >= study_bounds$xmin & coordinates$x <= study_bounds$xmax &
    coordinates$y >= study_bounds$ymin & coordinates$y <= study_bounds$ymax
  )
  
  list(
    coverage_proportion = coverage_proportion,
    sites_within_bounds = sites_in_bounds,
    study_area = study_area,
    sites_bounding_area = site_area
  )
}

# Helper functions for spatial analysis
# ============================================================================

#' Calculate nearest neighbor distances
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return Vector of nearest neighbor distances
calculate_nearest_neighbor_distances <- function(coordinates) {
  n <- nrow(coordinates)
  nn_distances <- numeric(n)
  
  for (i in seq_len(n)) {
    # Calculate distances to all other points
    distances <- sqrt(
      (coordinates$x[i] - coordinates$x[-i])^2 + 
      (coordinates$y[i] - coordinates$y[-i])^2
    )
    nn_distances[i] <- min(distances)
  }
  
  nn_distances
}

#' Calculate nearest neighbor index
#'
#' @param coordinates Data frame with x, y coordinates
#' @param nn_distances Vector of nearest neighbor distances
#'
#' @return Nearest neighbor index value
calculate_nearest_neighbor_index <- function(coordinates, nn_distances) {
  # Observed mean nearest neighbor distance
  observed_mean <- mean(nn_distances)
  
  # Expected mean under complete spatial randomness (CSR)
  n <- nrow(coordinates)
  area <- calculate_convex_hull_area(coordinates)
  
  if (area <= 0 || n <= 1) {
    return(NA)
  }
  
  density <- n / area
  expected_mean <- 1 / (2 * sqrt(density))
  
  # Nearest neighbor index
  nn_index <- observed_mean / expected_mean
  
  nn_index
}

#' Calculate spatial dispersion index
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return Spatial dispersion index
calculate_spatial_dispersion_index <- function(coordinates) {
  if (nrow(coordinates) < 2) return(NA)
  
  # Calculate centroid
  centroid_x <- mean(coordinates$x)
  centroid_y <- mean(coordinates$y)
  
  # Calculate distances from centroid
  distances <- sqrt(
    (coordinates$x - centroid_x)^2 + 
    (coordinates$y - centroid_y)^2
  )
  
  # Dispersion index as coefficient of variation of distances
  mean_distance <- mean(distances)
  sd_distance <- sd(distances)
  
  if (mean_distance == 0) return(0)
  
  dispersion_index <- sd_distance / mean_distance
  dispersion_index
}

#' Calculate convex hull area
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return Convex hull area
calculate_convex_hull_area <- function(coordinates) {
  if (nrow(coordinates) < 3) return(0)
  
  # Find convex hull using gift wrapping algorithm (simplified)
  hull_indices <- convex_hull_indices(coordinates)
  
  if (length(hull_indices) < 3) return(0)
  
  # Calculate area using shoelace formula
  hull_coords <- coordinates[hull_indices, ]
  n <- nrow(hull_coords)
  
  area <- 0
  for (i in seq_len(n)) {
    j <- if (i == n) 1 else i + 1
    area <- area + hull_coords$x[i] * hull_coords$y[j]
    area <- area - hull_coords$x[j] * hull_coords$y[i]
  }
  
  abs(area) / 2
}

#' Find convex hull indices (simplified implementation)
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return Vector of indices forming convex hull
convex_hull_indices <- function(coordinates) {
  n <- nrow(coordinates)
  if (n < 3) return(seq_len(n))
  
  # Find leftmost point
  leftmost <- which.min(coordinates$x)
  
  hull <- c(leftmost)
  current <- leftmost
  
  repeat {
    next_point <- if (current == 1) 2 else 1
    
    for (i in seq_len(n)) {
      if (i == current) next
      
      # Check if point i is more counterclockwise than next_point
      if (cross_product(coordinates[current, ], coordinates[next_point, ], 
                       coordinates[i, ]) > 0) {
        next_point <- i
      }
    }
    
    current <- next_point
    if (current == leftmost) break
    hull <- c(hull, current)
    
    # Prevent infinite loops
    if (length(hull) > n) break
  }
  
  hull
}

#' Calculate cross product for orientation test
#'
#' @param p1 First point
#' @param p2 Second point  
#' @param p3 Third point
#'
#' @return Cross product value
cross_product <- function(p1, p2, p3) {
  (p2$x - p1$x) * (p3$y - p1$y) - (p2$y - p1$y) * (p3$x - p1$x)
}

#' Calculate clustering coefficient
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return Clustering coefficient
calculate_clustering_coefficient <- function(coordinates) {
  n <- nrow(coordinates)
  if (n < 3) return(NA)
  
  # Calculate mean distance between all pairs
  total_distance <- 0
  pair_count <- 0
  
  for (i in seq_len(n - 1)) {
    for (j in (i + 1):n) {
      distance <- sqrt(
        (coordinates$x[i] - coordinates$x[j])^2 + 
        (coordinates$y[i] - coordinates$y[j])^2
      )
      total_distance <- total_distance + distance
      pair_count <- pair_count + 1
    }
  }
  
  mean_pairwise_distance <- total_distance / pair_count
  
  # Calculate nearest neighbor distances
  nn_distances <- calculate_nearest_neighbor_distances(coordinates)
  mean_nn_distance <- mean(nn_distances)
  
  # Clustering coefficient as ratio
  clustering_coeff <- mean_nn_distance / mean_pairwise_distance
  clustering_coeff
}

#' Calculate spatial autocorrelation (simplified Moran's I)
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return Spatial autocorrelation measure
calculate_spatial_autocorrelation <- function(coordinates) {
  n <- nrow(coordinates)
  if (n < 3) return(NA)
  
  # Create simple spatial weights matrix (inverse distance)
  weights <- matrix(0, n, n)
  
  for (i in seq_len(n)) {
    for (j in seq_len(n)) {
      if (i != j) {
        distance <- sqrt(
          (coordinates$x[i] - coordinates$x[j])^2 + 
          (coordinates$y[i] - coordinates$y[j])^2
        )
        weights[i, j] <- if (distance > 0) 1 / distance else 0
      }
    }
  }
  
  # Normalize weights
  row_sums <- rowSums(weights)
  for (i in seq_len(n)) {
    if (row_sums[i] > 0) {
      weights[i, ] <- weights[i, ] / row_sums[i]
    }
  }
  
  # Calculate Moran's I using coordinates as the variable
  # (measures spatial clustering of locations themselves)
  x_values <- coordinates$x
  x_mean <- mean(x_values)
  
  numerator <- 0
  denominator <- 0
  
  for (i in seq_len(n)) {
    for (j in seq_len(n)) {
      numerator <- numerator + weights[i, j] * (x_values[i] - x_mean) * (x_values[j] - x_mean)
    }
    denominator <- denominator + (x_values[i] - x_mean)^2
  }
  
  if (denominator == 0) return(0)
  
  morans_i <- numerator / denominator
  morans_i
}

#' Detect spatial clusters using simple density approach
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return List with cluster detection results
detect_spatial_clusters <- function(coordinates) {
  n <- nrow(coordinates)
  if (n < 3) {
    return(list(
      n_clusters = 0,
      cluster_assignments = rep(0, n),
      cluster_sizes = integer(0)
    ))
  }
  
  # Simple clustering based on nearest neighbor distances
  nn_distances <- calculate_nearest_neighbor_distances(coordinates)
  threshold <- quantile(nn_distances, 0.25)  # Use 25th percentile as threshold
  
  # Assign points to clusters based on proximity
  clusters <- rep(0, n)
  cluster_id <- 1
  
  for (i in seq_len(n)) {
    if (clusters[i] == 0) {
      # Start new cluster
      clusters[i] <- cluster_id
      
      # Find nearby points
      for (j in seq_len(n)) {
        if (i != j && clusters[j] == 0) {
          distance <- sqrt(
            (coordinates$x[i] - coordinates$x[j])^2 + 
            (coordinates$y[i] - coordinates$y[j])^2
          )
          if (distance <= threshold) {
            clusters[j] <- cluster_id
          }
        }
      }
      
      cluster_id <- cluster_id + 1
    }
  }
  
  # Calculate cluster sizes
  cluster_sizes <- table(clusters[clusters > 0])
  
  list(
    n_clusters = length(cluster_sizes),
    cluster_assignments = clusters,
    cluster_sizes = as.numeric(cluster_sizes),
    clustering_threshold = threshold
  )
}

#' Assess spatial regularity vs randomness vs clustering
#'
#' @param coordinates Data frame with x, y coordinates
#'
#' @return Character indicating spatial pattern type
assess_spatial_regularity <- function(coordinates) {
  if (nrow(coordinates) < 3) return("insufficient_data")
  
  # Calculate nearest neighbor index
  nn_distances <- calculate_nearest_neighbor_distances(coordinates)
  nn_index <- calculate_nearest_neighbor_index(coordinates, nn_distances)
  
  if (is.na(nn_index)) return("indeterminate")
  
  # Classify based on nearest neighbor index
  if (nn_index > 1.3) {
    "regular"
  } else if (nn_index < 0.7) {
    "clustered"
  } else {
    "random"
  }
}

#' Calculate distribution similarity score
#'
#' @param alt_metrics Alternative sites metrics
#' @param orig_metrics Original sites metrics
#'
#' @return Similarity score (0-1)
calculate_distribution_similarity_score <- function(alt_metrics, orig_metrics) {
  # Compare key metrics and calculate weighted similarity
  
  # Nearest neighbor similarity
  nn_ratio <- alt_metrics$mean_nearest_neighbor / orig_metrics$mean_nearest_neighbor
  nn_similarity <- 1 - abs(log(nn_ratio))  # Log ratio similarity
  nn_similarity <- max(0, min(1, nn_similarity))
  
  # Dispersion similarity
  disp_ratio <- alt_metrics$spatial_dispersion_index / orig_metrics$spatial_dispersion_index
  disp_similarity <- 1 - abs(log(disp_ratio))
  disp_similarity <- max(0, min(1, disp_similarity))
  
  # Area similarity
  area_ratio <- alt_metrics$convex_hull_area / orig_metrics$convex_hull_area
  area_similarity <- 1 - abs(log(area_ratio))
  area_similarity <- max(0, min(1, area_similarity))
  
  # Weighted average (equal weights for simplicity)
  overall_similarity <- (nn_similarity + disp_similarity + area_similarity) / 3
  
  overall_similarity
}

#' Summarize spatial quality assessment
#'
#' @param spatial_metrics Spatial pattern metrics
#' @param clustering_analysis Clustering analysis results
#' @param distribution_comparison Distribution comparison results
#'
#' @return List with quality summary
summarize_spatial_quality <- function(spatial_metrics, clustering_analysis, 
                                     distribution_comparison) {
  # Assess overall spatial quality
  quality_score <- 3  # Default: acceptable
  quality_issues <- character(0)
  
  # Check nearest neighbor index
  if (!is.na(spatial_metrics$nearest_neighbor_index)) {
    nn_index <- spatial_metrics$nearest_neighbor_index
    if (nn_index < 0.5) {
      quality_issues <- c(quality_issues, "Sites are highly clustered")
      quality_score <- min(quality_score, 2)
    } else if (nn_index > 2.0) {
      quality_issues <- c(quality_issues, "Sites are overly dispersed")
      quality_score <- min(quality_score, 2)
    }
  }
  
  # Check clustering
  if (!is.na(clustering_analysis$clustering_coefficient)) {
    if (clustering_analysis$clustering_coefficient < 0.3) {
      quality_issues <- c(quality_issues, "Poor spatial distribution")
      quality_score <- min(quality_score, 2)
    }
  }
  
  # Check distribution similarity if available
  if (length(distribution_comparison) > 0 && 
      !is.na(distribution_comparison$similarity_score)) {
    if (distribution_comparison$similarity_score < 0.6) {
      quality_issues <- c(quality_issues, "Poor match to original distribution")
      quality_score <- min(quality_score, 2)
    } else if (distribution_comparison$similarity_score > 0.8) {
      quality_score <- max(quality_score, 4)
    }
  }
  
  # Determine overall quality
  if (quality_score >= 4 && length(quality_issues) == 0) {
    overall_quality <- "excellent"
  } else if (quality_score >= 3 && length(quality_issues) <= 1) {
    overall_quality <- "good"
  } else if (quality_score >= 2) {
    overall_quality <- "acceptable"
  } else {
    overall_quality <- "poor"
  }
  
  list(
    overall_quality = overall_quality,
    quality_score = quality_score,
    quality_issues = quality_issues,
    spatial_pattern = clustering_analysis$regularity_assessment
  )
}

# Print method for spatial_evaluation
#' @export
print.spatial_evaluation <- function(x, ...) {
  cat("Spatial Distribution Evaluation\n")
  cat("===============================\n")
  
  cat("Spatial Pattern Metrics:\n")
  cat("  Number of sites:", x$spatial_pattern_metrics$n_sites, "\n")
  cat("  Mean nearest neighbor:", round(x$spatial_pattern_metrics$mean_nearest_neighbor, 2), "\n")
  cat("  Nearest neighbor index:", round(x$spatial_pattern_metrics$nearest_neighbor_index, 3), "\n")
  cat("  Convex hull area:", round(x$spatial_pattern_metrics$convex_hull_area, 2), "\n")
  
  cat("\nClustering Analysis:\n")
  cat("  Spatial pattern:", x$clustering_analysis$regularity_assessment, "\n")
  cat("  Number of clusters:", x$clustering_analysis$cluster_detection$n_clusters, "\n")
  
  cat("\nOverall Quality:\n")
  cat("  Quality:", x$quality_summary$overall_quality, "\n")
  cat("  Score:", x$quality_summary$quality_score, "/5\n")
  
  if (length(x$quality_summary$quality_issues) > 0) {
    cat("  Issues:", paste(x$quality_summary$quality_issues, collapse = "; "), "\n")
  }
}

# Diagnostic Reporting System
# ============================================================================

#' Generate comprehensive diagnostic report
#'
#' @param selection_results Selection results object
#' @param original_sites Original inaccessible sites data
#' @param processing_info Processing information and parameters
#' @param include_visualizations Logical, whether to include visualization functions
#'
#' @return Comprehensive diagnostic report object
#' @export
generate_diagnostic_report <- function(selection_results,
                                     original_sites = NULL,
                                     processing_info = NULL,
                                     include_visualizations = TRUE) {
  # Validate inputs
  if (!inherits(selection_results, "selection_results")) {
    stop("selection_results must be a selection_results object")
  }
  
  # Initialize report structure
  report <- list(
    summary = list(),
    failure_analysis = list(),
    performance_metrics = list(),
    quality_assessment = list(),
    recommendations = list(),
    detailed_diagnostics = list()
  )
  
  # Generate summary section
  report$summary <- generate_summary_section(selection_results, original_sites)
  
  # Analyze failures
  report$failure_analysis <- analyze_selection_failures(
    selection_results, 
    original_sites,
    processing_info
  )
  
  # Calculate performance metrics
  report$performance_metrics <- calculate_performance_metrics(
    selection_results,
    processing_info
  )
  
  # Assess overall quality
  report$quality_assessment <- assess_overall_quality(selection_results)
  
  # Generate recommendations
  report$recommendations <- generate_improvement_recommendations(
    report$failure_analysis,
    report$quality_assessment,
    processing_info
  )
  
  # Add detailed diagnostics
  report$detailed_diagnostics <- compile_detailed_diagnostics(
    selection_results,
    original_sites,
    processing_info
  )
  
  # Add visualization functions if requested
  if (include_visualizations) {
    report$visualization_functions <- create_visualization_functions()
  }
  
  class(report) <- "diagnostic_report"
  report
}

#' Generate summary section of diagnostic report
#'
#' @param selection_results Selection results object
#' @param original_sites Original sites data
#'
#' @return List with summary information
generate_summary_section <- function(selection_results, original_sites) {
  n_alternatives <- nrow(selection_results$alternative_sites)
  n_original <- if (!is.null(original_sites)) nrow(original_sites) else NA
  
  success_rate <- if (!is.null(selection_results$quality_metrics$success_rate)) {
    selection_results$quality_metrics$success_rate
  } else {
    if (!is.na(n_original) && n_original > 0) n_alternatives / n_original else NA
  }
  
  mean_similarity <- if (!is.null(selection_results$quality_metrics$similarity_stats)) {
    selection_results$quality_metrics$similarity_stats$mean
  } else {
    mean(selection_results$alternative_sites$similarity_score, na.rm = TRUE)
  }
  
  list(
    n_original_sites = n_original,
    n_alternative_sites = n_alternatives,
    success_rate = success_rate,
    mean_similarity_score = mean_similarity,
    processing_timestamp = Sys.time(),
    report_version = "1.0"
  )
}

#' Analyze selection failures in detail
#'
#' @param selection_results Selection results object
#' @param original_sites Original sites data
#' @param processing_info Processing information
#'
#' @return List with failure analysis
analyze_selection_failures <- function(selection_results, original_sites, 
                                      processing_info) {
  # Initialize failure analysis
  failure_analysis <- list(
    failed_sites = data.frame(),
    failure_reasons = character(0),
    failure_patterns = list(),
    spatial_failure_analysis = list()
  )
  
  # Check for failed sites in diagnostics
  if (!is.null(selection_results$diagnostics$failed_sites)) {
    failed_sites <- selection_results$diagnostics$failed_sites
    
    if (nrow(failed_sites) > 0) {
      # Categorize failure reasons
      failure_reasons <- categorize_failure_reasons(failed_sites)
      
      # Analyze spatial patterns of failures
      spatial_failure_analysis <- analyze_spatial_failure_patterns(
        failed_sites,
        original_sites
      )
      
      # Identify failure patterns
      failure_patterns <- identify_failure_patterns(
        failed_sites,
        processing_info
      )
      
      failure_analysis <- list(
        failed_sites = failed_sites,
        failure_reasons = failure_reasons,
        failure_patterns = failure_patterns,
        spatial_failure_analysis = spatial_failure_analysis,
        failure_rate = nrow(failed_sites) / 
          (nrow(failed_sites) + nrow(selection_results$alternative_sites))
      )
    }
  }
  
  failure_analysis
}

#' Calculate comprehensive performance metrics
#'
#' @param selection_results Selection results object
#' @param processing_info Processing information
#'
#' @return List with performance metrics
calculate_performance_metrics <- function(selection_results, processing_info) {
  performance_metrics <- list(
    processing_time = NA,
    memory_usage = NA,
    algorithm_efficiency = NA,
    convergence_metrics = list(),
    resource_utilization = list()
  )
  
  # Extract processing time
  if (!is.null(processing_info$processing_time)) {
    performance_metrics$processing_time <- processing_info$processing_time
  } else if (!is.null(selection_results$processing_info$processing_time)) {
    performance_metrics$processing_time <- selection_results$processing_info$processing_time
  }
  
  # Extract memory usage if available
  if (!is.null(processing_info$memory_usage)) {
    performance_metrics$memory_usage <- processing_info$memory_usage
  }
  
  # Calculate algorithm efficiency metrics
  if (!is.null(processing_info$algorithm_parameters)) {
    performance_metrics$algorithm_efficiency <- calculate_algorithm_efficiency(
      processing_info$algorithm_parameters,
      selection_results
    )
  }
  
  # Extract convergence metrics if available
  if (!is.null(processing_info$convergence_info)) {
    performance_metrics$convergence_metrics <- processing_info$convergence_info
  }
  
  performance_metrics
}

#' Assess overall quality of selection results
#'
#' @param selection_results Selection results object
#'
#' @return List with quality assessment
assess_overall_quality <- function(selection_results) {
  quality_scores <- list()
  
  # Similarity quality
  if (!is.null(selection_results$quality_metrics$similarity_stats)) {
    similarity_mean <- selection_results$quality_metrics$similarity_stats$mean
    quality_scores$similarity_quality <- rate_similarity_quality(similarity_mean)
  }
  
  # Spatial quality
  if (!is.null(selection_results$quality_metrics$spatial_metrics)) {
    spatial_metrics <- selection_results$quality_metrics$spatial_metrics
    quality_scores$spatial_quality <- rate_spatial_quality(spatial_metrics)
  }
  
  # Success rate quality
  if (!is.null(selection_results$quality_metrics$success_rate)) {
    success_rate <- selection_results$quality_metrics$success_rate
    quality_scores$success_rate_quality <- rate_success_rate_quality(success_rate)
  }
  
  # Calculate overall quality score
  if (length(quality_scores) > 0) {
    overall_score <- mean(unlist(quality_scores), na.rm = TRUE)
    overall_rating <- rate_overall_quality(overall_score)
  } else {
    overall_score <- NA
    overall_rating <- "insufficient_data"
  }
  
  list(
    individual_scores = quality_scores,
    overall_score = overall_score,
    overall_rating = overall_rating,
    quality_summary = summarize_quality_assessment(quality_scores, overall_rating)
  )
}

#' Generate improvement recommendations
#'
#' @param failure_analysis Failure analysis results
#' @param quality_assessment Quality assessment results
#' @param processing_info Processing information
#'
#' @return List with recommendations
generate_improvement_recommendations <- function(failure_analysis, 
                                               quality_assessment,
                                               processing_info) {
  recommendations <- list(
    high_priority = character(0),
    medium_priority = character(0),
    low_priority = character(0),
    parameter_adjustments = list(),
    algorithm_suggestions = character(0)
  )
  
  # Analyze failure patterns for recommendations
  if (length(failure_analysis$failure_reasons) > 0) {
    failure_recommendations <- generate_failure_based_recommendations(
      failure_analysis
    )
    recommendations$high_priority <- c(
      recommendations$high_priority,
      failure_recommendations$high_priority
    )
    recommendations$medium_priority <- c(
      recommendations$medium_priority,
      failure_recommendations$medium_priority
    )
  }
  
  # Analyze quality issues for recommendations
  if (!is.null(quality_assessment$individual_scores)) {
    quality_recommendations <- generate_quality_based_recommendations(
      quality_assessment
    )
    recommendations$medium_priority <- c(
      recommendations$medium_priority,
      quality_recommendations$medium_priority
    )
    recommendations$low_priority <- c(
      recommendations$low_priority,
      quality_recommendations$low_priority
    )
  }
  
  # Generate parameter adjustment suggestions
  if (!is.null(processing_info$algorithm_parameters)) {
    recommendations$parameter_adjustments <- suggest_parameter_adjustments(
      processing_info$algorithm_parameters,
      failure_analysis,
      quality_assessment
    )
  }
  
  # Generate algorithm suggestions
  recommendations$algorithm_suggestions <- suggest_algorithm_improvements(
    failure_analysis,
    quality_assessment,
    processing_info
  )
  
  recommendations
}

#' Compile detailed diagnostics information
#'
#' @param selection_results Selection results object
#' @param original_sites Original sites data
#' @param processing_info Processing information
#'
#' @return List with detailed diagnostics
compile_detailed_diagnostics <- function(selection_results, original_sites, 
                                        processing_info) {
  detailed_diagnostics <- list(
    data_quality_checks = list(),
    algorithm_diagnostics = list(),
    statistical_tests = list(),
    validation_results = list()
  )
  
  # Data quality checks
  detailed_diagnostics$data_quality_checks <- perform_data_quality_checks(
    selection_results,
    original_sites
  )
  
  # Algorithm-specific diagnostics
  if (!is.null(processing_info$algorithm_parameters)) {
    detailed_diagnostics$algorithm_diagnostics <- perform_algorithm_diagnostics(
      processing_info$algorithm_parameters,
      selection_results
    )
  }
  
  # Statistical validation tests
  detailed_diagnostics$statistical_tests <- perform_statistical_tests(
    selection_results,
    original_sites
  )
  
  # Cross-validation results if available
  if (!is.null(processing_info$validation_results)) {
    detailed_diagnostics$validation_results <- processing_info$validation_results
  }
  
  detailed_diagnostics
}

# Helper functions for diagnostic reporting
# ============================================================================

#' Categorize failure reasons
#'
#' @param failed_sites Data frame with failed sites information
#'
#' @return Named vector with failure reason counts
categorize_failure_reasons <- function(failed_sites) {
  if (!"failure_reason" %in% names(failed_sites)) {
    return(c("unknown" = nrow(failed_sites)))
  }
  
  failure_counts <- table(failed_sites$failure_reason)
  as.vector(failure_counts)
}

#' Analyze spatial patterns of failures
#'
#' @param failed_sites Data frame with failed sites
#' @param original_sites Original sites data
#'
#' @return List with spatial failure analysis
analyze_spatial_failure_patterns <- function(failed_sites, original_sites) {
  if (nrow(failed_sites) == 0 || is.null(original_sites)) {
    return(list(spatial_clustering = NA, failure_hotspots = data.frame()))
  }
  
  # Check if failures are spatially clustered
  if (all(c("x", "y") %in% names(failed_sites))) {
    failure_coords <- failed_sites[, c("x", "y")]
    
    if (nrow(failure_coords) >= 3) {
      clustering_analysis <- analyze_spatial_clustering(failure_coords)
      spatial_clustering <- clustering_analysis$regularity_assessment
    } else {
      spatial_clustering <- "insufficient_data"
    }
    
    # Identify failure hotspots (areas with high failure density)
    failure_hotspots <- identify_failure_hotspots(failure_coords)
  } else {
    spatial_clustering <- "no_coordinates"
    failure_hotspots <- data.frame()
  }
  
  list(
    spatial_clustering = spatial_clustering,
    failure_hotspots = failure_hotspots
  )
}

#' Identify failure patterns
#'
#' @param failed_sites Data frame with failed sites
#' @param processing_info Processing information
#'
#' @return List with identified patterns
identify_failure_patterns <- function(failed_sites, processing_info) {
  patterns <- list(
    temporal_patterns = list(),
    parameter_correlations = list(),
    environmental_correlations = list()
  )
  
  # Look for temporal patterns if timestamp available
  if ("timestamp" %in% names(failed_sites)) {
    patterns$temporal_patterns <- analyze_temporal_failure_patterns(
      failed_sites$timestamp
    )
  }
  
  # Look for correlations with processing parameters
  if (!is.null(processing_info$algorithm_parameters)) {
    patterns$parameter_correlations <- analyze_parameter_failure_correlations(
      failed_sites,
      processing_info$algorithm_parameters
    )
  }
  
  # Look for environmental correlations
  if (any(grepl("env_", names(failed_sites)))) {
    env_cols <- names(failed_sites)[grepl("env_", names(failed_sites))]
    patterns$environmental_correlations <- analyze_environmental_failure_correlations(
      failed_sites[env_cols]
    )
  }
  
  patterns
}

#' Calculate algorithm efficiency metrics
#'
#' @param algorithm_parameters Algorithm parameters used
#' @param selection_results Selection results
#'
#' @return List with efficiency metrics
calculate_algorithm_efficiency <- function(algorithm_parameters, selection_results) {
  efficiency_metrics <- list(
    convergence_rate = NA,
    solution_quality_per_time = NA,
    parameter_efficiency = list()
  )
  
  # Calculate convergence rate if iteration info available
  if ("max_iterations" %in% names(algorithm_parameters) && 
      "actual_iterations" %in% names(algorithm_parameters)) {
    efficiency_metrics$convergence_rate <- 
      algorithm_parameters$actual_iterations / algorithm_parameters$max_iterations
  }
  
  # Calculate solution quality per processing time
  if (!is.null(selection_results$quality_metrics$similarity_stats$mean) &&
      !is.null(selection_results$processing_info$processing_time)) {
    quality_score <- selection_results$quality_metrics$similarity_stats$mean
    processing_time <- selection_results$processing_info$processing_time
    
    if (processing_time > 0) {
      efficiency_metrics$solution_quality_per_time <- quality_score / processing_time
    }
  }
  
  efficiency_metrics
}

#' Rate similarity quality
#'
#' @param similarity_mean Mean similarity score
#'
#' @return Numeric quality rating (1-5)
rate_similarity_quality <- function(similarity_mean) {
  if (is.na(similarity_mean)) return(NA)
  
  if (similarity_mean >= 0.9) {
    5  # Excellent
  } else if (similarity_mean >= 0.8) {
    4  # Good
  } else if (similarity_mean >= 0.6) {
    3  # Acceptable
  } else if (similarity_mean >= 0.4) {
    2  # Poor
  } else {
    1  # Very poor
  }
}

#' Rate spatial quality
#'
#' @param spatial_metrics Spatial quality metrics
#'
#' @return Numeric quality rating (1-5)
rate_spatial_quality <- function(spatial_metrics) {
  if (is.null(spatial_metrics) || length(spatial_metrics) == 0) return(NA)
  
  # Simple rating based on available metrics
  # This would be more sophisticated in practice
  if (!is.null(spatial_metrics$mean_distance) && 
      !is.na(spatial_metrics$mean_distance)) {
    if (spatial_metrics$mean_distance > 1000) {
      4  # Good distribution
    } else if (spatial_metrics$mean_distance > 500) {
      3  # Acceptable
    } else {
      2  # Poor (too clustered)
    }
  } else {
    3  # Default acceptable rating
  }
}

#' Rate success rate quality
#'
#' @param success_rate Success rate value
#'
#' @return Numeric quality rating (1-5)
rate_success_rate_quality <- function(success_rate) {
  if (is.na(success_rate)) return(NA)
  
  if (success_rate >= 0.95) {
    5  # Excellent
  } else if (success_rate >= 0.85) {
    4  # Good
  } else if (success_rate >= 0.70) {
    3  # Acceptable
  } else if (success_rate >= 0.50) {
    2  # Poor
  } else {
    1  # Very poor
  }
}

#' Rate overall quality
#'
#' @param overall_score Overall quality score
#'
#' @return Character quality rating
rate_overall_quality <- function(overall_score) {
  if (is.na(overall_score)) return("insufficient_data")
  
  if (overall_score >= 4.5) {
    "excellent"
  } else if (overall_score >= 3.5) {
    "good"
  } else if (overall_score >= 2.5) {
    "acceptable"
  } else if (overall_score >= 1.5) {
    "poor"
  } else {
    "very_poor"
  }
}

#' Summarize quality assessment
#'
#' @param quality_scores Individual quality scores
#' @param overall_rating Overall quality rating
#'
#' @return Character summary
summarize_quality_assessment <- function(quality_scores, overall_rating) {
  summary_parts <- c()
  
  if (!is.null(quality_scores$similarity_quality)) {
    sim_rating <- rate_overall_quality(quality_scores$similarity_quality)
    summary_parts <- c(summary_parts, paste("Similarity:", sim_rating))
  }
  
  if (!is.null(quality_scores$spatial_quality)) {
    spatial_rating <- rate_overall_quality(quality_scores$spatial_quality)
    summary_parts <- c(summary_parts, paste("Spatial:", spatial_rating))
  }
  
  if (!is.null(quality_scores$success_rate_quality)) {
    success_rating <- rate_overall_quality(quality_scores$success_rate_quality)
    summary_parts <- c(summary_parts, paste("Success rate:", success_rating))
  }
  
  if (length(summary_parts) > 0) {
    paste("Overall:", overall_rating, "(", paste(summary_parts, collapse = ", "), ")")
  } else {
    paste("Overall:", overall_rating)
  }
}

#' Create visualization functions for diagnostic report
#'
#' @return List of visualization function definitions
create_visualization_functions <- function() {
  list(
    plot_similarity_distribution = function(similarity_scores) {
      if (length(similarity_scores) == 0) {
        plot.new()
        text(0.5, 0.5, "No similarity scores available", cex = 1.2)
        return(invisible())
      }
      
      hist(similarity_scores, 
           main = "Distribution of Similarity Scores",
           xlab = "Similarity Score",
           ylab = "Frequency",
           col = "lightblue",
           border = "darkblue",
           breaks = 20)
      
      abline(v = mean(similarity_scores, na.rm = TRUE), 
             col = "red", lwd = 2, lty = 2)
      
      legend("topright", 
             legend = paste("Mean =", round(mean(similarity_scores, na.rm = TRUE), 3)),
             col = "red", lty = 2, lwd = 2)
    },
    
    plot_spatial_distribution = function(coordinates, title = "Spatial Distribution") {
      if (nrow(coordinates) == 0) {
        plot.new()
        text(0.5, 0.5, "No coordinates available", cex = 1.2)
        return(invisible())
      }
      
      plot(coordinates$x, coordinates$y,
           main = title,
           xlab = "X Coordinate",
           ylab = "Y Coordinate",
           pch = 19,
           col = "blue")
      
      # Add convex hull
      if (nrow(coordinates) >= 3) {
        hull_indices <- convex_hull_indices(coordinates)
        hull_coords <- coordinates[c(hull_indices, hull_indices[1]), ]
        lines(hull_coords$x, hull_coords$y, col = "red", lwd = 2)
      }
    },
    
    plot_quality_summary = function(quality_scores) {
      if (length(quality_scores) == 0) {
        plot.new()
        text(0.5, 0.5, "No quality scores available", cex = 1.2)
        return(invisible())
      }
      
      scores <- unlist(quality_scores)
      names(scores) <- names(quality_scores)
      
      barplot(scores,
              main = "Quality Assessment Summary",
              ylab = "Quality Score (1-5)",
              col = "lightgreen",
              border = "darkgreen",
              ylim = c(0, 5))
      
      abline(h = 3, col = "orange", lty = 2, lwd = 2)
      text(length(scores)/2, 3.2, "Acceptable Threshold", col = "orange")
    }
  )
}

# Placeholder functions for complex analyses
# ============================================================================

identify_failure_hotspots <- function(failure_coords) {
  # Simplified implementation - would use more sophisticated clustering
  data.frame(
    hotspot_id = integer(0),
    center_x = numeric(0),
    center_y = numeric(0),
    failure_count = integer(0)
  )
}

analyze_temporal_failure_patterns <- function(timestamps) {
  list(
    pattern_detected = FALSE,
    pattern_type = "none"
  )
}

analyze_parameter_failure_correlations <- function(failed_sites, parameters) {
  list(
    correlations = list(),
    significant_factors = character(0)
  )
}

analyze_environmental_failure_correlations <- function(env_data) {
  list(
    correlations = list(),
    problematic_variables = character(0)
  )
}

generate_failure_based_recommendations <- function(failure_analysis) {
  list(
    high_priority = c("Review algorithm parameters", "Check data quality"),
    medium_priority = c("Consider alternative algorithms")
  )
}

generate_quality_based_recommendations <- function(quality_assessment) {
  list(
    medium_priority = c("Optimize similarity thresholds"),
    low_priority = c("Fine-tune spatial parameters")
  )
}

suggest_parameter_adjustments <- function(parameters, failure_analysis, quality_assessment) {
  list(
    buffer_distance = "Consider increasing buffer distance",
    similarity_threshold = "Consider lowering similarity threshold"
  )
}

suggest_algorithm_improvements <- function(failure_analysis, quality_assessment, processing_info) {
  c("Consider using ensemble methods", "Implement adaptive parameter tuning")
}

perform_data_quality_checks <- function(selection_results, original_sites) {
  list(
    missing_values_check = "passed",
    coordinate_validity_check = "passed",
    environmental_data_check = "passed"
  )
}

perform_algorithm_diagnostics <- function(parameters, selection_results) {
  list(
    parameter_validity = "valid",
    convergence_status = "converged",
    optimization_efficiency = "acceptable"
  )
}

perform_statistical_tests <- function(selection_results, original_sites) {
  list(
    normality_test = list(test = "shapiro", p_value = 0.05, result = "normal"),
    spatial_randomness_test = list(test = "clark_evans", p_value = 0.1, result = "random")
  )
}

# Print method for diagnostic_report
#' @export
print.diagnostic_report <- function(x, ...) {
  cat("Diagnostic Report\n")
  cat("=================\n")
  
  cat("Summary:\n")
  cat("  Original sites:", x$summary$n_original_sites, "\n")
  cat("  Alternative sites found:", x$summary$n_alternative_sites, "\n")
  cat("  Success rate:", round(x$summary$success_rate * 100, 1), "%\n")
  cat("  Mean similarity:", round(x$summary$mean_similarity_score, 3), "\n")
  
  cat("\nOverall Quality:", x$quality_assessment$overall_rating, "\n")
  
  if (length(x$failure_analysis$failure_reasons) > 0) {
    cat("\nFailures detected:", sum(x$failure_analysis$failure_reasons), "\n")
  }
  
  cat("\nRecommendations:\n")
  if (length(x$recommendations$high_priority) > 0) {
    cat("  High priority:", length(x$recommendations$high_priority), "items\n")
  }
  if (length(x$recommendations$medium_priority) > 0) {
    cat("  Medium priority:", length(x$recommendations$medium_priority), "items\n")
  }
  
  cat("\nGenerated:", format(x$summary$processing_timestamp), "\n")
}