# Changelog

## geoPick (development version)

### Documentation

- Most main functions now have runnable examples, and every exported
  function documents its return value.
- [`optimize_spatial_selection()`](https://ccarbajal16.github.io/geoPick/reference/optimize_spatial_selection.md)
  with the genetic algorithm runs faster, with the same results.

### Workspace, files and console output

- geoPick no longer writes to the global environment.
  [`load_example_datasets()`](https://ccarbajal16.github.io/geoPick/reference/load_example_datasets.md)
  now returns a new environment with the datasets; use
  `load_example_datasets(env = globalenv())` for the previous behaviour.
  [`compute_mahalanobis_distance()`](https://ccarbajal16.github.io/geoPick/reference/compute_mahalanobis_distance.md)
  no longer creates `inv_cov` in the workspace when the covariance
  matrix is singular.
- Removed `enable_early_termination()`, `disable_early_termination()`
  and `check_user_interrupt()`, which never stopped a run. Interrupt R
  as usual, with Esc or Ctrl+C.
- [`export_results_for_integration()`](https://ccarbajal16.github.io/geoPick/reference/export_results_for_integration.md)
  and
  [`export_validation_results_csv()`](https://ccarbajal16.github.io/geoPick/reference/export_validation_results_csv.md)
  now require a path instead of writing to the working directory. Failed
  exports give a warning and are listed in `export_errors`. The
  “shapefile” format, which never worked, is no longer documented.
- Progress output uses messages, so
  [`suppressMessages()`](https://rdrr.io/r/base/message.html) silences
  it.
- [`create_environmental_data()`](https://ccarbajal16.github.io/geoPick/reference/create_environmental_data.md)
  and
  [`create_test_environmental_data()`](https://ccarbajal16.github.io/geoPick/reference/create_test_environmental_data.md)
  accept `seed = NULL` to leave the random number state alone.
- [`monitor_memory_usage()`](https://ccarbajal16.github.io/geoPick/reference/monitor_memory_usage.md)
  and
  [`get_memory_usage()`](https://ccarbajal16.github.io/geoPick/reference/get_memory_usage.md)
  report the memory of the R process on Windows, where the former always
  gave 100 MB. Memory is `NA` when the system does not report it.

### Diagnostic reports

- [`generate_diagnostic_report()`](https://ccarbajal16.github.io/geoPick/reference/generate_diagnostic_report.md)
  no longer returns fixed values as if they were results. Missing values
  and coordinates are now checked, normality of the similarity scores is
  tested with Shapiro-Wilk, and recommendations depend on the recorded
  failures and low similarity.
- Diagnostics that were never computed have been removed from the
  report: `algorithm_diagnostics`, `failure_patterns`,
  `failure_hotspots`, the environmental data check, the spatial
  randomness test, and the parameter and algorithm suggestions. For
  spatial patterns, use
  [`evaluate_spatial_distribution()`](https://ccarbajal16.github.io/geoPick/reference/evaluate_spatial_distribution.md).
- The overall quality rating no longer includes a spatial score, which
  was always 3 for results from
  [`optimize_alternative_sites()`](https://ccarbajal16.github.io/geoPick/reference/optimize_alternative_sites.md).
  Ratings may therefore differ from earlier versions.
- `failure_reasons` is now named with each reason, as documented.
- [`calculate_similarity_statistics()`](https://ccarbajal16.github.io/geoPick/reference/calculate_similarity_statistics.md)
  no longer fails when all similarity scores are equal.

## geoPick 1.2.0

### Field access and site replacement

- [`ecssr_design()`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md)
  can now search nearby raster cell centres when you supply access rules
  instead of a candidate table. Existing pre-screened candidate tables
  still work. Retained sites stay fixed and no replacement is reused.
- [`assess_accessibility()`](https://ccarbajal16.github.io/geoPick/reference/assess_accessibility.md)
  screens reserves against exclusion masks, slope limits, straight-line
  distance to roads or access points, and accumulated travel costs. Hard
  limits apply before ranking, even when accessibility has zero weight.
  Inspect `screening` for exclusions and `assignments` for sites without
  a feasible replacement.

### Environmental coverage

- [`assess_feature_coverage()`](https://ccarbajal16.github.io/geoPick/reference/assess_feature_coverage.md)
  compares the original, retained and adapted designs over the same
  reference locations. It reports mean, 95th percentile and maximum
  environmental gaps, and shows where coverage improved or deteriorated.
  Use
  [`validate_ecssr()`](https://ccarbajal16.github.io/geoPick/reference/validate_ecssr.md)
  separately to test predictive accuracy.

### Upgrading from 1.1.0

- [`calculate_accessibility_scores()`](https://ccarbajal16.github.io/geoPick/reference/calculate_accessibility_scores.md)
  no longer simulates road distances or land-use values. For
  `distance_to_road`, supply projected `road_data` and a positive
  `max_distance` in metres. For `land_use_restriction`, supply a
  `landuse` column or a single-layer `landuse_data` raster. These rules
  now stop with an error if the required inputs are missing.

## geoPick 1.1.0

### Breaking changes

- [`optimize_alternative_sites()`](https://ccarbajal16.github.io/geoPick/reference/optimize_alternative_sites.md)
  now requires a projected raster. Transform site coordinates to the
  same CRS and specify distances in its map units. A raster with a
  geographic (longitude/latitude) or missing CRS now fails with an
  error.

### New features

- Experimental
  [`ecssr_design()`](https://ccarbajal16.github.io/geoPick/reference/ecssr_design.md)
  adapts an existing sampling plan using a feasible candidate pool, with
  a distribution-preservation score and an audit trail.
  [`validate_ecssr()`](https://ccarbajal16.github.io/geoPick/reference/validate_ecssr.md)
  compares predictions on a common spatial holdout using measurements at
  the actual sites.

### Improvements

- Candidate weights and optional Pareto filtering now determine the
  winning replacement. Minimum distances and similarity thresholds
  remain fixed. Use
  [`optimize_spatial_selection()`](https://ccarbajal16.github.io/geoPick/reference/optimize_spatial_selection.md)
  for joint optimization of a set of sites.
- Single-layer rasters, mixed Gower comparisons, failed-site
  diagnostics, and configuration round trips now have regression tests.

## geoPick 1.0.0

### Major Features

- **Core Optimization Engine**: Complete implementation of alternative
  sites optimization with environmental similarity, spatial
  optimization, and multi-criteria decision making
- **Advanced Similarity Metrics**: Support for Mahalanobis, Euclidean,
  and Gower distances with mixed data types
- **Spatial Optimization Algorithms**: Simulated annealing, genetic
  algorithms, and adaptive selection methods
- **Multi-Criteria Decision Making**: Flexible weighting systems and
  Pareto optimization
- **Performance Optimization**: Parallel processing, memory management,
  and fast algorithms for large datasets

### Similarity Functions

- [`calculate_environmental_similarity()`](https://ccarbajal16.github.io/geoPick/reference/calculate_environmental_similarity.md):
  Multivariate environmental similarity with multiple distance metrics
- [`normalize_environmental_data()`](https://ccarbajal16.github.io/geoPick/reference/normalize_environmental_data.md):
  Data normalization with multiple methods (z-score, min-max, robust)
- [`handle_missing_values()`](https://ccarbajal16.github.io/geoPick/reference/handle_missing_values.md):
  Comprehensive missing value handling strategies
- [`compute_mahalanobis_distance()`](https://ccarbajal16.github.io/geoPick/reference/compute_mahalanobis_distance.md),
  [`compute_euclidean_distance()`](https://ccarbajal16.github.io/geoPick/reference/compute_euclidean_distance.md),
  [`compute_gower_distance()`](https://ccarbajal16.github.io/geoPick/reference/compute_gower_distance.md):
  Specialized distance calculations

### Spatial Optimization

- [`optimize_spatial_selection()`](https://ccarbajal16.github.io/geoPick/reference/optimize_spatial_selection.md):
  Advanced spatial optimization with multiple algorithms
- [`simulated_annealing_optimizer()`](https://ccarbajal16.github.io/geoPick/reference/simulated_annealing_optimizer.md):
  Simulated annealing implementation with adaptive cooling
- [`genetic_algorithm_optimizer()`](https://ccarbajal16.github.io/geoPick/reference/genetic_algorithm_optimizer.md):
  Genetic algorithm with customizable operators
- [`calculate_spatial_metrics()`](https://ccarbajal16.github.io/geoPick/reference/calculate_spatial_metrics.md):
  Comprehensive spatial quality assessment

### Multi-Criteria Decision Making

- [`multi_criteria_selection()`](https://ccarbajal16.github.io/geoPick/reference/multi_criteria_selection.md):
  Flexible multi-criteria optimization
- [`apply_pareto_optimization()`](https://ccarbajal16.github.io/geoPick/reference/apply_pareto_optimization.md):
  Pareto frontier analysis for conflicting objectives
- [`calculate_composite_scores()`](https://ccarbajal16.github.io/geoPick/reference/calculate_composite_scores.md):
  Weighted scoring with multiple combination methods
- [`calculate_accessibility_scores()`](https://ccarbajal16.github.io/geoPick/reference/calculate_accessibility_scores.md):
  Accessibility constraint integration

### Performance & Validation

- [`profile_optimization_performance()`](https://ccarbajal16.github.io/geoPick/reference/profile_optimization_performance.md):
  Comprehensive performance profiling
- [`implement_performance_optimizations()`](https://ccarbajal16.github.io/geoPick/reference/implement_performance_optimizations.md):
  Automatic performance optimization
- [`validate_algorithm_improvements()`](https://ccarbajal16.github.io/geoPick/reference/validate_algorithm_improvements.md):
  Statistical validation and benchmarking
- [`optimize_memory_usage()`](https://ccarbajal16.github.io/geoPick/reference/optimize_memory_usage.md):
  Memory optimization for large datasets

### Quality Assessment

- [`calculate_similarity_statistics()`](https://ccarbajal16.github.io/geoPick/reference/calculate_similarity_statistics.md):
  Detailed similarity statistics with confidence intervals
- [`evaluate_spatial_distribution()`](https://ccarbajal16.github.io/geoPick/reference/evaluate_spatial_distribution.md):
  Spatial pattern analysis and quality metrics
- [`generate_diagnostic_report()`](https://ccarbajal16.github.io/geoPick/reference/generate_diagnostic_report.md):
  Comprehensive diagnostic reporting

### Reporting & Visualization

- [`generate_performance_comparison_report()`](https://ccarbajal16.github.io/geoPick/reference/generate_performance_comparison_report.md):
  Detailed performance reports
- [`create_performance_visualization_data()`](https://ccarbajal16.github.io/geoPick/reference/create_performance_visualization_data.md):
  Data preparation for visualization
- [`export_validation_results_csv()`](https://ccarbajal16.github.io/geoPick/reference/export_validation_results_csv.md):
  Results export functionality

### Configuration & Utilities

- [`create_optimization_config()`](https://ccarbajal16.github.io/geoPick/reference/create_optimization_config.md):
  Flexible configuration system
- [`validate_config()`](https://ccarbajal16.github.io/geoPick/reference/validate_config.md):
  Configuration validation
- [`create_benchmark_dataset()`](https://ccarbajal16.github.io/geoPick/reference/create_benchmark_dataset.md):
  Benchmark dataset generation
- [`sample_candidates_efficiently()`](https://ccarbajal16.github.io/geoPick/reference/sample_candidates_efficiently.md):
  Efficient candidate sampling for large datasets

### Documentation

- **Comprehensive Vignettes**: Four detailed vignettes covering
  introduction, advanced optimization, performance optimization, and
  validation
- **Complete Function Documentation**: Detailed documentation for all
  exported functions
- **Examples**: Extensive examples throughout documentation
- **Best Practices**: Guidelines for optimal usage

### Performance Improvements

- **Fast Similarity Calculations**: Optimized implementations using
  vectorized operations
- **Parallel Processing**: Multi-core support for large datasets
- **Memory Optimization**: Efficient memory management for large raster
  datasets
- **Adaptive Algorithms**: Automatic algorithm selection based on
  problem characteristics

### Quality Assurance

- **Comprehensive Testing**: Extensive test suite covering all major
  functionality
- **Statistical Validation**: Built-in validation against baseline
  methods
- **Performance Benchmarking**: Automated performance testing and
  comparison
- **Diagnostic Tools**: Comprehensive failure analysis and quality
  assessment

------------------------------------------------------------------------

### Development Notes

### Package Structure

- **R/**: Core R functions organized by functionality
- **man/**: Complete function documentation
- **vignettes/**: Four comprehensive tutorial vignettes
- **tests/**: Extensive test suite
- **examples/**: Practical usage examples

### Dependencies

- **Required**: R (\>= 4.0.0), terra (\>= 1.6.0), stats, utils, methods,
  parallel
- **Suggested**: testthat (\>= 3.0.0), knitr, rmarkdown, sf, ggplot2,
  dplyr

### Future Enhancements

- Integration with additional spatial data formats
- Enhanced visualization capabilities
- Additional optimization algorithms
- Extended accessibility constraint types
- Real-time optimization monitoring
