# Create configuration preset for different optimization scenarios

Create configuration preset for different optimization scenarios

## Usage

``` r
create_config_preset(preset_name = "balanced")
```

## Arguments

- preset_name:

  Name of preset configuration

## Value

optimization_config object

## Examples

``` r
create_config_preset("balanced")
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
```
