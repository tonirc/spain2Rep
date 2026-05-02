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
#' @importFrom ggplot2 ggplot aes geom_sf labs scale_fill_viridis_c scale_fill_manual
#' @importFrom scales viridis_pal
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
  border_color <- if (isTRUE(borders)) "white" else NA

  if (!is.numeric(fill_values)) {
    # Convert NA to an explicit "No data" factor level so it appears in the legend
    char_vals    <- ifelse(is.na(fill_values), "No data", as.character(fill_values))
    non_na_cats  <- sort(unique(char_vals[char_vals != "No data"]))
    has_no_data  <- any(char_vals == "No data")
    all_cats     <- c(non_na_cats, if (has_no_data) "No data" else NULL)
    data$rep_fill_value <- factor(char_vals, levels = all_cats)

    cat_colors <- scales::viridis_pal(option = palette)(length(non_na_cats))
    names(cat_colors) <- non_na_cats
    if (has_no_data) cat_colors["No data"] <- "grey85"

    ggplot2::ggplot(data) +
      ggplot2::geom_sf(
        ggplot2::aes(fill = rep_fill_value),
        color     = border_color,
        linewidth = 0.05
      ) +
      ggplot2::labs(fill = variable, title = title) +
      ggplot2::scale_fill_manual(values = cat_colors, drop = FALSE)

  } else {
    # Two-layer approach: grey base for all polygons, viridis on top for non-NA
    data$rep_fill_value <- fill_values

    ggplot2::ggplot(data) +
      ggplot2::geom_sf(
        fill      = "grey85",
        color     = border_color,
        linewidth = 0.05
      ) +
      ggplot2::geom_sf(
        data      = data[!is.na(data$rep_fill_value), ],
        ggplot2::aes(fill = rep_fill_value),
        color     = border_color,
        linewidth = 0.05
      ) +
      ggplot2::labs(fill = variable, title = title) +
      ggplot2::scale_fill_viridis_c(option = palette, na.value = "grey85")
  }
}
