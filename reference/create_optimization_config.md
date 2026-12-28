# Create Optimization Configuration

Creates a configuration object that controls all aspects of the
alternative sites optimization process, including similarity metrics,
spatial optimization algorithms, selection strategies, and performance
settings.

## Usage

``` r
create_optimization_config(
  similarity_config = list(),
  spatial_config = list(),
  selection_config = list(),
  performance_config = list()
)
```

## Arguments

- similarity_config:

  List with similarity algorithm parameters. See Details.

- spatial_config:

  List with spatial optimization parameters. See Details.

- selection_config:

  List with selection strategy parameters. See Details.

- performance_config:

  List with performance optimization parameters. See Details.

## Value

An `optimization_config` object with the following components:

- similarity:

  Similarity calculation settings

- spatial:

  Spatial optimization settings

- selection:

  Multi-criteria selection settings

- performance:

  Performance and computational settings

## Details

**Similarity Parameters:**

- `method`: Distance metric ("mahalanobis", "euclidean", "gower")

- `threshold`: Minimum similarity threshold (0-1)

- `categorical_vars`: Names of categorical variables

- `variable_weights`: Named vector of variable importance weights

**Spatial Parameters:**

- `optimization_method`: Algorithm ("simulated_annealing", "genetic",
  "random", "auto")

- `min_distance`: Minimum distance from existing sites in projected map
  units

- `max_iterations`: Maximum optimization iterations

The single-replacement workflow scores all eligible candidates directly.
The algorithm and iteration settings apply to spatial optimization of
sets.

**Selection Parameters:**

- `criteria_weights`: Three nonnegative weights summing to one, in
  similarity, spatial, accessibility order, or named using those three
  names.

- `selection_strategy`: Method ("weighted_sum", "pareto_optimal")

**Performance Parameters:**

- `parallel_processing`: Preference for parallel helpers. The main site
  loop runs serially.

- `progress_tracking`: Show progress updates

- `max_memory_gb`: Memory limit for large datasets

- `early_termination`: Enable early algorithm termination

## See also

[`optimize_alternative_sites`](https://ccarbajal16.github.io/geoPick/reference/optimize_alternative_sites.md)
for main optimization function,
[`validate_config`](https://ccarbajal16.github.io/geoPick/reference/validate_config.md)
for configuration validation,
[`implement_performance_optimizations`](https://ccarbajal16.github.io/geoPick/reference/implement_performance_optimizations.md)
for automatic optimization

## Author

Carlos Carbajal

## Examples

``` r
# Default configuration
config <- create_optimization_config()

# Custom similarity settings
config <- create_optimization_config(
  similarity_config = list(
    method = "mahalanobis",
    threshold = 0.8,
    variable_weights = c(temp = 2.0, precip = 1.5, elev = 1.0)
  )
)

# Performance-optimized configuration
config <- create_optimization_config(
  similarity_config = list(method = "euclidean"),
  spatial_config = list(
    optimization_method = "simulated_annealing",
    max_iterations = 500
  ),
  performance_config = list(
    parallel_processing = TRUE,
    progress_tracking = TRUE
  )
)

# Quality-focused configuration
config <- create_optimization_config(
  similarity_config = list(
    method = "mahalanobis",
    threshold = 0.9
  ),
  spatial_config = list(
    optimization_method = "genetic",
    max_iterations = 1000
  ),
  selection_config = list(
    criteria_weights = c(0.8, 0.2, 0.0),
    selection_strategy = "pareto_optimal"
  )
)
```
