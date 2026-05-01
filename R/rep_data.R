#' Load and filter Spanish Second Republic data
#'
#' Returns electoral and contextual data from the Electoral Atlas of the
#' Spanish Second Republic. Data are pre-processed and bundled with the
#' package; no internet connection is required.
#'
#' Key columns in the returned object:
#' \describe{
#'   \item{cod_muni}{INE municipality code.}
#'   \item{district}{Electoral circumscription (e.g. `"Barcelona_capital"`).}
#'   \item{region}{Autonomous community (e.g. `"Cataluña"`).}
#'   \item{turnout_real}{Observed turnout (0–1).}
#'   \item{pct_combined_left_coalition}{Left-coalition vote share (0–1).}
#'   \item{pct_combined_right_coalition}{Right-coalition vote share (0–1).}
#' }
#' Use [rep_metadata()] to see all available years, districts, and regions.
#'
#' @param year Integer. Election year. Currently available: `1936`.
#'   Defaults to the most recent available year.
#' @param district Character. Electoral district name. Must match a value in the
#'   `district` column. Case-sensitive.
#' @param region Character. Autonomous community name. Must match a value in the
#'   `region` column. Case-sensitive.
#' @param geometry Logical. When `TRUE` returns an `sf` object with municipal
#'   geometries attached; when `FALSE` (default) returns a plain `tibble`.
#' @param refresh Ignored. Retained for forward compatibility.
#'
#' @return A `tibble` when `geometry = FALSE`; an `sf` object otherwise.
#' @export
#'
#' @importFrom cli cli_abort
#' @importFrom tibble as_tibble
#' @importFrom sf st_drop_geometry
#'
#' @examples
#' \dontrun{
#' # Full dataset (most recent year)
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
#' }
rep_data <- function(
    year     = NULL,
    district = NULL,
    region   = NULL,
    geometry = FALSE,
    refresh  = FALSE
) {
  if (!is.logical(geometry) || length(geometry) != 1L || is.na(geometry)) {
    cli::cli_abort("{.arg geometry} must be TRUE or FALSE.")
  }

  year <- rep_validate_year(year)
  if (is.null(year)) {
    year <- max(rep_available_years())
  }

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

  if (isTRUE(geometry)) {
    return(data)
  }

  tibble::as_tibble(sf::st_drop_geometry(data))
}
