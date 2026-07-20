#' Load and filter Spanish Second Republic data
#'
#' Returns electoral or referendum data from the Electoral Atlas of the
#' Spanish Second Republic. Data are pre-processed and bundled with the
#' package; no internet connection is required.
#'
#' **Election data** (`type = "election"`, default) is available at two
#' geographic levels, controlled by `level`:
#' \describe{
#'   \item{`"municipality"`}{One row per municipality (years 1933, 1936),
#'     with vote shares grouped by ideological platform
#'     (`platform_summ`). Key columns: `cod_muni` (INE municipality code),
#'     `district` (electoral circumscription, e.g. `"Barcelona_capital"`),
#'     `region` (autonomous community), `turnout_real` (0-100),
#'     and, for each platform, `pct_combined_<platform>` (0-100).}
#'   \item{`"district"`}{One row per electoral district (years 1931, 1933,
#'     1936). With `detail = "shares"` (default), vote shares are grouped
#'     by platform, mirroring the municipality-level columns but using
#'     `pct_sumbased_<platform>` (0-100; there is no district-level
#'     `pct_combined` variant). With `detail = "candidates"`, one row per
#'     candidate is returned instead (`idcand1`, `full_cand_name`, `party`,
#'     `platform_summ`, `votes`, `elected_status`); this detail has no
#'     bundled geometry.}
#' }
#'
#' **Referendum data** (`type = "referendum"`) covers two statute
#' referendums, each with its own source-native columns:
#' \describe{
#'   \item{1933 (`municipio`, País Vasco)}{`cod_muni` (INE municipality
#'     code), `municipio` (municipality name), `province` (`"Álava"`,
#'     `"Gipuzkoa"`, or `"Bizkaia"`), `region` (`"País Vasco"`),
#'     `n_electores` (registered voters), `favorable`/`adverso`/`blanco`/
#'     `nulo` (vote counts; `nulo` is NA for Álava), and
#'     `pct_favorable`/`pct_adverso`/`pct_blanco`/`pct_nulo`/
#'     `pct_participacion` (percentages).}
#'   \item{1936 (`municipality`, Galicia)}{`cod_muni`, `municipality`,
#'     `province` (`"A Coruña"`, `"Lugo"`, `"Ourense"`, or `"Pontevedra"`),
#'     `region` (`"Galicia"`), and `perc_ayes`/`perc_nay`/`perc_blank`/
#'     `perc_turnout` (percentages). 21 of 335 municipalities have no
#'     bundled geometry (annexed by a neighbour before 1936, created after
#'     1936, or otherwise not resolvable to a 1930-shapefile polygon); they
#'     are still returned when `geometry = FALSE`.}
#' }
#'
#' Use [rep_metadata()] to see all available years, districts, and regions.
#'
#' @param year Integer. Year of the event. Election years depend on `level`:
#'   `1933` or `1936` for `level = "municipality"`; `1931`, `1933`, or `1936`
#'   for `level = "district"`. Referendum years: `1933` (País Vasco) or
#'   `1936` (Galicia). Defaults to the most recent available year for the
#'   requested `type`/`level`.
#' @param district Character. Electoral district name. Must match a value in
#'   the `district` column (not applicable to referendum data). Case-sensitive.
#' @param region Character. Autonomous community name. Must match a value in
#'   the `region` column. Case-sensitive.
#' @param type Character. `"election"` (default) or `"referendum"`.
#' @param level Character. Geographic level for election data: `"municipality"`
#'   (default) or `"district"`. Ignored for referendum data.
#' @param detail Character. For `level = "district"` election data: `"shares"`
#'   (default, platform-level vote shares) or `"candidates"` (one row per
#'   candidate, no geometry support). Ignored otherwise.
#' @param geometry Logical. When `TRUE` returns an `sf` object with
#'   geometries attached; when `FALSE` (default) returns a plain `tibble`.
#'   Not supported when `detail = "candidates"`.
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
#' # Full municipality-level election dataset (most recent year)
#' data <- rep_data()
#'
#' # Filter by year
#' data_1933 <- rep_data(year = 1933)
#'
#' # Filter by district
#' barcelona <- rep_data(district = "Barcelona_capital")
#'
#' # Filter by autonomous community
#' catalonia <- rep_data(region = "Cataluña")
#'
#' # Pipe-friendly
#' rep_data(year = 1936) |>
#'   dplyr::filter(turnout_real > 70)
#'
#' # Spatial object
#' map_data <- rep_data(year = 1936, geometry = TRUE)
#'
#' # District-level vote shares, including 1931
#' dist_1931 <- rep_data(year = 1931, level = "district")
#'
#' # District-level candidate detail (no geometry)
#' candidates <- rep_data(year = 1936, level = "district", detail = "candidates")
#'
#' # 1933 Basque Country Statute referendum (tabular)
#' ref <- rep_data(year = 1933, type = "referendum")
#'
#' # 1933 referendum with geometry
#' ref_map <- rep_data(year = 1933, type = "referendum", geometry = TRUE)
#'
#' # Filter referendum by region
#' ref_pv <- rep_data(year = 1933, type = "referendum", region = "País Vasco")
#'
#' # 1936 Galicia Statute referendum
#' ref_gal <- rep_data(year = 1936, type = "referendum")
#' }
rep_data <- function(
    year     = NULL,
    district = NULL,
    region   = NULL,
    type     = "election",
    level    = "municipality",
    detail   = "shares",
    geometry = FALSE,
    refresh  = FALSE
) {
  if (!is.logical(geometry) || length(geometry) != 1L || is.na(geometry)) {
    cli::cli_abort("{.arg geometry} must be TRUE or FALSE.")
  }

  rep_validate_type(type)

  if (type == "referendum") {
    if (!identical(level, "municipality")) {
      cli::cli_warn(c(
        "{.arg level} is not applicable to referendum data and will be ignored.",
        "i" = "Referendum data is only available at the municipality level."
      ))
    }
    if (!identical(detail, "shares")) {
      cli::cli_warn("{.arg detail} is not applicable to referendum data and will be ignored.")
    }

    year <- rep_validate_year(year, type = type)
    if (is.null(year)) {
      year <- max(rep_available_referendums())
    }

    data <- switch(as.character(year),
      "1933" = spain2rep_ref_1933,
      "1936" = spain2rep_ref_1936,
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
    rep_validate_level(level)
    rep_validate_detail(detail)

    if (level == "municipality" && detail == "candidates") {
      cli::cli_abort(c(
        "No candidate-level detail is bundled at the municipality level.",
        "i" = "Use {.code level = \"district\"} for candidate-level detail."
      ))
    }
    if (level == "district" && detail == "candidates" && isTRUE(geometry)) {
      cli::cli_abort(c(
        "{.arg geometry} is not supported when {.code detail = \"candidates\"}.",
        "i" = "Candidate-level data has many rows per district; use {.code detail = \"shares\"} for mapping."
      ))
    }

    year <- rep_validate_year(year, type = type, level = level)
    if (is.null(year)) {
      year <- max(rep_available_years(level))
    }

    data <- if (level == "district" && detail == "candidates") {
      spain2rep_district_candidates
    } else if (level == "district") {
      spain2rep_district
    } else {
      spain2rep_muni
    }

    data <- data[data$year == year, ]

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

  if (inherits(data, "sf")) {
    return(tibble::as_tibble(sf::st_drop_geometry(data)))
  }

  tibble::as_tibble(data)
}
