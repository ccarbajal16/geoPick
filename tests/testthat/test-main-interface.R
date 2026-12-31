test_that("one raster layer produces scored replacements within the search radius", {
  set.seed(42)
  sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
  config <- create_optimization_config(
    performance_config = list(parallel_processing = FALSE)
  )
  r <- example_raster()
  suppressMessages(out <- optimize_alternative_sites(sites, r, config, 50))
  expect_s3_class(out, "selection_results")
  alt <- out$alternative_sites
  expect_equal(alt$original_site_id, 1:3)
  expect_equal(out$quality_metrics$success_rate, 1)
  expect_equal(nrow(out$diagnostics$failed_sites), 0)
  distance <- sqrt((sites$x - alt$x)^2 + (sites$y - alt$y)^2)
  expect_true(all(distance >= 5 & distance <= 50))
  expect_equal(alt$composite_score,
               0.6 * alt$similarity_score + 0.3 * alt$spatial_score + 0.1)

  suppressMessages(check <- validate_optimization_results(
    out, sites, r, config, validation_level = "comprehensive"
  ))
  expect_equal(check$performance_validation$processing_time,
               out$processing_info$processing_time)
  expect_type(check$recommendations, "character")

  set.seed(42)
  suppressMessages(legacy <- process_inaccessible_sites_optimized(sites, r, config, 50))
  expect_equal(legacy$alternative_sites, alt)
  expect_equal(legacy$success_rate, 1)
})

test_that("a failed site does not shift later IDs or erase a successful retry", {
  set.seed(123)
  sites <- data.frame(x = c(100, 200), y = c(100, 200))
  config <- create_optimization_config(
    performance_config = list(parallel_processing = FALSE)
  )
  process <- process_single_site_optimized
  attempts <- integer(2)
  local_mocked_bindings(
    process_single_site_optimized = function(site_id, ...) {
      attempts[site_id] <<- attempts[site_id] + 1L
      if (site_id == 1 || attempts[site_id] == 1) stop("Spatial optimization failed")
      process(site_id = site_id, ...)
    }
  )
  suppressMessages(out <- optimize_alternative_sites(sites, example_raster(), config, 50))
  expect_equal(attempts, c(2, 2))
  expect_equal(out$alternative_sites$original_site_id, 2)
  expect_equal(out$quality_metrics$success_rate, 0.5)
  expect_equal(out$diagnostics$failed_sites$site_id, 1)
  expect_match(out$diagnostics$failed_sites$failure_reason, "Spatial optimization")
  expect_equal(out$diagnostics$performance_stats$error_rate, 0.5)
  expect_equal(out$diagnostics$processing_errors[[1]]$site_id, 1)
})

test_that("sites without eligible candidates are not processing errors", {
  set.seed(42)
  sites <- data.frame(x = c(-100, 200), y = c(-100, 200))
  config <- create_optimization_config(
    performance_config = list(parallel_processing = FALSE)
  )
  suppressMessages(out <- optimize_alternative_sites(
    sites, example_raster(), config, 50, existing_sites = sites[2, ]
  ))
  expect_equal(nrow(out$alternative_sites), 0)
  expect_equal(out$diagnostics$failed_sites$site_id, 1:2)
  expect_match(out$diagnostics$failed_sites$failure_reason[1], "buffer")
  expect_match(out$diagnostics$failed_sites$failure_reason[2], "minimum distance")
  expect_equal(out$diagnostics$performance_stats$error_rate, 0)
})

test_that("invalid coordinates and radii fail before candidate extraction", {
  sites <- data.frame(x = 100, y = 100)
  r <- example_raster()
  expect_error(optimize_alternative_sites(transform(sites, x = NA_real_), r),
               "finite numeric")
  expect_error(optimize_alternative_sites(sites, r, existing_sites = transform(sites, y = "A")),
               "finite numeric")
  for (radius in list(NA_real_, Inf, 0, c(50, 60))) {
    expect_error(optimize_alternative_sites(sites, r, buffer_distance = radius),
                 "buffer_distance")
  }
})

test_that("geographic and unreferenced rasters cannot use planar radii", {
  sites <- data.frame(x = 1, y = 2)
  for (crs in c("EPSG:4326", "")) {
    r <- terra::rast(crs = crs)
    expect_error(optimize_alternative_sites(sites, r), "projected CRS")
    expect_error(select_optimal_algorithms(sites, r, create_optimization_config(), 50),
                 "projected CRS")
  }
  expect_false(terra::is.lonlat(create_synthetic_raster(c(0, 400, 0, 400), 1)))
})

test_that("categorical raster values are sampled without interpolation", {
  set.seed(42)
  cover <- terra::as.factor(example_raster() %% 2)
  names(cover) <- "cover"
  sites <- data.frame(x = 199, y = 210)
  suppressMessages(out <- optimize_alternative_sites(sites, cover, buffer_distance = 50))
  expect_equal(out$diagnostics$algorithm_parameters$similarity_method, "gower")
  expect_equal(out$alternative_sites$similarity_score, 1)
  expect_equal(out$diagnostics$performance_stats$n_errors, 0)
})

test_that("weights change the winning site without relaxing hard constraints", {
  r <- example_raster()
  names(r) <- "elevation"
  sites <- data.frame(x = 190, y = 210)
  existing <- data.frame(x = 190, y = 190)
  # A perfect match at the existing site is excluded. The second candidate
  # matches the original cell; the third is farther from the existing site.
  local_mocked_bindings(
    extract_candidate_sites_from_buffer = function(...) {
      data.frame(x = c(190, 200, 190), y = c(190, 210, 280),
                 elevation = c(190, 190, 100))
    }
  )
  choose <- function(weights, strategy = "weighted_sum", threshold = 0) {
    set.seed(17)
    config <- create_optimization_config(
      similarity_config = list(method = "euclidean", threshold = threshold),
      spatial_config = list(min_distance = 10),
      selection_config = list(criteria_weights = weights,
                              selection_strategy = strategy)
    )
    suppressMessages(out <- optimize_alternative_sites(sites, r, config, 80, existing))
    expect_equal(out$diagnostics$performance_stats$n_errors, 0)
    out$alternative_sites
  }

  match <- choose(c(1, 0, 0))
  expect_equal(match$x, 200)
  expect_equal(match$similarity_score, 1)
  spread <- choose(c(spatial = 1, accessibility = 0, similarity = 0))
  expect_equal(spread$y, 280)
  expect_equal(spread$composite_score, 90 / (90 + 80))
  expect_equal(choose(c(0, 1, 0), "pareto_optimal")$y, 280)
  expect_equal(choose(c(0, 1, 0), threshold = 0.9)$x, 200)
  expect_error(create_optimization_config(
    selection_config = list(criteria_weights = c(0.4, 0.6))
  ), "criteria_weights")
})
