# Create Example Accessible Sites Dataset

Creates a dataset of environmental monitoring sites that remain
accessible. These can be used as spatial context in optimization.

## Usage

``` r
create_accessible_sites_data()
```

## Value

A data frame with 12 accessible sites

## Examples

``` r
# Create the dataset
sites <- create_accessible_sites_data()
head(sites)
#>   site_id   x   y ecosystem elevation established     status
#> 1 ACC_001 120 150    forest       420  2008-05-15 accessible
#> 2 ACC_002 200 250    forest       480  2008-06-20 accessible
#> 3 ACC_003 280 350 grassland       320  2009-03-10 accessible
#> 4 ACC_004 360 450 grassland       380  2009-04-25 accessible
#> 5 ACC_005 440 350 grassland       340  2010-07-08 accessible
#> 6 ACC_006 520 250    forest       290  2010-08-15 accessible
```
