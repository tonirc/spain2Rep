#' Plot electoral variables on a map
#'
#' Creates a publication-ready choropleth map from an `sf` object returned by
#' [rep_data()] with `geometry = TRUE`.
#'
#' @param data An `sf` object returned by [rep_data()] with `geometry = TRUE`.
#' @param variable Character. Name of the column to map.
#' @param palette Character. A viridis palette option (`"viridis"`, `"magma"`,
#'   `"plasma"`, `"inferno"`, `"cividis"`, `"rocket"`, `"mako"`, `"turbo"`).
#'   Default `"viridis"`.
#' @param title Character. Plot title. Defaults to the variable name.
#' @param borders Logical. Draw white polygon borders when `TRUE` (default).
#'
#' @return A `ggplot` object.
#' @export
#'
#' @importFrom cli cli_abort
#' @importFrom ggplot2 ggplot aes geom_sf labs scale_fill_viridis_c scale_fill_viridis_d
#'
#' @examples
#' \dontrun{
#' map_data <- rep_data(year = 1936, geometry = TRUE)
#'
#' # Turnout map
#' rep_plot(map_data, variable = "turnout_real")
#'
#' # Left-coalition vote share
#' rep_plot(map_data, variable = "pct_combined_left_coalition")
#' }
rep_plot <- function(data, variable, palette = "viridis", title = NULL, borders = TRUE) {
  if (!inherits(data, "sf")) {
    cli::cli_abort("{.arg data} must be an sf object. Use rep_data(geometry = TRUE).")
  }

  rep_assert_scalar_character(variable, "variable")

  if (!variable %in% names(data)) {
    cli::cli_abort("Variable {.val {variable}} is not present in {.arg data}.")
  }

  if (is.null(title)) {
    title <- variable
  }

  fill_values <- data[[variable]]
  data$rep_fill_value <- fill_values
  border_color <- if (isTRUE(borders)) "white" else NA

  p <- ggplot2::ggplot(data) +
    ggplot2::geom_sf(
      ggplot2::aes(fill = rep_fill_value),
      color = border_color,
      linewidth = 0.05
    ) +
    ggplot2::labs(fill = variable, title = title)

  if (is.numeric(fill_values)) {
    p <- p + ggplot2::scale_fill_viridis_c(option = palette, na.value = "grey85")
  } else {
    p <- p + ggplot2::scale_fill_viridis_d(option = palette, na.value = "grey85")
  }

  p
}
