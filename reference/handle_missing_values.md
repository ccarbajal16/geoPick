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
