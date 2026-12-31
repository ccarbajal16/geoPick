test_that("functions leave the global environment alone", {
  before <- ls(globalenv(), all.names = TRUE)

  suppressMessages(datasets <- load_example_datasets())
  expect_true(all(c("test_sites", "environmental_data", "example_config") %in%
                    ls(datasets)))

  # A singular covariance matrix takes the regularized path.
  expect_warning(
    distances <- compute_mahalanobis_distance(
      c(1, 1), rbind(c(1, 1), c(2, 2)), matrix(1, 2, 2)
    ), "Singular"
  )
  expect_equal(distances[1], 0)
  expect_true(is.finite(distances[2]))

  after <- ls(globalenv(), all.names = TRUE)
  expect_setequal(setdiff(after, ".Random.seed"), setdiff(before, ".Random.seed"))
})

test_that("a NULL seed keeps the random number state", {
  set.seed(1)
  first <- create_test_environmental_data(seed = NULL)
  second <- create_test_environmental_data(seed = NULL)
  expect_false(identical(first$temperature, second$temperature))
})

test_that("exports need a path and report failures", {
  sites <- data.frame(x = 1:2, y = 1:2, similarity_score = 0.9,
                      composite_score = 0.8)
  result <- create_selection_results(sites, list(success_rate = 1),
                                     list(), list(processing_time = 1))
  expect_error(suppressMessages(export_results_for_integration(result)),
               "export_path")
  expect_error(export_validation_results_csv(list()), "output_dir")

  dir <- tempfile("export")
  on.exit(unlink(dir, recursive = TRUE))
  expect_warning(
    status <- suppressMessages(export_results_for_integration(
      result, file.path(dir, "sites"), c("csv", "unknown")
    )), "Could not export unknown"
  )
  expect_named(status$export_errors, "unknown")
  expect_true(file.exists(status$exported_files$csv))
})

test_that("progress output can be silenced", {
  sites <- data.frame(x = 200, y = 200)
  expect_message(optimize_alternative_sites(sites, example_raster(),
                                            buffer_distance = 60),
                 "Optimized Alternative Sites Selection")
  expect_silent(suppressMessages(
    optimize_alternative_sites(sites, example_raster(), buffer_distance = 60)
  ))
})

test_that("memory usage comes from the operating system", {
  expect_equal(
    parse_tasklist_memory('"Rterm.exe","1234","Console","1","204,800 K"'), 200
  )
  expect_equal(
    parse_tasklist_memory('"Rterm.exe","1234","Console","1","204.800 KB"'), 200
  )
  expect_true(is.na(parse_tasklist_memory("INFO: No tasks are running")))

  usage <- get_memory_usage()
  skip_if(is.na(usage), "The system does not report process memory")
  expect_gt(usage, 10)
  tracker <- create_progress_tracker(1, enable_progress = FALSE)
  tracker <- monitor_memory_usage(tracker)
  expect_gt(tracker$memory_usage[[1]]$memory_mb, 10)
})
