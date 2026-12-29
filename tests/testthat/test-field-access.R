field_example <- function() {
  r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
                   ymin = 0, ymax = 10, crs = "EPSG:32618")
  r <- terra::setValues(r, 1:9)
  sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5)
  list(r = r, sites = sites, original = sites[c(1, 3, 5, 7), ])
}

test_that("overlapping searches retain original coordinates and unique reserves", {
  x <- field_example()
  x$original$site_id[1] <- "cell_2"
  x$original$x[2] <- 24
  plan <- ecssr_design(x$original, c("c", "e"), raster_data = x$r,
                       buffer_distance = 20, min_distance = 10,
                       accessibility = list(exclusion_mask = x$r == 4))
  expect_equal(plan$screening$x, c(15, 35, 55))
  expect_equal(plan$candidates$x, c(15, 55))
  expect_equal(plan$adapted$x, c(5, 15, 55, 65))
  expect_equal(plan$adapted$site_id[c(1, 4)], c("cell_2", "g"))
  expect_equal(anyDuplicated(plan$adapted$site_id), 0L)
  expect_equal(plan$assignments$status, c("replaced", "replaced"))
  expect_true(all(plan$assignments$replacement_id %in% plan$candidates$site_id))
  expect_equal(plan$screening$reason[2], "Excluded by mask")

  # Validation uses the feasible planning frame and actual replacement IDs.
  observed <- transform(plan$adapted, response = x / 10)
  test <- transform(x$sites[8:9, ], response = x / 10)
  evaluation <- validate_ecssr(plan, observed, test, x$r)
  expect_equal(evaluation$metrics$status, c("missing_observations", "ok", "ok"))
  expect_equal(evaluation$metrics$rmse[3], 0, tolerance = 1e-10)
})

test_that("automatic candidates are cell centres inside a circle, not its box", {
  r <- example_raster()
  sites <- data.frame(site_id = "A", x = 10, y = 10)
  plan <- ecssr_design(sites, "A", raster_data = r, buffer_distance = 20,
                       accessibility = list(exclusion_mask = r < 0))
  expect_equal(nrow(plan$candidates), 2)
  expect_equal(sort(plan$candidates$x), c(10, 30))
  expect_equal(sort(plan$candidates$y), c(10, 30))
  expect_false(any(plan$candidates$x == 30 & plan$candidates$y == 30))
})

test_that("access exclusions precede ranking, scaling and soft preferences", {
  x <- field_example()
  r <- x$r
  candidates <- transform(x$sites[c(2, 4, 6, 8), ], accessibility = c(1, 1, 1, 0))
  rules <- list(exclusion_mask = r == 2, slope = r, max_slope = 8,
                travel_cost = terra::setValues(r, c(0, 0, 0, NA, 0, 22, 0, 20, 0)),
                max_cost = 20)
  result <- ecssr_design(x$original, "c", candidates, r, 50,
                         accessibility = rules)
  expect_equal(result$assignments$replacement_id, "h")
  expect_equal(result$assignments$accessibility, 0)
  expect_equal(result$screening$feasible, c(FALSE, FALSE, FALSE, TRUE))
  expect_match(result$screening$reason[2], "Missing or invalid travel_cost")
  expect_match(result$screening$reason[3], "Exceeded travel_cost")
  expect_equal(result$diagnostics,
               ecssr_design(x$original, "c", candidates[4, ], r, 50)$diagnostics)
  expect_equal(result$retained$site_id, c("a", "e", "g"))
})

test_that("unknown access and predictors cannot produce feasible locations", {
  x <- field_example()
  r <- terra::setValues(x$r, c(NA, 2:9))
  mask <- terra::setValues(x$r, c(0, NA, rep(0, 7)))
  screen <- assess_accessibility(x$sites, r,
                                 list(exclusion_mask = mask, slope = x$r,
                                      max_slope = 3))
  expect_equal(which(screen$feasible), 3L)
  expect_match(screen$reason[1], "environmental")
  expect_match(screen$reason[2], "exclusion_mask")
  expect_match(screen$reason[4], "slope")
  expect_true(all(is.na(screen$accessibility[-3])))
})

test_that("missing access rules and spatial mismatches fail explicitly", {
  x <- field_example()
  check <- function(...) assess_accessibility(x$sites, x$r, list(...))
  expect_error(ecssr_design(x$original, "c", raster_data = x$r,
                            buffer_distance = 20), "explicit accessibility")
  expect_error(check(max_slope = 30), "both slope and max_slope")
  expect_error(check(travel_cost = x$r, max_cost = -1), "max_cost")
  expect_error(check(max_sloep = 5), "named")
  expect_error(check(exclusion_mask = x$r), "only 0, 1")
  expect_error(check(exclusion_mask = terra::shift(x$r, dx = 0.1)), "aligned")
  expect_error(check(exclusion_mask = c(x$r, x$r)), "aligned")
  roads <- terra::vect("LINESTRING (5 0, 5 10)", crs = "EPSG:4326")
  expect_error(check(roads = roads, max_road_distance = 10), "same projected")
})

test_that("an empty local search never expands or relaxes a hard rule", {
  x <- field_example()
  for (radius in c(1, 30)) {
    plan <- ecssr_design(x$original, "c", raster_data = x$r,
                         buffer_distance = radius,
                         accessibility = list(exclusion_mask = x$r > 0))
    expect_equal(plan$adapted, plan$retained)
    expect_equal(nrow(plan$candidates), 0L)
    expect_equal(plan$assignments$status, "unresolved")
    expect_match(plan$assignments$reason,
                 if (radius == 1) "search radius" else "access and predictor")
  }
})

test_that("road geometry and travel cost give reproducible rankings", {
  x <- field_example()
  roads <- terra::vect(c("LINESTRING (5 0, 5 10)", "LINESTRING (75 0, 75 10)"),
                       crs = terra::crs(x$r))
  pool <- x$sites[c(2, 4, 6, 8), ]
  rules <- list(roads = roads, max_road_distance = 20)
  screen <- assess_accessibility(pool, x$r, rules)
  expect_equal(screen$road_distance, c(10, 30, 20, 0))
  expect_equal(screen$accessibility, c(0.5, NA, 0, 1))
  expect_equal(screen$feasible, c(TRUE, FALSE, TRUE, TRUE))
  scores <- calculate_accessibility_scores(pool, list(list(
    type = "distance_to_road", road_data = roads, max_distance = 20
  )))
  expect_equal(scores, c(0.5, 0, 0, 1))
  land <- calculate_accessibility_scores(pool, list(list(
    type = "land_use_restriction", landuse_data = x$r, allowed_landuse = c(4, 8)
  )))
  expect_equal(land, c(0, 1, 0, 1))
  plan <- ecssr_design(x$original, "c", pool, x$r, 50,
                       weights = c(accessibility = 1, similarity = 0,
                                   spatial = 0, representativeness = 0),
                       accessibility = list(travel_cost = x$r, max_cost = 8))
  expect_equal(plan$assignments$replacement_id, "b")
  expect_equal(plan$assignments$score, 0.75)
})

test_that("all access points count and zero budgets accept only exact matches", {
  x <- field_example()
  points <- terra::vect(c("POINT (5 5)", "POINT (75 5)"), crs = terra::crs(x$r))
  result <- assess_accessibility(x$sites, x$r, list(
    roads = points, max_road_distance = 0, travel_cost = x$r * 0, max_cost = 0
  ))
  expect_equal(result$road_distance, c(0, 10, 20, 30, 30, 20, 10, 0, 10))
  expect_equal(which(result$feasible), c(1, 8))
  expect_equal(result$accessibility[result$feasible], c(1, 1))
})

test_that("coverage changes compare the same reference environments", {
  x <- field_example()
  d <- ecssr_design(x$original, "c", x$sites[2, ], x$r, 20)
  coverage <- assess_feature_coverage(d, x$r, x$sites)
  expect_equal(coverage$locations$original, c(0, 1, 0, 1, 0, 1, 0, 1, 2) / 8)
  expect_equal(coverage$locations$change, c(0, -1, 1, rep(0, 6)) / 8)
  expect_equal(coverage$summary$mean_loss, c(0, 2, 1) / 72)
  expect_equal(coverage$summary$mean_gap[1], coverage$summary$mean_gap[3])
  expect_error(assess_feature_coverage(d, x$r, x$sites[1, ]), "vary")
  empty <- ecssr_design(x$original, x$original$site_id, x$sites[2, ], x$r, 1)
  gaps <- assess_feature_coverage(empty, x$r, x$sites)
  expect_true(all(is.na(gaps$summary$mean_gap[2:3])))
})
