# Package index

## Reading data

- [`read_cube()`](https://sbegueria.github.io/segmntr/reference/read_cube.md)
  : Read a netCDF cube with terra, in the orientation the segmntr
  pipeline needs.
- [`read_cube_nc()`](https://sbegueria.github.io/segmntr/reference/read_cube_nc.md)
  : ncdf4 reader with read_cube()'s orientation convention.
- [`nc_time_to_date()`](https://sbegueria.github.io/segmntr/reference/nc_time_to_date.md)
  : Convert a netCDF time dimension to Dates.

## Event catalogue

- [`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
  : Compute per-event metrics for a segmented catalogue.

## Spatial helpers

- [`make_raster()`](https://sbegueria.github.io/segmntr/reference/make_raster.md)
  : A lon/lat (WGS84) SpatRaster template matching coordinate vectors.

- [`cell_area()`](https://sbegueria.github.io/segmntr/reference/cell_area.md)
  : Per-cell area (km^2) as a SpatRaster matching x's geometry.

- [`total_area()`](https://sbegueria.github.io/segmntr/reference/total_area.md)
  :

  Total area (km^2) of the non-NA cells of a single-layer SpatRaster.
  Mirrors the old `sum(raster::area(x, na.rm=TRUE))`.

- [`cog()`](https://sbegueria.github.io/segmntr/reference/cog.md) :
  Value-weighted centre of gravity of a single-layer SpatRaster.
  Replacement for SDMTools::COGravity (spatial part): weights are
  \|value\|.

## Maps

- [`base_map()`](https://sbegueria.github.io/segmntr/reference/base_map.md)
  : Start a ggplot map of a SpatRaster with country + coastline
  overlays. The caller appends a scale_fill\_\*() and labs()/ggtitle().
  Boundaries are clipped to the raster's extent, so it works for both
  global and regional (single-event) maps.

- [`boundary_layers()`](https://sbegueria.github.io/segmntr/reference/boundary_layers.md)
  :

  Country + coastline overlay layers for a lon/lat ggplot (e.g. centroid
  maps). Returns a list of layers (two geom_sf + coord_sf) to add to a
  ggplot built on point data with `aes(lon, lat, ...)`;
  `inherit.aes=FALSE` keeps the point aesthetics from leaking into the
  boundary layers.

- [`world_countries()`](https://sbegueria.github.io/segmntr/reference/world_countries.md)
  : Natural Earth country polygons (fetched lazily, cached)

- [`world_coastline()`](https://sbegueria.github.io/segmntr/reference/world_coastline.md)
  : Natural Earth coastline (fetched lazily, cached)

## Benchmarking

- [`system_info()`](https://sbegueria.github.io/segmntr/reference/system_info.md)
  : Gather basic system / session details for benchmarking.
- [`benchmark_report()`](https://sbegueria.github.io/segmntr/reference/benchmark_report.md)
  : Print a benchmarking block: system details + total wall-clock time.

## Package

- [`segmntr`](https://sbegueria.github.io/segmntr/reference/segmntr-package.md)
  [`segmntr-package`](https://sbegueria.github.io/segmntr/reference/segmntr-package.md)
  : segmntr: geophysical event catalogues from spar cubes
