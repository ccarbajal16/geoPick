# Create Example Inaccessible Sites Dataset

Creates a realistic dataset of environmental monitoring sites that have
become inaccessible for various reasons. This function generates the
inaccessible_sites dataset used in examples and vignettes.

## Usage

``` r
create_inaccessible_sites_data()
```

## Value

A data frame with 18 inaccessible sites across 3 ecosystem types

## Examples

``` r
# Create the dataset
sites <- create_inaccessible_sites_data()
head(sites)
#>   site_id   x   y ecosystem elevation established priority reason_inaccessible
#> 1 FOR_001 150 200    forest       450  2010-05-15     high    landowner_denial
#> 2 FOR_002 180 240    forest       520  2010-06-20     high        road_closure
#> 3 FOR_003 220 180    forest       380  2011-03-10   medium     safety_concerns
#> 4 FOR_004 250 220    forest       490  2011-04-25     high    landowner_denial
#> 5 FOR_005 280 260    forest       560  2012-07-08   medium        road_closure
#> 6 FOR_006 320 200    forest       420  2012-08-15     high     safety_concerns

# View by ecosystem
table(sites$ecosystem)
#> 
#>    forest grassland   wetland 
#>         8         6         4 
```
