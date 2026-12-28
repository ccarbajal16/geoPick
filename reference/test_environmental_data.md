# Test Environmental Data

A simplified environmental dataset with 3 variables on a 50x50 grid,
designed for quick testing and examples. This dataset provides faster
processing times while still demonstrating package functionality.

## Usage

``` r
test_environmental_data
```

## Format

A list with 5 components:

- temperature:

  Numeric vector. Temperature values (simplified)

- precipitation:

  Numeric vector. Precipitation values (simplified)

- elevation:

  Numeric vector. Elevation values (simplified)

- x:

  Numeric vector. X coordinates of grid points

- y:

  Numeric vector. Y coordinates of grid points

## Source

Simplified version of the main environmental_data

## Details

This simplified dataset is ideal for:

- Quick function testing

- Learning examples in vignettes

- Performance benchmarking

- Debugging and development

The reduced complexity (3 variables, 2500 grid points) allows for fast
processing while still demonstrating all package capabilities.

## Examples

``` r
data(test_environmental_data)

# Check data structure
str(test_environmental_data)
#> List of 5
#>  $ temperature  : num [1:2500] 16.2 15.2 11.7 14 13.5 ...
#>  $ precipitation: num [1:2500] 777 817 863 774 768 ...
#>  $ elevation    : num [1:2500] 171.2 459.9 55.8 443.4 352 ...
#>  $ x            : num [1:2500] 50 60.2 70.4 80.6 90.8 ...
#>  $ y            : num [1:2500] 50 50 50 50 50 50 50 50 50 50 ...

# Quick visualization
plot(test_environmental_data$x, test_environmental_data$y,
     col = cut(test_environmental_data$temperature, 5),
     pch = ".", main = "Temperature Distribution")
```
