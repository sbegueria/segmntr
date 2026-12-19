# Total area (km^2) of the non-NA cells of a single-layer SpatRaster. Mirrors the old `sum(raster::area(x, na.rm=TRUE))`.

Total area (km^2) of the non-NA cells of a single-layer SpatRaster.
Mirrors the old `sum(raster::area(x, na.rm=TRUE))`.

## Usage

``` r
total_area(x, unit = "km")
```

## Arguments

- x:

  A single-layer `SpatRaster`.

- unit:

  Area unit (default `'km'`).

## Value

A single numeric total area.
