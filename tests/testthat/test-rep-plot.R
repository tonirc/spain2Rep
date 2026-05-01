test_that("rep_plot returns a ggplot object", {
  map_data <- rep_data(year = 1936, geometry = TRUE)
  plt <- rep_plot(map_data, variable = "turnout_real")

  expect_s3_class(plt, "ggplot")
})

test_that("rep_plot errors when data is not sf", {
  tbl <- rep_data(year = 1936, geometry = FALSE)

  expect_error(rep_plot(tbl, variable = "turnout_real"), "sf object")
})

test_that("rep_plot errors when variable is absent", {
  map_data <- rep_data(year = 1936, geometry = TRUE)

  expect_error(rep_plot(map_data, variable = "nonexistent_col"), "not present")
})

test_that("rep_plot accepts categorical variables", {
  map_data <- rep_data(year = 1936, geometry = TRUE)
  plt <- rep_plot(map_data, variable = "district")

  expect_s3_class(plt, "ggplot")
})
