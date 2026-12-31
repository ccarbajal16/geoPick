# Create synthetic raster data for testing

Create synthetic raster data for testing

## Usage

``` r
create_synthetic_raster(extent, n_layers)
```

## Arguments

- extent:

  Synthetic extent in metres (xmin, xmax, ymin, ymax).

- n_layers:

  Number of layers

## Value

A synthetic SpatRaster in EPSG:3857 with metre coordinates.

## Examples

``` r
create_synthetic_raster(c(0, 1000, 0, 1000), n_layers = 2)
#> class       : SpatRaster
#> size        : 100, 100, 2  (nrow, ncol, nlyr)
#> resolution  : 10, 10  (x, y)
#> extent      : 0, 1000, 0, 1000  (xmin, xmax, ymin, ymax)
#> coord. ref. : WGS 84 / Pseudo-Mercator (EPSG:3857)
#> source(s)   : memory
#> names       :  layer_1, layer_2
#> min values  : 0.000082, 0.00004
#> max values  : 0.999972,       1
```
