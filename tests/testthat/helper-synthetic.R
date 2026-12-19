# A small synthetic cube with events whose properties are known by construction.
# Grid: 12 x 10 cells of 0.5 degrees, 8 time steps, latitude descending (north
# first), which is the orientation that read_cube() returns.
synthetic_case <- function() {
  lons <- seq(-5.75, -0.25, by = 0.5)            # 12 cell centres
  lats <- seq(44.75, 40.25, by = -0.5)           # 10 cell centres, north first
  tmes <- seq(as.Date("2001-01-01"), by = "month", length.out = 8)
  thres <- -1.28
  idx <- array(0.5, c(12, 10, 8))                # wet background
  lab <- array(0L, c(12, 10, 8))
  # Event 1: grows and shrinks over months 2-5.
  put <- function(xs, ys, t, v, id) {
    idx[xs, ys, t] <<- v; lab[xs, ys, t] <<- id
  }
  put(2:3, 2:3, 2, -1.5, 1L)                     # 4 cells
  put(2:5, 2:4, 3, -2.0, 1L)                     # 12 cells
  put(2:4, 2:4, 4, -1.8, 1L)                     # 9 cells
  put(3,   3,   5, -1.3, 1L)                     # 1 cell
  # Event 2: two months, far from event 1.
  put(9:11, 7:9, 6, -2.5, 2L)                    # 9 cells
  put(9:10, 7:8, 7, -1.4, 2L)                    # 4 cells
  # One labelled cell whose index is above the threshold, as the cells that a
  # morphological closing adds: it counts for area, not for severity.
  idx[5, 5, 3] <- -1.0; lab[5, 5, 3] <- 1L; lab[5, 4, 3] <- 1L
  # One labelled cell with a missing index: it is left out of every property.
  idx[11, 9, 6] <- NA
  list(lons = lons, lats = lats, tmes = tmes, thres = thres, idx = idx, lab = lab)
}

# Brute-force event properties from the dense arrays and a (lon, lat) matrix of
# cell areas. Independent of event_metrics(): plain loops over cells.
ref_properties <- function(cs, acell, id) {
  nt <- dim(cs$lab)[3]
  area_t <- numeric(nt); sev <- 0; months <- integer(0)
  for (t in seq_len(nt)) for (i in seq_len(dim(cs$lab)[1])) for (j in seq_len(dim(cs$lab)[2])) {
    if (cs$lab[i, j, t] != id) next
    months <- union(months, t)
    if (is.na(cs$idx[i, j, t])) next
    area_t[t] <- area_t[t] + acell[i, j]
    sev <- sev + max(cs$thres - cs$idx[i, j, t], 0) * acell[i, j]
  }
  list(duration = max(months) - min(months) + 1, area = max(area_t), volume = sum(area_t),
       severity = sev, meanarea = mean(area_t[min(months):max(months)]),
       first = min(months), last = max(months))
}

# Area of a cell bounded by meridians l1, l2 and parallels p1, p2 on a sphere
# with the authalic radius of the WGS84 ellipsoid (km2).
sphere_cell_area <- function(l1, l2, p1, p2, R = 6371.0072)
  R^2 * (l2 - l1) * pi / 180 * (sin(p2 * pi / 180) - sin(p1 * pi / 180))
