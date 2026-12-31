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

## Examples

``` r
candidates <- data.frame(temp = c(15.2, 16.1, 14.8),
                         soil = c("clay", "sand", "clay"))
compute_gower_distance(data.frame(temp = 15, soil = "clay"), candidates,
                       categorical_vars = "soil")
#> [1] 0.07692308 0.92307692 0.07692308
```
