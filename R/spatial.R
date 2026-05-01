#' @keywords internal
rep_district_column <- function(year) {
  if (identical(year, 1931L)) {
    return("dist31")
  }

  "dist33_36"
}

#' @keywords internal
rep_read_sf <- function(path) {
  x <- sf::st_read(path, quiet = TRUE)

  if (any(!sf::st_is_valid(x))) {
    x <- sf::st_make_valid(x)
  }

  x
}

#' @keywords internal
rep_overlay_first <- function(points, polygons, field_name) {
  idx <- sf::st_intersects(points, polygons)

  out <- vapply(idx, function(i) {
    if (length(i) < 1L) {
      return(NA_character_)
    }
    as.character(polygons[[field_name]][i[[1]]])
  }, character(1))

  out
}

#' @keywords internal
rep_add_spatial_keys <- function(muni_sf, year, cache_dir) {
  district_file <- if (identical(year, 1931L)) {
    "districts_31.geojson"
  } else {
    "districts_33_36.geojson"
  }

  district_path <- file.path(cache_dir, district_file)
  community_path <- file.path(cache_dir, "communities.geojson")

  if (!file.exists(district_path) || !file.exists(community_path)) {
    cli::cli_abort("District/community geometry files are required for filtering.")
  }

  districts <- rep_read_sf(district_path)
  communities <- rep_read_sf(community_path)

  if (sf::st_crs(districts) != sf::st_crs(muni_sf)) {
    districts <- sf::st_transform(districts, sf::st_crs(muni_sf))
  }

  if (sf::st_crs(communities) != sf::st_crs(muni_sf)) {
    communities <- sf::st_transform(communities, sf::st_crs(muni_sf))
  }

  # Use a projected CRS for robust point-in-polygon matching.
  muni_work <- sf::st_transform(muni_sf, 3857)
  districts_work <- sf::st_transform(districts, 3857)
  communities_work <- sf::st_transform(communities, 3857)

  district_field <- rep_district_column(year)
  points <- sf::st_point_on_surface(sf::st_geometry(muni_work))

  muni_sf$district <- rep_overlay_first(points, districts_work, district_field)
  muni_sf$region <- rep_overlay_first(points, communities_work, "community_key")

  muni_sf
}
