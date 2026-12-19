# Country + coastline overlay layers for a lon/lat ggplot (e.g. centroid maps). Returns a list of layers (two geom_sf + coord_sf) to add to a ggplot built on point data with `aes(lon, lat, ...)`; `inherit.aes=FALSE` keeps the point aesthetics from leaking into the boundary layers.

Country + coastline overlay layers for a lon/lat ggplot (e.g. centroid
maps). Returns a list of layers (two geom_sf + coord_sf) to add to a
ggplot built on point data with `aes(lon, lat, ...)`;
`inherit.aes=FALSE` keeps the point aesthetics from leaking into the
boundary layers.

## Usage

``` r
boundary_layers(
  countries = world_countries(),
  coast = world_coastline(),
  xlim = NULL,
  ylim = NULL
)
```

## Arguments

- countries, coast:

  `sf` overlays (default the cached rnaturalearth layers).

- xlim, ylim:

  Optional plot limits (lon/lat degrees).

## Value

A list of ggplot2 layers.
