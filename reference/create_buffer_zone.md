# Create a buffer polygon around site coordinates

Create a buffer polygon around site coordinates

## Usage

``` r
create_buffer_zone(site_coords, buffer_distance, crs)
```

## Arguments

- site_coords:

  Numeric vector of length 2 representing x and y

- buffer_distance:

  Buffer radius in map units

- crs:

  Coordinate reference system for the buffer geometry

## Value

SpatVector polygon of the buffer area
