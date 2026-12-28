# Example Environmental Data

A dataset containing environmental variables across a 120x120 grid
covering the study area. This dataset includes both continuous and
categorical environmental variables commonly used in ecological site
selection and environmental similarity assessments.

## Usage

``` r
environmental_data
```

## Format

A list with 8 components:

- temperature:

  Numeric vector. Mean annual temperature in degrees Celsius

- precipitation:

  Numeric vector. Annual precipitation in millimeters

- elevation:

  Numeric vector. Elevation in meters above sea level

- slope:

  Numeric vector. Slope in degrees

- soil_ph:

  Numeric vector. Soil pH (0-14 scale)

- landcover:

  Factor. Land cover type ("wetland", "grassland", "forest")

- x:

  Numeric vector. X coordinates of grid points

- y:

  Numeric vector. Y coordinates of grid points

## Source

Simulated data with realistic spatial autocorrelation patterns

## Details

The environmental data represents realistic spatial patterns:

- **Temperature**: Shows latitudinal gradients and elevation effects

- **Precipitation**: Varies with topography and geographic position

- **Elevation**: Realistic topographic variation across the landscape

- **Slope**: Derived from elevation patterns, flatter in low areas

- **Soil pH**: Correlated with elevation and ecosystem type

- **Land cover**: Categorical variable based on elevation and moisture

This dataset can be used with the Gower distance method to handle the
mixed continuous and categorical variables appropriately.

## Examples

``` r
data(environmental_data)

# Check data structure
str(environmental_data)
#> List of 8
#>  $ temperature  : num [1:14400] 10.48 10.66 9.44 8.92 10.51 ...
#>  $ precipitation: num [1:14400] 803 750 689 871 829 ...
#>  $ elevation    : num [1:14400] 194 214 257 227 264 ...
#>  $ slope        : num [1:14400] 3.67 6.11 8.88 3.67 9.17 ...
#>  $ soil_ph      : num [1:14400] 6.1 6.51 6.25 5.96 6.13 ...
#>  $ landcover    : Factor w/ 3 levels "wetland","grassland",..: 1 1 2 2 2 2 2 2 3 2 ...
#>  $ x            : num [1:14400] 0 5.04 10.08 15.13 20.17 ...
#>  $ y            : num [1:14400] 0 0 0 0 0 0 0 0 0 0 ...

# Summary statistics for continuous variables
summary(environmental_data$temperature)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   2.936  11.050  12.843  12.633  14.349  19.624 
summary(environmental_data$precipitation)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   622.5   837.1   890.2   890.0   942.3  1163.3 
summary(environmental_data$elevation)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>  -96.03  145.98  216.04  216.47  296.57  501.26 

# Land cover distribution
table(environmental_data$landcover)
#> 
#>   wetland grassland    forest 
#>      7163      4924      2313 

# Create a simple visualization
plot(environmental_data$x, environmental_data$y, 
     col = environmental_data$landcover, pch = ".",
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Land Cover Distribution")
legend("topright", legend = levels(environmental_data$landcover),
       col = 1:3, pch = 16)
```
