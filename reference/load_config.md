# Load configuration from file

Load configuration from file

## Usage

``` r
load_config(file_path)
```

## Arguments

- file_path:

  Path to configuration file

## Value

optimization_config object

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
