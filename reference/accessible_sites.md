# Example Accessible Sites Dataset

A dataset containing coordinates and metadata for 12 environmental
monitoring sites that remain accessible. These sites can be used as
spatial context when optimizing alternative site selection to maintain
good spatial coverage and avoid clustering.

## Usage

``` r
accessible_sites
```

## Format

A data frame with 12 rows and 6 variables:

- site_id:

  Character. Unique site identifier (e.g., "ACC_001")

- x:

  Numeric. X coordinate in projected coordinate system

- y:

  Numeric. Y coordinate in projected coordinate system

- ecosystem:

  Character. Ecosystem type ("forest", "grassland", "wetland")

- elevation:

  Numeric. Elevation in meters above sea level

- established:

  Date. Date when the site was originally established

- status:

  Character. Site status (all "accessible")

## Source

Simulated data based on typical environmental monitoring networks

## Details

This dataset represents the remaining accessible portion of a monitoring
network. When optimizing alternative sites, these accessible sites
should be considered to:

- Maintain good spatial distribution across the study area

- Avoid clustering of sites in accessible areas

- Ensure minimum distance requirements are met

- Preserve the overall sampling design integrity

## Examples

``` r
data(accessible_sites)
data(inaccessible_sites)

# Compare accessible vs inaccessible sites
plot(accessible_sites$x, accessible_sites$y, 
     col = "green", pch = 15, cex = 1.2,
     xlim = range(c(accessible_sites$x, inaccessible_sites$x)),
     ylim = range(c(accessible_sites$y, inaccessible_sites$y)),
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Monitoring Network Status")
points(inaccessible_sites$x, inaccessible_sites$y, 
       col = "red", pch = 16, cex = 1.2)
legend("topright", 
       legend = c("Accessible", "Inaccessible"),
       col = c("green", "red"), pch = c(15, 16))
```
