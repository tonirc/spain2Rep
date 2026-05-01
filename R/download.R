#' Synchronize source data into local cache
#'
#' @param refresh Logical; if TRUE, forces a fresh copy of source files.
#' @return Character path to cache directory.
#' @keywords internal
rep_sync_cache <- function(refresh = FALSE) {
  if (!is.logical(refresh) || length(refresh) != 1L || is.na(refresh)) {
    cli::cli_abort("{.arg refresh} must be TRUE or FALSE.")
  }

  source_dir <- rep_resolve_data_dir()
  cache_dir <- rep_cache_dir()

  files <- c(
    "municipios.geojson",
    "districts_31.geojson",
    "districts_33_36.geojson",
    "communities.geojson"
  )

  for (nm in files) {
    src <- file.path(source_dir, nm)
    dst <- file.path(cache_dir, nm)

    if (!file.exists(src)) {
      next
    }

    if (isTRUE(refresh) || !file.exists(dst)) {
      ok <- file.copy(src, dst, overwrite = TRUE)
      if (!isTRUE(ok)) {
        cli::cli_abort("Failed to copy {.file {src}} into local cache.")
      }
    }
  }

  cache_dir
}
