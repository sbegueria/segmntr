# ncdf4 reader with read_cube()'s orientation convention.

For netCDF files that terra/GDAL cannot open (e.g. the SEDI.nc HDF-chunk
issue). Returns the cube as (lon, lat-DESCENDING, time), matching
read_cube(), so downstream code (segmentation, mapping) is
orientation-consistent across the two read paths. `ncvar_get` returns
axes in the file's storage order, which may be (lon,lat,..) or
(lat,lon,..); only the first two are transposed when needed. Dates are
parsed from the file's time axis.

## Usage

``` r
read_cube_nc(file, lon = "lon", lat = "lat", time = "time", layers = NULL)
```

## Arguments

- file:

  Path to the netCDF file.

- lon, lat, time:

  Names of the dimensions in the file.

- layers:

  Optional integer vector of time layers to keep (default all).

## Value

list(cube, lons, lats, tmes).
