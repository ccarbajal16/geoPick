# Candidate cell centres, never a new sampling design. Read only the local
# windows, including an extra pixel to avoid dropping centres on the radius.
replacement_cells <- function(original, lost, raster_data, radius) {
  padding <- terra::res(raster_data)
  cells <- lapply(lost, function(i) {
    x <- original$x[i]
    y <- original$y[i]
    window <- terra::ext(x - radius - padding[1], x + radius + padding[1],
                         y - radius - padding[2], y + radius + padding[2])
    ids <- terra::cells(raster_data, window)
    if (!length(ids)) return(numeric())
    xy <- terra::xyFromCell(raster_data, ids)
    ids[(xy[, 1] - x)^2 + (xy[, 2] - y)^2 <= radius^2]
  })
  occupied <- terra::cellFromXY(raster_data, as.matrix(original[c("x", "y")]))
  ids <- sort(setdiff(unlist(cells), occupied))
  if (!length(ids)) return(original[0, ])
  xy <- terra::xyFromCell(raster_data, ids)
  prefix <- "cell_"
  while (any(startsWith(original$site_id, prefix))) prefix <- paste0("_", prefix)
  data.frame(site_id = paste0(prefix, ids), x = xy[, 1], y = xy[, 2])
}

road_distances <- function(sites, roads) {
  if (!inherits(roads, "SpatVector") || !nrow(roads) ||
      !terra::geomtype(roads) %in% c("lines", "points") ||
      !nzchar(terra::crs(roads)) || !isFALSE(terra::is.lonlat(roads))) {
    stop("roads must be a nonempty projected SpatVector of lines or points")
  }
  if (!nrow(sites)) return(numeric())
  if (terra::geomtype(roads) == "points") {
    # A multipart point can contain several access points per feature.
    # Use every coordinate, not just the first point of each geometry.
    xy <- terra::crds(roads)
    access <- data.frame(x = xy[, 1], y = xy[, 2])
    return(nearest_existing_distances(sites, access) * terra::linearUnits(roads))
  }
  points <- terra::vect(as.matrix(sites[c("x", "y")]), type = "points",
                        crs = terra::crs(roads))
  # One multipart geometry avoids a candidates-by-road-segments matrix.
  if (nrow(roads) > 1L) roads <- terra::aggregate(roads)
  as.numeric(terra::distance(points, roads, unit = "m"))
}

#' Screen replacement locations against field access rules
#'
#' Hard limits are checked before environmental scoring. They apply to
#' potential replacements only, never to retained sites. Unknown access
#' values and missing predictor values are not considered feasible.
#'
#' @param candidates Data frame with `site_id`, `x`, `y`, and optionally a
#'   numeric `accessibility` preference from 0 to 1. Supply coordinates in
#'   the projected CRS of `raster_data`.
#' @param raster_data Projected environmental `SpatRaster`. Keep predictor
#'   values at the original sites even where access is prohibited.
#' @param accessibility Named list with one or more of these rules:
#'   * `exclusion_mask`: one raster layer; 0 allows a visit, 1 excludes it.
#'   * `slope` and `max_slope`: slope raster and inclusive limit in the
#'     same units (for example, both in degrees).
#'   * `roads` and `max_road_distance`: projected `SpatVector` of roads
#'     (lines) or access points and maximum straight-line distance in metres.
#'     This does not measure path length or check for barriers.
#'   * `travel_cost` and `max_cost`: raster of accumulated travel cost from
#'     access points and inclusive budget in matching units (e.g. minutes).
#'     Use accumulated costs, not per-cell friction.
#'
#'   Raster rules must have one layer on the predictor grid. Missing,
#'   infinite or negative costs and slopes exclude a site. All limits are
#'   inclusive. Deliberately exclude any evaluation region before planning.
#' @details Among feasible sites the preference is the minimum of the supplied
#'   preference (default 1) and `1 - value / limit` for each road distance or
#'   travel budget. A zero limit accepts only zero, with preference 1.
#'   The slope and mask are hard filters only. A zero preference is not a veto.
#'   Screening cannot verify landowner permission or actual field conditions.
#' @return A row per candidate with coordinates, measured access variables,
#'   `feasible`, first exclusion `reason` and `accessibility` (missing if
#'   excluded). Use [ecssr_design()] to filter before selecting replacements.
#' @examples
#' r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
#'                  ymin = 0, ymax = 10, crs = "EPSG:32618")
#' r <- terra::setValues(r, c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8))
#' sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)
#'
#' # Exclude one cell and all slopes above 20 degrees
#' mask <- terra::setValues(r, c(0, 1, rep(0, 7)))
#' slope <- terra::setValues(r, c(5, 8, 10, 25, 12, 6, 4, 30, 9))
#' assess_accessibility(sites, r, list(exclusion_mask = mask, slope = slope,
#'                                     max_slope = 20))
#' @export
assess_accessibility <- function(candidates, raster_data, accessibility) {
  sites <- ecssr_sites(candidates, "candidates", allow_empty = TRUE)
  validate_ecssr_raster(raster_data)
  rules <- accessibility
  allowed <- c("exclusion_mask", "slope", "max_slope", "roads",
               "max_road_distance", "travel_cost", "max_cost")
  if (!is.list(rules) || !length(rules) || is.null(names(rules)) ||
      anyDuplicated(names(rules)) || !all(names(rules) %in% allowed) ||
      any(vapply(rules, is.null, logical(1)))) {
    stop("accessibility requires named, non-null access rules; see ?assess_accessibility")
  }
  for (pair in list(c("slope", "max_slope"), c("roads", "max_road_distance"),
                    c("travel_cost", "max_cost"))) {
    if (any(pair %in% names(rules))) {
      if (!all(pair %in% names(rules))) {
        stop("Supply both ", pair[1], " and ", pair[2])
      }
      ecssr_distance(rules[[pair[2]]], pair[2])
    }
  }

  xy <- as.matrix(sites[c("x", "y")])
  score <- candidate_preference(candidates)
  reason <- rep(NA_character_, nrow(sites))
  for (key in c("exclusion_mask", "slope", "travel_cost", "roads")) {
    layer <- rules[[key]]
    if (is.null(layer)) next
    if (key == "roads") {
      if (!inherits(layer, "SpatVector") ||
          !identical(terra::crs(layer), terra::crs(raster_data))) {
        stop("roads must use the same projected CRS as raster_data")
      }
      value <- road_distances(sites, layer)
      key <- "road_distance"
    } else {
      if (!inherits(layer, "SpatRaster") || terra::nlyr(layer) != 1L ||
          terra::is.factor(layer) || !nzchar(terra::crs(layer)) ||
          !terra::compareGeom(raster_data, layer, stopOnError = FALSE) ||
          !identical(as.vector(terra::ext(layer)), as.vector(terra::ext(raster_data)))) {
        stop(key, " must be one numeric or logical layer aligned with raster_data")
      }
      value <- if (nrow(sites)) terra::extract(layer, xy)[[1]] else numeric()
    }
    sites[[key]] <- value
    unknown <- !is.finite(value) | value < 0
    reason[is.na(reason) & unknown] <- paste("Missing or invalid", key)
    if (key == "exclusion_mask") {
      if (any(is.finite(value) & !value %in% c(0, 1))) {
        stop("exclusion_mask must contain only 0, 1 or missing values")
      }
      reason[is.na(reason) & value == 1] <- "Excluded by mask"
    } else {
      limit <- switch(key, slope = rules$max_slope, travel_cost = rules$max_cost,
                      road_distance = rules$max_road_distance)
      reason[is.na(reason) & value > limit] <- paste("Exceeded", key, "limit")
      if (key != "slope" && limit > 0) score <- pmin(score, 1 - value / limit)
    }
  }
  if (nrow(sites)) {
    z <- terra::extract(raster_data, xy)
    missing <- rowSums(!is.finite(as.matrix(z))) > 0
    reason[is.na(reason) & missing] <- "Missing environmental predictors"
  }
  sites$feasible <- is.na(reason)
  sites$reason <- reason
  sites$accessibility <- score
  sites$accessibility[!sites$feasible] <- NA_real_
  sites
}

candidate_preference <- function(candidates) {
  access <- candidates[["accessibility"]]
  if (is.null(access)) return(rep(1, nrow(candidates)))
  if (!is.numeric(access) || !is.null(dim(access)) ||
      any(!is.finite(access) | access < 0 | access > 1)) {
    stop("accessibility must contain finite scores between zero and one")
  }
  access
}
