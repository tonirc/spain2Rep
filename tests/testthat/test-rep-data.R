test_that("rep_data returns a tibble by default", {
  out <- rep_data(year = 1936)

  expect_s3_class(out, "tbl_df")
  expect_true(all(c("cod_muni", "district", "region") %in% names(out)))
  expect_false(inherits(out, "sf"))
})

test_that("rep_data returns sf when geometry is TRUE", {
  out <- rep_data(year = 1936, geometry = TRUE)

  expect_s3_class(out, "sf")
  expect_true("cod_muni" %in% names(out))
})

test_that("rep_data district filter works", {
  out <- rep_data(year = 1936, district = "Barcelona_capital")

  expect_true(nrow(out) > 0)
  expect_true(all(out$district == "Barcelona_capital"))
})

test_that("rep_data region filter works", {
  out <- rep_data(year = 1936, region = "Cataluña")

  expect_true(nrow(out) > 0)
  expect_true(all(out$region == "Cataluña"))
})

test_that("rep_data validates district-region combinations", {
  expect_error(
    rep_data(year = 1936, district = "Sevilla_capital", region = "Cataluña"),
    "does not belong"
  )
})

test_that("rep_data errors on unavailable year", {
  expect_error(rep_data(year = 1931), "not available")
})

test_that("rep_data geometry=FALSE drops geometry column", {
  out <- rep_data(year = 1936)

  expect_false("geometry" %in% names(out))
})
