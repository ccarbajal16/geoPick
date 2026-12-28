# Example Inaccessible Sites Dataset

A dataset containing coordinates and metadata for 18 environmental
monitoring sites that have become inaccessible due to various reasons.
This dataset represents a realistic scenario where established
monitoring sites can no longer be accessed and alternative locations
need to be found.

## Usage

``` r
inaccessible_sites
```

## Format

A data frame with 18 rows and 7 variables:

- site_id:

  Character. Unique site identifier (e.g., "FOR_001", "GRA_001")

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

- priority:

  Character. Site priority level ("high", "medium", "low")

- reason_inaccessible:

  Character. Reason why site became inaccessible

## Source

Simulated data based on typical environmental monitoring networks

## Details

The dataset includes sites from three different ecosystem types:

- **Forest sites** (8 sites): Located in forested areas with higher
  elevations

- **Grassland sites** (6 sites): Located in grassland ecosystems at
  moderate elevations

- **Wetland sites** (4 sites): Located in wetland areas at lower
  elevations

Common reasons for inaccessibility include landowner denial, road
closures, safety concerns, budget cuts, land use changes, flooding, and
access restrictions. This reflects real-world challenges in
environmental monitoring programs.

## Examples

``` r
data(inaccessible_sites)

# View the dataset structure
str(inaccessible_sites)
#> 'data.frame':    18 obs. of  8 variables:
#>  $ site_id            : chr  "FOR_001" "FOR_002" "FOR_003" "FOR_004" ...
#>  $ x                  : num  150 180 220 250 280 320 350 380 400 450 ...
#>  $ y                  : num  200 240 180 220 260 200 240 180 300 340 ...
#>  $ ecosystem          : chr  "forest" "forest" "forest" "forest" ...
#>  $ elevation          : num  450 520 380 490 560 420 510 390 280 320 ...
#>  $ established        : Date, format: "2010-05-15" "2010-06-20" ...
#>  $ priority           : chr  "high" "high" "medium" "high" ...
#>  $ reason_inaccessible: chr  "landowner_denial" "road_closure" "safety_concerns" "landowner_denial" ...

# Summary by ecosystem type
table(inaccessible_sites$ecosystem)
#> 
#>    forest grassland   wetland 
#>         8         6         4 

# Sites by priority level
table(inaccessible_sites$priority)
#> 
#>   high    low medium 
#>      9      2      7 

# Plot site locations
plot(inaccessible_sites$x, inaccessible_sites$y, 
     col = as.factor(inaccessible_sites$ecosystem),
     pch = 16, cex = 1.2,
     xlab = "X Coordinate", ylab = "Y Coordinate",
     main = "Inaccessible Sites by Ecosystem")
legend("topright", legend = unique(inaccessible_sites$ecosystem),
       col = 1:3, pch = 16)
```
