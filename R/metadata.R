#' Package metadata and citation details
#'
#' Returns a named list with information about the package and its data
#' sources, including available years, districts, and regions.
#'
#' @return A named list with the following elements:
#' \describe{
#'   \item{package}{Package name.}
#'   \item{available_years}{Integer vector of available election years.}
#'   \item{districts}{Character vector of available electoral districts.}
#'   \item{regions}{Character vector of available autonomous communities.}
#'   \item{source_project}{Name of the underlying data project.}
#'   \item{source_url}{URL of the Electoral Atlas.}
#'   \item{note}{Citation guidance.}
#' }
#' @export
#'
#' @importFrom stats na.omit
#'
#' @examples
#' \dontrun{
#' rep_metadata()
#' }
rep_metadata <- function() {
  list(
    package              = "spain2Rep",
    available_years      = rep_available_years(),
    available_referendums = rep_available_referendums(),
    districts            = sort(unique(stats::na.omit(spain2rep_1936$district))),
    regions              = sort(unique(stats::na.omit(spain2rep_1936$region))),
    source_project       = "Electoral Atlas of the Spanish Second Republic",
    source_url           = "https://www.tonirodon.cat/second-republic-atlas/en/",
    note                 = "Please cite both this package and the Electoral Atlas project."
  )
}
