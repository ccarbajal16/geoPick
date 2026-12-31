# Create site data object

Create site data object

## Usage

``` r
create_site_data(coordinates, environmental_values, metadata = list())
```

## Arguments

- coordinates:

  Data frame with x, y coordinates

- environmental_values:

  Data frame with environmental variable values

- metadata:

  List with additional metadata (crs, buffer_distance, etc.)

## Value

site_data object

## Examples

``` r
create_site_data(
  coordinates = data.frame(x = c(100, 200), y = c(150, 250)),
  environmental_values = data.frame(temp = c(15, 18), precip = c(790, 820))
)
#> Site Data Object
#> ================
#> Number of sites: 2 
#> Environmental variables: 2 
#> Variable names: temp, precip 
```
