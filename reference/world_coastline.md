# Natural Earth coastline (fetched lazily, cached)

Coastlines as an `sf` object from
[`rnaturalearth::ne_coastline()`](https://docs.ropensci.org/rnaturalearth/reference/ne_coastline.html).
See
[`world_countries()`](https://sbegueria.github.io/segmntr/reference/world_countries.md)
for the caching behaviour.

## Usage

``` r
world_coastline(scale = "medium")
```

## Arguments

- scale:

  Natural Earth scale (`'small'`, `'medium'`, `'large'`).

## Value

An `sf` object of coastlines.
