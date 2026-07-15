#' Package metadata and citation details
#'
#' Returns a named list with information about the package and its data
#' sources, including available years, districts, and regions.
#'
#' @return A named list with the following elements:
#' \describe{
#'   \item{package}{Package name.}
#'   \item{available_years}{Named list of integer vectors of available
#'     election years, one element per geographic `level`
#'     (`"municipality"`, `"district"`).}
#'   \item{available_referendums}{Integer vector of available referendum years.}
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
    package                = "spain2Rep",
    available_years        = list(
      municipality = rep_available_years("municipality"),
      district     = rep_available_years("district")
    ),
    available_referendums  = rep_available_referendums(),
    districts               = sort(unique(stats::na.omit(spain2rep_district$district))),
    regions                 = sort(unique(stats::na.omit(spain2rep_muni$region))),
    source_project          = "Electoral Atlas of the Spanish Second Republic",
    source_url              = "https://www.tonirodon.cat/second-republic-atlas/en/",
    note                    = "Please cite both this package and the Electoral Atlas project."
  )
}
