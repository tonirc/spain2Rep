#' @keywords internal
rep_validate_type <- function(type) {
  allowed <- c("election", "referendum")
  if (!is.character(type) || length(type) != 1L || is.na(type)) {
    cli::cli_abort("{.arg type} must be a single character value.")
  }
  if (!type %in% allowed) {
    cli::cli_abort(c(
      "Invalid {.arg type}.",
      "x" = "{.val {type}} is not a recognised type.",
      "i" = "Use one of: {paste(allowed, collapse = ', ')}."
    ))
  }
  invisible(type)
}

#' @keywords internal
rep_validate_level <- function(level) {
  allowed <- c("municipality", "district")
  if (!is.character(level) || length(level) != 1L || is.na(level)) {
    cli::cli_abort("{.arg level} must be a single character value.")
  }
  if (!level %in% allowed) {
    cli::cli_abort(c(
      "Invalid {.arg level}.",
      "x" = "{.val {level}} is not a recognised level.",
      "i" = "Use one of: {paste(allowed, collapse = ', ')}."
    ))
  }
  invisible(level)
}

#' @keywords internal
rep_validate_detail <- function(detail) {
  allowed <- c("shares", "candidates")
  if (!is.character(detail) || length(detail) != 1L || is.na(detail)) {
    cli::cli_abort("{.arg detail} must be a single character value.")
  }
  if (!detail %in% allowed) {
    cli::cli_abort(c(
      "Invalid {.arg detail}.",
      "x" = "{.val {detail}} is not a recognised detail.",
      "i" = "Use one of: {paste(allowed, collapse = ', ')}."
    ))
  }
  invisible(detail)
}

#' @keywords internal
rep_validate_year <- function(year, type = "election", level = "municipality") {
  if (is.null(year)) {
    return(NULL)
  }

  if (!is.numeric(year) || length(year) != 1L || is.na(year)) {
    cli::cli_abort("{.arg year} must be a single numeric value.")
  }

  year <- as.integer(year)

  available <- if (type == "referendum") rep_available_referendums() else rep_available_years(level)
  label     <- if (type == "referendum") "referendum" else paste0(level, "-level election")

  if (!year %in% available) {
    cli::cli_abort(c(
      "Year is not available for {label} data.",
      "x" = "Requested year: {year}.",
      "i" = "Available {label} years: {paste(available, collapse = ', ')}."
    ))
  }

  year
}

#' @importFrom dplyr distinct
#' @importFrom sf st_drop_geometry
#' @importFrom stats na.omit
#' @keywords internal
rep_validate_district_region <- function(data, district = NULL, region = NULL) {
  rep_assert_scalar_character(district, "district")
  rep_assert_scalar_character(region, "region")

  district_values <- unique(stats::na.omit(data$district))
  region_values   <- unique(stats::na.omit(data$region))

  if (!is.null(district) && !district %in% district_values) {
    cli::cli_abort(c(
      "Unknown district.",
      "x" = "{.val {district}} is not present in the data.",
      "i" = "Use one of: {paste(head(sort(district_values), 12), collapse = ', ')} ..."
    ))
  }

  if (!is.null(region) && !region %in% region_values) {
    cli::cli_abort(c(
      "Unknown region.",
      "x" = "{.val {region}} is not present in the data.",
      "i" = "Use one of: {paste(sort(region_values), collapse = ', ')}"
    ))
  }

  if (!is.null(district) && !is.null(region)) {
    plain_data  <- if (inherits(data, "sf")) sf::st_drop_geometry(data) else data
    valid_pairs <- dplyr::distinct(
      plain_data,
      district,
      region
    )

    pair_ok <- any(
      !is.na(valid_pairs$district) &
        !is.na(valid_pairs$region) &
        valid_pairs$district == district &
        valid_pairs$region == region
    )

    if (!pair_ok) {
      cli::cli_abort(
        "District {.val {district}} does not belong to region {.val {region}}."
      )
    }
  }

  invisible(TRUE)
}
