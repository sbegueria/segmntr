test_that("map helpers return ggplot layers", {
  skip_if_not_installed("rnaturalearthdata")
  skip_on_cran()
  co <- world_countries("small"); cl <- world_coastline("small")
  expect_s3_class(co, "sf")
  expect_s3_class(cl, "sf")
  expect_identical(world_countries("small"), co)               # served from the session cache
  r <- terra::rast(nrows = 4, ncols = 4, xmin = -10, xmax = 5, ymin = 35, ymax = 45, crs = "EPSG:4326")
  terra::values(r) <- 1:16
  expect_s3_class(base_map(r, countries = co, coast = cl), "ggplot")
  expect_length(boundary_layers(countries = co, coast = cl), 3)
})
