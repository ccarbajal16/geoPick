# Calculate Gower distance for mixed data types

Calculate Gower distance for mixed data types

## Usage

``` r
compute_gower_distance(
  target_values,
  candidate_values,
  categorical_vars = NULL,
  weights = NULL
)
```

## Arguments

- target_values:

  Target environmental values (named vector or data.frame row)

- candidate_values:

  Candidate environmental values (matrix or data.frame)

- categorical_vars:

  Names of categorical variables

- weights:

  Optional nonnegative variable weights.

## Value

Numeric vector of Gower distances
