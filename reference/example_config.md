# Example Optimization Configuration

A pre-configured optimization setup that demonstrates best practices for
alternative site selection. This configuration balances solution quality
with computational efficiency and can serve as a starting point for
customization.

## Usage

``` r
example_config
```

## Format

An optimization_config object (list) with 4 main components:

- similarity:

  List with similarity calculation parameters

- spatial:

  List with spatial optimization parameters

- selection:

  List with multi-criteria selection parameters

- performance:

  List with performance optimization parameters

## Source

Default configuration based on best practices

## Details

**Similarity Configuration:**

- Method: Mahalanobis distance (accounts for variable correlations)

- Threshold: 0.8 (high similarity requirement)

- Variable weights: Emphasizes temperature and precipitation

- Handles categorical land cover variable

**Spatial Configuration:**

- Method: Simulated annealing (good for medium-sized problems)

- Minimum distance: 50 units between sites

- Maximum iterations: 500 (balanced speed vs quality)

**Selection Configuration:**

- Criteria weights: 60% similarity, 30% spatial, 10% accessibility

- Strategy: Weighted sum approach

## Examples

``` r
data(example_config)

# View configuration structure
str(example_config)
#> List of 4
#>  $ similarity :List of 6
#>   ..$ method          : chr "mahalanobis"
#>   ..$ threshold       : num 0.8
#>   ..$ categorical_vars: chr "landcover"
#>   ..$ variable_weights: Named num [1:6] 2.5 2.2 1.8 1.3 1 1.5
#>   .. ..- attr(*, "names")= chr [1:6] "temperature" "precipitation" "elevation" "slope" ...
#>   ..$ normalize       : logi TRUE
#>   ..$ missing_method  : chr "pairwise"
#>  $ spatial    :List of 4
#>   ..$ optimization_method: chr "simulated_annealing"
#>   ..$ min_distance       : num 50
#>   ..$ max_iterations     : num 500
#>   ..$ early_termination  : logi TRUE
#>  $ selection  :List of 3
#>   ..$ criteria_weights  : num [1:3] 0.6 0.3 0.1
#>   ..$ selection_strategy: chr "weighted_sum"
#>   ..$ tie_breaking      : chr "random"
#>  $ performance:List of 4
#>   ..$ parallel_processing: logi FALSE
#>   ..$ progress_tracking  : logi TRUE
#>   ..$ max_memory_gb      : num 2
#>   ..$ early_termination  : logi TRUE
#>  - attr(*, "class")= chr "optimization_config"

# Check similarity settings
example_config$similarity
#> $method
#> [1] "mahalanobis"
#> 
#> $threshold
#> [1] 0.8
#> 
#> $categorical_vars
#> [1] "landcover"
#> 
#> $variable_weights
#>   temperature precipitation     elevation         slope       soil_ph 
#>           2.5           2.2           1.8           1.3           1.0 
#>     landcover 
#>           1.5 
#> 
#> $normalize
#> [1] TRUE
#> 
#> $missing_method
#> [1] "pairwise"
#> 

# Modify for your needs
my_config <- example_config
my_config$similarity$threshold <- 0.7  # More relaxed threshold
my_config$spatial$min_distance <- 100  # Larger minimum distance
```
