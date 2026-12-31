# Save configuration to file

Save configuration to file

## Usage

``` r
save_config(config, file_path)
```

## Arguments

- config:

  optimization_config object

- file_path:

  Path to save configuration file

## Value

Invisible TRUE on success

## Examples

``` r
path <- tempfile(fileext = ".json")
save_config(create_optimization_config(), path)
load_config(path)
#> Optimization Configuration
#> ==========================
#> Similarity:
#>   Method: mahalanobis 
#>   Threshold: 0.8 
#>   Normalization: zscore 
#> Spatial:
#>   Algorithm: simulated_annealing 
#>   Min distance: 100 
#>   Max iterations: 1000 
#> Selection:
#>   Strategy: weighted_sum 
#>   Criteria weights: similarity=0.6, spatial=0.3, accessibility=0.1 
#> Performance:
#>   Parallel processing: TRUE 
#>   Progress tracking: TRUE 
unlink(path)
```
