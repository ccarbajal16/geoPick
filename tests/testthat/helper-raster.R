example_raster <- function() {
  r <- terra::rast(
    nrows = 20, ncols = 20, xmin = 0, xmax = 400, ymin = 0, ymax = 400,
    crs = "EPSG:32618"
  )
  terra::setValues(r, seq_len(terra::ncell(r)))
}
