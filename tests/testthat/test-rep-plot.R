test_that("rep_plot returns ggplot", {
  data_dir <- rep_test_data_dir()
  skip_if_not(dir.exists(data_dir))

  old_opt <- getOption("spain2Rep.data_dir")
  options(spain2Rep.data_dir = data_dir)
  on.exit(options(spain2Rep.data_dir = old_opt), add = TRUE)

  map_data <- rep_data(year = 1936, geometry = TRUE)
  plt <- rep_plot(map_data, variable = "turnout_1936")

  expect_s3_class(plt, "ggplot")
})
