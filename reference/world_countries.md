# Natural Earth country polygons (fetched lazily, cached)

Country borders as an `sf` object from
[`rnaturalearth::ne_countries()`](https://docs.ropensci.org/rnaturalearth/reference/ne_countries.html),
fetched from rnaturalearth on first use and cached for the session. Used
as the default `countries` layer in
[`base_map()`](https://sbegueria.github.io/segmntr/reference/base_map.md)
and
[`boundary_layers()`](https://sbegueria.github.io/segmntr/reference/boundary_layers.md);
call it directly only if you want the polygons for other purposes.

## Usage

``` r
world_countries(scale = "medium")
```

## Arguments

- scale:

  Natural Earth scale: `'small'`, `'medium'` or `'large'`. `'medium'`
  (the default) requires the `rnaturalearthdata` package.

## Value

An `sf` object of country polygons.
