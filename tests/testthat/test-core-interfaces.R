test_that("site and selection objects validate their data", {
  config <- create_optimization_config()
  expect_s3_class(config, "optimization_config")
  expect_true(validate.optimization_config(config))
  expect_error(create_optimization_config(similarity_config = list(threshold = 2)),
               "threshold")

  coords <- data.frame(x = 1:2, y = 3:4)
  env <- data.frame(temp = c(15, 18))
  expect_s3_class(create_site_data(coords, env), "site_data")
  expect_error(create_site_data(coords, env[1, , drop = FALSE]), "same number")
  expect_error(create_selection_results(coords, list(), list(), list()),
               "similarity_score")
  sites <- transform(coords, similarity_score = 0.8, composite_score = 0.7)
  result <- create_selection_results(sites, list(), list(), list())
  expect_s3_class(result, "selection_results")
  expect_identical(result$alternative_sites, sites)
})

test_that("saved configurations retain named priorities and variable weights", {
  path <- tempfile(fileext = ".json")
  on.exit(unlink(path))
  config <- create_optimization_config(
    similarity_config = list(variable_weights = c(elevation = 2, slope = 1)),
    selection_config = list(criteria_weights = c(
      spatial = 1/3, accessibility = 0, similarity = 2/3
    ))
  )
  save_config(config, path)
  loaded <- load_config(path)
  expect_equal(loaded$selection$criteria_weights, config$selection$criteria_weights)
  expect_equal(loaded$similarity$variable_weights, config$similarity$variable_weights)
  save_config(create_optimization_config(), path)
  expect_null(load_config(path)$similarity$variable_weights)
})

test_that("similarity matches matrix columns by position or name", {
  candidates <- rbind(c(1, 2), c(2, 4), c(2, 1))
  scores <- calculate_environmental_similarity(c(1, 2), candidates,
                                               method = "euclidean")
  expect_equal(scores[1], 1)
  expect_true(all(scores[-1] < 1))
  colnames(candidates) <- c("a", "b")
  expect_equal(calculate_environmental_similarity(c(b = 2, a = 1), candidates,
                                                   method = "euclidean"), scores)
  expect_error(calculate_environmental_similarity(1, candidates), "Dimension")
  expect_equal(calculate_environmental_similarity(1, data.frame(a = 1)), 1)
  expect_equal(calculate_environmental_similarity(1, data.frame(a = 1:3),
                                                  method = "gower"), c(1, 0.5, 0))
})

test_that("Gower weights only variables available for comparison", {
  target <- c(temp = 2, soil = "clay")
  candidates <- data.frame(
    temp = c(2, 3, 3, NA), soil = c("clay", "clay", "sand", "clay")
  )
  scores <- calculate_environmental_similarity(
    target, candidates, categorical_vars = "soil", method = "gower",
    weights = c(soil = 3, temp = 1)
  )
  expect_equal(scores, c(1, 0.75, 0, 1))
})

test_that("single scores retain their scale and optional criteria have zero weight", {
  scores <- multi_criteria_selection(0.8, 0.5)
  expect_equal(unname(scores$weights), c(2/3, 1/3, 0))
  expect_equal(scores$composite_scores, 0.7)
  expect_equal(scores$breakdown$composite_score, 0.7)
  expect_equal(multi_criteria_selection(0.8, 0.5, 1)$composite_scores, 0.73)
})

test_that("spatial selection indices refer to the original candidate rows", {
  sites <- data.frame(x = c(1, 2, 100), y = 0)
  result <- optimize_spatial_selection(
    sites, 1, existing_sites = data.frame(x = 0, y = 0),
    min_distance = 10, optimization_method = "random"
  )
  expect_equal(result$selected_indices, 3)
  expect_equal(result$selected_sites, sites[result$selected_indices, ])
})
