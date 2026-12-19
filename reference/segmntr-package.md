# segmntr: geophysical event catalogues from spar cubes

The geophysical workflow layer on top of the domain-agnostic `spar`
engine. `segmntr` reads gridded cubes from netCDF, and turns a segmented
`spar` label cube into an event catalogue with physically weighted
per-event metrics (maximum affected area, area-weighted space-time
volume, integrated severity), plus helpers for mapping events with
terra + ggplot2 and rnaturalearth boundaries.

## See also

Useful links:

- <https://github.com/sbegueria/segmntr>

- <https://sbegueria.github.io/segmntr/>

- Report bugs at <https://github.com/sbegueria/segmntr/issues>

## Author

**Maintainer**: Santiago Beguería <santiago.begueria@csic.es>

Authors:

- Borja Latorre
