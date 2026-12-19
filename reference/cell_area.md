# Per-cell area (km^2) as a SpatRaster matching x's geometry.

Per-cell area (km^2) as a SpatRaster matching x's geometry.

## Usage

``` r
cell_area(x, unit = "km")
```

## Arguments

- x:

  A `SpatRaster`.

- unit:

  Area unit passed to
  [`terra::cellSize()`](https://rspatial.github.io/terra/reference/cellSize.html)
  (default `'km'`).

## Value

A single-layer `SpatRaster` of cell areas.
