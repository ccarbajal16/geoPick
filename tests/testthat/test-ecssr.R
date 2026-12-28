ecssr_example <- function() {
  r <- terra::rast(nrows = 1, ncols = 9, xmin = 0, xmax = 90,
                   ymin = 0, ymax = 10, crs = "EPSG:32618")
  values <- c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8)
  r <- terra::setValues(r, values)
  sites <- data.frame(site_id = letters[1:9], x = seq(5, 85, 10), y = 5,
                      response = 3 + 2 * values)
  list(r = r, original = sites[c(1, 2, 4, 5), ], pool = sites[c(3, 6, 7), ],
       train = sites[1:7, ], test = sites[8:9, ])
}

test_that("distribution preservation changes a local choice and matches exact energy", {
  x <- ecssr_example()
  lost <- c("e", "b")
  local <- ecssr_design(x$original, lost, x$pool, x$r, 22,
                        weights = c(spatial = 0, similarity = 1,
                                    representativeness = 0, accessibility = 0))
  full <- ecssr_design(x$original, lost, x$pool, x$r, 22,
                       weights = c(similarity = 0.6, spatial = 0,
                                   accessibility = 0, representativeness = 0.4))
  expect_equal(local$adapted$site_id, c("a", "c", "d", "f"))
  expect_equal(full$adapted$site_id, c("a", "c", "d", "g"))
  expect_identical(full$assignments$original_id, lost)
  expect_equal(full$assignments$step, c(2, 1))
  expect_equal(full$assignments$replacement_id, c("g", "c"))
  expect_false("response" %in% names(full$adapted))
  expect_equal(full$diagnostics$energy, c(0, 0.1125, 0.03125))
  expect_lt(full$diagnostics$energy[3], local$diagnostics$energy[3])
  # For two replacements out of four, E_full = (2/4)^2 * E_displaced.
  expect_equal(1 - full$assignments$representativeness[1],
               full$diagnostics$energy[3] * 4 / 2)
})

test_that("competing sites cannot reuse a reserve or evade hard constraints", {
  x <- ecssr_example()
  lost <- c("b", "e")
  one <- ecssr_design(x$original, lost, x$pool[1, ], x$r, 22)
  expect_equal(one$assignments$status, c("replaced", "unresolved"))
  expect_match(one$assignments$reason[2], "Earlier replacements")
  expect_equal(one$adapted$site_id, c("a", "c", "d"))
  expect_equal(one$diagnostics$n, c(4, 2, 3))
  none <- ecssr_design(x$original, lost, x$pool, x$r, 22, min_similarity = 1)
  expect_equal(none$adapted, none$retained)
  expect_equal(none$assignments$eligible, c(0, 0))
  expect_match(none$assignments$reason, "No reserve")
  empty <- ecssr_design(x$original, x$original$site_id, x$pool, x$r, 1)
  expect_equal(nrow(empty$adapted), 0)
  expect_true(is.na(empty$diagnostics$energy[3]))

  # With all sites lost, both near reserves are initially eligible. Selecting
  # the first excludes its neighbour, even though their IDs are distinct.
  pool <- x$pool[c(2, 3), ]
  pool$accessibility <- c(1, 0)
  spaced <- ecssr_design(x$original[c(2, 4), ], lost, pool, x$r, 60,
                         min_distance = 15,
                         weights = c(accessibility = 1, similarity = 0,
                                     spatial = 0, representativeness = 0))
  expect_equal(spaced$adapted$site_id, "f")
  expect_equal(spaced$assignments$eligible, c(2, 0))
})

test_that("ECSSR rejects invalid frames and unprojected coordinates", {
  x <- ecssr_example()
  expect_error(ecssr_design(x$original, "z", x$pool, x$r, 30), "inaccessible_ids")
  expect_error(ecssr_design(x$original, "b", x$original, x$r, 30), "distinct")
  expect_error(ecssr_design(x$original, "b", x$pool, terra::rast(), 30),
               "projected CRS")
  expect_error(ecssr_design(x$original, "b", x$pool, x$r, 30, weights = 1),
               "weights")
  expect_error(ecssr_design(x$original, "b", transform(x$pool, x = x + 100),
                            x$r, 30), "finite raster")
})

test_that("predictive validation matches actual measurements by location", {
  x <- ecssr_example()
  d <- ecssr_design(x$original, c("b", "e"), x$pool, x$r, 22)
  out <- validate_ecssr(d, x$train[7:1, ], x$test, x$r)
  expect_equal(out$metrics$rmse, rep(0, 3), tolerance = 1e-10)
  expect_equal(out$metrics$r2, rep(1, 3))
  expect_equal(out$predictions$adapted, x$test$response)

  # Lost sites do not need measurements to evaluate the field design.
  available <- x$train[!x$train$site_id %in% c("b", "e"), ]
  field <- validate_ecssr(d, available, x$test, x$r)
  expect_equal(field$metrics$status, c("missing_observations", "ok", "ok"))
  expect_true(is.na(field$metrics$rmse[1]))
  # Conversely, original responses cannot stand in for missing replacements.
  missing <- validate_ecssr(d, x$original, x$test, x$r)
  expect_true(all(is.na(missing$predictions$adapted)))
  expect_equal(missing$metrics$status[3], "missing_observations")
})

test_that("the holdout cannot be part of planning, even as an unused reserve", {
  x <- ecssr_example()
  d <- ecssr_design(x$original, "b", x$pool, x$r, 22)
  overlap <- transform(x$test, x = c(66, 85))
  expect_error(validate_ecssr(d, x$train, overlap, x$r), "spatial holdout")
  expect_error(validate_ecssr(d, x$train, x$test, x$r, min_separation = 11),
               "spatial holdout")
  expect_error(validate_ecssr(d, x$train, x$test, terra::shift(x$r, dx = 1)),
               "same projected predictor raster")
  expect_error(validate_ecssr(d, transform(x$train, x = x + 1), x$test, x$r),
               "coordinates must match")
  expect_error(validate_ecssr(d, x$train, x$test, x$r,
                              predict_fun = function(...) 1), "prediction")
  result <- validate_ecssr(d, x$train, x$test, x$r,
                           predict_fun = function(train_x, train_y, test_x) {
                             rep(mean(train_y), nrow(test_x))
                           })
  expect_equal(result$predictions$original, rep(mean(x$original$response), 2))
})
