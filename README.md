# geoPick - Alternative Sites Optimization for R

An advanced R package for optimizing alternative sampling site selection when original sites become inaccessible. This package implements sophisticated environmental similarity metrics, spatial optimization algorithms, and multi-criteria decision making to ensure high-quality replacement sites that maintain the statistical and environmental properties of the original sampling design.

## Repository

📂 **GitHub Repository**: [https://github.com/ccarbajal16/geoPick.git](https://github.com/ccarbajal16/geoPick.git)

🚀 **Quick Install**: `devtools::install_github("ccarbajal16/geoPick")`

## Features

### 🎯 Advanced Environmental Similarity
- **Multiple Distance Metrics**: Mahalanobis, Euclidean, and Gower distances for mixed data types
- **Smart Normalization**: Automatic variable scaling to prevent bias
- **Missing Value Handling**: Robust strategies for incomplete environmental data
- **Variable Weighting**: Customizable importance weights for different environmental factors

### 🗺️ Spatial Optimization
- **Multiple Algorithms**: Simulated annealing, genetic algorithms, and adaptive selection
- **Constraint Handling**: Minimum distance requirements and spatial distribution optimization
- **Scalable Performance**: Efficient algorithms for datasets of any size
- **Quality Metrics**: Comprehensive spatial pattern assessment

### ⚖️ Multi-Criteria Decision Making
- **Weighted Scoring**: Flexible combination of environmental, spatial, and accessibility criteria
- **Pareto Optimization**: Handle conflicting objectives optimally
- **Transparent Ranking**: Detailed scoring breakdown for each candidate
- **Accessibility Integration**: Incorporate practical field constraints

### 📊 Performance & Diagnostics
- **Comprehensive Metrics**: Detailed similarity statistics and confidence intervals
- **Quality Assessment**: Automated evaluation of selection quality
- **Performance Profiling**: Built-in benchmarking and optimization tools
- **Diagnostic Reports**: Detailed failure analysis and recommendations

### ⚡ High Performance
- **Parallel Processing**: Multi-core support for large datasets
- **Memory Optimization**: Efficient handling of large raster datasets
- **Fast Algorithms**: Optimized implementations for critical functions
- **Progress Tracking**: Real-time monitoring of long-running operations

## Installation

### Install from GitHub (Recommended)

The development version of geoPick can be installed directly from GitHub:

```r
# Install devtools if you haven't already
if (!requireNamespace("devtools", quietly = TRUE)) {
  install.packages("devtools")
}

# Install geoPick from GitHub
devtools::install_github("ccarbajal16/geoPick")

# Load the package
library(geoPick)
```

### Alternative Installation Methods

#### Install from Local Source

If you have downloaded the source code locally:

```r
# Install from local directory
devtools::install_local("path/to/geoPick")

# Load the package
library(geoPick)
```

#### Install Specific Version or Branch

```r
# Install specific release version
devtools::install_github("ccarbajal16/geoPick@v1.0.0")

# Install from development branch
devtools::install_github("ccarbajal16/geoPick@development")
```

### Dependencies

geoPick requires the following R packages:

- `terra` (>= 1.7.0) - for raster data handling
- `sf` (>= 1.0.0) - for spatial data operations
- `dplyr` (>= 1.1.0) - for data manipulation

These dependencies will be automatically installed when you install geoPick.

## Quick Start

### Basic Usage

```r
library(geoPick)
library(terra)

# Load your data
inaccessible_sites <- data.frame(
  x = c(100, 200, 300),
  y = c(100, 200, 300)
)

# Load environmental raster data
raster_data <- rast("environmental_layers.tif")

# Run optimization with default settings
results <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  buffer_distance = 500
)

# View results
print(results)
summary(results$alternative_sites)
```

### Advanced Configuration

```r
# Create custom configuration
config <- create_optimization_config(
  similarity = list(
    method = "mahalanobis",
    threshold = 0.8,
    variable_weights = c(temp = 2.0, precip = 1.5, elevation = 1.0)
  ),
  spatial = list(
    optimization_method = "simulated_annealing",
    min_distance = 100,
    max_iterations = 1000
  ),
  selection = list(
    criteria_weights = c(0.6, 0.3, 0.1),  # similarity, spatial, accessibility
    selection_strategy = "pareto_optimal"
  )
)

# Run with custom configuration
results <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  config = config,
  buffer_distance = 750
)
```

## Detailed Examples

### Example 1: Basic Alternative Site Selection

```r
# Set up example data
set.seed(123)
test_sites <- data.frame(
  x = runif(10, 0, 1000),
  y = runif(10, 0, 1000)
)

# Create synthetic environmental data
# In practice, use real raster data with terra::rast()
env_data <- create_synthetic_raster(
  extent = c(0, 1000, 0, 1000),
  n_layers = 5
)

# Basic optimization
results <- optimize_alternative_sites(
  inaccessible_sites = test_sites,
  raster_data = env_data,
  buffer_distance = 250
)

# Examine results
cat("Success rate:", results$quality_metrics$success_rate * 100, "%\n")
cat("Mean similarity:", round(results$quality_metrics$similarity_stats$mean, 3), "\n")

# View alternative sites
head(results$alternative_sites)
```

### Example 2: Custom Similarity Metrics

```r
# Configure for categorical environmental variables
config <- create_optimization_config()
config$similarity$method <- "gower"
config$similarity$categorical_vars <- c("landcover", "soil_type")
config$similarity$variable_weights <- c(
  temperature = 2.0,
  precipitation = 1.8,
  elevation = 1.5,
  landcover = 1.2,
  soil_type = 1.0
)

results <- optimize_alternative_sites(
  inaccessible_sites = test_sites,
  raster_data = env_data,
  config = config,
  buffer_distance = 300
)

# Analyze variable-specific similarity
if (length(results$quality_metrics$variable_breakdown) > 0) {
  for (var in names(results$quality_metrics$variable_breakdown)) {
    var_stats <- results$quality_metrics$variable_breakdown[[var]]
    cat(var, "similarity:", round(var_stats$correlation, 3), "\n")
  }
}
```

### Example 3: Spatial Optimization Focus

```r
# Configure for optimal spatial distribution
config <- create_optimization_config()
config$spatial$optimization_method <- "genetic"
config$spatial$min_distance <- 200
config$spatial$max_iterations <- 500
config$selection$criteria_weights <- c(0.4, 0.6, 0.0)  # Emphasize spatial

# Include existing accessible sites
existing_sites <- data.frame(
  x = c(100, 900, 500),
  y = c(100, 900, 500)
)

results <- optimize_alternative_sites(
  inaccessible_sites = test_sites,
  raster_data = env_data,
  config = config,
  buffer_distance = 400,
  existing_sites = existing_sites
)

# Evaluate spatial distribution
spatial_metrics <- evaluate_spatial_distribution(
  alternative_sites = results$alternative_sites,
  existing_sites = existing_sites
)

print(spatial_metrics$spatial_pattern_metrics)
```

### Example 4: Performance Optimization

```r
# Profile performance for your dataset
profiling_results <- profile_optimization_performance(
  inaccessible_sites = test_sites[1:5, ],
  raster_data = env_data,
  profile_iterations = 3
)

# Apply performance optimizations
optimized_config <- implement_performance_optimizations()

# Run with optimized settings
results <- optimize_alternative_sites(
  inaccessible_sites = test_sites,
  raster_data = env_data,
  config = optimized_config,
  buffer_distance = 250
)

cat("Processing time:", results$processing_info$processing_time, "seconds\n")
```

### Example 5: Validation and Benchmarking

```r
# Create benchmark dataset
benchmark <- create_benchmark_dataset(
  n_sites = 15,
  raster_extent = c(0, 1000, 0, 1000),
  n_layers = 4
)

# Validate algorithm improvements
validation_results <- validate_algorithm_improvements(
  test_sites = benchmark$inaccessible_sites,
  raster_data = benchmark$raster_data,
  n_iterations = 3
)

# Generate performance report
report <- generate_performance_comparison_report(validation_results)

# Print summary
print_performance_summary(validation_results)

# Export results
export_validation_results_csv(validation_results, "validation_output")
```

## Configuration Options

### Similarity Configuration

```r
similarity_config <- list(
  method = "mahalanobis",           # "euclidean", "mahalanobis", "gower"
  threshold = 0.8,                  # Minimum similarity threshold (0-1)
  categorical_vars = NULL,          # Names of categorical variables
  variable_weights = NULL,          # Named vector of variable weights
  normalize = TRUE,                 # Whether to normalize variables
  missing_method = "pairwise"       # "pairwise", "listwise", "mean", "median"
)
```

### Spatial Configuration

```r
spatial_config <- list(
  optimization_method = "simulated_annealing",  # "genetic", "random", "auto"
  min_distance = NULL,              # Minimum distance between sites
  max_iterations = 1000,            # Maximum optimization iterations
  early_termination = TRUE          # Enable early stopping
)
```

### Selection Configuration

```r
selection_config <- list(
  criteria_weights = c(0.6, 0.3, 0.1),  # [similarity, spatial, accessibility]
  selection_strategy = "weighted_sum",    # "pareto_optimal"
  tie_breaking = "random"                 # "first", "average"
)
```

### Performance Configuration

```r
performance_config <- list(
  parallel_processing = TRUE,       # Enable multi-core processing
  progress_tracking = TRUE,         # Show progress updates
  max_memory_gb = 4,               # Memory limit for large datasets
  early_termination = TRUE         # Enable early stopping
)
```

## Function Reference

### Main Functions

- `optimize_alternative_sites()` - Main optimization function
- `create_optimization_config()` - Create configuration object
- `validate_algorithm_improvements()` - Performance validation
- `profile_optimization_performance()` - Performance profiling

### Similarity Functions

- `calculate_environmental_similarity()` - Environmental similarity calculation
- `normalize_environmental_data()` - Data normalization
- `handle_missing_values()` - Missing value handling
- `compute_mahalanobis_distance()` - Mahalanobis distance calculation
- `compute_euclidean_distance()` - Euclidean distance calculation
- `compute_gower_distance()` - Gower distance for mixed data

### Spatial Functions

- `optimize_spatial_selection()` - Spatial optimization
- `calculate_spatial_metrics()` - Spatial quality metrics
- `simulated_annealing_optimizer()` - Simulated annealing algorithm
- `genetic_algorithm_optimizer()` - Genetic algorithm
- `evaluate_spatial_distribution()` - Spatial distribution analysis

### Decision Functions

- `multi_criteria_selection()` - Multi-criteria decision making
- `calculate_composite_scores()` - Composite score calculation
- `apply_pareto_optimization()` - Pareto optimization
- `calculate_accessibility_scores()` - Accessibility scoring

### Evaluation Functions

- `calculate_similarity_statistics()` - Similarity statistics
- `evaluate_spatial_distribution()` - Spatial evaluation
- `generate_diagnostic_report()` - Diagnostic reporting

## Performance Tips

### For Large Datasets

1. **Enable Parallel Processing**:
   ```r
   config$performance$parallel_processing <- TRUE
   ```

2. **Use Fast Similarity Methods**:
   ```r
   config$similarity$method <- "euclidean"  # Faster than mahalanobis
   ```

3. **Reduce Spatial Iterations**:
   ```r
   config$spatial$max_iterations <- 200  # Reduce for speed
   ```

4. **Sample Large Candidate Sets**:
   ```r
   # Automatically samples if > 1000 candidates
   results <- optimize_alternative_sites(...)
   ```

### For High-Quality Results

1. **Use Mahalanobis Distance**:
   ```r
   config$similarity$method <- "mahalanobis"
   ```

2. **Increase Spatial Iterations**:
   ```r
   config$spatial$max_iterations <- 2000
   ```

3. **Use Genetic Algorithm**:
   ```r
   config$spatial$optimization_method <- "genetic"
   ```

4. **Enable Pareto Optimization**:
   ```r
   config$selection$selection_strategy <- "pareto_optimal"
   ```

## Troubleshooting

### Common Issues

**Issue**: "No candidate sites found in buffer"
- **Solution**: Increase `buffer_distance` or check raster data coverage

**Issue**: "Insufficient candidate sites after applying distance constraints"
- **Solution**: Reduce `min_distance` or increase `buffer_distance`

**Issue**: "Singular covariance matrix detected"
- **Solution**: Use `euclidean` distance or check for constant variables

**Issue**: Slow performance with large datasets
- **Solution**: Enable parallel processing and use performance optimizations

### Error Messages

- **"Input validation failed"**: Check that input data has required columns (x, y)
- **"Raster data must contain at least one layer"**: Verify raster data is loaded correctly
- **"No valid similarity scores found"**: Check environmental data quality and similarity threshold

### Getting Help

1. Check function documentation: `?optimize_alternative_sites`
2. Run diagnostic reports: `generate_diagnostic_report()`
3. Profile performance: `profile_optimization_performance()`
4. Validate results: `validate_algorithm_improvements()`

## Citation

If you use this package in your research, please cite:

```
geoPick - Alternative Sites Optimization for R (2024)
Advanced algorithms for environmental sampling site selection
```

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Changelog

### Version 1.0.0
- Initial release with core optimization functionality
- Advanced similarity metrics and spatial optimization
- Multi-criteria decision making
- Performance optimization and validation tools
- Comprehensive documentation and examples