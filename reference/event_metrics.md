# Compute per-event metrics for a segmented catalogue.

For each event it accumulates, over the event's bounding box and time
span: area max affected area (km2) -\> magnitude = log10(area) meanarea
mean affected area (km2) stvol area-weighted space-time volume (km2 \*
steps) -\> m_stvol severity area-weighted excess below threshold,
integrated -\> m_severity plus inclusive extents, real dates and
centroid lon/lat. Working on each event's bounding box (not the whole
grid) keeps it fast on large cubes.

## Usage

``` r
event_metrics(seg, drought, spei, rst, thres, lons, lats, tmes)
```

## Arguments

- seg:

  data.frame from segment() (id, size, x/y/z_min, x/y/z_max,
  x/y/z_centroid).

- drought:

  spar label cube (event ids).

- spei:

  index array (lon, lat, time), same orientation as `drought`.

- rst:

  SpatRaster template, make_raster(lons, lats). Only its cell areas are
  used.

- thres:

  threshold value (index units).

- lons, lats, tmes:

  coordinate / date vectors.

## Value

`seg` with the metric columns added, sorted by magnitude (desc).
