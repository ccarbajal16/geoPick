#' Measure changes in environmental coverage after site replacement
#'
#' Compare the original, retained and adapted ECSSR designs at identical
#' reference locations. This diagnostic never selects or moves sites.
#'
#' @param design Output of [ecssr_design()].
#' @param raster_data Same continuous predictor raster used in `design`.
#' @param domain Data frame of unique `x`, `y` reference coordinates in the
#'   raster CRS. Use a representative grid or a fixed sample of the prediction
#'   domain, not just the feasible reserves. Rows have equal weight.
#' @details Each continuous predictor is scaled by its range over the supplied
#'   domain. Constant domain predictors are omitted. The coverage gap is the
#'   smallest root mean squared difference in scaled predictors to a site
#'   in the design. Lower is better. This is not a probability of extrapolation
#'   or a predictive error estimate. Keep the domain fixed across comparisons.
#'   When tuning replacements, do not use a held-out validation region.
#' @return `summary` gives the mean, 95th percentile and maximum gap plus the
#'   average positive increase from the original (losses are not cancelled by
#'   gains elsewhere). `locations` gives per-location gaps and the signed
#'   adapted-minus-original `change`. Empty designs have missing gaps.
#'   `predictors` lists the nonconstant layers used.
#' @seealso [validate_ecssr()]
#' @examples
#' r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
#'                  ymin = 0, ymax = 10, crs = "EPSG:32618")
#' r <- terra::setValues(r, c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8))
#' sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)
#' design <- ecssr_design(sites[c(1, 2, 4, 5), ], c("b", "e"),
#'                        candidates = sites[c(3, 6, 7), ],
#'                        raster_data = r, buffer_distance = 22)
#' coverage <- assess_feature_coverage(design, r, domain = sites[c("x", "y")])
#' coverage$summary
#' @export
assess_feature_coverage <- function(design, raster_data, domain) {
  check_design_raster(design, raster_data)
  if (!is.data.frame(domain) || !nrow(domain) ||
      !all(c("x", "y") %in% names(domain)) ||
      !is.numeric(domain$x) || !is.numeric(domain$y) ||
      any(!is.finite(domain$x)) || any(!is.finite(domain$y)) ||
      anyDuplicated(domain[c("x", "y")])) {
    stop("domain must contain unique, finite numeric x and y locations")
  }
  locations <- data.frame(x = domain$x, y = domain$y)
  reference <- ecssr_features(raster_data, locations)
  span <- apply(reference, 2, function(x) diff(range(x)))
  keep <- span > 0
  if (!any(keep)) stop("At least one predictor must vary across the domain")
  scale_features <- function(x) {
    sweep(x[, keep, drop = FALSE], 2, span[keep] * sqrt(sum(keep)), "/")
  }
  reference <- scale_features(reference)

  # Retained sites are shared. Compute their distances only once, then
  # update the nearest distance with lost or replacement sites.
  gaps <- function(sites, nearest = rep(Inf, nrow(reference))) {
    if (!nrow(sites)) return(nearest)
    features <- scale_features(ecssr_features(raster_data, sites))
    for (i in seq_len(nrow(features))) {
      delta <- sweep(reference, 2, features[i, ], "-")
      nearest <- pmin(nearest, sqrt(rowSums(delta^2)))
    }
    nearest
  }
  changed <- function(sites) {
    sites[!sites$site_id %in% design$retained$site_id, , drop = FALSE]
  }
  retained <- gaps(design$retained)
  locations$original <- gaps(changed(design$original), retained)
  locations$retained <- retained
  locations$adapted <- gaps(changed(design$adapted), retained)
  summary <- design$diagnostics[c("design", "n")]
  summary$mean_gap <- summary$p95_gap <- summary$max_gap <- summary$mean_loss <- NA_real_
  for (i in seq_len(nrow(summary))) {
    name <- summary$design[i]
    if (!summary$n[i]) {
      locations[[name]] <- NA_real_
      next
    }
    d <- locations[[name]]
    summary$mean_gap[i] <- mean(d)
    summary$p95_gap[i] <- stats::quantile(d, 0.95, names = FALSE)
    summary$max_gap[i] <- max(d)
    summary$mean_loss[i] <- mean(pmax(0, d - locations$original))
  }
  locations$change <- locations$adapted - locations$original
  list(summary = summary, locations = locations, predictors = names(span)[keep])
}
