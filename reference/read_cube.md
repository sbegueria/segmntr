# Read a netCDF cube with terra, in the orientation the segmntr pipeline needs.

terra reads a SpatRaster with rows running north-\>south and time as
layers. We return a base array `cube` with dims (lon, lat, time) where
**lat is DESCENDING (north first)**, i.e. matching terra's native row
order. With this convention, filling a `make_raster(lons, lats)`
template via `values(rst) <- as.vector(cube[,,t])` reproduces the map
without flipping (verify once on a known slice). Coordinates are
returned in the same order: `lons` ascending, `lats` descending, `tmes`
as Dates parsed from the file.

## Usage

``` r
read_cube(file, layers = NULL)
```

## Arguments

- file:

  Path to a netCDF readable by terra/GDAL.

- layers:

  Optional integer vector of time layers to read (default all).

## Value

list(r, cube, lons, lats, tmes).
