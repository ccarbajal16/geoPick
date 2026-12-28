# Process a single inaccessible site with full optimization pipeline

Process a single inaccessible site with full optimization pipeline

## Usage

``` r
process_single_site_optimized(
  site_coords,
  site_id,
  raster_data,
  config,
  buffer_distance,
  existing_sites = NULL
)
```

## Arguments

- site_coords:

  Coordinates of the inaccessible site

- site_id:

  Unique identifier for the site

- raster_data:

  Environmental raster data

- config:

  Optimization configuration

- buffer_distance:

  Buffer distance for candidate extraction

- existing_sites:

  Existing accessible sites (optional)

## Value

List with optimization results for the site
