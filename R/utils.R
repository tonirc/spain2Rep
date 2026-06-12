utils::globalVariables("rep_fill_value")

#' @keywords internal
rep_available_years <- function() {
  c(1936L)
}

#' @keywords internal
rep_available_referendums <- function() {
  c(1933L)
}

#' @importFrom cli cli_abort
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
