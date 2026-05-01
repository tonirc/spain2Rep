#' @keywords internal
rep_available_years <- function() {
  c(1936)
}

#' @keywords internal
rep_cache_dir <- function() {
  cache_dir <- tools::R_user_dir("spain2Rep", which = "cache")
  dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
  cache_dir
}

#' @keywords internal
rep_package_root <- function() {
  ns <- tryCatch(getNamespace("spain2Rep"), error = function(e) NULL)

  if (!is.null(ns)) {
    ns_path <- tryCatch(getNamespaceInfo(ns, "path"), error = function(e) "")
    if (nzchar(ns_path)) {
      return(normalizePath(ns_path, winslash = "/", mustWork = FALSE))
    }
  }

  normalizePath(getwd(), winslash = "/", mustWork = FALSE)
}

#' @keywords internal
rep_data_dir_candidates <- function() {
  env_dir <- Sys.getenv("SPAIN2REP_DATA_DIR", unset = "")
  opt_dir <- getOption("spain2Rep.data_dir", default = "")
  pkg_root <- rep_package_root()

  c(
    env_dir,
    opt_dir,
    file.path(pkg_root, "inst", "extdata"),
    file.path(pkg_root, "..", "Website", "data")
  )
}

#' @keywords internal
rep_resolve_data_dir <- function() {
  candidates <- rep_data_dir_candidates()
  candidates <- unique(candidates[nzchar(candidates)])

  for (path in candidates) {
    if (dir.exists(path) && file.exists(file.path(path, "municipios.geojson"))) {
      return(normalizePath(path, winslash = "/", mustWork = TRUE))
    }
  }

  cli::cli_abort(c(
    "Could not find source data directory.",
    "i" = "Set either:",
    "i" = "  Sys.setenv(SPAIN2REP_DATA_DIR = '/absolute/path/to/Website/data')",
    "i" = "or set options(spain2Rep.data_dir = '/absolute/path/to/Website/data')."
  ))
}

#' @keywords internal
rep_assert_scalar_character <- function(x, arg_name) {
  if (is.null(x)) {
    return(invisible(NULL))
  }

  if (!is.character(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg_name}} must be a single non-missing character value.")
  }

  invisible(NULL)
}
