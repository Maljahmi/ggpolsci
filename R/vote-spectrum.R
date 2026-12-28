#' Draw where the votes sit from left to right
#'
#' One row for each country: the parties of an election are stacked by their
#' left-right position, and the height of a block is the party's share of the
#' vote. It shows at a glance whether the votes of a country are in the center,
#' in two camps or at the ends, and compares countries on the same scale.
#'
#' The positions are the `left_right` scores of [party_table], from 0 (left) to
#' 10 (right), rounded to half a point. They are long-run averages of expert
#' surveys, not the position of a party in one election. Votes for parties with
#' no score, such as a new alliance, are in the dashed blocks on the right, so
#' that a side does not look smaller than it is without a sign of it. To place
#' them, or to use the scores of one election, add a column `left_right` to
#' `data`: where it has a number, it is used in place of the average.
#'
#' Where a block is only a part of its stack, its name has its share of the
#' vote. For a figure 3.5 inches wide, use
#' `theme = theme_polsci(base_size = 7)`.
#'
#' @param country Country codes, such as `c("DEU", "GBR")`, drawn from top to
#'   bottom.
#' @param data A data frame like [parlgov_elections].
#' @param before Use the last election on or before this day or year. `NULL`
#'   (the default) is the latest election in `data`.
#' @param min_label Parties with at least this share of the vote are named
#'   (default 5, in percent).
#' @param theme A complete ggplot2 theme, `theme_polsci()` by default.
#' @return A ggplot object.
#' @family party history
#' @seealso [party_history()], [party_table], [median_party()]
#' @examples
#' vote_spectrum(c("DEU", "GBR", "SWE"))
#'
#' # a position of your own for an alliance that has no score
#' nl <- subset(parlgov_elections, country == "NLD")
#' nl$left_right <- ifelse(nl$party_name_short == "GL-PvdA", 3, NA)
#' vote_spectrum("NLD", data = nl)
#' @export
vote_spectrum <- function(country, data = ggpolsci::parlgov_elections, before = NULL,
                          min_label = 5, theme = theme_polsci()) {
  bad <- function(msg) {
    cli::cli_abort("{paste0('vote_spectrum(): ', msg)}", class = "ggpolsci_error_vote_spectrum",
                   call = NULL)
  }
  if (missing(country) || !is.character(country) || length(country) == 0 || anyNA(country)) {
    bad("`country` must be country codes, such as c(\"DEU\", \"GBR\").")
  }
  need <- c("country", "election_date", "partyfacts_id", "party_name_short", "vote_share")
  if (!is.data.frame(data) || !all(need %in% names(data))) {
    bad(paste0("`data` must be a data frame with the columns ", paste(need, collapse = ", "), "."))
  }
  if (!(is.numeric(min_label) && length(min_label) == 1L && is.finite(min_label))) {
    bad("`min_label` must be one number.")
  }
  if (!is.null(data$left_right) && !(is.numeric(data$left_right) &&
      all(data$left_right >= 0 & data$left_right <= 10, na.rm = TRUE))) {
    bad("`left_right` in `data` must be numbers from 0 (left) to 10 (right).")
  }
  check_autoplot_theme(theme)
  before <- history_bound(before, "before", "12-31", bad)
  tb <- pc_table()
  d <- do.call(rbind, lapply(unique(country), function(cc) {
    e <- country_window(data, cc, NULL, before, "DEU", bad)
    e <- as.data.frame(e)[e$election_date == max(e$election_date) & !is.na(e$vote_share), ]
    lumped <- e$lumped %in% TRUE
    own <- if (is.null(e$left_right)) rep(NA_real_, nrow(e)) else e$left_right
    e <- e[need]
    i <- match(e$partyfacts_id, tb$partyfacts_id, incomparables = NA)
    e$x <- round(ifelse(is.na(own), tb$left_right[i], own) * 2) / 2
    e$col <- colors_from_rows(i, 0)
    e$name <- ifelse(is.na(i), as.character(e$party_name_short), tb$name_short[i])
    e$row <- paste(cc, format(e$election_date, "%Y"))
    # the votes that cannot be placed: a block for each large party, one for the rest
    no <- is.na(e$x)
    e[no, c("x", "col")] <- list(12.5, NA)
    e <- e[!no | (!lumped & e$vote_share >= min_label), ]
    rest <- e[1, ]
    rest[c("vote_share", "x", "col", "name")] <- list(100 - sum(e$vote_share), 12.5, NA, "other")
    rbind(e, if (rest$vote_share >= 0.5) rest)
  }))
  d$row <- factor(d$row, unique(d$row))
  # the blocks with a name are on top of the others, next to their names
  d <- d[order(d$row, d$x, d$name != "other" & d$vote_share >= min_label, -d$vote_share), ]
  d$top <- stats::ave(d$vote_share, d$row, d$x, FUN = cumsum)
  # a block that is not nearly all of its stack has its share next to its name
  part <- d$vote_share < 0.8 * stats::ave(d$vote_share, d$row, d$x, FUN = sum)
  lab <- d[d$vote_share >= min_label, ]
  part <- part[d$vote_share >= min_label]
  key <- paste(lab$row, lab$x)
  several <- key %in% key[duplicated(key)]
  lab$name <- paste0(lab$name, ifelse(several | part, paste0(
    ifelse(several, " ", "\n"), round(lab$vote_share), "%"), ""))
  # the names of a stack, the top block first, above the stack
  names_of <- tapply(lab$name, key, function(z) paste(rev(z), collapse = "\n"))
  lab <- lab[!duplicated(key), ]
  lab$text <- names_of[paste(lab$row, lab$x)]
  # next to another name, a name is written away from it
  side <- function(by) paste(lab$row, lab$x + by) %in% paste(lab$row, lab$x)
  lab$h <- 0.5 + 0.5 * (side(0.5) - side(-0.5))
  lab$at <- lab$x + 0.44 * (lab$h - 0.5)
  lab$top <- tapply(d$top, paste(d$row, d$x), max)[paste(lab$row, lab$x)]

  ggplot2::ggplot(d) +
    ggplot2::geom_rect(
      ggplot2::aes(xmin = .data$x - 0.22, xmax = .data$x + 0.22,
                   ymin = .data$top - .data$vote_share, ymax = .data$top),
      fill = d$col, colour = ifelse(is.na(d$col), "grey50", paper_or_white(theme$rect$fill)),
      linetype = ifelse(is.na(d$col), "22", "solid"),
      linewidth = ifelse(is.na(d$col), 0.3, 0.5)) +
    ggplot2::geom_hline(yintercept = 0, colour = theme$text$colour, linewidth = 0.3, alpha = 0.4) +
    ggplot2::geom_text(
      ggplot2::aes(.data$at, .data$top, label = .data$text, hjust = .data$h,
                   size = ggplot2::from_theme(0.8 * fontsize)),
      data = lab, vjust = -0.3, lineheight = 0.9) +
    ggplot2::facet_grid(ggplot2::vars(.data$row), switch = "y") +
    ggplot2::scale_x_continuous(limits = c(-0.3, 13), breaks = c(0, 5, 10, 12.5),
                                labels = c("Left", "Center", "Right", "No score")) +
    ggplot2::scale_y_continuous(breaks = c(0, 20, 40, 60),
                                expand = ggplot2::expansion(c(0, 0.4))) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(x = NULL, y = "Share of the vote (%)", caption = wrap_caption(paste0(
      "Positions: long-run averages of expert scores, rounded to half a point, not positions in ",
      "this election. Parties under ", min_label, "% are not named."))) +
    theme +
    ggplot2::theme(strip.placement = "outside",
                   strip.text.y.left = ggplot2::element_text(angle = 0, hjust = 1))
}
