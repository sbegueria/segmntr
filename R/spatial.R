# spatial.R
# -----------------------------------------------------------------------------
# Spatial helpers for segmntr: sf + terra + tidyterra + ggplot2, with country /
# coastline boundaries fetched from rnaturalearth (no local shapefiles needed).
# -----------------------------------------------------------------------------

# Session cache for the rnaturalearth layers, so maps do not refetch.
.segmntr_cache <- new.env(parent = emptyenv())

#' Natural Earth country polygons (fetched lazily, cached)
#'
#' Country borders as an `sf` object from [rnaturalearth::ne_countries()],
#' fetched from rnaturalearth on first use and cached for the session. Used as the
#' default `countries` layer in [base_map()] and [boundary_layers()]; call it
#' directly only if you want the polygons for other purposes.
#'
#' @param scale Natural Earth scale: `'small'`, `'medium'` or `'large'`. `'medium'`
#'   (the default) requires the `rnaturalearthdata` package.
#' @return An `sf` object of country polygons.
#' @export
world_countries <- function(scale = 'medium') {
  key <- paste0('countries_', scale)
  if (is.null(.segmntr_cache[[key]]))
    .segmntr_cache[[key]] <- rnaturalearth::ne_countries(scale = scale, returnclass = 'sf')
  .segmntr_cache[[key]]
}

#' Natural Earth coastline (fetched lazily, cached)
#'
#' Coastlines as an `sf` object from [rnaturalearth::ne_coastline()]. See
#' [world_countries()] for the caching behaviour.
#'
#' @param scale Natural Earth scale (`'small'`, `'medium'`, `'large'`).
#' @return An `sf` object of coastlines.
#' @export
world_coastline <- function(scale = 'medium') {
  key <- paste0('coastline_', scale)
  if (is.null(.segmntr_cache[[key]]))
    .segmntr_cache[[key]] <- rnaturalearth::ne_coastline(scale = scale, returnclass = 'sf')
  .segmntr_cache[[key]]
}

#' A lon/lat (WGS84) SpatRaster template matching coordinate vectors.
#'
#' The coordinates are cell centres on a regular grid. The limits of the raster
#' are the outer edges of the first and last cells (centres plus or minus half
#' a cell), so that each cell of the raster has the width and height of the
#' grid step. Rows of the raster run from north to south whatever the order of
#' `lats`, as in any `terra` raster.
#'
#' @param lons,lats Numeric vectors of cell-centre longitudes / latitudes,
#'   regularly spaced, in ascending or descending order.
#' @param res Grid step in degrees, one value or `c(lon step, lat step)`. Only
#'   needed for a dimension with a single cell, where the step cannot be
#'   derived from the coordinates.
#' @return A `terra` `SpatRaster` with the given geometry and CRS `EPSG:4326`.
#' @examples
#' r <- make_raster(seq(-179.75, 179.75, by = 0.5), seq(89.75, -89.75, by = -0.5))
#' terra::res(r)                 # 0.5 0.5
#' as.vector(terra::ext(r))      # xmin -180, xmax 180, ymin -90, ymax 90
#' @export
make_raster <- function(lons, lats, res = NULL) {
  if (!is.null(res)) res <- rep_len(as.numeric(res), 2)
  step <- function(v, r, what) {
    if (!is.numeric(v) || !length(v) || anyNA(v)) stop(what, ' must be a numeric vector without missing values')
    if (length(v) == 1) {
      if (is.null(r) || !is.finite(r) || r <= 0)
        stop('a single ', what, ' value needs the grid step: use the argument res')
      return(r)
    }
    d <- diff(v); s <- (v[length(v)] - v[1]) / (length(v) - 1)
    if (s == 0 || any(abs(d - s) > 1e-6 * max(abs(s), 1e-12) + 1e-9))
      stop(what, ' must be regularly spaced')
    abs(s)
  }
  dx <- step(lons, res[1], 'lons'); dy <- step(lats, res[2], 'lats')
  terra::rast(nrows=length(lats), ncols=length(lons),
              xmin=min(lons) - dx/2, xmax=max(lons) + dx/2,
              ymin=min(lats) - dy/2, ymax=max(lats) + dy/2,
              crs='EPSG:4326')
}

#' Read a netCDF cube with terra, in the orientation the segmntr pipeline needs.
#'
#' terra reads a SpatRaster with rows running north->south and time as layers.
#' We return a base array `cube` with dims (lon, lat, time) where **lat is
#' DESCENDING (north first)**, i.e. matching terra's native row order. With this
#' convention, filling a `make_raster(lons, lats)` template via
#' `values(rst) <- as.vector(cube[,,t])` reproduces the map without flipping
#' (verify once on a known slice). Coordinates are returned in the same order:
#' `lons` ascending, `lats` descending, `tmes` as Dates parsed from the file.
#'
#' @param file Path to a netCDF readable by terra/GDAL.
#' @param layers Optional integer vector of time layers to read (default all).
#' @return list(r, cube, lons, lats, tmes).
#' @export
read_cube <- function(file, layers=NULL) {
  r <- terra::rast(file)
  if (!is.null(layers)) r <- r[[layers]]
  lons <- terra::xFromCol(r, seq_len(terra::ncol(r)))   # ascending
  lats <- terra::yFromRow(r, seq_len(terra::nrow(r)))   # descending (north first)
  tmes <- as.Date(terra::time(r))                        # from the file's time axis
  cube <- aperm(terra::as.array(r), c(2, 1, 3))          # (lat,lon,time)->(lon,lat,time)
  list(r=r, cube=cube, lons=lons, lats=lats, tmes=tmes)
}

#' Convert a netCDF time dimension to Dates.
#'
#' Parses a CF-style "<unit> since <origin>" string (months / days / hours) and
#' returns the dates for the dimension's values.
#' @param td A netCDF dimension object (e.g. `nc$dim$time`).
#' @return A vector of `Date`s.
#' @export
nc_time_to_date <- function(td) {
  parts <- strsplit(tolower(td$units), ' since ')[[1]]
  unit  <- trimws(parts[1])
  org   <- strsplit(trimws(parts[2]), '[ t]')[[1]][1]      # date part only
  np    <- length(strsplit(org, '-')[[1]])
  org   <- as.Date(paste0(org, c('-01-01', '-01', '')[np]))  # pad to YYYY-MM-DD
  v <- td$vals
  if (grepl('month', unit)) seq(org, by='month', length.out=max(v) + 1)[v + 1]
  else if (grepl('day', unit))  org + v
  else if (grepl('hour', unit)) as.Date(as.POSIXct(org, tz='UTC') + v * 3600)
  else org + v
}

#' ncdf4 reader with read_cube()'s orientation convention.
#'
#' For netCDF files that terra/GDAL cannot open (e.g. the SEDI.nc HDF-chunk
#' issue). Returns the cube as (lon, lat-DESCENDING, time), matching read_cube(),
#' so downstream code (segmentation, mapping) is orientation-consistent across
#' the two read paths. `ncvar_get` returns axes in the file's storage order,
#' which may be (lon,lat,..) or (lat,lon,..); only the first two are transposed
#' when needed. Dates are parsed from the file's time axis.
#'
#' @param file Path to the netCDF file.
#' @param lon,lat,time Names of the dimensions in the file.
#' @param layers Optional integer vector of time layers to keep (default all).
#' @return list(cube, lons, lats, tmes).
#' @export
read_cube_nc <- function(file, lon='lon', lat='lat', time='time', layers=NULL) {
  nc <- ncdf4::nc_open(file); on.exit(ncdf4::nc_close(nc))
  lons <- nc$dim[[lon]]$vals
  lats <- nc$dim[[lat]]$vals
  tmes <- nc_time_to_date(nc$dim[[time]])
  cube <- ncdf4::ncvar_get(nc)
  if (dim(cube)[1] == length(lats) && dim(cube)[2] == length(lons))
    cube <- aperm(cube, c(2, 1, 3))                      # (lat,lon,..)->(lon,lat,..)
  if (lats[1] < lats[length(lats)]) {                    # ascending -> descending
    lats <- rev(lats)
    cube <- cube[, rev(seq_len(dim(cube)[2])), , drop=FALSE]
  }
  if (!is.null(layers)) { cube <- cube[, , layers, drop=FALSE]; tmes <- tmes[layers] }
  list(cube=cube, lons=lons, lats=lats, tmes=tmes)
}

#' Per-cell area (km^2) as a SpatRaster matching x's geometry.
#' @param x A `SpatRaster`.
#' @param unit Area unit passed to [terra::cellSize()] (default `'km'`).
#' @return A single-layer `SpatRaster` of cell areas.
#' @export
cell_area <- function(x, unit='km') terra::cellSize(x, unit=unit)

#' Total area (km^2) of the non-NA cells of a single-layer SpatRaster.
#' Mirrors the old `sum(raster::area(x, na.rm=TRUE))`.
#' @param x A single-layer `SpatRaster`.
#' @param unit Area unit (default `'km'`).
#' @return A single numeric total area.
#' @export
total_area <- function(x, unit='km') {
  a <- terra::cellSize(x, unit=unit, mask=TRUE)   # NA where x is NA
  sum(terra::values(a), na.rm=TRUE)
}

#' Value-weighted centre of gravity of a single-layer SpatRaster.
#' Replacement for SDMTools::COGravity (spatial part): weights are |value|.
#' @param r A single-layer `SpatRaster`.
#' @return Named numeric `c(cog_x, cog_x.sd, cog_y, cog_y.sd)`.
#' @export
cog <- function(r) {
  v  <- terra::values(r)[, 1]
  xy <- terra::xyFromCell(r, seq_len(terra::ncell(r)))
  w  <- abs(v); w[is.na(w)] <- 0
  if (sum(w) == 0) return(c(cog_x=NA, cog_x.sd=NA, cog_y=NA, cog_y.sd=NA))
  cx <- sum(xy[, 1] * w) / sum(w)
  cy <- sum(xy[, 2] * w) / sum(w)
  c(cog_x    = cx,
    cog_x.sd = sqrt(sum(w * (xy[, 1] - cx)^2) / sum(w)),
    cog_y    = cy,
    cog_y.sd = sqrt(sum(w * (xy[, 2] - cy)^2) / sum(w)))
}

#' Country + coastline overlay layers for a lon/lat ggplot (e.g. centroid maps).
#' Returns a list of layers (two geom_sf + coord_sf) to add to a ggplot built on
#' point data with `aes(lon, lat, ...)`; `inherit.aes=FALSE` keeps the point
#' aesthetics from leaking into the boundary layers.
#' @param countries,coast `sf` overlays (default the cached rnaturalearth layers).
#' @param xlim,ylim Optional plot limits (lon/lat degrees).
#' @return A list of ggplot2 layers.
#' @export
boundary_layers <- function(countries=world_countries(), coast=world_coastline(),
                            xlim=NULL, ylim=NULL) {
  list(
    geom_sf(data=countries, fill=NA, color='grey80', linewidth=0.2,
            inherit.aes=FALSE),
    geom_sf(data=coast, color='black', linewidth=0.3, inherit.aes=FALSE),
    coord_sf(xlim=xlim, ylim=ylim, expand=FALSE)
  )
}

#' Start a ggplot map of a SpatRaster with country + coastline overlays.
#' The caller appends a scale_fill_*() and labs()/ggtitle(). Boundaries are
#' clipped to the raster's extent, so it works for both global and regional
#' (single-event) maps.
#' @param rst A SpatRaster (one or more layers; facet multi-layer in the caller).
#' @param countries,coast `sf` overlays (default the cached rnaturalearth layers).
#' @return A `ggplot` object.
#' @export
base_map <- function(rst,
                     countries=world_countries(), coast=world_coastline()) {
  ggplot() +
    tidyterra::geom_spatraster(data=rst) +
    geom_sf(data=countries, fill=NA, color='grey80', linewidth=0.2) +
    geom_sf(data=coast, color='black', linewidth=0.3) +
    coord_sf(xlim=c(terra::xmin(rst), terra::xmax(rst)),
             ylim=c(terra::ymin(rst), terra::ymax(rst)), expand=FALSE) +
    theme_void()
}
