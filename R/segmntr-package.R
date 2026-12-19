#' segmntr: geophysical event catalogues from spar cubes
#'
#' The geophysical workflow layer on top of the domain-agnostic `spar` engine.
#' `segmntr` reads gridded cubes from netCDF, and turns a segmented `spar` label
#' cube into an event catalogue with physically weighted per-event metrics
#' (maximum affected area, area-weighted space-time volume, integrated severity),
#' plus helpers for mapping events with terra + ggplot2 and rnaturalearth
#' boundaries.
#'
#' @importFrom ggplot2 ggplot geom_sf coord_sf theme_void
#' @keywords internal
"_PACKAGE"
