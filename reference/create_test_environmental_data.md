# Create Test Environmental Data

Creates a simplified environmental dataset for quick testing and
examples. Uses a smaller 50x50 grid with 3 variables for faster
processing.

## Usage

``` r
create_test_environmental_data(seed = 12345)
```

## Arguments

- seed:

  Random seed for reproducible data generation, or `NULL` to use the
  current random number state

## Value

A list with simplified environmental variables and coordinates

## Examples

``` r
# Create test dataset
test_env <- create_test_environmental_data(seed = 12345)
str(test_env)
#> List of 5
#>  $ temperature  : num [1:2500] 16.2 16.4 14.8 14.1 16.2 ...
#>  $ precipitation: num [1:2500] 709 860 821 662 720 ...
#>  $ elevation    : num [1:2500] 231 412 317 103 136 ...
#>  $ x            : num [1:2500] 50 60.2 70.4 80.6 90.8 ...
#>  $ y            : num [1:2500] 50 50 50 50 50 50 50 50 50 50 ...
```
