# A lon/lat (WGS84) SpatRaster template matching coordinate vectors.

The coordinates are cell centres on a regular grid. The limits of the
raster are the outer edges of the first and last cells (centres plus or
minus half a cell), so that each cell of the raster has the width and
height of the grid step. Rows of the raster run from north to south
whatever the order of `lats`, as in any `terra` raster.

## Usage

``` r
make_raster(lons, lats, res = NULL)
```

## Arguments

- lons, lats:

  Numeric vectors of cell-centre longitudes / latitudes, regularly
  spaced, in ascending or descending order.

- res:

  Grid step in degrees, one value or `c(lon step, lat step)`. Only
  needed for a dimension with a single cell, where the step cannot be
  derived from the coordinates.

## Value

A `terra` `SpatRaster` with the given geometry and CRS `EPSG:4326`.

## Examples

``` r
r <- make_raster(seq(-179.75, 179.75, by = 0.5), seq(89.75, -89.75, by = -0.5))
terra::res(r)                 # 0.5 0.5
#> [1] 0.5 0.5
as.vector(terra::ext(r))      # xmin -180, xmax 180, ymin -90, ymax 90
#> xmin xmax ymin ymax 
#> -180  180  -90   90 
```
