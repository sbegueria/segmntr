test_that("make_raster returns a lon/lat template with one cell per coordinate", {
  lons <- seq(-5.75, -0.25, by = 0.5); lats <- seq(44.75, 40.25, by = -0.5)
  r <- make_raster(lons, lats)
  expect_s4_class(r, "SpatRaster")
  expect_equal(terra::ncol(r), length(lons))
  expect_equal(terra::nrow(r), length(lats))
  expect_true(terra::is.lonlat(r))
})

test_that("cell_area agrees with the area of a spherical cell", {
  # a raster defined by its true cell edges: 0.5 degree cells
  r <- terra::rast(nrows = 20, ncols = 8, xmin = 0, xmax = 4, ymin = 0, ymax = 10, crs = "EPSG:4326")
  a <- matrix(as.vector(terra::values(cell_area(r))), 8, 20)   # (lon, lat north first)
  expect_equal(dim(terra::values(cell_area(r))), c(160L, 1L))
  for (j in c(1, 10, 20)) {
    p2 <- 10 - (j - 1) * 0.5; p1 <- p2 - 0.5
    expect_equal(a[1, j], sphere_cell_area(0, 0.5, p1, p2), tolerance = 0.01)
  }
  expect_equal(a[1, ], a[8, ])                                  # no dependence on longitude
  expect_gt(a[1, 20], a[1, 1])                                  # larger towards the equator
  r60 <- terra::rast(nrows = 2, ncols = 2, xmin = 0, xmax = 1, ymin = 60, ymax = 61, crs = "EPSG:4326")
  expect_equal(terra::values(cell_area(r60))[3], sphere_cell_area(0, 0.5, 60, 60.5), tolerance = 0.01)
})

test_that("total_area sums the area of the cells that are not missing", {
  r <- terra::rast(nrows = 4, ncols = 4, xmin = 0, xmax = 2, ymin = 40, ymax = 42, crs = "EPSG:4326")
  a <- as.vector(terra::values(cell_area(r)))
  v <- c(1, NA, 1, 1, NA, NA, 1, 1, 1, 1, 1, NA, 1, 1, 1, 1)
  terra::values(r) <- v
  expect_equal(total_area(r), sum(a[!is.na(v)]))
  terra::values(r) <- NA_real_
  expect_equal(total_area(r), 0)
})

test_that("cog returns the weighted centre and spread", {
  r <- terra::rast(nrows = 3, ncols = 3, xmin = 0, xmax = 3, ymin = 0, ymax = 3, crs = "EPSG:4326")
  v <- rep(NA_real_, 9); v[5] <- -2
  terra::values(r) <- v
  expect_equal(cog(r), c(cog_x = 1.5, cog_x.sd = 0, cog_y = 1.5, cog_y.sd = 0))
  v <- rep(NA_real_, 9); v[4] <- -1; v[6] <- -3            # middle row, west and east cells
  terra::values(r) <- v
  g <- cog(r)
  expect_equal(unname(g["cog_x"]), (0.5 * 1 + 2.5 * 3) / 4)
  expect_equal(unname(g["cog_y"]), 1.5)
  expect_equal(unname(g["cog_x.sd"]), sqrt((1 * (0.5 - 2)^2 + 3 * (2.5 - 2)^2) / 4))
  terra::values(r) <- NA_real_
  expect_true(all(is.na(cog(r))))
})

test_that("make_raster places the limits at the outer cell edges", {
  lons <- seq(-179.75, 179.75, by = 0.5); lats <- seq(89.75, -89.75, by = -0.5)
  r <- make_raster(lons, lats)
  expect_equal(unname(as.vector(terra::ext(r))), c(-180, 180, -90, 90))
  expect_equal(terra::res(r), c(0.5, 0.5))
  expect_equal(terra::xFromCol(r, c(1, 720)), c(-179.75, 179.75))
  expect_equal(terra::yFromRow(r, c(1, 360)), c(89.75, -89.75))
  # ascending latitudes give the same raster
  expect_equal(unname(as.vector(terra::ext(make_raster(lons, rev(lats))))), c(-180, 180, -90, 90))
  expect_equal(terra::res(make_raster(lons, rev(lats))), c(0.5, 0.5))
})

test_that("the cells of a global grid add up to the area of the Earth", {
  lons <- seq(-179.75, 179.75, by = 0.5); lats <- seq(89.75, -89.75, by = -0.5)
  a <- matrix(as.vector(terra::values(cell_area(make_raster(lons, lats)))), 720, 360)
  expect_equal(sum(a), 510065622, tolerance = 1e-4)        # WGS84 ellipsoid, km2
  expect_equal(sum(a), 4 * pi * 6371.0072^2, tolerance = 1e-4)
  # single cells: equator and 60 N, against the spherical cell (ellipsoid: within 1%)
  expect_equal(a[1, 180], sphere_cell_area(0, 0.5, 0, 0.5), tolerance = 0.01)
  expect_equal(a[1, 60], sphere_cell_area(0, 0.5, 60, 60.5), tolerance = 0.01)
  expect_equal(a[1, ], a[720, ])
})

test_that("a regional grid has cells of the size of the grid step", {
  lons <- seq(10.25, 14.75, by = 0.5); lats <- seq(47.75, 44.25, by = -0.5)      # 10 x 8 cells
  r <- make_raster(lons, lats)
  expect_equal(c(terra::ncol(r), terra::nrow(r)), c(10, 8))
  expect_equal(terra::res(r), c(0.5, 0.5))
  expect_equal(unname(as.vector(terra::ext(r))), c(10, 15, 44, 48))
  a <- matrix(as.vector(terra::values(cell_area(r))), 10, 8)
  ref <- outer(1:10, 1:8, function(i, j) sphere_cell_area(lons[i] - 0.25, lons[i] + 0.25, lats[j] - 0.25, lats[j] + 0.25))
  expect_equal(a, ref, tolerance = 0.01)
  expect_equal(sum(a), sphere_cell_area(10, 15, 44, 48), tolerance = 0.01)   # was 21% too small
  # the same cells cut from the global grid have the same areas
  gl <- seq(-179.75, 179.75, by = 0.5); ga <- seq(89.75, -89.75, by = -0.5)
  g <- matrix(as.vector(terra::values(cell_area(make_raster(gl, ga)))), 720, 360)
  expect_equal(a, g[match(lons, gl), match(lats, ga)], tolerance = 1e-8)
})

test_that("make_raster handles single cells and rejects irregular grids", {
  expect_error(make_raster(5, c(1, 2)), "res")
  r <- make_raster(5.25, 40.25, res = 0.5)
  expect_equal(unname(as.vector(terra::ext(r))), c(5, 5.5, 40, 40.5))
  r <- make_raster(c(1, 2, 3), 10, res = c(1, 2))
  expect_equal(unname(as.vector(terra::ext(r))), c(0.5, 3.5, 9, 11))
  expect_error(make_raster(c(1, 2, 4), c(1, 2)), "regularly spaced")
  expect_error(make_raster(c(1, NA), c(1, 2)), "missing")
})
