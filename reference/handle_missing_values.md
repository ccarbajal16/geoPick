# Handle missing values in environmental data

Handle missing values in environmental data

## Usage

``` r
handle_missing_values(data, method = "pairwise", categorical_vars = NULL)
```

## Arguments

- data:

  Data frame with potential missing values

- method:

  Missing value handling method ("pairwise", "listwise", "mean",
  "median")

- categorical_vars:

  Names of categorical variables

## Value

Data frame with missing values handled

## Examples

``` r
env <- data.frame(temp = c(15, NA, 17), precip = c(790, 820, NA))
handle_missing_values(env, method = "mean")
#>   temp precip
#> 1   15    790
#> 2   16    820
#> 3   17    805
```
