# Changelog

## segmntr 0.2.0

First release. The previous public state of this repository was an empty
placeholder.

### New

- [`read_cube()`](https://sbegueria.github.io/segmntr/reference/read_cube.md)
  (terra) and
  [`read_cube_nc()`](https://sbegueria.github.io/segmntr/reference/read_cube_nc.md)
  (ncdf4) read a netCDF cube and return it as (longitude, latitude north
  first, time), with coordinates and dates.
- [`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
  turns the table returned by
  [`spar::segment()`](https://sbegueria.github.io/spar/reference/segment.html)
  into an event catalogue: duration, area, mean area, space-time volume,
  integrated severity, dates, centroid coordinates, and the magnitudes
  `magnitude = log10(area)`, `m_stvol` and `m_severity`.
- Spatial helpers:
  [`make_raster()`](https://sbegueria.github.io/segmntr/reference/make_raster.md),
  [`cell_area()`](https://sbegueria.github.io/segmntr/reference/cell_area.md),
  [`total_area()`](https://sbegueria.github.io/segmntr/reference/total_area.md),
  [`cog()`](https://sbegueria.github.io/segmntr/reference/cog.md).
- Map helpers with Natural Earth boundaries:
  [`base_map()`](https://sbegueria.github.io/segmntr/reference/base_map.md),
  [`boundary_layers()`](https://sbegueria.github.io/segmntr/reference/boundary_layers.md),
  [`world_countries()`](https://sbegueria.github.io/segmntr/reference/world_countries.md),
  [`world_coastline()`](https://sbegueria.github.io/segmntr/reference/world_coastline.md).
- [`system_info()`](https://sbegueria.github.io/segmntr/reference/system_info.md)
  and
  [`benchmark_report()`](https://sbegueria.github.io/segmntr/reference/benchmark_report.md)
  for timing runs.
- Two vignettes, `segmntr` (the workflow on a regional crop, formerly
  `02_workflow`) and `single_event`. R does not accept vignette names
  that start with a digit, and the previous names (`01_spar_intro`, …)
  were dropped from the built package. The introduction on synthetic
  data moved to the `spar` package as its vignette. The previous
  vignette on the event catalogue was removed and will return as a
  website article. The data bundled with the vignettes are a regional
  crop of the index and one event, both from the index computed with the
  SPEIbase code version 2.13.1.
- A test suite. The event properties are checked against a synthetic
  cube whose events are known by construction.

### Notes

- Requires `spar` 0.2.0 or later. In that version the morphological
  operators treat missing cells as neutral, so that the opening does not
  erode events along coastlines.

### Bug fixes

- [`make_raster()`](https://sbegueria.github.io/segmntr/reference/make_raster.md)
  used the first and last cell centres as the limits of the raster, so
  that the cells were narrower than the grid step. On a global 0.5° grid
  the cell areas were 0.42% too small at the equator and the total area
  0.14% too small. On a small regional grid the error was much larger
  (21% for a grid of 10 × 8 cells). The limits are now the outer cell
  edges. The areas, volumes and severities returned by
  [`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
  change accordingly. A new argument `res` gives the grid step for a
  dimension with a single cell, and coordinates that are not regularly
  spaced are an error.
- [`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
  assumed latitudes in descending order, as returned by
  [`read_cube()`](https://sbegueria.github.io/segmntr/reference/read_cube.md)
  and
  [`read_cube_nc()`](https://sbegueria.github.io/segmntr/reference/read_cube_nc.md).
  With ascending latitudes each cell received the area of its mirror
  latitude. Both orders are now handled.

### Known issues

- The centroid columns (`x_centroid`, `lon`, `tme_centroid`, …) are the
  mean cell index truncated to a whole cell, as returned by
  [`spar::segment()`](https://sbegueria.github.io/spar/reference/segment.html).
  They are used as indices, so they are left as they are.
- `spar` is listed in `Depends` and its methods are not imported in the
  namespace, so `segmntr` has to be attached with
  [`library(segmntr)`](https://github.com/sbegueria/segmntr) for
  [`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)
  to work.
- `sf` and `rnaturalearthdata` are listed in `Imports` but are only
  needed at run time by the map helpers.
