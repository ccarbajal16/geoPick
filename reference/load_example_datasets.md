# Load Example Datasets

Convenience function to create all example datasets at once. After
[`library(geoPick)`](https://ccarbajal16.github.io/geoPick/), the same
datasets are also available by name.

## Usage

``` r
load_example_datasets(env = new.env(parent = emptyenv()))
```

## Arguments

- env:

  Environment to load the datasets into. By default, a new environment,
  so nothing in your workspace changes.

## Value

The environment holding the datasets, invisibly

## Examples

``` r
# Load all example datasets
datasets <- load_example_datasets()
#> Loading example datasets...
#> Loaded datasets:
#> - inaccessible_sites (18 sites)
#> - accessible_sites (12 sites)
#> - environmental_data (6 variables, 120x120 grid)
#> - test_sites (5 sites for quick testing)
#> - test_environmental_data (3 variables, 50x50 grid)
#> - example_config (optimization configuration)
ls(datasets)
#> [1] "accessible_sites"        "environmental_data"     
#> [3] "example_config"          "inaccessible_sites"     
#> [5] "test_environmental_data" "test_sites"             
head(datasets$test_sites)
#>    site_id   x   y ecosystem elevation established priority reason_inaccessible
#> 1  TEST_01 150 200    forest       450  2010-05-15     high    landowner_denial
#> 5  TEST_02 280 260    forest       560  2012-07-08   medium        road_closure
#> 9  TEST_03 400 300 grassland       280  2011-04-20   medium     land_use_change
#> 13 TEST_04 470 460 grassland       340  2013-06-10   medium     land_use_change
#> 16 TEST_05 150 480   wetland       200  2011-09-20     high access_restrictions
```
