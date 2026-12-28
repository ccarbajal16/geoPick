# Create Test Sites Dataset

Creates a small subset of 5 inaccessible sites for quick testing and
examples.

## Usage

``` r
create_test_sites_data()
```

## Value

A data frame with 5 test sites

## Examples

``` r
# Create test sites
test_sites <- create_test_sites_data()
print(test_sites)
#>    site_id   x   y ecosystem elevation established priority reason_inaccessible
#> 1  TEST_01 150 200    forest       450  2010-05-15     high    landowner_denial
#> 5  TEST_02 280 260    forest       560  2012-07-08   medium        road_closure
#> 9  TEST_03 400 300 grassland       280  2011-04-20   medium     land_use_change
#> 13 TEST_04 470 460 grassland       340  2013-06-10   medium     land_use_change
#> 16 TEST_05 150 480   wetland       200  2011-09-20     high access_restrictions
```
