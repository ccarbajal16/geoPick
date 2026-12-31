# Multi-Criteria Decision Making System
# ============================================================================

#' Normalize criteria matrix to 0-1 scale
#'
#' @param criteria_matrix Matrix of criteria scores (sites x criteria)
#' @param method Normalization method ("min_max", "z_score", "robust")
#'
#' @return Normalized criteria matrix
#' @examples
#' criteria <- cbind(similarity = c(0.9, 0.7, 0.8), spatial = c(0.4, 0.8, 0.6))
#' normalize_criteria_matrix(criteria)
#' @export
normalize_criteria_matrix <- function(criteria_matrix, method = "min_max") {
  if (!is.matrix(criteria_matrix)) {
    criteria_matrix <- as.matrix(criteria_matrix)
  }
  
  normalized_matrix <- criteria_matrix
  
  for (i in seq_len(ncol(criteria_matrix))) {
    col_data <- criteria_matrix[, i]
    
    # Handle missing values
    if (any(is.na(col_data))) {
      warning("Missing values found in criteria matrix, using mean imputation")
      col_data[is.na(col_data)] <- mean(col_data, na.rm = TRUE)
    }
    
    # Apply normalization method
    normalized_matrix[, i] <- switch(method,
      "min_max" = {
        min_val <- min(col_data, na.rm = TRUE)
        max_val <- max(col_data, na.rm = TRUE)
        if (max_val == min_val) {
          # A single candidate has no range. Preserve scores already on [0, 1].
          if (min_val >= 0 && max_val <= 1) col_data else rep(1, length(col_data))
        } else {
          (col_data - min_val) / (max_val - min_val)
        }
      },
      "z_score" = {
        mean_val <- mean(col_data, na.rm = TRUE)
        sd_val <- sd(col_data, na.rm = TRUE)
        if (sd_val == 0) {
          rep(0, length(col_data))  # No variation
        } else {
          pnorm((col_data - mean_val) / sd_val)  # Convert to 0-1 scale
        }
      },
      "robust" = {
        median_val <- stats::median(col_data, na.rm = TRUE)
        mad_val <- mad(col_data, na.rm = TRUE)
        if (mad_val == 0) {
          rep(0.5, length(col_data))  # No variation
        } else {
          pnorm((col_data - median_val) / mad_val)  # Convert to 0-1 scale
        }
      },
      stop("Unknown normalization method: ", method)
    )
  }
  
  normalized_matrix
}

#' Apply criteria weights with different weighting schemes
#'
#' @param criteria_matrix Matrix of criteria scores (sites x criteria)
#' @param weights Vector of criteria weights
#' @param weighting_scheme Weighting scheme ("linear", "exponential", "rank")
#'
#' @return Weighted criteria matrix
#' @export
apply_criteria_weights <- function(criteria_matrix, weights, 
                                 weighting_scheme = "linear") {
  if (!is.matrix(criteria_matrix)) {
    criteria_matrix <- as.matrix(criteria_matrix)
  }
  
  # Validate inputs
  if (length(weights) != ncol(criteria_matrix)) {
    stop("Number of weights must match number of criteria")
  }
  
  weighted_matrix <- criteria_matrix
  
  for (i in seq_len(ncol(criteria_matrix))) {
    weight <- weights[i]
    
    weighted_matrix[, i] <- switch(weighting_scheme,
      "linear" = {
        criteria_matrix[, i] * weight
      },
      "exponential" = {
        criteria_matrix[, i]^weight
      },
      "rank" = {
        # Convert to ranks and apply weight
        ranks <- rank(criteria_matrix[, i], ties.method = "average")
        (ranks / max(ranks)) * weight
      },
      stop("Unknown weighting scheme: ", weighting_scheme)
    )
  }
  
  weighted_matrix
}

#' Validate and normalize criteria weights
#'
#' @param weights Vector of criteria weights
#' @param n_criteria Number of criteria (for validation)
#' @param normalize Whether to normalize weights to sum to 1
#'
#' @return Validated and optionally normalized weights
#' @export
validate_criteria_weights <- function(weights, n_criteria, normalize = TRUE) {
  # Check if weights are provided
  if (is.null(weights)) {
    # Equal weights if none provided
    weights <- rep(1/n_criteria, n_criteria)
  }
  
  # Validate length
  if (length(weights) != n_criteria) {
    stop("Number of weights (", length(weights), 
         ") must match number of criteria (", n_criteria, ")")
  }
  
  # Check for negative weights
  if (any(weights < 0)) {
    stop("All weights must be non-negative")
  }
  
  # Check for all zero weights
  if (all(weights == 0)) {
    stop("At least one weight must be positive")
  }
  
  # Normalize if requested
  if (normalize) {
    weights <- weights / sum(weights)
  }
  
  weights
}

#' Multi-criteria selection of alternative sites
#'
#' @param similarity_scores Environmental similarity scores
#' @param spatial_scores Spatial optimization scores
#' @param accessibility_scores Accessibility constraint scores
#' @param weights Criteria weights (similarity, spatial, accessibility)
#' @param method Decision making method ("weighted_sum", "pareto")
#'
#' @return List with ranked candidates and composite scores
#' @examples
#' selection <- multi_criteria_selection(
#'   similarity_scores = c(0.9, 0.7, 0.8),
#'   spatial_scores = c(0.4, 0.8, 0.6),
#'   accessibility_scores = c(1, 0.5, 0.8)
#' )
#' selection$composite_scores
#' selection$ranks
#' @export
multi_criteria_selection <- function(similarity_scores,
                                   spatial_scores,
                                   accessibility_scores = NULL,
                                   weights = c(0.6, 0.3, 0.1),
                                   method = "weighted_sum") {
  # Validate inputs
  n_candidates <- length(similarity_scores)
  
  if (length(spatial_scores) != n_candidates) {
    stop("Length of spatial_scores must match similarity_scores")
  }
  
  # Handle accessibility scores
  if (is.null(accessibility_scores)) {
    accessibility_scores <- rep(1, n_candidates)
    weights <- c(weights[1:2], accessibility = 0)
  } else if (length(accessibility_scores) != n_candidates) {
    stop("Length of accessibility_scores must match similarity_scores")
  }
  
  # Create criteria matrix
  criteria_matrix <- cbind(
    similarity = similarity_scores,
    spatial = spatial_scores,
    accessibility = accessibility_scores
  )
  
  # Validate and normalize weights
  weights <- validate_criteria_weights(weights, ncol(criteria_matrix))
  
  # Apply decision making method
  if (method == "pareto") {
    # Pareto optimization approach
    pareto_indices <- apply_pareto_optimization(criteria_matrix)
    
    # Among Pareto-optimal solutions, rank by weighted sum
    if (length(pareto_indices) > 1) {
      pareto_matrix <- criteria_matrix[pareto_indices, , drop = FALSE]
      pareto_composite <- calculate_composite_scores(pareto_matrix, weights)
      pareto_ranks <- rank_candidates(pareto_composite)
      
      # Create full ranking with Pareto-optimal solutions first
      full_ranks <- rep(length(similarity_scores) + 1, n_candidates)
      full_ranks[pareto_indices] <- pareto_ranks
      
      # Rank non-Pareto solutions
      non_pareto <- setdiff(seq_len(n_candidates), pareto_indices)
      if (length(non_pareto) > 0) {
        non_pareto_composite <- calculate_composite_scores(
          criteria_matrix[non_pareto, , drop = FALSE], weights
        )
        non_pareto_ranks <- rank_candidates(non_pareto_composite) + 
                           length(pareto_indices)
        full_ranks[non_pareto] <- non_pareto_ranks
      }
      
      composite_scores <- calculate_composite_scores(criteria_matrix, weights)
      ranks <- full_ranks
    } else {
      # Only one or no Pareto-optimal solution
      composite_scores <- calculate_composite_scores(criteria_matrix, weights)
      ranks <- rank_candidates(composite_scores)
    }
  } else {
    # Weighted sum approach
    composite_scores <- calculate_composite_scores(criteria_matrix, weights, method)
    ranks <- rank_candidates(composite_scores)
  }
  
  # Create detailed breakdown
  criteria_names <- c("similarity", "spatial", "accessibility")
  breakdown <- create_scoring_breakdown(
    criteria_matrix, weights, criteria_names, seq_len(n_candidates)
  )
  
  # Return comprehensive results
  list(
    composite_scores = composite_scores,
    ranks = ranks,
    criteria_matrix = criteria_matrix,
    weights = weights,
    method = method,
    breakdown = breakdown,
    pareto_optimal = if (method == "pareto") pareto_indices else NULL
  )
}

#' Calculate composite scores combining multiple criteria
#'
#' @param criteria_matrix Matrix of criteria scores (sites x criteria)
#' @param weights Vector of criteria weights
#' @param method Combination method
#'
#' @return Vector of composite scores
#' @examples
#' criteria <- cbind(similarity = c(0.9, 0.7, 0.8), spatial = c(0.4, 0.8, 0.6))
#' calculate_composite_scores(criteria, weights = c(0.6, 0.4))
#' @export
calculate_composite_scores <- function(criteria_matrix, weights, 
                                     method = "weighted_sum") {
  if (!is.matrix(criteria_matrix)) {
    criteria_matrix <- as.matrix(criteria_matrix)
  }
  
  # Validate inputs
  if (length(weights) != ncol(criteria_matrix)) {
    stop("Number of weights must match number of criteria")
  }
  
  if (abs(sum(weights) - 1.0) > 1e-6) {
    warning("Weights do not sum to 1, normalizing")
    weights <- weights / sum(weights)
  }
  
  # Normalize criteria to 0-1 scale
  normalized_matrix <- normalize_criteria_matrix(criteria_matrix)
  
  # Calculate composite scores based on method
  switch(method,
    "weighted_sum" = {
      as.vector(normalized_matrix %*% weights)
    },
    "geometric_mean" = {
      # Geometric mean with weights as exponents
      apply(normalized_matrix, 1, function(row) {
        prod(row^weights)
      })
    },
    stop("Unknown method: ", method)
  )
}

#' Apply Pareto optimization for conflicting objectives
#'
#' @param criteria_matrix Matrix of criteria scores
#' @param maximize Vector indicating which criteria to maximize
#'
#' @return Pareto-optimal solution indices
#' @examples
#' criteria <- cbind(similarity = c(0.9, 0.7, 0.8), spatial = c(0.4, 0.8, 0.6))
#' apply_pareto_optimization(criteria)
#' @export
apply_pareto_optimization <- function(criteria_matrix, 
                                    maximize = rep(TRUE, ncol(criteria_matrix))) {
  if (!is.matrix(criteria_matrix)) {
    criteria_matrix <- as.matrix(criteria_matrix)
  }
  
  # Validate inputs
  if (length(maximize) != ncol(criteria_matrix)) {
    stop("Length of maximize must match number of criteria")
  }
  
  n_sites <- nrow(criteria_matrix)
  n_criteria <- ncol(criteria_matrix)
  
  # Convert minimization objectives to maximization by negating
  adjusted_matrix <- criteria_matrix
  for (i in 1:n_criteria) {
    if (!maximize[i]) {
      adjusted_matrix[, i] <- -adjusted_matrix[, i]
    }
  }
  
  # Find Pareto-optimal solutions
  pareto_optimal <- logical(n_sites)
  
  for (i in 1:n_sites) {
    is_dominated <- FALSE
    
    for (j in 1:n_sites) {
      if (i != j) {
        # Check if solution j dominates solution i
        dominates <- all(adjusted_matrix[j, ] >= adjusted_matrix[i, ]) &&
                    any(adjusted_matrix[j, ] > adjusted_matrix[i, ])
        
        if (dominates) {
          is_dominated <- TRUE
          break
        }
      }
    }
    
    pareto_optimal[i] <- !is_dominated
  }
  
  which(pareto_optimal)
}

#' Rank candidates by composite scores
#'
#' @param composite_scores Vector of composite scores
#' @param tie_breaking Method for handling ties ("random", "first", "average")
#'
#' @return Vector of ranks (1 = best)
#' @examples
#' rank_candidates(c(0.7, 0.9, 0.8), tie_breaking = "first")
#' @export
rank_candidates <- function(composite_scores, tie_breaking = "random") {
  if (length(composite_scores) == 0) {
    return(integer(0))
  }
  
  # Handle missing values
  if (any(is.na(composite_scores))) {
    warning("Missing values in composite scores, ranking them last")
  }
  
  # Rank scores (higher scores get better ranks)
  ranks <- switch(tie_breaking,
    "random" = {
      rank(-composite_scores, ties.method = "random")
    },
    "first" = {
      rank(-composite_scores, ties.method = "first")
    },
    "average" = {
      rank(-composite_scores, ties.method = "average")
    },
    "min" = {
      rank(-composite_scores, ties.method = "min")
    },
    "max" = {
      rank(-composite_scores, ties.method = "max")
    },
    stop("Unknown tie breaking method: ", tie_breaking)
  )
  
  ranks
}

#' Create detailed scoring breakdown for transparency
#'
#' @param criteria_matrix Matrix of criteria scores (sites x criteria)
#' @param weights Vector of criteria weights
#' @param criteria_names Names of criteria columns
#' @param site_ids Site identifiers
#'
#' @return Data frame with detailed scoring breakdown
#' @export
create_scoring_breakdown <- function(criteria_matrix, weights, 
                                   criteria_names = NULL, site_ids = NULL) {
  if (!is.matrix(criteria_matrix)) {
    criteria_matrix <- as.matrix(criteria_matrix)
  }
  
  n_sites <- nrow(criteria_matrix)
  n_criteria <- ncol(criteria_matrix)
  
  # Set default names if not provided
  if (is.null(criteria_names)) {
    criteria_names <- paste0("Criterion_", seq_len(n_criteria))
  }
  if (is.null(site_ids)) {
    site_ids <- seq_len(n_sites)
  }
  
  # Normalize criteria
  normalized_matrix <- normalize_criteria_matrix(criteria_matrix)
  
  # Calculate weighted scores
  weighted_scores <- sweep(normalized_matrix, 2, weights, "*")
  
  # Calculate composite scores
  composite_scores <- rowSums(weighted_scores)
  
  # Create breakdown data frame
  breakdown_df <- data.frame(
    site_id = site_ids,
    stringsAsFactors = FALSE
  )
  
  # Add raw criteria scores
  for (i in seq_len(n_criteria)) {
    breakdown_df[[paste0(criteria_names[i], "_raw")]] <- criteria_matrix[, i]
    breakdown_df[[paste0(criteria_names[i], "_normalized")]] <- normalized_matrix[, i]
    breakdown_df[[paste0(criteria_names[i], "_weighted")]] <- weighted_scores[, i]
  }
  
  # Add composite score and rank
  breakdown_df$composite_score <- composite_scores
  breakdown_df$rank <- rank_candidates(composite_scores)
  
  # Sort by rank
  breakdown_df[order(breakdown_df$rank), ]
}

#' Generate explanation text for site selection
#'
#' @param breakdown_df Scoring breakdown data frame from create_scoring_breakdown
#' @param site_id Site ID to explain
#' @param criteria_names Names of criteria
#' @param weights Criteria weights
#'
#' @return Character string explaining the selection
#' @export
explain_site_selection <- function(breakdown_df, site_id, 
                                 criteria_names = NULL, weights = NULL) {
  # Find the site in the breakdown
  site_row <- breakdown_df[breakdown_df$site_id == site_id, ]
  
  if (nrow(site_row) == 0) {
    return(paste("Site", site_id, "not found in breakdown data"))
  }
  
  # Extract information
  rank <- site_row$rank
  composite_score <- round(site_row$composite_score, 3)
  
  # Start explanation
  explanation <- paste0(
    "Site ", site_id, " ranked #", rank, 
    " with composite score ", composite_score, ".\n\n"
  )
  
  # Add criteria breakdown
  if (!is.null(criteria_names) && !is.null(weights)) {
    explanation <- paste0(explanation, "Criteria breakdown:\n")
    
    for (i in seq_along(criteria_names)) {
      criterion <- criteria_names[i]
      weight <- round(weights[i], 3)
      
      raw_col <- paste0(criterion, "_raw")
      norm_col <- paste0(criterion, "_normalized")
      weighted_col <- paste0(criterion, "_weighted")
      
      if (all(c(raw_col, norm_col, weighted_col) %in% names(site_row))) {
        raw_score <- round(site_row[[raw_col]], 3)
        norm_score <- round(site_row[[norm_col]], 3)
        weighted_score <- round(site_row[[weighted_col]], 3)
        
        explanation <- paste0(
          explanation,
          "- ", criterion, " (weight ", weight, "): ",
          "raw=", raw_score, ", normalized=", norm_score, 
          ", weighted=", weighted_score, "\n"
        )
      }
    }
  }
  
  explanation
}

#' Select top N candidates with optional diversity constraints
#'
#' @param composite_scores Vector of composite scores
#' @param n_select Number of candidates to select
#' @param diversity_threshold Minimum diversity score between selections
#' @param diversity_matrix Optional matrix of diversity scores between candidates
#'
#' @return Indices of selected candidates
#' @examples
#' select_top_candidates(c(0.7, 0.9, 0.8), n_select = 2)
#' @export
select_top_candidates <- function(composite_scores, n_select = 1, 
                                diversity_threshold = NULL, 
                                diversity_matrix = NULL) {
  if (n_select <= 0) {
    return(integer(0))
  }
  
  n_candidates <- length(composite_scores)
  if (n_select >= n_candidates) {
    return(seq_len(n_candidates))
  }
  
  # Simple selection without diversity constraints
  if (is.null(diversity_threshold) || is.null(diversity_matrix)) {
    ranks <- rank_candidates(composite_scores)
    return(which(ranks <= n_select))
  }
  
  # Selection with diversity constraints
  selected <- integer(0)
  remaining <- seq_len(n_candidates)
  
  # Select the best candidate first
  best_idx <- which.max(composite_scores)
  selected <- c(selected, best_idx)
  remaining <- remaining[remaining != best_idx]
  
  # Select remaining candidates considering diversity
  while (length(selected) < n_select && length(remaining) > 0) {
    # Calculate diversity scores for remaining candidates
    diversity_scores <- numeric(length(remaining))
    
    for (i in seq_along(remaining)) {
      candidate_idx <- remaining[i]
      
      # Minimum diversity to all selected candidates
      min_diversity <- min(diversity_matrix[candidate_idx, selected])
      diversity_scores[i] <- min_diversity
    }
    
    # Filter candidates that meet diversity threshold
    diverse_candidates <- remaining[diversity_scores >= diversity_threshold]
    
    if (length(diverse_candidates) == 0) {
      # No candidates meet diversity threshold, select best remaining
      next_idx <- remaining[which.max(composite_scores[remaining])]
    } else {
      # Select best candidate among diverse ones
      diverse_scores <- composite_scores[diverse_candidates]
      next_idx <- diverse_candidates[which.max(diverse_scores)]
    }
    
    selected <- c(selected, next_idx)
    remaining <- remaining[remaining != next_idx]
  }
  
  selected
}

#' Calculate accessibility scores based on user-defined constraints
#'
#' @param candidate_sites Data frame with candidate site coordinates and attributes
#' @param accessibility_constraints List of soft scoring specifications.
#'   For `distance_to_road` supply `road_data` (projected `SpatVector` of
#'   lines or points in the candidates' CRS) and `max_distance` in metres.
#'   For `land_use_restriction` supply a `landuse` column or a single-layer
#'   `landuse_data` raster matching the coordinate system of the candidates.
#'   Use [assess_accessibility()] for mandatory exclusions.
#' @param constraint_weights Vector of weights for different constraint types
#'
#' @return Vector of accessibility scores (0-1, higher is better)
#' @export
calculate_accessibility_scores <- function(candidate_sites, 
                                         accessibility_constraints = NULL,
                                         constraint_weights = NULL) {
  n_sites <- nrow(candidate_sites)
  
  # Return all 1s if no constraints specified
  if (is.null(accessibility_constraints) || length(accessibility_constraints) == 0) {
    return(rep(1, n_sites))
  }
  
  # Initialize scores matrix
  n_constraints <- length(accessibility_constraints)
  constraint_scores <- matrix(1, nrow = n_sites, ncol = n_constraints)
  
  # Set default weights if not provided
  if (is.null(constraint_weights)) {
    constraint_weights <- rep(1/n_constraints, n_constraints)
  }
  
  # Validate weights
  constraint_weights <- validate_criteria_weights(constraint_weights, n_constraints)
  
  # Calculate scores for each constraint type
  for (i in seq_len(n_constraints)) {
    constraint <- accessibility_constraints[[i]]
    constraint_type <- constraint$type
    if (is.null(constraint$penalty_function)) {
      constraint$penalty_function <- if (constraint_type == "land_use_restriction") {
        "step"
      } else {
        "linear"
      }
    }
    
    constraint_scores[, i] <- switch(constraint_type,
      "distance_to_road" = {
        calculate_distance_constraint_score(
          candidate_sites, constraint$road_data, 
          constraint$max_distance, constraint$penalty_function
        )
      },
      "elevation_range" = {
        calculate_elevation_constraint_score(
          candidate_sites, constraint$min_elevation, 
          constraint$max_elevation, constraint$penalty_function
        )
      },
      "slope_limit" = {
        calculate_slope_constraint_score(
          candidate_sites, constraint$max_slope, 
          constraint$penalty_function
        )
      },
      "land_use_restriction" = {
        calculate_landuse_constraint_score(
          candidate_sites, constraint$allowed_landuse, 
          constraint$landuse_data, constraint$penalty_function
        )
      },
      "custom_constraint" = {
        # Allow user-defined constraint function
        if (is.function(constraint$constraint_function)) {
          constraint$constraint_function(candidate_sites, constraint$parameters)
        } else {
          rep(1, n_sites)
        }
      },
      {
        warning("Unknown constraint type: ", constraint_type)
        rep(1, n_sites)
      }
    )
  }
  
  # Combine constraint scores using weights
  accessibility_scores <- as.vector(constraint_scores %*% constraint_weights)
  
  # Ensure scores are in 0-1 range
  pmax(0, pmin(1, accessibility_scores))
}

#' Calculate distance-based constraint scores
#'
#' @param candidate_sites Data frame with site coordinates
#' @param road_data Projected SpatVector of roads or access points
#' @param max_distance Maximum acceptable straight-line distance in metres
#' @param penalty_function Function to calculate penalty ("linear", "exponential", "step")
#'
#' @return Vector of constraint scores
calculate_distance_constraint_score <- function(candidate_sites, road_data, 
                                              max_distance, 
                                              penalty_function = "linear") {
  ecssr_distance(max_distance, "max_distance", positive = TRUE)
  distances <- road_distances(candidate_sites, road_data)
  
  # Apply penalty function
  scores <- switch(penalty_function,
    "linear" = {
      pmax(0, 1 - distances / max_distance)
    },
    "exponential" = {
      exp(-distances / (max_distance / 3))
    },
    "step" = {
      ifelse(distances <= max_distance, 1, 0)
    },
    {
      # Default linear penalty
      pmax(0, 1 - distances / max_distance)
    }
  )
  
  pmax(0, pmin(1, scores))
}

#' Calculate elevation-based constraint scores
#'
#' @param candidate_sites Data frame with site coordinates and elevation
#' @param min_elevation Minimum acceptable elevation
#' @param max_elevation Maximum acceptable elevation
#' @param penalty_function Penalty function for out-of-range elevations
#'
#' @return Vector of constraint scores
calculate_elevation_constraint_score <- function(candidate_sites, 
                                               min_elevation = NULL, 
                                               max_elevation = NULL,
                                               penalty_function = "linear") {
  n_sites <- nrow(candidate_sites)
  
  # Check if elevation data is available
  if (!"elevation" %in% names(candidate_sites)) {
    warning("No elevation data available, assuming all sites are acceptable")
    return(rep(1, n_sites))
  }
  
  elevations <- candidate_sites$elevation
  scores <- rep(1, n_sites)
  
  # Apply minimum elevation constraint
  if (!is.null(min_elevation)) {
    below_min <- elevations < min_elevation
    if (any(below_min)) {
      penalty <- switch(penalty_function,
        "linear" = {
          pmax(0, 1 - (min_elevation - elevations[below_min]) / 
                      (min_elevation * 0.1))
        },
        "exponential" = {
          exp(-(min_elevation - elevations[below_min]) / 
              (min_elevation * 0.1))
        },
        "step" = {
          rep(0, sum(below_min))
        },
        rep(0, sum(below_min))
      )
      scores[below_min] <- penalty
    }
  }
  
  # Apply maximum elevation constraint
  if (!is.null(max_elevation)) {
    above_max <- elevations > max_elevation
    if (any(above_max)) {
      penalty <- switch(penalty_function,
        "linear" = {
          pmax(0, 1 - (elevations[above_max] - max_elevation) / 
                      (max_elevation * 0.1))
        },
        "exponential" = {
          exp(-(elevations[above_max] - max_elevation) / 
              (max_elevation * 0.1))
        },
        "step" = {
          rep(0, sum(above_max))
        },
        rep(0, sum(above_max))
      )
      scores[above_max] <- pmin(scores[above_max], penalty)
    }
  }
  
  pmax(0, pmin(1, scores))
}

#' Calculate slope-based constraint scores
#'
#' @param candidate_sites Data frame with site coordinates and slope
#' @param max_slope Maximum acceptable slope (degrees or percent)
#' @param penalty_function Penalty function for excessive slopes
#'
#' @return Vector of constraint scores
calculate_slope_constraint_score <- function(candidate_sites, max_slope,
                                           penalty_function = "linear") {
  n_sites <- nrow(candidate_sites)
  
  # Check if slope data is available
  if (!"slope" %in% names(candidate_sites)) {
    warning("No slope data available, assuming all sites are acceptable")
    return(rep(1, n_sites))
  }
  
  slopes <- candidate_sites$slope
  
  # Calculate scores based on slope constraint
  scores <- switch(penalty_function,
    "linear" = {
      pmax(0, 1 - pmax(0, slopes - max_slope) / max_slope)
    },
    "exponential" = {
      exp(-pmax(0, slopes - max_slope) / (max_slope / 3))
    },
    "step" = {
      ifelse(slopes <= max_slope, 1, 0)
    },
    {
      # Default linear penalty
      pmax(0, 1 - pmax(0, slopes - max_slope) / max_slope)
    }
  )
  
  pmax(0, pmin(1, scores))
}

#' Calculate land use constraint scores
#'
#' @param candidate_sites Data frame with site coordinates
#' @param allowed_landuse Vector of allowed land use codes
#' @param landuse_data Spatial data with land use information
#' @param penalty_function Penalty for non-allowed land uses
#'
#' @return Vector of constraint scores
calculate_landuse_constraint_score <- function(candidate_sites, 
                                             allowed_landuse,
                                             landuse_data = NULL,
                                             penalty_function = "step") {
  if ("landuse" %in% names(candidate_sites)) {
    landuse_values <- candidate_sites$landuse
  } else {
    if (!inherits(landuse_data, "SpatRaster") || terra::nlyr(landuse_data) != 1L) {
      stop("Supply a landuse column or a single-layer landuse_data raster")
    }
    xy <- as.matrix(candidate_sites[c("x", "y")])
    landuse_values <- terra::extract(landuse_data, xy)[[1]]
  }
  
  # Calculate scores based on land use constraints
  scores <- switch(penalty_function,
    "step" = {
      ifelse(landuse_values %in% allowed_landuse, 1, 0)
    },
    "linear" = {
      # Partial penalty for non-allowed land uses
      ifelse(landuse_values %in% allowed_landuse, 1, 0.3)
    },
    "exponential" = {
      # Exponential penalty for non-allowed land uses
      ifelse(landuse_values %in% allowed_landuse, 1, 0.1)
    },
    {
      # Default step function
      ifelse(landuse_values %in% allowed_landuse, 1, 0)
    }
  )
  
  scores[is.na(landuse_values)] <- 0
  scores
}

#' Handle constraint violations with penalty functions
#'
#' @param constraint_scores Matrix of constraint scores (sites x constraints)
#' @param violation_penalties Vector of penalty multipliers for violations
#' @param violation_threshold Threshold below which a constraint is considered violated
#'
#' @return Adjusted constraint scores with penalties applied
#' @export
handle_constraint_violations <- function(constraint_scores, 
                                       violation_penalties = NULL,
                                       violation_threshold = 0.5) {
  if (!is.matrix(constraint_scores)) {
    constraint_scores <- as.matrix(constraint_scores)
  }
  
  n_constraints <- ncol(constraint_scores)
  
  # Set default penalties if not provided
  if (is.null(violation_penalties)) {
    violation_penalties <- rep(0.5, n_constraints)
  }
  
  # Apply penalties for constraint violations
  adjusted_scores <- constraint_scores
  
  for (i in seq_len(n_constraints)) {
    violations <- constraint_scores[, i] < violation_threshold
    if (any(violations)) {
      penalty <- violation_penalties[i]
      adjusted_scores[violations, i] <- constraint_scores[violations, i] * penalty
    }
  }
  
  adjusted_scores
}