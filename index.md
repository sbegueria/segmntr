# segmntr

`segmntr` builds catalogues of space-time events from gridded
geophysical fields. An event is a connected set of cells in longitude,
latitude and time in which an index is beyond a threshold, for example a
drought index below −1.28. The package is the geophysical layer on top
of [`spar`](https://github.com/sbegueria/spar), which stores the cube as
a sparse array and does the thresholding, the morphological cleaning and
the labelling.

`segmntr` adds:

- readers that return a netCDF cube in a fixed orientation (longitude,
  latitude north first, time), with the coordinates and the dates
  ([`read_cube()`](https://sbegueria.github.io/segmntr/reference/read_cube.md),
  [`read_cube_nc()`](https://sbegueria.github.io/segmntr/reference/read_cube_nc.md));
- the properties of each event, with cell areas computed on the
  ellipsoid
  ([`event_metrics()`](https://sbegueria.github.io/segmntr/reference/event_metrics.md)):
  duration, area (the largest extent reached in one time step),
  space-time volume (the extent summed over time), integrated severity
  (the deficit below the threshold, multiplied by cell area and summed),
  and the magnitude, defined as the base-10 logarithm of the area in
  km²;
- helpers for maps with `terra`, `ggplot2` and Natural Earth boundaries
  ([`base_map()`](https://sbegueria.github.io/segmntr/reference/base_map.md),
  [`boundary_layers()`](https://sbegueria.github.io/segmntr/reference/boundary_layers.md)),
  and per-event diagnostics
  ([`cog()`](https://sbegueria.github.io/segmntr/reference/cog.md),
  [`total_area()`](https://sbegueria.github.io/segmntr/reference/total_area.md)).

## Installation

`segmntr` depends on `spar`, which is not on CRAN and contains C++ code.

``` r

# install.packages("remotes")
remotes::install_github("sbegueria/spar")
remotes::install_github("sbegueria/segmntr")
```

## Example

``` r

library(spar)
library(segmntr)

# A small synthetic index on a 0.5-degree grid: 40 x 30 cells, 24 months
set.seed(1)
lons <- seq(-9.75, 9.75, by = 0.5)
lats <- seq(49.75, 35.25, by = -0.5)            # north first
tmes <- seq(as.Date("2001-01-01"), by = "month", length.out = 24)
idx  <- array(rnorm(40 * 30 * 24, sd = 0.6), c(40, 30, 24))
for (t in 1:24)                                 # one anomaly that grows and decays
  idx[, , t] <- idx[, , t] - 3 * exp(-(t - 12)^2 / 18) *
    outer(exp(-((1:40) - 20)^2 / 60), exp(-((1:30) - 15)^2 / 60))

thres <- -1.28
x <- spar(idx * 1000)                # spar stores integers: scale first
spar.thres(x, thres * 1000)          # flag cells at or below the threshold
open(x); close(x)                    # clean the flagged set
seg <- segment(x)                    # label the events; x now holds the ids

rst <- make_raster(lons, lats)
events <- event_metrics(seg, x, idx, rst, thres, lons, lats, tmes)
head(events[, c("id", "tme_min", "tme_max", "z_ext", "area", "stvol", "severity", "magnitude")])
```

`z_ext` is the duration in time steps, `area` is in km², `stvol` in km²
× time steps, and `severity` in index units × km² × time steps.

## Documentation

- Two vignettes: the workflow on a regional crop
  ([`vignette("segmntr", package = "segmntr")`](https://sbegueria.github.io/segmntr/articles/segmntr.md))
  and the report of a single event (`"single_event"`). The introduction
  to the underlying array on synthetic data is the vignette of the
  `spar` package.
- Articles on the definition of an event, the event properties and the
  workflow are in `vignettes/articles/` and are built into the package
  website with
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

## Known limitations

See `NEWS.md` for the known issues of this version. Coordinates passed
to
[`make_raster()`](https://sbegueria.github.io/segmntr/reference/make_raster.md)
are cell centres on a regular grid.

## Citation

If you use `segmntr`, please cite it as:

> Beguería, S. and Latorre, B. (2026). *segmntr: Geophysical Event
> Catalogues from Segmented spar Cubes*. R package version 0.2.0.
> <https://doi.org/10.5281/zenodo.25402123>

The DOI resolves to the latest archived version, and each release has
its own DOI on the Zenodo record. The same citation is available in R
with `citation("segmntr")`, with a BibTeX entry, and in machine-readable
form in
[`CITATION.cff`](https://sbegueria.github.io/segmntr/CITATION.cff).

## Use of AI tools

AI coding assistants were used to help write documentation and tests and
to review the code. The authors reviewed all the work and are
responsible for it.

## Licence

GPL-3. See `LICENSE.md`.
