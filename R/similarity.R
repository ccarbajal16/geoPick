# Environmental Similarity Engine
# ============================================================================

#' Calculate multivariate environmental similarity
#'
#' @param target_values Environmental values at inaccessible site (vector or single-row data.frame)
#' @param candidate_values Environmental values at candidate sites (matrix or data.frame)
#' @param categorical_vars Names of categorical variables
#' @param weights Variable importance weights (named vector)
#' @param method Distance metric ("mahalanobis", "euclidean", "gower")
#' @param normalize Logical, whether to normalize data before distance calculation
#' @param missing_method Method for handling missing values
#'
#' @return Numeric vector of similarity scores (0-1 scale)
#' @export
calculate_environmental_similarity <- function(target_values,
                                             candidate_values,
                                             categorical_vars = NULL,
                                             weights = NULL,
                                             method = "mahalanobis",
                                             normalize = TRUE,
                                             missing_method = "pairwise") {
  # Validate inputs
  if (!method %in% c("mahalanobis", "euclidean", "gower")) {
    stop("method must be one of: mahalanobis, euclidean, gower")
  }
  
  if (!is.data.frame(candidate_values) && !is.matrix(candidate_values)) {
    stop("candidate_values must be a matrix or data.frame")
  }
  
  # Resolve column names before indexing the target by variable. Unnamed
  # matrices acquire V1, V2, ... when converted to a data frame.
  if (is.data.frame(target_values)) {
    if (nrow(target_values) != 1) {
      stop("target_values data.frame must have exactly one row")
    }
    if (method != "gower") {
      target_values <- unlist(target_values, use.names = TRUE)
    }
  }
  if (length(target_values) != ncol(candidate_values)) {
    stop("Dimension mismatch between target_values and candidate_values")
  }
  if (is.matrix(candidate_values)) {
    if (is.null(colnames(candidate_values))) {
      colnames(candidate_values) <- names(target_values)
    }
    candidate_values <- as.data.frame(candidate_values)
  }
  if (is.null(names(target_values))) {
    names(target_values) <- names(candidate_values)
  } else if (!setequal(names(target_values), names(candidate_values))) {
    stop("Target and candidate variable names must match")
  }
  target_values <- target_values[names(candidate_values)]
  
  # Handle missing values if requested
  if (missing_method != "pairwise") {
    # Combine target and candidates for consistent imputation
    target_row <- if (is.data.frame(target_values)) target_values else {
      as.data.frame(as.list(target_values), check.names = FALSE)
    }
    combined_data <- rbind(target_row, candidate_values)
    
    processed_data <- handle_missing_values(
      combined_data, 
      method = missing_method,
      categorical_vars = categorical_vars
    )
    
    # Split back
    target_values <- processed_data[1, , drop = FALSE]
    if (method != "gower") target_values <- unlist(target_values)
    candidate_values <- processed_data[-1, , drop = FALSE]
  }
  
  # Apply variable weights if provided
  if (!is.null(weights) && method != "gower") {
    # Validate weights
    if (!is.numeric(weights)) {
      stop("weights must be numeric")
    }
    
    if (is.null(names(weights))) {
      if (length(weights) != length(target_values)) {
        stop("Unnamed weights must have same length as variables")
      }
      names(weights) <- names(target_values)
    }
    
    # Check that all variables have weights
    missing_weights <- setdiff(names(target_values), names(weights))
    if (length(missing_weights) > 0) {
      warning("Missing weights for variables: ", 
              paste(missing_weights, collapse = ", "), 
              ". Using weight = 1.0")
      for (var in missing_weights) {
        weights[var] <- 1.0
      }
    }
    
    # Apply weights by scaling variables
    for (var in names(target_values)) {
      if (var %in% names(weights)) {
        weight_factor <- sqrt(weights[var])  # Square root for distance weighting
        target_values[var] <- target_values[var] * weight_factor
        candidate_values[[var]] <- candidate_values[[var]] * weight_factor
      }
    }
  }
  
  # Calculate distances based on method
  if (method == "mahalanobis") {
    # Identify numeric variables for covariance calculation
    if (is.null(categorical_vars)) {
      categorical_vars <- character(0)
    }
    numeric_vars <- setdiff(names(candidate_values), categorical_vars)
    numeric_vars <- numeric_vars[sapply(candidate_values[numeric_vars], is.numeric)]
    
    if (length(numeric_vars) == 0) {
      stop("No numeric variables found for Mahalanobis distance")
    }
    
    # Extract numeric data
    target_numeric <- target_values[numeric_vars]
    candidate_numeric <- candidate_values[numeric_vars]
    
    # Handle normalization
    if (normalize) {
      combined_numeric <- rbind(
        data.frame(t(target_numeric)),
        candidate_numeric
      )
      normalized <- normalize_environmental_data(combined_numeric, method = "zscore")
      target_numeric <- as.numeric(normalized[1, , drop = FALSE])
      names(target_numeric) <- colnames(normalized)
      candidate_numeric <- normalized[-1, , drop = FALSE]
    }
    
    # Calculate covariance matrix
    # One observation cannot estimate covariance. Use unit variance in
    # the same feature space rather than propagating an all-NA matrix.
    cov_matrix <- if (nrow(candidate_numeric) == 1L) {
      diag(ncol(candidate_numeric))
    } else {
      stats::cov(candidate_numeric, use = "pairwise.complete.obs")
    }
    
    # Calculate Mahalanobis distances
    distances <- compute_mahalanobis_distance(
      target_numeric, 
      candidate_numeric, 
      cov_matrix
    )
    
  } else if (method == "euclidean") {
    # For Euclidean, use only numeric variables
    if (is.null(categorical_vars)) {
      categorical_vars <- character(0)
    }
    numeric_vars <- setdiff(names(candidate_values), categorical_vars)
    numeric_vars <- numeric_vars[sapply(candidate_values[numeric_vars], is.numeric)]
    
    if (length(numeric_vars) == 0) {
      stop("No numeric variables found for Euclidean distance")
    }
    
    # Extract numeric data
    target_numeric <- target_values[numeric_vars]
    candidate_numeric <- candidate_values[numeric_vars]
    
    # Calculate Euclidean distances (normalization handled internally)
    distances <- compute_euclidean_distance(
      target_numeric, 
      candidate_numeric, 
      normalized = !normalize
    )
    
  } else if (method == "gower") {
    distances <- compute_gower_distance(target_values, candidate_values,
                                        categorical_vars, weights)
  }
  
  # Convert distances to similarity scores (0-1 scale)
  # Use negative exponential transformation: similarity = exp(-distance)
  # This ensures similarity is between 0 and 1, with 1 being perfect match
  
  # Handle infinite or missing distances
  if (!any(is.finite(distances))) return(rep(NA_real_, length(distances)))
  distances[!is.finite(distances)] <- NA_real_
  
  # Apply exponential transformation
  if (method == "gower") {
    # Gower distance is already 0-1, so invert directly
    similarity_scores <- 1 - distances
  } else {
    # For other methods, use exponential decay
    # Scale distances to reasonable range first
    max_distance <- quantile(distances, 0.95, na.rm = TRUE)
    if (max_distance == 0) max_distance <- 1
    
    scaled_distances <- distances / max_distance
    similarity_scores <- exp(-scaled_distances)
  }
  
  # Ensure scores are in 0-1 range
  similarity_scores <- pmax(0, pmin(1, similarity_scores))
  
  similarity_scores
}

#' Normalize environmental data
#'
#' @param data Data frame of environmental variables
#' @param method Normalization method ("zscore", "minmax", "robust")
#' @param categorical_vars Names of categorical variables to exclude
#'
#' @return Normalized data frame
#' @examples
#' candidates <- data.frame(temp = c(15.2, 16.1, 14.8), precip = c(790, 820, 780))
#' normalize_environmental_data(candidates, method = "minmax")
#' @export
normalize_environmental_data <- function(data, method = "zscore", 
                                        categorical_vars = NULL) {
  # Validate inputs
  if (!is.data.frame(data)) {
    stop("data must be a data.frame")
  }
  
  if (!method %in% c("zscore", "minmax", "robust")) {
    stop("method must be one of: zscore, minmax, robust")
  }
  
  # Identify numeric variables to normalize
  if (is.null(categorical_vars)) {
    categorical_vars <- character(0)
  }
  
  numeric_vars <- setdiff(names(data), categorical_vars)
  numeric_vars <- numeric_vars[sapply(data[numeric_vars], is.numeric)]
  
  # Create copy of data for normalization
  normalized_data <- data
  
  # Apply normalization to numeric variables
  for (var in numeric_vars) {
    var_data <- data[[var]]
    
    # Skip if all values are missing
    if (all(is.na(var_data))) {
      next
    }
    
    # Apply selected normalization method
    if (method == "zscore") {
      # Z-score normalization (mean = 0, sd = 1)
      var_mean <- mean(var_data, na.rm = TRUE)
      var_sd <- sd(var_data, na.rm = TRUE)
      
      if (var_sd == 0) {
        # Handle constant variables
        normalized_data[[var]] <- rep(0, length(var_data))
      } else {
        normalized_data[[var]] <- (var_data - var_mean) / var_sd
      }
      
    } else if (method == "minmax") {
      # Min-max normalization (range 0-1)
      var_min <- min(var_data, na.rm = TRUE)
      var_max <- max(var_data, na.rm = TRUE)
      
      if (var_min == var_max) {
        # Handle constant variables
        normalized_data[[var]] <- rep(0.5, length(var_data))
      } else {
        normalized_data[[var]] <- (var_data - var_min) / (var_max - var_min)
      }
      
    } else if (method == "robust") {
      # Robust normalization using median and MAD
      var_median <- stats::median(var_data, na.rm = TRUE)
      var_mad <- mad(var_data, na.rm = TRUE)
      
      if (var_mad == 0) {
        # Handle constant variables
        normalized_data[[var]] <- rep(0, length(var_data))
      } else {
        normalized_data[[var]] <- (var_data - var_median) / var_mad
      }
    }
  }
  
  normalized_data
}

#' Encode categorical variables for distance calculations
#'
#' @param data Data frame containing categorical variables
#' @param categorical_vars Names of categorical variables to encode
#' @param method Encoding method ("dummy", "ordinal", "target")
#'
#' @return Data frame with encoded categorical variables
#' @examples
#' env <- data.frame(temp = 15:17, soil = c("clay", "sand", "clay"))
#' encode_categorical_variables(env, "soil")
#' @export
encode_categorical_variables <- function(data, categorical_vars, 
                                        method = "dummy") {
  # Validate inputs
  if (!is.data.frame(data)) {
    stop("data must be a data.frame")
  }
  
  if (!method %in% c("dummy", "ordinal")) {
    stop("method must be one of: dummy, ordinal")
  }
  
  if (length(categorical_vars) == 0) {
    return(data)
  }
  
  # Check that categorical variables exist in data
  missing_vars <- setdiff(categorical_vars, names(data))
  if (length(missing_vars) > 0) {
    stop("Categorical variables not found in data: ", 
         paste(missing_vars, collapse = ", "))
  }
  
  encoded_data <- data
  
  for (var in categorical_vars) {
    var_data <- data[[var]]
    
    if (method == "dummy") {
      # Create dummy variables (one-hot encoding)
      unique_vals <- unique(var_data[!is.na(var_data)])
      
      # Remove original variable
      encoded_data[[var]] <- NULL
      
      # Create dummy variables for each unique value
      for (val in unique_vals) {
        dummy_name <- paste0(var, "_", make.names(as.character(val)))
        encoded_data[[dummy_name]] <- as.numeric(var_data == val)
        encoded_data[[dummy_name]][is.na(var_data)] <- NA
      }
      
    } else if (method == "ordinal") {
      # Convert to numeric ordinal encoding
      if (is.factor(var_data)) {
        encoded_data[[var]] <- as.numeric(var_data)
      } else {
        # Create factor and convert to numeric
        encoded_data[[var]] <- as.numeric(as.factor(var_data))
      }
    }
  }
  
  encoded_data
}

#' Handle missing values in environmental data
#'
#' @param data Data frame with potential missing values
#' @param method Missing value handling method ("pairwise", "listwise", "mean", "median")
#' @param categorical_vars Names of categorical variables
#'
#' @return Data frame with missing values handled
#' @examples
#' env <- data.frame(temp = c(15, NA, 17), precip = c(790, 820, NA))
#' handle_missing_values(env, method = "mean")
#' @export
handle_missing_values <- function(data, method = "pairwise", 
                                 categorical_vars = NULL) {
  # Validate inputs
  if (!is.data.frame(data)) {
    stop("data must be a data.frame")
  }
  
  if (!method %in% c("pairwise", "listwise", "mean", "median", "mode")) {
    stop("method must be one of: pairwise, listwise, mean, median, mode")
  }
  
  if (is.null(categorical_vars)) {
    categorical_vars <- character(0)
  }
  
  # For pairwise deletion, return data as-is (handled during distance calculation)
  if (method == "pairwise") {
    return(data)
  }
  
  # For listwise deletion, remove rows with any missing values
  if (method == "listwise") {
    complete_cases <- complete.cases(data)
    if (sum(complete_cases) == 0) {
      warning("No complete cases found after listwise deletion")
    }
    return(data[complete_cases, , drop = FALSE])
  }
  
  # For imputation methods, fill missing values
  imputed_data <- data
  numeric_vars <- setdiff(names(data), categorical_vars)
  numeric_vars <- numeric_vars[sapply(data[numeric_vars], is.numeric)]
  
  # Impute numeric variables
  for (var in numeric_vars) {
    var_data <- data[[var]]
    missing_idx <- is.na(var_data)
    
    if (any(missing_idx)) {
      if (method == "mean") {
        impute_value <- mean(var_data, na.rm = TRUE)
      } else if (method == "median") {
        impute_value <- stats::median(var_data, na.rm = TRUE)
      }
      
      if (!is.na(impute_value)) {
        imputed_data[[var]][missing_idx] <- impute_value
      }
    }
  }
  
  # Impute categorical variables with mode
  for (var in categorical_vars) {
    var_data <- data[[var]]
    missing_idx <- is.na(var_data)
    
    if (any(missing_idx)) {
      # Calculate mode (most frequent value)
      var_table <- table(var_data, useNA = "no")
      if (length(var_table) > 0) {
        mode_value <- names(var_table)[which.max(var_table)]
        imputed_data[[var]][missing_idx] <- mode_value
      }
    }
  }
  
  imputed_data
}

#' Calculate Mahalanobis distance
#'
#' @param target_values Target environmental values (numeric vector)
#' @param candidate_values Candidate environmental values (matrix or data.frame)
#' @param covariance_matrix Covariance matrix for distance calculation
#'
#' @return Numeric vector of Mahalanobis distances
#' @examples
#' candidates <- data.frame(temp = c(15.2, 16.1, 14.8), precip = c(790, 820, 780))
#' compute_mahalanobis_distance(c(15, 800), candidates,
#'                              covariance_matrix = diag(c(0.5, 400)))
#' @export
compute_mahalanobis_distance <- function(target_values, candidate_values, 
                                        covariance_matrix) {
  # Validate inputs
  if (!is.numeric(target_values)) {
    stop("target_values must be numeric")
  }
  
  if (!is.matrix(candidate_values) && !is.data.frame(candidate_values)) {
    stop("candidate_values must be a matrix or data.frame")
  }
  
  # Convert to matrix if data.frame
  if (is.data.frame(candidate_values)) {
    candidate_values <- as.matrix(candidate_values)
  }
  
  # Check dimensions
  if (length(target_values) != ncol(candidate_values)) {
    stop("Dimension mismatch between target_values and candidate_values")
  }
  
  if (nrow(covariance_matrix) != length(target_values) || 
      ncol(covariance_matrix) != length(target_values)) {
    stop("Covariance matrix dimensions don't match variable count")
  }
  
  # Handle singular covariance matrix by adding small regularization
  inv_cov <- tryCatch({
    solve(covariance_matrix)
  }, error = function(e) {
    # Add regularization to diagonal
    reg_cov <- covariance_matrix + diag(1e-6, nrow(covariance_matrix))
    warning("Singular covariance matrix detected, added regularization")
    solve(reg_cov)
  })
  
  # Calculate Mahalanobis distance for each candidate
  distances <- numeric(nrow(candidate_values))
  
  for (i in seq_len(nrow(candidate_values))) {
    diff <- candidate_values[i, ] - target_values
    distances[i] <- sqrt(as.numeric(t(diff) %*% inv_cov %*% diff))
  }
  
  distances
}

#' Calculate Euclidean distance with normalization
#'
#' @param target_values Target environmental values (numeric vector)
#' @param candidate_values Candidate environmental values (matrix or data.frame)
#' @param normalized Logical, whether data is already normalized
#'
#' @return Numeric vector of Euclidean distances
#' @examples
#' candidates <- data.frame(temp = c(15.2, 16.1, 14.8), precip = c(790, 820, 780))
#' compute_euclidean_distance(c(15, 800), as.matrix(candidates))
#' @export
compute_euclidean_distance <- function(target_values, candidate_values, 
                                      normalized = FALSE) {
  # Validate inputs
  if (!is.numeric(target_values)) {
    stop("target_values must be numeric")
  }
  
  if (!is.matrix(candidate_values) && !is.data.frame(candidate_values)) {
    stop("candidate_values must be a matrix or data.frame")
  }
  
  # Convert to matrix if data.frame
  if (is.data.frame(candidate_values)) {
    candidate_values <- as.matrix(candidate_values)
  }
  
  # Check dimensions
  if (length(target_values) != ncol(candidate_values)) {
    stop("Dimension mismatch between target_values and candidate_values")
  }
  
  # Normalize if not already normalized
  if (!normalized) {
    # Calculate ranges for normalization
    all_values <- rbind(target_values, candidate_values)
    ranges <- apply(all_values, 2, function(x) diff(range(x, na.rm = TRUE)))
    
    # Avoid division by zero
    ranges[ranges == 0] <- 1
    
    # Normalize target and candidates
    target_norm <- target_values / ranges
    candidate_norm <- t(t(candidate_values) / ranges)
  } else {
    target_norm <- target_values
    candidate_norm <- candidate_values
  }
  
  # Calculate Euclidean distance for each candidate
  distances <- numeric(nrow(candidate_norm))
  
  for (i in seq_len(nrow(candidate_norm))) {
    diff <- candidate_norm[i, ] - target_norm
    distances[i] <- sqrt(sum(diff^2, na.rm = TRUE))
  }
  
  distances
}

#' Calculate Gower distance for mixed data types
#'
#' @param target_values Target environmental values (named vector or data.frame row)
#' @param candidate_values Candidate environmental values (matrix or data.frame)
#' @param categorical_vars Names of categorical variables
#' @param weights Optional nonnegative variable weights.
#'
#' @return Numeric vector of Gower distances
#' @examples
#' candidates <- data.frame(temp = c(15.2, 16.1, 14.8),
#'                          soil = c("clay", "sand", "clay"))
#' compute_gower_distance(data.frame(temp = 15, soil = "clay"), candidates,
#'                        categorical_vars = "soil")
#' @export
compute_gower_distance <- function(target_values, candidate_values,
                                   categorical_vars = NULL, weights = NULL) {
  # Validate inputs
  if (!is.vector(target_values) && !is.data.frame(target_values)) {
    stop("target_values must be a vector or single-row data.frame")
  }
  
  if (!is.matrix(candidate_values) && !is.data.frame(candidate_values)) {
    stop("candidate_values must be a matrix or data.frame")
  }
  
  if (is.data.frame(target_values) && nrow(target_values) != 1L) {
    stop("target_values data.frame must have exactly one row")
  }
  
  # Convert to data.frame if matrix
  if (is.matrix(candidate_values)) {
    candidate_values <- as.data.frame(candidate_values)
  }
  
  # Check dimensions
  if (length(target_values) != ncol(candidate_values)) {
    stop("Dimension mismatch between target_values and candidate_values")
  }
  
  vars <- names(candidate_values)
  if (is.null(names(target_values))) names(target_values) <- vars
  if (!setequal(names(target_values), vars)) {
    stop("Target and candidate variable names must match")
  }
  if (!is.null(names(weights))) {
    weights <- weights[vars]
    weights[is.na(names(weights))] <- 1
  }
  weights <- validate_criteria_weights(weights, length(vars))

  # Compute each range once. A mixed R vector coerces numbers to strings,
  # so restore numeric types only for continuous variables.
  total <- available <- numeric(nrow(candidate_values))
  for (j in seq_along(vars)) {
    key <- vars[j]
    target <- target_values[[key]]
    values <- candidate_values[[key]]
    if (is.na(target) || weights[j] == 0) next
    valid <- !is.na(values)
    if (key %in% categorical_vars || is.factor(values)) {
      component <- as.character(values) != as.character(target)
    } else {
      target <- as.numeric(target)
      values <- as.numeric(values)
      span <- diff(range(c(target, values), na.rm = TRUE))
      if (span == 0) span <- 1
      component <- abs(values - target) / span
    }
    total[valid] <- total[valid] + weights[j] * component[valid]
    available[valid] <- available[valid] + weights[j]
  }
  available[available == 0] <- NA_real_
  total / available
}
# Performance-Optimized Similarity Functions
# ============================================================================

#' Fast environmental similarity calculation for large datasets
#'
#' @param target_values Target environmental values
#' @param candidate_values Candidate environmental values
#' @param method Distance metric ("euclidean_fast", "mahalanobis_fast")
#' @param weights Variable weights (optional)
#'
#' @return Similarity scores
#' @export
calculate_environmental_similarity_fast <- function(target_values,
                                                   candidate_values,
                                                   method = "euclidean_fast",
                                                   weights = NULL) {
  
  # Convert to matrix for faster operations
  if (!is.matrix(candidate_values)) {
    candidate_values <- as.matrix(candidate_values)
  }
  
  if (is.data.frame(target_values)) {
    target_values <- as.numeric(target_values[1, ])
  }
  
  # Fast euclidean distance calculation
  if (method == "euclidean_fast") {
    return(compute_euclidean_distance_fast(target_values, candidate_values, weights))
  }
  
  # Fast mahalanobis distance (simplified covariance)
  if (method == "mahalanobis_fast") {
    return(compute_mahalanobis_distance_fast(target_values, candidate_values, weights))
  }
  
  # Fallback to standard method
  calculate_environmental_similarity(
    target_values = target_values,
    candidate_values = candidate_values,
    method = gsub("_fast", "", method),
    weights = weights
  )
}

#' Fast euclidean distance calculation using vectorized operations
#'
#' @param target_values Target values vector
#' @param candidate_matrix Candidate values matrix
#' @param weights Variable weights (optional)
#'
#' @return Similarity scores
compute_euclidean_distance_fast <- function(target_values, candidate_matrix, 
                                           weights = NULL) {
  
  # Apply weights if provided
  if (!is.null(weights)) {
    weight_sqrt <- sqrt(weights)
    target_values <- target_values * weight_sqrt
    candidate_matrix <- sweep(candidate_matrix, 2, weight_sqrt, "*")
  }
  
  # Vectorized distance calculation
  # Use sweep for efficient broadcasting
  diff_matrix <- sweep(candidate_matrix, 2, target_values, "-")
  
  # Calculate squared distances
  squared_distances <- rowSums(diff_matrix^2, na.rm = TRUE)
  distances <- sqrt(squared_distances)
  
  # Convert to similarity scores using exponential decay
  max_distance <- quantile(distances, 0.95, na.rm = TRUE)
  if (max_distance == 0) max_distance <- 1
  
  similarity_scores <- exp(-distances / max_distance)
  
  # Ensure 0-1 range
  pmax(0, pmin(1, similarity_scores))
}

#' Fast mahalanobis distance with simplified covariance
#'
#' @param target_values Target values vector
#' @param candidate_matrix Candidate values matrix
#' @param weights Variable weights (optional)
#'
#' @return Similarity scores
compute_mahalanobis_distance_fast <- function(target_values, candidate_matrix, 
                                             weights = NULL) {
  
  # Use diagonal covariance matrix for speed (assumes independence)
  var_vector <- apply(candidate_matrix, 2, stats::var, na.rm = TRUE)
  var_vector[!is.finite(var_vector) | var_vector == 0] <- 1
  
  # Apply weights to variances
  if (!is.null(weights)) {
    var_vector <- var_vector / weights
  }
  
  # Standardize differences by standard deviations
  diff_matrix <- sweep(candidate_matrix, 2, target_values, "-")
  standardized_diff <- sweep(diff_matrix, 2, sqrt(var_vector), "/")
  
  # Calculate distances
  distances <- sqrt(rowSums(standardized_diff^2, na.rm = TRUE))
  
  # Convert to similarity scores
  max_distance <- quantile(distances, 0.95, na.rm = TRUE)
  if (max_distance == 0) max_distance <- 1
  
  similarity_scores <- exp(-distances / max_distance)
  
  # Ensure 0-1 range
  pmax(0, pmin(1, similarity_scores))
}

#' Pre-normalize environmental data for faster repeated calculations
#'
#' @param data Environmental data matrix or data.frame
#' @param method Normalization method
#'
#' @return List with normalized data and normalization parameters
#' @export
prenormalize_environmental_data <- function(data, method = "zscore") {
  
  if (!is.matrix(data)) {
    data <- as.matrix(data)
  }
  
  # Calculate normalization parameters
  if (method == "zscore") {
    means <- colMeans(data, na.rm = TRUE)
    sds <- apply(data, 2, sd, na.rm = TRUE)
    sds[sds == 0] <- 1  # Avoid division by zero
    
    # Normalize data
    normalized_data <- sweep(data, 2, means, "-")
    normalized_data <- sweep(normalized_data, 2, sds, "/")
    
    normalization_params <- list(
      method = "zscore",
      means = means,
      sds = sds
    )
    
  } else if (method == "minmax") {
    mins <- apply(data, 2, min, na.rm = TRUE)
    maxs <- apply(data, 2, max, na.rm = TRUE)
    ranges <- maxs - mins
    ranges[ranges == 0] <- 1  # Avoid division by zero
    
    # Normalize data
    normalized_data <- sweep(data, 2, mins, "-")
    normalized_data <- sweep(normalized_data, 2, ranges, "/")
    
    normalization_params <- list(
      method = "minmax",
      mins = mins,
      ranges = ranges
    )
  }
  
  list(
    normalized_data = normalized_data,
    normalization_params = normalization_params
  )
}

#' Apply pre-calculated normalization to new data
#'
#' @param data New data to normalize
#' @param normalization_params Parameters from prenormalize_environmental_data
#'
#' @return Normalized data
#' @export
apply_normalization <- function(data, normalization_params) {
  
  if (!is.matrix(data)) {
    data <- as.matrix(data)
  }
  
  method <- normalization_params$method
  
  if (method == "zscore") {
    normalized_data <- sweep(data, 2, normalization_params$means, "-")
    normalized_data <- sweep(normalized_data, 2, normalization_params$sds, "/")
    
  } else if (method == "minmax") {
    normalized_data <- sweep(data, 2, normalization_params$mins, "-")
    normalized_data <- sweep(normalized_data, 2, normalization_params$ranges, "/")
  }
  
  normalized_data
}