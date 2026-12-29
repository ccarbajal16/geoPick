# geoPick (development version)

* `ecssr_design()` can search nearby cell centres for lost sites or screen
  supplied reserves with `assess_accessibility()`. Exclusions, slope limits,
  road distance and travel budgets are enforced before ranking. Retained
  locations stay fixed and unsuccessful searches remain visible.
* `assess_feature_coverage()` compares environmental gaps before and after
  replacement over a shared set of reference locations.
* `calculate_accessibility_scores()` now uses road geometry and land-use
  raster values instead of random draws. Supply actual spatial data for
  these rules.

# geoPick 1.1.0

## Breaking changes

* `optimize_alternative_sites()` now requires a projected raster. Transform
  site coordinates to the same CRS and specify distances in its map units.
  A raster with a geographic (longitude/latitude) or missing CRS now
  fails with an error.

## New features

* Experimental `ecssr_design()` adapts an existing sampling plan using a
  feasible candidate pool, with a distribution-preservation score and an
  audit trail. `validate_ecssr()` compares predictions on a common spatial
  holdout using measurements at the actual sites.

## Improvements

* Candidate weights and optional Pareto filtering now determine the winning
  replacement. Minimum distances and similarity thresholds remain fixed.
  Use `optimize_spatial_selection()` for joint optimization of a set of sites.
* Single-layer rasters, mixed Gower comparisons, failed-site diagnostics,
  and configuration round trips now have regression tests.

# geoPick 1.0.0

## Major Features

* **Core Optimization Engine**: Complete implementation of alternative sites optimization with environmental similarity, spatial optimization, and multi-criteria decision making
* **Advanced Similarity Metrics**: Support for Mahalanobis, Euclidean, and Gower distances with mixed data types
* **Spatial Optimization Algorithms**: Simulated annealing, genetic algorithms, and adaptive selection methods
* **Multi-Criteria Decision Making**: Flexible weighting systems and Pareto optimization
* **Performance Optimization**: Parallel processing, memory management, and fast algorithms for large datasets

## Similarity Functions

* `calculate_environmental_similarity()`: Multivariate environmental similarity with multiple distance metrics
* `normalize_environmental_data()`: Data normalization with multiple methods (z-score, min-max, robust)
* `handle_missing_values()`: Comprehensive missing value handling strategies
* `compute_mahalanobis_distance()`, `compute_euclidean_distance()`, `compute_gower_distance()`: Specialized distance calculations

## Spatial Optimization

* `optimize_spatial_selection()`: Advanced spatial optimization with multiple algorithms
* `simulated_annealing_optimizer()`: Simulated annealing implementation with adaptive cooling
* `genetic_algorithm_optimizer()`: Genetic algorithm with customizable operators
* `calculate_spatial_metrics()`: Comprehensive spatial quality assessment

## Multi-Criteria Decision Making

* `multi_criteria_selection()`: Flexible multi-criteria optimization
* `apply_pareto_optimization()`: Pareto frontier analysis for conflicting objectives
* `calculate_composite_scores()`: Weighted scoring with multiple combination methods
* `calculate_accessibility_scores()`: Accessibility constraint integration

## Performance & Validation

* `profile_optimization_performance()`: Comprehensive performance profiling
* `implement_performance_optimizations()`: Automatic performance optimization
* `validate_algorithm_improvements()`: Statistical validation and benchmarking
* `optimize_memory_usage()`: Memory optimization for large datasets

## Quality Assessment

* `calculate_similarity_statistics()`: Detailed similarity statistics with confidence intervals
* `evaluate_spatial_distribution()`: Spatial pattern analysis and quality metrics
* `generate_diagnostic_report()`: Comprehensive diagnostic reporting

## Reporting & Visualization

* `generate_performance_comparison_report()`: Detailed performance reports
* `create_performance_visualization_data()`: Data preparation for visualization
* `export_validation_results_csv()`: Results export functionality

## Configuration & Utilities

* `create_optimization_config()`: Flexible configuration system
* `validate_config()`: Configuration validation
* `create_benchmark_dataset()`: Benchmark dataset generation
* `sample_candidates_efficiently()`: Efficient candidate sampling for large datasets

## Documentation

* **Comprehensive Vignettes**: Four detailed vignettes covering introduction, advanced optimization, performance optimization, and validation
* **Complete Function Documentation**: Detailed documentation for all exported functions
* **Examples**: Extensive examples throughout documentation
* **Best Practices**: Guidelines for optimal usage

## Performance Improvements

* **Fast Similarity Calculations**: Optimized implementations using vectorized operations
* **Parallel Processing**: Multi-core support for large datasets
* **Memory Optimization**: Efficient memory management for large raster datasets
* **Adaptive Algorithms**: Automatic algorithm selection based on problem characteristics

## Quality Assurance

* **Comprehensive Testing**: Extensive test suite covering all major functionality
* **Statistical Validation**: Built-in validation against baseline methods
* **Performance Benchmarking**: Automated performance testing and comparison
* **Diagnostic Tools**: Comprehensive failure analysis and quality assessment

---

## Development Notes

## Package Structure

* **R/**: Core R functions organized by functionality
* **man/**: Complete function documentation
* **vignettes/**: Four comprehensive tutorial vignettes
* **tests/**: Extensive test suite
* **examples/**: Practical usage examples

## Dependencies

* **Required**: R (>= 4.0.0), terra (>= 1.6.0), stats, utils, methods, parallel
* **Suggested**: testthat (>= 3.0.0), knitr, rmarkdown, sf, ggplot2, dplyr

## Future Enhancements

* Integration with additional spatial data formats
* Enhanced visualization capabilities
* Additional optimization algorithms
* Extended accessibility constraint types
* Real-time optimization monitoring