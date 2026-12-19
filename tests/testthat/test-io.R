test_that("nc_time_to_date parses months, days and hours since an origin", {
  expect_equal(nc_time_to_date(list(units = "days since 1900-01-01", vals = c(0, 31, 59))),
               as.Date(c("1900-01-01", "1900-02-01", "1900-03-01")))
  expect_equal(nc_time_to_date(list(units = "months since 1901-01", vals = c(0, 1, 13))),
               as.Date(c("1901-01-01", "1901-02-01", "1902-02-01")))
  expect_equal(nc_time_to_date(list(units = "hours since 2000-01-01 00:00:00", vals = c(0, 24, 49))),
               as.Date(c("2000-01-01", "2000-01-02", "2000-01-03")))
  expect_equal(nc_time_to_date(list(units = "Days since 1980", vals = c(0, 366))),
               as.Date(c("1980-01-01", "1981-01-01")))
})

write_test_nc <- function(file, cube, lons, lats, order = c("lonlat", "latlon")) {
  order <- match.arg(order)
  dlon <- ncdf4::ncdim_def("lon", "degrees_east", lons)
  dlat <- ncdf4::ncdim_def("lat", "degrees_north", lats)
  dtim <- ncdf4::ncdim_def("time", "days since 2000-01-01", c(0, 31, 60))
  dims <- if (order == "lonlat") list(dlon, dlat, dtim) else list(dlat, dlon, dtim)
  v <- ncdf4::ncvar_def("idx", "1", dims, missval = -9999, prec = "double")
  nc <- ncdf4::nc_create(file, v)
  ncdf4::ncvar_put(nc, v, if (order == "lonlat") cube else aperm(cube, c(2, 1, 3)))
  ncdf4::nc_close(nc)
}

test_that("read_cube_nc returns (lon, lat descending, time) whatever the file order", {
  lons <- c(10, 10.5, 11, 11.5); lats_asc <- c(40, 40.5, 41)
  set.seed(31)
  cube <- array(round(rnorm(4 * 3 * 3), 3), c(4, 3, 3))       # (lon, lat ascending, time)
  cube[2, 1, 1] <- NA
  expected <- cube[, 3:1, , drop = FALSE]                      # latitude north first
  for (ord in c("lonlat", "latlon")) {
    f <- tempfile(fileext = ".nc")
    write_test_nc(f, cube, lons, lats_asc, ord)
    d <- read_cube_nc(f)
    expect_equal(as.vector(d$lons), lons)
    expect_equal(as.vector(d$lats), rev(lats_asc))
    expect_equal(as.vector(d$tmes), as.numeric(as.Date(c("2000-01-01", "2000-02-01", "2000-03-01"))))
    expect_equal(unname(d$cube), expected, info = ord)
    d2 <- read_cube_nc(f, layers = 2:3)
    expect_equal(unname(d2$cube), expected[, , 2:3], info = ord)
    expect_equal(as.vector(d2$tmes), as.numeric(as.Date(c("2000-02-01", "2000-03-01"))))
    unlink(f)
  }
})

test_that("read_cube and read_cube_nc agree on the same file", {
  lons <- c(10, 10.5, 11, 11.5); lats_asc <- c(40, 40.5, 41)
  set.seed(32)
  cube <- array(round(rnorm(4 * 3 * 3), 3), c(4, 3, 3))
  f <- tempfile(fileext = ".nc"); on.exit(unlink(f))
  write_test_nc(f, cube, lons, lats_asc, "lonlat")
  a <- read_cube_nc(f)
  b <- suppressWarnings(read_cube(f))
  expect_equal(b$lons, as.vector(a$lons))
  expect_equal(b$lats, as.vector(a$lats))
  expect_equal(unname(b$cube), unname(a$cube))
  expect_equal(as.numeric(b$tmes), as.vector(a$tmes))
  expect_s4_class(b$r, "SpatRaster")
})

test_that("system_info returns the documented fields", {
  si <- system_info()
  expect_named(si, c("os", "cpu", "cores", "ram", "r"))
  expect_output(benchmark_report(Sys.time() - 2), "Total elapsed")
})
