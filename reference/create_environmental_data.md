# Create Example Environmental Data

Creates a realistic environmental dataset with spatial patterns across a
120x120 grid. Includes both continuous and categorical variables.

## Usage

``` r
create_environmental_data(seed = 12345)
```

## Arguments

- seed:

  Random seed for reproducible data generation, or `NULL` to use the
  current random number state

## Value

A list with environmental variables and coordinates

## Examples

``` r
# Create the dataset
env_data <- create_environmental_data(seed = 12345)
str(env_data)
#> List of 8
#>  $ temperature  : num [1:14400] 10.48 10.66 9.44 8.92 10.51 ...
#>  $ precipitation: num [1:14400] 803 750 689 871 829 ...
#>  $ elevation    : num [1:14400] 194 214 257 227 264 ...
#>  $ slope        : num [1:14400] 3.67 6.11 8.88 3.67 9.17 ...
#>  $ soil_ph      : num [1:14400] 6.1 6.51 6.25 5.96 6.13 ...
#>  $ landcover    : Factor w/ 3 levels "wetland","grassland",..: 1 1 2 2 2 2 2 2 3 2 ...
#>  $ x            : num [1:14400] 0 5.04 10.08 15.13 20.17 ...
#>  $ y            : num [1:14400] 0 0 0 0 0 0 0 0 0 0 ...

# Summary of variables
summary(env_data$temperature)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   2.936  11.050  12.843  12.633  14.349  19.624 
table(env_data$landcover)
#> 
#>   wetland grassland    forest 
#>      7163      4924      2313 
```
