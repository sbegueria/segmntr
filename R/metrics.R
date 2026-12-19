# metrics.R
# -----------------------------------------------------------------------------
# Per-event metrics for a segmented catalogue - the single, canonical place
# where area / volume / severity / magnitude are computed. Used by both
# 1_segment_events.Rmd and run_segmentation.R (and add_severity.R), so they can
# never drift. Source after spar.R and spatial.R.
# -----------------------------------------------------------------------------

#' Compute per-event metrics for a segmented catalogue.
#'
#' For each event it accumulates, over the event's bounding box and time span:
#'   area      max affected area (km2)        -> magnitude  = log10(area)
#'   meanarea  mean affected area (km2)
#'   stvol     area-weighted space-time volume (km2 * steps) -> m_stvol
#'   severity  area-weighted excess below threshold, integrated -> m_severity
#' plus inclusive extents, real dates and centroid lon/lat. Working on each
#' event's bounding box (not the whole grid) keeps it fast on large cubes.
#'
#' @param seg     data.frame from segment() (id, size, x/y/z_min, x/y/z_max,
#'                x/y/z_centroid).
#' @param drought spar label cube (event ids).
#' @param spei    index array (lon, lat, time), same orientation as `drought`.
#' @param rst     SpatRaster template, make_raster(lons, lats). Only its cell
#'                areas are used.
#' @param thres   threshold value (index units).
#' @param lons,lats,tmes coordinate / date vectors.
#' @return `seg` with the metric columns added, sorted by magnitude (desc).
#' @export
event_metrics <- function(seg, drought, spei, rst, thres, lons, lats, tmes) {
  seg$tme_min      <- tmes[seg$z_min]
  seg$tme_max      <- tmes[seg$z_max]
  seg$tme_centroid <- tmes[seg$z_centroid]
  seg$x_ext <- seg$x_max - seg$x_min + 1
  seg$y_ext <- seg$y_max - seg$y_min + 1
  seg$z_ext <- seg$z_max - seg$z_min + 1     # duration (time steps)
  seg$lon   <- lons[seg$x_centroid]
  seg$lat   <- lats[seg$y_centroid]

  # per-cell areas (km2) as a (lon, lat) matrix - computed once, sliced per bbox
  acell <- matrix(as.vector(terra::values(cell_area(rst))),
                  nrow = length(lons), ncol = length(lats))
  # the raster has its rows from north to south; if the latitudes of the cube
  # are in ascending order, put the areas in the order of the cube
  if (length(lats) > 1 && lats[1] < lats[length(lats)])
    acell <- acell[, rev(seq_len(ncol(acell))), drop = FALSE]

  for (i in seq_len(nrow(seg))) {
    xr <- seg$x_min[i]:seg$x_max[i]
    yr <- seg$y_min[i]:seg$y_max[i]
    ab <- as.vector(acell[xr, yr, drop = FALSE])      # bbox cell areas
    ars <- numeric(seg$z_max[i] - seg$z_min[i] + 1)
    j <- 0; sev <- 0
    for (t in seg$z_min[i]:seg$z_max[i]) {
      j <- j + 1
      v  <- as.vector(spei[xr, yr, t])
      dd <- as.vector(drought[xr, yr, t])
      inEvent <- !is.na(dd) & dd == seg$id[i] & !is.na(v)
      ars[j] <- sum(ab[inEvent])
      # severity counts only the excess BELOW threshold; morphology-dilated
      # cells above it (v > thres) contribute area but zero deficit.
      excess <- thres - v[inEvent]; excess[excess < 0] <- 0
      sev    <- sev + sum(excess * ab[inEvent])
    }
    seg$area[i]     <- max(ars)
    seg$meanarea[i] <- mean(ars)
    seg$stvol[i]    <- sum(ars)
    seg$severity[i] <- sev
  }

  seg$magnitude  <- log10(seg$area)        # spatial magnitude (max area)
  seg$m_stvol    <- log10(seg$stvol)       # space-time volume (cos-lat weighted)
  seg$m_severity <- log10(seg$severity)    # energy-like magnitude (integrated excess)
  seg$magn       <- as.factor(floor(seg$magnitude))

  seg <- seg[order(seg$magnitude, decreasing = TRUE), ]
  rownames(seg) <- seq_len(nrow(seg))
  seg
}
