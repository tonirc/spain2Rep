#' Load and filter Spanish Second Republic data
#'
#' Returns electoral or referendum data from the Electoral Atlas of the
#' Spanish Second Republic. Data are pre-processed and bundled with the
#' package; no internet connection is required.
#'
#' **Election data** (`type = "election"`, default) — key columns:
#' \describe{
#'   \item{cod_muni}{INE municipality code.}
#'   \item{district}{Electoral circumscription (e.g. `"Barcelona_capital"`).}
#'   \item{region}{Autonomous community (e.g. `"Cataluña"`).}
#'   \item{turnout_real}{Observed turnout (0–1).}
#'   \item{pct_combined_left_coalition}{Left-coalition vote share (0–1).}
#'   \item{pct_combined_right_coalition}{Right-coalition vote share (0–1).}
#' }
#'
#' **Referendum data** (`type = "referendum"`) — key columns:
#' \describe{
#'   \item{cod_muni}{INE municipality code.}
#'   \item{municipio}{Municipality name.}
#'   \item{province}{Province (e.g. `"Álava"`, `"Gipuzkoa"`, `"Bizkaia"`).}
#'   \item{region}{Autonomous community (`"País Vasco"`).}
#'   \item{n_electores}{Registered voters.}
#'   \item{favorable}{Votes in favour.}
#'   \item{adverso}{Votes against.}
#'   \item{blanco}{Blank votes.}
#'   \item{nulo}{Null votes (NA for Álava).}
#'   \item{pct_favorable}{Percentage of valid votes in favour.}
#'   \item{pct_participacion}{Turnout percentage.}
#' }
#'
#' Use [rep_metadata()] to see all available years, districts, and regions.
#'
#' @param year Integer. Year of the event. Election years: `1936`.
#'   Referendum years: `1933`. Defaults to the most recent available year
#'   for the requested `type`.
#' @param district Character. Electoral district name (elections only). Must
#'   match a value in the `district` column. Case-sensitive.
#' @param region Character. Autonomous community name. Must match a value in
#'   the `region` column. Case-sensitive.
#' @param type Character. `"election"` (default) or `"referendum"`.
#' @param geometry Logical. When `TRUE` returns an `sf` object with municipal
#'   geometries attached; when `FALSE` (default) returns a plain `tibble`.
#' @param refresh Ignored. Retained for forward compatibility.
#'
#' @return A `tibble` when `geometry = FALSE`; an `sf` object otherwise.
#' @export
#'
#' @importFrom cli cli_abort cli_warn
#' @importFrom tibble as_tibble
#' @importFrom sf st_drop_geometry
#' @importFrom stats na.omit
#'
#' @examples
#' \dontrun{
#' # Full election dataset (most recent year)
#' data <- rep_data()
#'
#' # Filter by year
#' data_1936 <- rep_data(year = 1936)
#'
#' # Filter by district
#' barcelona <- rep_data(district = "Barcelona_capital")
#'
#' # Filter by autonomous community
#' catalonia <- rep_data(region = "Cataluña")
#'
#' # Pipe-friendly
#' rep_data(year = 1936) |>
#'   dplyr::filter(turnout_real > 0.7)
#'
#' # Spatial object
#' map_data <- rep_data(year = 1936, geometry = TRUE)
#'
#' # 1933 Basque Country Statute referendum (tabular)
#' ref <- rep_data(year = 1933, type = "referendum")
#'
#' # 1933 referendum with geometry
#' ref_map <- rep_data(year = 1933, type = "referendum", geometry = TRUE)
#'
#' # Filter referendum by region
#' ref_pv <- rep_data(year = 1933, type = "referendum", region = "País Vasco")
#' }
rep_data <- function(
    year     = NULL,
    district = NULL,
    region   = NULL,
    type     = "election",
    geometry = FALSE,
    refresh  = FALSE
) {
  if (!is.logical(geometry) || length(geometry) != 1L || is.na(geometry)) {
    cli::cli_abort("{.arg geometry} must be TRUE or FALSE.")
  }

  rep_validate_type(type)

  year <- rep_validate_year(year, type = type)
  if (is.null(year)) {
    year <- if (type == "referendum") {
      max(rep_available_referendums())
    } else {
      max(rep_available_years())
    }
  }

  if (type == "referendum") {
    data <- switch(as.character(year),
      "1933" = spain2rep_ref_1933,
      cli::cli_abort("No referendum data found for year {year}.")
    )

    if (!is.null(district)) {
      cli::cli_warn(c(
        "{.arg district} is not applicable to referendum data and will be ignored.",
        "i" = "Use {.arg region} to filter referendum results."
      ))
    }

    rep_assert_scalar_character(region, "region")
    if (!is.null(region)) {
      region_values <- unique(stats::na.omit(data$region))
      if (!region %in% region_values) {
        cli::cli_abort(c(
          "Unknown region.",
          "x" = "{.val {region}} is not present in the referendum data.",
          "i" = "Available regions: {paste(sort(region_values), collapse = ', ')}."
        ))
      }
      data <- data[!is.na(data$region) & data$region == region, ]
    }
  } else {
    data <- switch(as.character(year),
      "1936" = spain2rep_1936,
      cli::cli_abort("Internal data for year {year} not found.")
    )

    rep_validate_district_region(data, district = district, region = region)

    if (!is.null(district)) {
      data <- data[!is.na(data$district) & data$district == district, ]
    }

    if (!is.null(region)) {
      data <- data[!is.na(data$region) & data$region == region, ]
    }
  }

  if (isTRUE(geometry)) {
    return(data)
  }

  tibble::as_tibble(sf::st_drop_geometry(data))
}
