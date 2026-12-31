test_that("population diversity is the mean pairwise Jaccard distance", {
  # Pairs share 1 of 3, 0 of 4 and 1 of 3 sites.
  population <- list(c(1, 2), c(2, 3), c(3, 4))
  expect_equal(calculate_population_diversity(population), mean(c(2/3, 1, 2/3)))
  expect_equal(calculate_population_diversity(list(5, 5)), 0)
  expect_equal(calculate_population_diversity(list(1:3)), 0)
})
