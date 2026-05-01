#' Load and filter Spanish Second Republic data
#'
#' Downloads (or reads cached) electoral Atlas data and returns either a tidy
#' tabular object or spatial features.
#'
#' @param year Election year. Currently available: 1936.
#' @param district Optional district name.
#' @param region Optional autonomous community key.
#' @param geometry Logical; return `sf` object when TRUE.
#' @param refresh Logical; force cache refresh.
#'
#' @return A `tibble` when `geometry = FALSE`; an `sf` object otherwise.
#' @export
rep_data <- function(
    year = NULL,
    district = NULL,
    region = NULL,
    geometry = FALSE,
    refresh = FALSE
) {
  if (!is.logical(geometry) || length(geometry) != 1L || is.na(geometry)) {
    cli::cli_abort("{.arg geometry} must be TRUE or FALSE.")
  }

  year <- rep_validate_year(year)
  if (is.null(year)) {
    year <- max(rep_available_years())
  }

  cache_dir <- rep_sync_cache(refresh = refresh)
  muni_path <- file.path(cache_dir, "municipios.geojson")

  if (!file.exists(muni_path)) {
    cli::cli_abort("Cached municipalities data not found.")
  }

  data <- rep_read_sf(muni_path)
  data$year <- year

  data <- rep_add_spatial_keys(data, year = year, cache_dir = cache_dir)
  rep_validate_district_region(data, district = district, region = region)

  if (!is.null(district)) {
    data <- data[data$district == district, ]
  }

  if (!is.null(region)) {
    data <- data[data$region == region, ]
  }

  if (isTRUE(geometry)) {
    return(data)
  }

  tibble::as_tibble(sf::st_drop_geometry(data))
}
