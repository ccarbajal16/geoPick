# Experimental, finite-pool replacement of an existing sampling design.

ecssr_sites <- function(sites, label, allow_empty = FALSE) {
  if (!is.data.frame(sites) || (!allow_empty && !nrow(sites)) ||
      !all(c("site_id", "x", "y") %in% names(sites))) {
    stop(label, " must contain site_id, x and y and at least one row")
  }
  if (anyNA(sites$site_id) || any(!nzchar(trimws(sites$site_id))) ||
      anyDuplicated(as.character(sites$site_id))) {
    stop(label, " must have unique, non-missing site IDs")
  }
  if (!is.numeric(sites$x) || !is.numeric(sites$y) ||
      any(!is.finite(sites$x)) || any(!is.finite(sites$y))) {
    stop(label, " coordinates must be finite numeric values")
  }
  # Do not carry responses or metadata from the old location to the new one.
  data.frame(site_id = as.character(sites$site_id), x = sites$x, y = sites$y)
}

validate_ecssr_raster <- function(raster_data) {
  if (!inherits(raster_data, "SpatRaster")) stop("Expected a SpatRaster")
  validate_projected_raster(raster_data)
  if (any(terra::is.factor(raster_data)) || anyDuplicated(names(raster_data))) {
    stop("ECSSR requires continuous layers with unique names")
  }
}

ecssr_features <- function(raster_data, sites) {
  validate_ecssr_raster(raster_data)
  z <- terra::extract(raster_data, as.matrix(sites[c("x", "y")]))
  if (!all(vapply(z, is.numeric, logical(1))) || any(!is.finite(as.matrix(z)))) {
    stop("Every site needs complete, finite raster values")
  }
  as.matrix(z)
}

ecssr_distance <- function(value, name, positive = FALSE) {
  if (!is.numeric(value) || length(value) != 1L || !is.finite(value) ||
      value < 0 || (positive && value == 0)) {
    stop(name, " must be a finite ", if (positive) "positive" else "nonnegative",
         " number")
  }
}

# Sum distances from each query to a reference set without allocating a
# pairwise distance matrix for the entire candidate pool.
distance_sums <- function(query, reference) {
  total <- numeric(nrow(query))
  for (j in seq_len(nrow(reference))) {
    delta <- sweep(query, 2, reference[j, ], "-")
    total <- total + sqrt(rowSums(delta^2))
  }
  total
}

design_energy <- function(a, b) {
  if (!nrow(b)) return(NA_real_)
  cross <- sum(distance_sums(a, b)) / (nrow(a) * nrow(b))
  within_a <- sum(distance_sums(a, a)) / nrow(a)^2
  within_b <- sum(distance_sums(b, b)) / nrow(b)^2
  max(0, 2 * cross - within_a - within_b)
}

#' Adapt a sampling design using environmental and spatial constraints
#'
#' Experimental Environmentally Constrained Sampling Site Replacement (ECSSR).
#' Supply feasible alternatives or search locally under access rules. Site IDs
#' identify physical locations, not sampling assignments. No response or other
#' site-specific attribute is copied from a displaced site.
#'
#' @param original_sites Data frame with unique `site_id` and numeric `x`, `y`.
#' @param inaccessible_ids IDs in `original_sites` to replace.
#' @param candidates Data frame of accessible alternatives with distinct
#'   `site_id`, `x`, `y` and optional `accessibility` scores from 0 to 1.
#'   Without access rules, remove prohibited sites beforehand. When omitted,
#'   search raster cell centres within `buffer_distance` of lost sites,
#'   excluding cells occupied by any original site. Overlapping searches
#'   share one candidate per cell. Generated IDs use the raster cell number.
#' @param raster_data Projected `terra::SpatRaster` of continuous predictors.
#'   All coordinates must be in this CRS. Do not include the prediction target.
#' @param buffer_distance Maximum distance from the original, in map units.
#' @param min_distance Minimum distance to retained and previously selected sites.
#' @param min_similarity Minimum environmental similarity from 0 to 1.
#' @param weights Named nonnegative weights, normalized to sum to one. Set
#'   `representativeness` to zero for a matched local-only comparison.
#' @param accessibility Hard field access rules as in [assess_accessibility()].
#'   Required when `candidates` is omitted. These restrictions apply even
#'   when the accessibility weight is zero. Only feasible reserves enter
#'   the environmental scaling and ranking.
#'
#' @details
#' Each layer is range-scaled once over the original and candidate pool.
#' Environmental distance is the root mean squared difference across layers.
#' Similarity is one minus distance. Spatial separation is d/(d+r), where d
#' is distance to the nearest retained or selected site and r the search radius
#' (0.5 when there are no such sites). Missing accessibility scores default
#' to a constant 1 when the column is absent.
#'
#' Representativeness is one minus half the empirical energy discrepancy
#' between the successfully displaced sites and their proposed replacements.
#' The discrepancy is twice the mean cross-set distance minus the two mean
#' within-set distances, including self-pairs. Retained sites cancel for
#' equal-sized designs. The reported `energy` instead compares each actual
#' design with the full original, including when replacements are incomplete.
#'
#' Sites with fewer initially eligible candidates are processed first; ties
#' follow original row order. Equal scores choose the first candidate row.
#' This is greedy, not a global optimum. It does not preserve survey inclusion
#' probabilities. Use pre-screened candidates and inspect unresolved sites.
#' The distribution term is a running average: its sensitivity to one new
#' point can diminish as more replacements are made.
#'
#' @return An `ecssr_design` list with `original`, `retained` and `adapted`
#'   site tables, an `assignments` audit table, `diagnostics` with design sizes
#'   and energy discrepancies (smaller is closer), and the candidate frame,
#'   weights and raster metadata needed for comparison and validation.
#'   When access rules are supplied, `screening` records all locations
#'   checked and the first reason for each exclusion; `candidates` contains
#'   only those that passed. Inspect `assignments` before fieldwork.
#' @seealso [validate_ecssr()], [optimize_alternative_sites()]
#' @examples
#' r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
#'                  ymin = 0, ymax = 10, crs = "EPSG:32618")
#' r <- terra::setValues(r, c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8))
#' sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)
#' design <- ecssr_design(sites[c(1, 2, 4, 5), ], c("b", "e"),
#'                        candidates = sites[c(3, 6, 7), ],
#'                        raster_data = r, buffer_distance = 22)
#' design$assignments
#' design$diagnostics
#' @export
ecssr_design <- function(original_sites, inaccessible_ids, candidates = NULL,
                         raster_data, buffer_distance, min_distance = 0,
                         min_similarity = 0,
                         weights = c(similarity = 0.4, spatial = 0.2,
                                     accessibility = 0, representativeness = 0.4),
                         accessibility = NULL) {
  original <- ecssr_sites(original_sites, "original_sites")
  lost <- match(as.character(inaccessible_ids), original$site_id)
  if (!length(lost) || anyNA(lost) || anyDuplicated(lost)) {
    stop("inaccessible_ids must identify distinct original sites")
  }
  ecssr_distance(buffer_distance, "buffer_distance", positive = TRUE)
  ecssr_distance(min_distance, "min_distance")
  ecssr_distance(min_similarity, "min_similarity")
  if (min_similarity > 1) stop("min_similarity cannot exceed one")
  criteria <- c("similarity", "spatial", "accessibility", "representativeness")
  if (!is.numeric(weights) || any(!is.finite(weights)) || !is.finite(sum(weights)) ||
      !setequal(names(weights), criteria)) {
    stop("Supply finite named weights for ", paste(criteria, collapse = ", "))
  }
  weights <- validate_criteria_weights(weights, length(criteria))[criteria]
  if (is.null(candidates)) {
    if (is.null(accessibility)) {
      stop("Supply pre-screened candidates or explicit accessibility rules")
    }
    validate_ecssr_raster(raster_data)
    candidates <- replacement_cells(original, lost, raster_data, buffer_distance)
  }
  screening <- NULL
  if (!is.null(accessibility)) {
    screening <- assess_accessibility(candidates, raster_data, accessibility)
    candidates <- screening[screening$feasible, , drop = FALSE]
  }
  pool <- ecssr_sites(candidates, "candidates", allow_empty = !is.null(screening))
  frame <- rbind(original, pool)
  if (anyDuplicated(frame$site_id) || anyDuplicated(frame[c("x", "y")])) {
    stop("Original and candidate locations must have distinct IDs and coordinates")
  }
  access <- candidate_preference(candidates)

  z <- ecssr_features(raster_data, frame)
  low <- apply(z, 2, min)
  span <- apply(z, 2, max) - low
  span[span == 0] <- 1
  z <- sweep(sweep(z, 2, low, "-"), 2, span * sqrt(ncol(z)), "/")
  n <- nrow(original)
  retained <- original[-lost, , drop = FALSE]
  available <- nearest_existing_distances(pool, retained)
  options <- lapply(lost, function(i) {
    radius <- sqrt((pool$x - original$x[i])^2 + (pool$y - original$y[i])^2)
    rows <- which(radius <= buffer_distance & available >= min_distance)
    sim <- pmax(0, 1 - distance_sums(z[n + rows, , drop = FALSE],
                                     z[i, , drop = FALSE]))
    data.frame(row = rows, similarity = sim)[sim >= min_similarity, , drop = FALSE]
  })

  mapped <- seq_len(n)
  mapped[lost] <- NA_integer_
  priority <- order(vapply(options, nrow, integer(1)), lost)
  audit <- data.frame(original_id = original$site_id[lost],
                      step = order(priority),
                      replacement_id = NA_character_, eligible = 0L,
                      similarity = NA_real_, spatial = NA_real_,
                      accessibility = NA_real_, representativeness = NA_real_,
                      score = NA_real_, status = "unresolved", reason = NA_character_)
  removed <- chosen <- integer()
  imbalance <- 0
  for (j in priority) {
    i <- lost[j]
    opts <- options[[j]]
    opts <- opts[available[opts$row] >= min_distance, , drop = FALSE]
    audit$eligible[j] <- nrow(opts)
    if (!nrow(opts)) {
      audit$reason[j] <- if (nrow(options[[j]])) {
        "Earlier replacements used or excluded all eligible reserves"
      } else if (!is.null(screening)) {
        nearby <- (screening$x - original$x[i])^2 +
          (screening$y - original$y[i])^2 <= buffer_distance^2
        if (!any(nearby)) {
          "No candidate locations in the search radius"
        } else if (!any(screening$feasible[nearby])) {
          "No nearby candidate passed access and predictor checks"
        } else {
          "No feasible reserve met separation and similarity requirements"
        }
      } else {
        "No reserve met the radius, separation and similarity requirements"
      }
      next
    }

    rows <- opts$row
    proposed <- z[n + rows, , drop = FALSE]
    # Maintain k^2 * energy / 2: add new cross-pairs and subtract
    # new within-set pairs. Only the new candidate varies across rows.
    next_imbalance <- imbalance +
      distance_sums(z[i, , drop = FALSE], z[chosen, , drop = FALSE]) -
      distance_sums(z[i, , drop = FALSE], z[removed, , drop = FALSE]) +
      distance_sums(proposed, z[c(removed, i), , drop = FALSE]) -
      distance_sums(proposed, z[chosen, , drop = FALSE])
    d <- available[rows]
    scores <- cbind(
      similarity = opts$similarity,
      spatial = ifelse(is.finite(d), d / (d + buffer_distance), 0.5),
      accessibility = access[rows],
      representativeness = 1 - next_imbalance / (length(chosen) + 1)^2
    )
    total <- rowSums(apply_criteria_weights(scores, weights))
    best <- which.max(total)
    winner <- rows[best]
    mapped[i] <- n + winner
    removed <- c(removed, i)
    chosen <- c(chosen, mapped[i])
    imbalance <- next_imbalance[best]
    audit$replacement_id[j] <- pool$site_id[winner]
    audit[j, criteria] <- as.list(scores[best, ])
    audit$score[j] <- total[best]
    audit$status[j] <- "replaced"
    available <- pmin(available, sqrt((pool$x - pool$x[winner])^2 +
                                     (pool$y - pool$y[winner])^2))
    available[winner] <- -Inf
  }

  mapped <- mapped[!is.na(mapped)]
  reference <- z[seq_len(n), , drop = FALSE]
  diagnostics <- data.frame(
    design = c("original", "retained", "adapted"),
    n = c(n, nrow(retained), length(mapped)),
    energy = c(0, design_energy(reference, reference[-lost, , drop = FALSE]),
               design_energy(reference, z[mapped, , drop = FALSE]))
  )
  structure(list(original = original, retained = retained,
                 adapted = frame[mapped, , drop = FALSE], assignments = audit,
                 diagnostics = diagnostics, candidates = pool, weights = weights,
                 screening = screening,
                 crs = terra::crs(raster_data), layers = names(raster_data),
                 extent = as.vector(terra::ext(raster_data)),
                 resolution = terra::res(raster_data)),
            class = "ecssr_design")
}

check_design_raster <- function(design, raster_data) {
  if (!inherits(design, "ecssr_design")) stop("Expected an ecssr_design")
  if (!inherits(raster_data, "SpatRaster") ||
      !identical(design$crs, terra::crs(raster_data)) ||
      !identical(design$layers, names(raster_data)) ||
      !identical(design$extent, as.vector(terra::ext(raster_data))) ||
      !identical(design$resolution, terra::res(raster_data))) {
    stop("Use the same projected predictor raster as for the design")
  }
}

#' Compare predictive performance after ECSSR replacement
#'
#' Fit the same regression procedure to the original, retained and adapted
#' designs. Evaluate all three on the same independent spatial holdout.
#' Use the original as a retrospective reference only when observations exist.
#'
#' @param design Output of [ecssr_design()].
#' @param observations Data frame of measurements with `site_id`, `x`, `y`,
#'   and numeric `response`. Omit sites without measurements. Each replacement
#'   requires its own measurement; the original response is never transferred.
#' @param holdout Data frame with the same columns for a spatial region set
#'   aside before planning. Neither its IDs nor its raster cells may occur
#'   in the original or candidate pool.
#' @param raster_data Same predictor raster used for the design.
#' @param min_separation Minimum distance in map units from each holdout
#'   point to the entire planning frame. Set this for the study's spatial scale.
#' @param predict_fun Optional function of `(train_x, train_y, test_x)` returning
#'   one finite prediction per test row. Predictors are numeric matrices.
#'   The default is ordinary least squares with an intercept. Fit any
#'   preprocessing only on the training rows.
#'
#' @return List with `metrics` (sample sizes, status, RMSE, MAE, predictive
#'   R-squared and environmental energy) and `predictions` by holdout ID.
#'   Incomplete designs are marked `missing_observations` instead of silently
#'   dropping rows. R-squared is undefined for a constant holdout response.
#' @details This function evaluates one fixed spatial split. For blocked
#'   cross-validation, rebuild the design inside each training split before
#'   calling this function. Do not tune weights on the evaluation blocks.
#' @examples
#' r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
#'                  ymin = 0, ymax = 10, crs = "EPSG:32618")
#' r <- terra::setValues(r, c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8))
#' sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)
#' design <- ecssr_design(sites[c(1, 2, 4, 5), ], c("b", "e"),
#'                        candidates = sites[c(3, 6, 7), ],
#'                        raster_data = r, buffer_distance = 22)
#'
#' # Measurements at the visited sites and in a separate holdout area
#' measured <- transform(sites, response = c(3, 4, 3.5, 5, 3.8, 3.5, 4.2, 3.4, 4.6))
#' result <- validate_ecssr(design, measured[1:7, ], measured[8:9, ], r)
#' result$metrics
#' @export
validate_ecssr <- function(design, observations, holdout, raster_data,
                           min_separation = 0, predict_fun = NULL) {
  check_design_raster(design, raster_data)
  ecssr_distance(min_separation, "min_separation")
  measured <- ecssr_sites(observations, "observations")
  test <- ecssr_sites(holdout, "holdout")
  for (data in list(observations, holdout)) {
    y <- data[["response"]]
    if (!is.numeric(y) || !is.null(dim(y)) || any(!is.finite(y))) {
      stop("Each response must be a finite numeric measurement")
    }
  }
  frame <- rbind(design$original, design$candidates)
  cells <- function(s) terra::cellFromXY(raster_data, as.matrix(s[c("x", "y")]))
  if (any(test$site_id %in% c(frame$site_id, measured$site_id)) ||
      any(cells(test) %in% cells(frame)) ||
      any(nearest_existing_distances(test, frame) < min_separation)) {
    stop("Reserve a separate spatial holdout before selecting any sites")
  }
  idx <- match(measured$site_id, frame$site_id)
  if (anyNA(idx) || any(measured$x != frame$x[idx] | measured$y != frame$y[idx])) {
    stop("Observation IDs and coordinates must match the planning frame")
  }
  test_x <- ecssr_features(raster_data, test)
  actual <- holdout[["response"]]
  predictions <- data.frame(site_id = test$site_id, observed = actual)
  metrics <- design$diagnostics
  metrics$n_test <- nrow(test)
  metrics$status <- "ok"
  metrics$rmse <- metrics$mae <- metrics$r2 <- NA_real_
  if (is.null(predict_fun)) {
    predict_fun <- function(train_x, train_y, test_x) {
      model <- stats::lm.fit(cbind(1, train_x), train_y)
      if (anyNA(model$coefficients)) {
        stop("Rank-deficient training design: use fewer predictors or predict_fun")
      }
      as.vector(cbind(1, test_x) %*% model$coefficients)
    }
  }
  for (i in seq_len(nrow(metrics))) {
    name <- metrics$design[i]
    train <- design[[name]]
    rows <- match(train$site_id, measured$site_id)
    predictions[[name]] <- NA_real_
    if (!nrow(train) || anyNA(rows)) {
      metrics$status[i] <- if (!nrow(train)) "empty" else "missing_observations"
      next
    }
    train_x <- ecssr_features(raster_data, train)
    pred <- predict_fun(train_x, observations[["response"]][rows], test_x)
    if (!is.numeric(pred) || !is.null(dim(pred)) ||
        length(pred) != length(actual) || any(!is.finite(pred))) {
      stop("predict_fun must return one finite numeric prediction per holdout site")
    }
    predictions[[name]] <- pred
    error <- pred - actual
    metrics$rmse[i] <- sqrt(mean(error^2))
    metrics$mae[i] <- mean(abs(error))
    sst <- sum((actual - mean(actual))^2)
    if (sst > 0) metrics$r2[i] <- 1 - sum(error^2) / sst
  }
  list(metrics = metrics, predictions = predictions)
}
