test_that("rep_data returns a tibble by default", {
  data_dir <- rep_test_data_dir()
  skip_if_not(dir.exists(data_dir))

  old_opt <- getOption("spain2Rep.data_dir")
  options(spain2Rep.data_dir = data_dir)
  on.exit(options(spain2Rep.data_dir = old_opt), add = TRUE)

  out <- rep_data(year = 1936)

  expect_s3_class(out, "tbl_df")
  expect_true(all(c("cod_muni", "left_1936", "district", "region") %in% names(out)))
})

test_that("rep_data returns sf when geometry is TRUE", {
  data_dir <- rep_test_data_dir()
  skip_if_not(dir.exists(data_dir))

  old_opt <- getOption("spain2Rep.data_dir")
  options(spain2Rep.data_dir = data_dir)
  on.exit(options(spain2Rep.data_dir = old_opt), add = TRUE)

  out <- rep_data(year = 1936, geometry = TRUE)
  expect_s3_class(out, "sf")
})

test_that("rep_data validates district-region combinations", {
  data_dir <- rep_test_data_dir()
  skip_if_not(dir.exists(data_dir))

  old_opt <- getOption("spain2Rep.data_dir")
  options(spain2Rep.data_dir = data_dir)
  on.exit(options(spain2Rep.data_dir = old_opt), add = TRUE)

  expect_error(
    rep_data(year = 1936, district = "Sevilla (provincia)", region = "cat"),
    "does not belong"
  )
})

test_that("rep_data errors on unavailable year", {
  expect_error(rep_data(year = 1931), "not available")
})
