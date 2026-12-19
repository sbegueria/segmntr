# Start a ggplot map of a SpatRaster with country + coastline overlays. The caller appends a scale_fill\_\*() and labs()/ggtitle(). Boundaries are clipped to the raster's extent, so it works for both global and regional (single-event) maps.

Start a ggplot map of a SpatRaster with country + coastline overlays.
The caller appends a scale_fill\_\*() and labs()/ggtitle(). Boundaries
are clipped to the raster's extent, so it works for both global and
regional (single-event) maps.

## Usage

``` r
base_map(rst, countries = world_countries(), coast = world_coastline())
```

## Arguments

- rst:

  A SpatRaster (one or more layers; facet multi-layer in the caller).

- countries, coast:

  `sf` overlays (default the cached rnaturalearth layers).

## Value

A `ggplot` object.
