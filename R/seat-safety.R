#' Draw every seat by how safe it is
#'
#' Each seat is one dot, placed by its winning margin and stacked in the row of
#' the party that won it, so the close seats of a party (on the left, in the
#' shaded band) and its safe seats are seen at once. The rows are named with
#' the seats of the party and how many of them were close.
#'
#' The dots are stacked in steps of one point of margin. A row is as high as its
#' tallest stack, so the dots of all rows have the same scale and can be
#' compared. For a figure 3.5 inches wide, use `size = 0.6` and
#' `theme = theme_polsci(base_size = 7)`.
#'
#' @param data A data frame with one row per seat.
#' @param winner,margin Columns of `data`: the party that won the seat, and its
#'   winning margin in percentage points.
#' @param country The country of the parties, for their colors, as in
#'   [party_colors()].
#' @param marginal A seat with a margin below this whole number of points is
#'   close (default 5).
#' @param top The number of parties with a row of their own (default 6, the
#'   parties with the most seats). The others share the row "Other".
#' @param size The size of the dots (default 1.3).
#' @param theme A complete ggplot2 theme, `theme_polsci()` by default.
#' @return A ggplot object.
#' @family seat charts
#' @seealso [party_margin()] for maps of the margin, [seats_at_swing()] for the
#'   seats that a swing would move.
#' @examples
#' seat_safety(districts_example, winner, margin, country = "GBR")
#' @export
seat_safety <- function(data, winner, margin, country = NULL, marginal = 5, top = 6,
                        size = 1.3, theme = theme_polsci()) {
  bad <- function(msg) {
    cli::cli_abort("{paste0('seat_safety(): ', msg)}", class = "ggpolsci_error_seat_safety",
                   call = NULL)
  }
  if (!is.data.frame(data) || nrow(data) == 0) bad("`data` must be a data frame with rows.")
  check_autoplot_theme(theme)
  party <- as.character(rlang::eval_tidy(rlang::enquo(winner), data))
  margin <- rlang::eval_tidy(rlang::enquo(margin), data)
  if (length(party) != nrow(data) || anyNA(party)) bad("`winner` must name a party for every seat.")
  if (!is.numeric(margin) || length(margin) != nrow(data) || !all(is.finite(margin)) ||
      any(margin < 0 | margin > 100)) {
    bad("`margin` must be a number of points from 0 to 100 for every seat.")
  }
  marginal <- history_whole(marginal, "marginal", 1, bad)
  if (marginal > 100) bad("`marginal` must be 100 points or fewer.")
  top <- history_whole(top, "top", 1, bad)

  n <- sort(table(party), decreasing = TRUE)
  own <- names(utils::head(n, top))
  rest <- n[!names(n) %in% own]
  row <- ifelse(party %in% own, party, "Other")
  rows <- c(setdiff(own, "Other"), if ("Other" %in% row) "Other")
  idx <- match_parties(rows, country = country, fn = "seat_safety", on_ambiguous = "mark")
  col <- colors_from_rows(idx, 0)
  paper <- paper_or_white(theme$rect$fill)
  col <- role_colors(col, "line", paper)

  d <- data.frame(row = match(row, rows), x = pmin(floor(margin), 99) + 0.5)
  d$k <- stats::ave(d$x, d$row, d$x, FUN = seq_along)
  high <- pmax(tapply(d$k, d$row, max), 3)  # room for a name of two lines
  mid <- -cumsum(high + 3) + (high + 3) / 2
  d$y <- mid[d$row] + d$k - (stats::ave(d$k, d$row, d$x, FUN = max) + 1) / 2
  close <- tapply(margin < marginal, factor(row, rows), sum)
  seats <- tapply(margin, factor(row, rows), length)
  lab <- paste0(rows, "\n", seats, ifelse(seats == 1, " seat, ", " seats, "), close, " close")

  ggplot2::ggplot(d, ggplot2::aes(.data$x, .data$y)) +
    ggplot2::annotate("rect", xmin = 0, xmax = marginal, ymin = -Inf, ymax = Inf,
                      fill = theme$text$colour, alpha = 0.08) +
    ggplot2::geom_point(colour = col[d$row], size = size) +
    ggplot2::scale_x_continuous(limits = c(0, NA), expand = ggplot2::expansion(c(0, 0.02))) +
    ggplot2::scale_y_continuous(breaks = unname(mid), labels = lab,
                                limits = c(-sum(high + 3), 0), expand = c(0, 0)) +
    ggplot2::labs(x = "Winning margin (points)", y = NULL,
                  caption = wrap_caption(paste0(
                    "One dot is one seat, in steps of 1 point. Shaded: won by less than ", marginal,
                    if (marginal == 1) " point." else " points.",
                    if (length(rest) > 0) paste0(" Other: ", paste(names(rest), rest, collapse = ", "), ".")))) +
    theme +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                   axis.ticks.y = ggplot2::element_blank())
}
