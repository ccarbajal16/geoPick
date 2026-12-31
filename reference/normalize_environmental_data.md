# Normalize environmental data

Normalize environmental data

## Usage

``` r
normalize_environmental_data(data, method = "zscore", categorical_vars = NULL)
```

## Arguments

- data:

  Data frame of environmental variables

- method:

  Normalization method ("zscore", "minmax", "robust")

- categorical_vars:

  Names of categorical variables to exclude

## Value

Normalized data frame

## Examples

``` r
candidates <- data.frame(temp = c(15.2, 16.1, 14.8), precip = c(790, 820, 780))
normalize_environmental_data(candidates, method = "minmax")
#>        temp precip
#> 1 0.3076923   0.25
#> 2 1.0000000   1.00
#> 3 0.0000000   0.00
```
