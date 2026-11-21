#' A plain figure theme for political science
#'
#' A light theme built on [ggplot2::theme_minimal()]. It has a pale major
#' grid, no minor grid, black axis text, a bold title and a gray caption, both
#' aligned to the left edge of the plot, a legend at the bottom and bold
#' facet labels. The theme itself uses only black and grays, so its text,
#' grid and axes print well in black and white. That says nothing about the
#' colors of the data: two party colors can print as the same gray. See
#' [check_colorblind()] for a grayscale preview, and the grayscale check of
#' [save_figure()].
#'
#' With many parties the bottom legend can run past the figure edge. Use
#' `+ ggplot2::guides(fill = ggplot2::guide_legend(nrow = 2))` or
#' `+ ggplot2::theme(legend.position = "right")`. AJPS wants the legend below
#' or inside the plot, so use `guide_legend(nrow = 2)` there.
#'
#' AJPS asks for no background gridlines. To remove them, add
#' `+ ggplot2::theme(panel.grid = ggplot2::element_blank())`.
#'
#' @param base_size Base font size in points.
#' @param base_family Base font family. The default uses the device's font.
#' @return A ggplot2 theme.
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(wt, mpg)) +
#'   geom_point() +
#'   labs(title = "Fuel economy falls with weight", caption = "Source: mtcars") +
#'   theme_polsci()
#' @export
theme_polsci <- function(base_size = 9, base_family = "") {
  ggplot2::theme_minimal(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      panel.grid.major = ggplot2::element_line(colour = "grey88", linewidth = 0.3, inherit.blank = TRUE),
      panel.grid.minor = ggplot2::element_blank(),
      axis.text = ggplot2::element_text(colour = "black", inherit.blank = TRUE),
      axis.ticks = ggplot2::element_line(colour = "grey40", linewidth = 0.3, inherit.blank = TRUE),
      plot.title = ggplot2::element_text(face = "bold", hjust = 0, inherit.blank = TRUE),
      plot.title.position = "plot",
      plot.caption = ggplot2::element_text(colour = "grey30", hjust = 0, inherit.blank = TRUE),
      plot.caption.position = "plot",
      legend.position = "bottom",
      strip.text = ggplot2::element_text(face = "bold", hjust = 0, inherit.blank = TRUE),
      strip.background = ggplot2::element_blank()
    )
}
