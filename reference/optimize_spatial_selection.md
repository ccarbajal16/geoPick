# Optimize Spatial Distribution of Alternative Sites

Optimizes the spatial distribution of alternative sites using advanced
algorithms to ensure good spatial coverage and avoid clustering while
respecting distance constraints and existing site locations.

## Usage

``` r
optimize_spatial_selection(
  candidate_sites,
  n_select,
  existing_sites = NULL,
  min_distance = NULL,
  optimization_method = "simulated_annealing",
  max_iterations = 1000,
  progress_callback = NULL,
  early_termination = TRUE,
  ...
)
```

## Arguments

- candidate_sites:

  Data frame with candidate alternative sites. Must contain 'x' and 'y'
  coordinate columns.

- n_select:

  Number of sites to select from the candidates.

- existing_sites:

  Optional data frame with coordinates of existing accessible sites to
  consider in spatial optimization.

- min_distance:

  Minimum distance required between selected sites and between selected
  and existing sites.

- optimization_method:

  Spatial optimization algorithm:

  - "simulated_annealing": Good for medium to large problems

  - "genetic": Good for small to medium problems

  - "random": Fastest, provides baseline comparison

  - "auto": Automatically selects based on problem size

- max_iterations:

  Maximum number of optimization iterations.

- progress_callback:

  Optional function to call for progress updates.

- early_termination:

  Whether to enable early termination based on convergence.

- ...:

  Additional parameters passed to specific optimization algorithms.

## Value

A `spatial_optimization_result` object containing:

- selected_sites:

  Data frame with optimally selected sites

- selected_indices:

  Indices of selected sites in original candidate set

- spatial_score:

  Overall spatial quality score

- spatial_metrics:

  Detailed spatial distribution metrics

- optimization_method:

  Algorithm used for optimization

- convergence_info:

  Information about algorithm convergence

- processing_time:

  Time taken for optimization

- parameters:

  Optimization parameters used

## Details

This function implements several spatial optimization algorithms:

**Simulated Annealing:** Uses a probabilistic approach that gradually
reduces the acceptance of worse solutions. Good for avoiding local
optima in medium to large problems.

**Genetic Algorithm:** Evolves a population of solutions using
selection, crossover, and mutation. Effective for smaller problems with
complex constraints.

**Random Selection:** Provides a baseline for comparison and is the
fastest option when spatial optimization is not critical.

The optimization considers multiple spatial quality criteria including
nearest neighbor distances, clustering indices, and spatial evenness.
Distance constraints ensure selected sites maintain minimum separation
from each other and existing sites.

## See also

[`calculate_spatial_metrics`](https://ccarbajal16.github.io/geoPick/reference/calculate_spatial_metrics.md)
for spatial quality assessment,
[`simulated_annealing_optimizer`](https://ccarbajal16.github.io/geoPick/reference/simulated_annealing_optimizer.md),
[`genetic_algorithm_optimizer`](https://ccarbajal16.github.io/geoPick/reference/genetic_algorithm_optimizer.md)
for specific algorithms,
[`evaluate_spatial_distribution`](https://ccarbajal16.github.io/geoPick/reference/evaluate_spatial_distribution.md)
for detailed spatial analysis

## Author

Carlos Carbajal

## Examples

``` r
# Create candidate sites
set.seed(1)
candidate_sites <- data.frame(
  x = runif(50, 0, 100),
  y = runif(50, 0, 100)
)

# Basic spatial optimization
result <- optimize_spatial_selection(
  candidate_sites = candidate_sites,
  n_select = 5,
  optimization_method = "genetic",
  max_iterations = 30
)

print(result)
#> Spatial Optimization Results
#> ============================
#> Method: genetic 
#> Sites selected: 5 
#> Spatial score: 0.837 
#> Processing time: 0.57 seconds
#> 
#> Spatial Metrics:
#>   Mean nearest neighbor: 14.62 
#>   Clustering index: 1.933 
#>   Spatial evenness: 0.043 
plot(result$selected_sites[, c("x", "y")])


# With distance constraints and existing sites
existing_sites <- data.frame(
  x = c(20, 80),
  y = c(20, 80)
)

result <- optimize_spatial_selection(
  candidate_sites = candidate_sites,
  n_select = 3,
  existing_sites = existing_sites,
  min_distance = 15,
  optimization_method = "simulated_annealing",
  max_iterations = 200
)
```
