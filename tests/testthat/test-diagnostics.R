make_results <- function(scores = c(0.9, 0.8, 0.95, 0.7), failed = NULL,
                         x = seq_along(scores)) {
  sites <- data.frame(x = x, y = seq_along(scores),
                      similarity_score = scores, composite_score = scores)
  create_selection_results(
    sites,
    list(success_rate = 1, similarity_stats = list(mean = mean(scores))),
    list(failed_sites = failed), list()
  )
}

test_that("data quality checks respond to the data", {
  original <- data.frame(x = 1:4, y = 1:4)
  checks <- function(...) {
    generate_diagnostic_report(...)$detailed_diagnostics$data_quality_checks
  }

  clean <- checks(make_results(), original)
  expect_equal(clean$missing_values_check, "passed")
  expect_equal(clean$coordinate_validity_check, "passed")
  expect_length(clean$issues, 0)

  original$x <- NA_real_
  missing <- checks(make_results(), original)
  expect_equal(missing$missing_values_check, "failed")
  expect_equal(missing$coordinate_validity_check, "failed")
  expect_match(missing$issues[1], "4 of 4 original sites")

  infinite <- checks(make_results(x = c(1, 2, Inf, 4)))
  expect_equal(infinite$missing_values_check, "passed")
  expect_equal(infinite$coordinate_validity_check, "failed")

  empty <- checks(make_results(numeric(0)))
  expect_equal(empty$missing_values_check, "not_assessed")
})

test_that("the normality test is computed from the similarity scores", {
  scores <- c(0.9, 0.8, 0.95, 0.7, 0.1)
  test <- generate_diagnostic_report(
    make_results(scores)
  )$detailed_diagnostics$statistical_tests$normality_test
  expect_equal(test$p_value, stats::shapiro.test(scores)$p.value)

  constant <- generate_diagnostic_report(
    make_results(rep(0.8, 4))
  )$detailed_diagnostics$statistical_tests$normality_test
  expect_true(is.na(constant$p_value))
  expect_no_error(calculate_similarity_statistics(rep(0.8, 4)))
})

test_that("recommendations and ratings follow from the results", {
  good <- generate_diagnostic_report(make_results(rep(0.95, 4)))
  expect_length(unlist(good$recommendations), 0)
  expect_equal(good$quality_assessment$overall_score, 5)

  failed <- data.frame(site_id = 5:7, failure_reason = c(
    "No candidates meet similarity threshold",
    "No candidates meet similarity threshold", "Error: something else"
  ))
  poor <- generate_diagnostic_report(make_results(rep(0.3, 4), failed))
  expect_equal(
    poor$failure_analysis$failure_reasons[[
      "No candidates meet similarity threshold"
    ]], 2
  )
  expect_match(poor$recommendations$high_priority, "similarity threshold (2",
               fixed = TRUE, all = FALSE)
  expect_length(poor$recommendations$high_priority, 2)
  expect_length(poor$recommendations$medium_priority, 1)
  expect_output(print(poor), "Mean similarity is low")
})

test_that("reports advise on failures recorded by the optimizer", {
  # A site outside the raster exercises the optimizer's own failure strings.
  sites <- data.frame(x = c(200, 5000), y = c(200, 5000))
  suppressMessages(
    result <- optimize_alternative_sites(sites, example_raster(),
                                         buffer_distance = 60)
  )
  report <- generate_diagnostic_report(result, sites)
  expect_equal(sum(report$failure_analysis$failure_reasons),
               nrow(result$diagnostics$failed_sites))
  expect_gt(length(report$recommendations$high_priority), 0)
  expect_no_match(report$recommendations$high_priority,
                  "Review the recorded", fixed = TRUE)
})
