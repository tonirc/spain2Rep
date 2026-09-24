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

test_that("rep_data supports municipality-level data for 1933", {
  out <- rep_data(year = 1933)

  expect_s3_class(out, "tbl_df")
  expect_true(nrow(out) > 0)
  expect_true(all(c("cod_muni", "district", "region") %in% names(out)))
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

test_that("rep_data errors on unavailable municipality year", {
  expect_error(rep_data(year = 1931), "not available")
})

test_that("rep_data geometry=FALSE drops geometry column", {
  out <- rep_data(year = 1936)

  expect_false("geometry" %in% names(out))
})

test_that("rep_data supports district-level vote shares, including 1931", {
  out <- rep_data(year = 1931, level = "district")

  expect_s3_class(out, "tbl_df")
  expect_true(nrow(out) > 0)
  expect_true(all(c("district", "region") %in% names(out)))
})

test_that("rep_data district level supports geometry", {
  out <- rep_data(year = 1936, level = "district", geometry = TRUE)

  expect_s3_class(out, "sf")
})

test_that("rep_data supports candidate-level district detail", {
  out <- rep_data(year = 1936, level = "district", detail = "candidates")

  expect_s3_class(out, "tbl_df")
  expect_false(inherits(out, "sf"))
  expect_true(all(c("idcand1", "full_cand_name", "party", "votes") %in% names(out)))
})

test_that("rep_data errors when geometry is requested with candidate detail", {
  expect_error(
    rep_data(level = "district", detail = "candidates", geometry = TRUE),
    "not supported"
  )
})

test_that("rep_data errors on candidate detail at municipality level", {
  expect_error(
    rep_data(level = "municipality", detail = "candidates"),
    "No candidate-level detail"
  )
})

test_that("rep_data referendum type is unaffected by level/detail", {
  ref <- rep_data(year = 1936, type = "referendum")

  expect_true(nrow(ref) > 0)
  expect_true(all(c("cod_muni", "region") %in% names(ref)))
})

test_that("rep_data errors on the not-yet-released 1933 referendum year", {
  expect_error(rep_data(year = 1933, type = "referendum"), "not available")
})

test_that("rep_data supports the 1936 Galicia referendum", {
  ref <- rep_data(year = 1936, type = "referendum")

  expect_true(nrow(ref) > 0)
  expect_false(inherits(ref, "sf"))
  expect_true(all(c("cod_muni", "municipality", "province", "region") %in% names(ref)))
  expect_true(all(ref$region == "Galicia"))
})

test_that("rep_data 1936 referendum supports geometry and region filtering", {
  ref_map <- rep_data(year = 1936, type = "referendum", geometry = TRUE)
  expect_s3_class(ref_map, "sf")

  ref_ourense <- rep_data(year = 1936, type = "referendum", region = "Galicia") |>
    dplyr::filter(province == "Ourense")
  expect_true(nrow(ref_ourense) > 0)
})
