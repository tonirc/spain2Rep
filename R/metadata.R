#' Package metadata and citation details
#'
#' @return A named list with package and data metadata.
#' @export
rep_metadata <- function() {
  list(
    package = "spain2Rep",
    available_years = rep_available_years(),
    source_project = "Electoral Atlas of the Spanish Second Republic",
    source_url = "https://www.tonirodon.cat/second-republic-atlas/en/",
    note = "Please cite both this package and the Electoral Atlas project."
  )
}
