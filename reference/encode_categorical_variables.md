# Encode categorical variables for distance calculations

Encode categorical variables for distance calculations

## Usage

``` r
encode_categorical_variables(data, categorical_vars, method = "dummy")
```

## Arguments

- data:

  Data frame containing categorical variables

- categorical_vars:

  Names of categorical variables to encode

- method:

  Encoding method ("dummy", "ordinal", "target")

## Value

Data frame with encoded categorical variables

## Examples

``` r
env <- data.frame(temp = 15:17, soil = c("clay", "sand", "clay"))
encode_categorical_variables(env, "soil")
#>   temp soil_clay soil_sand
#> 1   15         1         0
#> 2   16         0         1
#> 3   17         1         0
```
