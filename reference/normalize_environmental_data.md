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
