# Load Example Datasets

Convenience function to load all example datasets at once. This creates
the datasets in the global environment.

## Usage

``` r
load_example_datasets(env = .GlobalEnv)
```

## Arguments

- env:

  Environment to load datasets into (default: global environment)

## Examples

``` r
# Load all example datasets
load_example_datasets()
#> Loading example datasets...
#> Loaded datasets:
#> - inaccessible_sites (18 sites)
#> - accessible_sites (12 sites)
#> - environmental_data (6 variables, 120x120 grid)
#> - test_sites (5 sites for quick testing)
#> - test_environmental_data (3 variables, 50x50 grid)
#> - example_config (optimization configuration)

# Check what was loaded
ls(pattern = "sites|environmental|config")
#> character(0)
```
