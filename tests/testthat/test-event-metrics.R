test_that("event_metrics reproduces the properties of known synthetic events", {
  cs <- synthetic_case()
  rst <- make_raster(cs$lons, cs$lats)
  acell <- matrix(as.vector(terra::values(cell_area(rst))), length(cs$lons), length(cs$lats))

  drought <- spar::spar(cs$lab)                       # label cube
  seg <- data.frame(id = 1:2, size = c(sum(cs$lab == 1), sum(cs$lab == 2)),
                    x_min = c(2, 9), y_min = c(2, 7), z_min = c(2, 6),
                    x_max = c(5, 11), y_max = c(5, 9), z_max = c(5, 7),
                    x_centroid = c(3, 10), y_centroid = c(3, 8), z_centroid = c(3, 6))
  out <- event_metrics(seg, drought, cs$idx, rst, cs$thres, cs$lons, cs$lats, cs$tmes)

  expect_equal(nrow(out), 2)
  for (id in 1:2) {
    r <- out[out$id == id, ]; ref <- ref_properties(cs, acell, id)
    expect_equal(r$z_ext, ref$duration)                 # duration (time steps)
    expect_equal(r$area, ref$area)                      # largest extent in one time step
    expect_equal(r$stvol, ref$volume)                   # extent summed over time
    expect_equal(r$severity, ref$severity)              # deficit x area, summed
    expect_equal(r$meanarea, ref$meanarea)
    expect_equal(r$magnitude, log10(ref$area))          # magnitude = log10(area)
    expect_equal(r$m_stvol, log10(ref$volume))
    expect_equal(r$m_severity, log10(ref$severity))
    expect_equal(r$tme_min, cs$tmes[ref$first])
    expect_equal(r$tme_max, cs$tmes[ref$last])
    expect_equal(as.integer(as.character(r$magn)), floor(log10(ref$area)))
  }
  expect_equal(out$z_ext[out$id == 1], 4)
  expect_equal(out$z_ext[out$id == 2], 2)
  expect_equal(out$x_ext[out$id == 1], 4)
  expect_equal(out$lon[out$id == 2], cs$lons[10])
  expect_equal(out$lat[out$id == 2], cs$lats[8])
  # sorted by decreasing magnitude
  expect_false(is.unsorted(rev(out$magnitude)))
  expect_equal(out$id[1], 1)
})

test_that("cells above the threshold add area but no severity; missing cells add nothing", {
  cs <- synthetic_case()
  rst <- make_raster(cs$lons, cs$lats)
  acell <- matrix(as.vector(terra::values(cell_area(rst))), length(cs$lons), length(cs$lats))
  seg <- data.frame(id = 1:2, size = c(27, 13),
                    x_min = c(2, 9), y_min = c(2, 7), z_min = c(2, 6),
                    x_max = c(5, 11), y_max = c(5, 9), z_max = c(5, 7),
                    x_centroid = c(3, 10), y_centroid = c(3, 8), z_centroid = c(3, 6))
  out <- event_metrics(seg, spar::spar(cs$lab), cs$idx, rst, cs$thres, cs$lons, cs$lats, cs$tmes)
  e1 <- out[out$id == 1, ]; e2 <- out[out$id == 2, ]
  # event 1, month 3: 12 cells of the block plus the two added cells (5,4) and (5,5)
  expect_equal(e1$area, sum(acell[2:5, 2:4]) + acell[5, 5])
  # removing the two cells above the threshold leaves the severity unchanged
  sev_blocks <- sum(acell[2:3, 2:3]) * 0.22 + sum(acell[2:5, 2:4][-12]) * 0.72 +
                sum(acell[2:4, 2:4]) * 0.52 + acell[3, 3] * 0.02
  # (5,4) is inside the 2:5 x 2:4 block: its index is -2.0, so it does count
  sev_ref <- sum(acell[2:3, 2:3]) * 0.22 + sum(acell[2:5, 2:4]) * 0.72 +
             sum(acell[2:4, 2:4]) * 0.52 + acell[3, 3] * 0.02
  expect_equal(e1$severity, sev_ref)
  expect_lt(sev_blocks, sev_ref)
  # event 2, month 6: the cell with a missing index is excluded from the area
  expect_equal(e2$area, sum(acell[9:11, 7:9]) - acell[11, 9])
})

test_that("event_metrics works on the output of the spar pipeline", {
  cs <- synthetic_case()
  rst <- make_raster(cs$lons, cs$lats)
  acell <- matrix(as.vector(terra::values(cell_area(rst))), length(cs$lons), length(cs$lats))
  x <- spar::spar(cs$idx * 1000)
  spar::spar.thres(x, cs$thres * 1000)
  seg <- spar::segment(x)
  out <- event_metrics(seg, x, cs$idx, rst, cs$thres, cs$lons, cs$lats, cs$tmes)
  lab <- x[, , ]
  expect_equal(nrow(out), 2)
  for (r in seq_len(nrow(out))) {
    cs2 <- cs; cs2$lab <- ifelse(is.na(lab), 0L, lab)
    ref <- ref_properties(cs2, acell, out$id[r])
    expect_equal(out$area[r], ref$area)
    expect_equal(out$stvol[r], ref$volume)
    expect_equal(out$severity[r], ref$severity)
    expect_equal(out$z_ext[r], ref$duration)
  }
  expect_equal(sort(out$z_ext), c(2, 4))
})

test_that("areas agree with spherical cells computed from the cell edges", {
  cs <- synthetic_case()
  rst <- make_raster(cs$lons, cs$lats)
  # independent cell areas: spherical cells of 0.5 degrees around each centre
  acell <- outer(seq_along(cs$lons), seq_along(cs$lats), function(i, j)
    sphere_cell_area(cs$lons[i] - 0.25, cs$lons[i] + 0.25, cs$lats[j] - 0.25, cs$lats[j] + 0.25))
  seg <- data.frame(id = 1:2, size = c(sum(cs$lab == 1), sum(cs$lab == 2)),
                    x_min = c(2, 9), y_min = c(2, 7), z_min = c(2, 6),
                    x_max = c(5, 11), y_max = c(5, 9), z_max = c(5, 7),
                    x_centroid = c(3, 10), y_centroid = c(3, 8), z_centroid = c(3, 6))
  out <- event_metrics(seg, spar::spar(cs$lab), cs$idx, rst, cs$thres, cs$lons, cs$lats, cs$tmes)
  for (id in 1:2) {
    r <- out[out$id == id, ]; ref <- ref_properties(cs, acell, id)
    # the ellipsoid of terra and the sphere differ by less than 0.5% at these latitudes;
    # before the fix of make_raster() the areas were about 10% too small on this grid
    expect_equal(r$area, ref$area, tolerance = 0.005)
    expect_equal(r$stvol, ref$volume, tolerance = 0.005)
    expect_equal(r$severity, ref$severity, tolerance = 0.005)
  }
})

test_that("a cube with ascending latitudes gives the same catalogue", {
  cs <- synthetic_case()
  seg <- data.frame(id = 1:2, size = c(sum(cs$lab == 1), sum(cs$lab == 2)),
                    x_min = c(2, 9), y_min = c(2, 7), z_min = c(2, 6),
                    x_max = c(5, 11), y_max = c(5, 9), z_max = c(5, 7),
                    x_centroid = c(3, 10), y_centroid = c(3, 8), z_centroid = c(3, 6))
  a <- event_metrics(seg, spar::spar(cs$lab), cs$idx, make_raster(cs$lons, cs$lats), cs$thres, cs$lons, cs$lats, cs$tmes)
  ny <- length(cs$lats); fl <- ny:1
  seg2 <- seg; seg2$y_min <- ny + 1 - seg$y_max; seg2$y_max <- ny + 1 - seg$y_min; seg2$y_centroid <- ny + 1 - seg$y_centroid
  b <- event_metrics(seg2, spar::spar(cs$lab[, fl, ]), cs$idx[, fl, ], make_raster(cs$lons, rev(cs$lats)),
                     cs$thres, cs$lons, rev(cs$lats), cs$tmes)
  for (v in c("area", "meanarea", "stvol", "severity", "lon", "lat", "z_ext"))
    expect_equal(b[[v]][order(b$id)], a[[v]][order(a$id)])
})
