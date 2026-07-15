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

test_that("rep_plot adds a district-border layer when requested", {
  map_data <- rep_data(year = 1936, geometry = TRUE)

  plt_plain   <- rep_plot(map_data, variable = "turnout_real")
  plt_borders <- rep_plot(map_data, variable = "turnout_real", district_borders = TRUE)

  expect_s3_class(plt_borders, "ggplot")
  expect_length(plt_borders$layers, length(plt_plain$layers) + 1)
})

test_that("rep_plot district_borders preserves a filtered map's extent", {
  cat_map <- rep_data(year = 1936, region = "Cataluña", geometry = TRUE)

  plt_plain    <- rep_plot(cat_map, variable = "turnout_real")
  plt_borders  <- rep_plot(cat_map, variable = "turnout_real", district_borders = TRUE)
  plain_ranges <- ggplot2::ggplot_build(plt_plain)$layout$panel_params[[1]]
  border_ranges <- ggplot2::ggplot_build(plt_borders)$layout$panel_params[[1]]

  expect_equal(border_ranges$x_range, plain_ranges$x_range)
  expect_equal(border_ranges$y_range, plain_ranges$y_range)
})

test_that("rep_plot errors on invalid district_borders", {
  map_data <- rep_data(year = 1936, geometry = TRUE)

  expect_error(
    rep_plot(map_data, variable = "turnout_real", district_borders = "yes"),
    "TRUE or FALSE"
  )
})
