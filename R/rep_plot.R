#' Plot electoral variables on a map
#'
#' @param data An `sf` object returned by [rep_data()] with `geometry = TRUE`.
#' @param variable Variable name to map.
#' @param palette A viridis palette option name.
#' @param title Optional plot title.
#' @param borders Logical; draw internal polygon borders.
#'
#' @return A `ggplot` object.
#' @export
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
