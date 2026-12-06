#' A plain figure theme for political science
#'
#' A light theme built on [ggplot2::theme_minimal()]. It has a pale major
#' grid, no minor grid, axis text in the ink color, a bold title and a gray
#' caption, both aligned to the left edge of the plot, a legend at the bottom
#' and bold facet labels. With the default ink and paper the theme itself
#' uses only black and grays, so its text, grid and axes print well in black
#' and white. That says nothing about the colors of the data: two party
#' colors can print as the same gray. See [check_colorblind()] for a
#' grayscale preview, and the grayscale check of [save_figure()].
#'
#' The grays of the grid, the axis ticks and the caption are mixes of `ink`
#' and `paper`, so the theme also works on a tinted or dark paper, for example
#' `theme_polsci(paper = "#FAF7F2")` or
#' `theme_polsci(ink = "grey90", paper = "grey10")`. The seat charts of
#' [geom_parliament()] and [geom_seatbar()] take their outline, majority line
#' and label colors from the same `ink` and `paper`.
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
#' @param header_family Font family of the titles and headers. `NULL` (the
#'   default) uses `base_family`.
#' @param base_line_size,base_rect_size Base sizes of line and rectangle
#'   elements, as in [ggplot2::theme_minimal()].
#' @param ink,paper The foreground and background colors (black and white by
#'   default), passed on to [ggplot2::theme_minimal()].
#' @param accent The accent color of geoms that use one, such as the line of
#'   [ggplot2::geom_smooth()].
#' @return A ggplot2 theme.
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(wt, mpg)) +
#'   geom_point() +
#'   labs(title = "Fuel economy falls with weight", caption = "Source: mtcars") +
#'   theme_polsci()
#'
#' # a dark version
#' ggplot(mtcars, aes(wt, mpg)) +
#'   geom_point() +
#'   theme_polsci(ink = "grey90", paper = "grey10")
#' @export
theme_polsci <- function(base_size = 9, base_family = "", header_family = NULL,
                         base_line_size = base_size / 22,
                         base_rect_size = base_size / 22,
                         ink = "black", paper = "white", accent = "#3366FF") {
  # the theme's grays as shares of the way from ink to paper: grey88, grey40
  # and grey30 with the default black ink and white paper
  gray <- function(level) theme_mix(ink, paper, level / 255)
  ggplot2::theme_minimal(base_size = base_size, base_family = base_family,
                         header_family = header_family,
                         base_line_size = base_line_size,
                         base_rect_size = base_rect_size, ink = ink,
                         paper = paper, accent = accent) +
    ggplot2::theme(
      panel.grid.major = ggplot2::element_line(colour = gray(224), linewidth = 0.3, inherit.blank = TRUE),
      panel.grid.minor = ggplot2::element_blank(),
      axis.text = ggplot2::element_text(colour = ink, inherit.blank = TRUE),
      axis.ticks = ggplot2::element_line(colour = gray(102), linewidth = 0.3, inherit.blank = TRUE),
      plot.title = ggplot2::element_text(face = "bold", hjust = 0, inherit.blank = TRUE),
      plot.title.position = "plot",
      plot.caption = ggplot2::element_text(colour = gray(77), hjust = 0, inherit.blank = TRUE),
      plot.caption.position = "plot",
      legend.position = "bottom",
      strip.text = ggplot2::element_text(face = "bold", hjust = 0, inherit.blank = TRUE),
      strip.background = ggplot2::element_blank()
    )
}

#' A theme for seat charts
#'
#' [theme_polsci()] with no axis text, axis titles or ticks and no panel grid,
#' and the legend at the bottom. Use it with [geom_parliament()], whose seat
#' positions mean nothing to the reader. The bars of [geom_seatbar()] and the
#' blocks of [geom_seat_blocks()] have axes that mean something, so keep the axes there.
#'
#' @param ... Passed to [theme_polsci()]: `base_size`, `ink`, `paper` and so on.
#' @return A ggplot2 theme.
#' @examples
#' seats <- data.frame(party = c("Lab", "Con", "LD"), seats = c(411, 121, 72))
#' ggplot2::ggplot(seats, ggplot2::aes(seats = seats, fill = party)) +
#'   geom_parliament() +
#'   theme_seats()
#' @export
theme_seats <- function(...) {
  theme_polsci(...) +
    ggplot2::theme(
      axis.text = ggplot2::element_blank(),
      axis.title = ggplot2::element_blank(),
      axis.ticks = ggplot2::element_blank(),
      panel.grid = ggplot2::element_blank(),
      legend.position = "bottom"
    )
}

# A color `amount` of the way from `ink` to `paper` in sRGB (0 gives the
# ink), as a hex color. A transparent or NA paper counts as white.
theme_mix <- function(ink, paper, amount) {
  v <- mix_color(ink, paper_or_white(paper), amount)
  rgb_hex(v)
}
