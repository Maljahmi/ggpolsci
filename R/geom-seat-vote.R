# Votes to seats: each party's share of the votes against its share of the
# seats, as arrows, a scatter or ribbons between two bars.

# Where the two bars and the label zones of the ribbon style sit on the x
# axis (data units; the y axis is percent, 0 to 100)
ribbon_frame <- list(votes = c(1.3, 1.8), seats = c(4.8, 5.3), width = 6.6,
                     below = -8)

# The names of the indices that `indices` of geom_seat_vote() takes
vote_index_names <- c("gallagher", "lh", "enp", "golosov",
                      "largest_seat_bonus")

#' @noRd
StatSeatVote <- ggplot2::ggproto("StatSeatVote", ggplot2::Stat,
  required_aes = c("votes", "seats", "fill"),
  # `lumped` is a hidden aesthetic: it has no scale and no legend
  optional_aes = "lumped",

  setup_data = function(data, params) {
    data$fill <- fill_in_data_order(data$fill)
    ok <- !is.na(data$seats) & !is.na(data$votes) & !is.na(data$fill)
    if (any(ok)) {
      # an animated chart counts each state apart
      panel <- panel_with_frame(data)
      check_seats(data$seats[ok], "geom_seat_vote")
      check_votes(data$votes[ok], "geom_seat_vote")
      inform_repeated_parties(data$fill[ok], panel[ok], "geom_seat_vote")
      sums <- tapply(data$votes[ok], panel[ok], sum)
      if (any(sums <= 0)) {
        cli::cli_abort("geom_seat_vote(): a panel has no votes.", class = "ggpolsci_error_args", call = NULL)
      }
      seat_sums <- tapply(data$seats[ok], panel[ok], sum)
      if (any(seat_sums <= 0)) {
        cli::cli_abort(c("geom_seat_vote(): a panel (or state of an animation) has no seats.",
                         i = "Shares of the seats need at least one seat in each."),
                       class = "ggpolsci_error_args", call = NULL)
      }
    }
    data
  },

  compute_panel = function(data, scales, style = "arrows", indices = NULL,
                           min_label = 0.03, labels = TRUE) {
    by_frame(data, function(d) vote_panel(d, style, indices, min_label))
  }
)

# Votes must be numbers of 0 or more
check_votes <- function(votes, fn) {
  ok <- is.numeric(votes) && !anyNA(votes) && all(is.finite(votes)) &&
    all(votes >= 0)
  if (!ok) {
    cli::cli_abort(paste0(fn, "(): `votes` must be numbers of 0 or more ",
                          "(votes or vote shares)."), class = "ggpolsci_error_args", call = NULL)
  }
  invisible(votes)
}

# The parties of one panel (or one state of an animated panel): one row for
# each party, with its share of the votes and of the seats in percent (a
# party with no seats has a row), its gap, and the columns the style needs.
# Shares are of the sum over all rows, a lumped row included.
vote_panel <- function(data, style, indices, min_label) {
  fill <- data$fill
  lev <- levels(fill)
  idx <- as.integer(fill)
  present <- sort(unique(idx))
  lumped_row <- lumped_flag(data$lumped, nrow(data))
  votes <- vapply(present, function(k) sum(data$votes[idx == k]), 0)
  seats <- vapply(present, function(k) sum(data$seats[idx == k]), 0)
  lumped <- vapply(present, function(k) any(lumped_row[idx == k]), TRUE)
  n <- length(present)
  vote <- 100 * votes / sum(votes)
  seat <- 100 * seats / sum(seats)
  gap <- seat - vote
  nl <- which(!lumped)
  lu <- which(lumped)
  out <- data.frame(fill = factor(lev[present], levels = lev), group = present,
                    label = lev[present], lumped = lumped, vote = vote,
                    seat = seat, gap = gap, n_seats = round(seats),
                    stringsAsFactors = FALSE)
  if (style == "arrows") {
    # sorted by the gap, the biggest gain on top; a lumped row is last
    o <- c(nl[order(-gap[nl], present[nl])], lu)
    rank <- integer(n)
    rank[o] <- seq_len(n)
    out$x <- vote
    out$xend <- seat
    out$y <- n - rank + 1
    # room after the longest arrow for the labels
    out$xmax <- rep(max(c(vote, seat)) * 1.3, n)
  } else if (style == "scatter") {
    lim <- max(c(vote, seat)) * 1.05
    out$x <- vote
    out$y <- seat
    out$xmin <- 0
    out$xmax <- lim
    out$ymin <- 0
    out$ymax <- lim
    out$lim <- lim
  } else {
    # the same party order on both bars: the order of the levels, a lumped
    # row last
    o <- c(nl, lu)
    vs <- stack_spans(vote, o)
    ss <- stack_spans(seat, o)
    out$vmin <- 100 - vs$end
    out$vmax <- 100 - vs$start
    out$smin <- 100 - ss$end
    out$smax <- 100 - ss$start
    out$x <- mean(ribbon_frame$votes)
    out$y <- (out$vmin + out$vmax) / 2
    out$xmin <- 0
    out$xmax <- ribbon_frame$width
    out$ymin <- ribbon_frame$below
    out$ymax <- if (is.null(indices)) 100 else 106
  }
  out$index_label <- if (is.null(indices)) {
    NA_character_
  } else {
    vote_index_text(out$label, votes, seats, lumped, indices)
  }
  out
}

# The text of the `indices` label, from election_indices()
vote_index_text <- function(party, votes, seats, lumped, indices) {
  d <- data.frame(party = party, votes = votes, seats = seats, lumped = lumped,
                  stringsAsFactors = FALSE)
  bounds <- any(lumped)
  res <- suppressMessages(election_indices(
    d, party, votes, seats, others = if (bounds) "bounds" else "error"
  ))
  num <- function(v) formatC(v, digits = 1, format = "f")
  parts <- vapply(indices, function(i) {
    switch(i,
      gallagher = paste0("Gallagher ", num(res$gallagher)),
      lh = paste0("Loosemore-Hanby ", num(res$lh)),
      golosov = paste0("Golosov ", num(res$golosov)),
      largest_seat_bonus = paste0("Seat bonus of the largest party ",
                                  sprintf("%+.1f", res$largest_seat_bonus)),
      enp = {
        rng <- function(lo, hi) {
          if (is.null(hi) || isTRUE(num(lo) == num(hi))) num(lo)
          else paste0(num(lo), "-", num(hi))
        }
        if (bounds) {
          paste0("ENP ", rng(res$enp_votes_lower, res$enp_votes_upper),
                 " votes, ", rng(res$enp_seats_lower, res$enp_seats_upper),
                 " seats")
        } else {
          paste0("ENP ", num(res$enp_votes), " votes, ", num(res$enp_seats),
                 " seats")
        }
      })
  }, "")
  paste(parts, collapse = "; ")
}

# The edge of a ribbon between two bars: `n` points along an S curve
ribbon_edge <- function(x0, x1, y0, y1, n = 30) {
  t <- seq(0, 1, length.out = n)
  s <- 1 / (1 + exp(-9 * (t - 0.5)))
  w <- (s - s[1]) / (s[n] - s[1])
  data.frame(x = x0 + t * (x1 - x0), y = y0 + w * (y1 - y0))
}

# The polygon of one ribbon: the top edge from the votes bar to the seats
# bar and the bottom edge back, always 2 * `n` points, so a ribbon tweens
# point by point (a party with no seats pinches to a point)
ribbon_polygon <- function(vmin, vmax, smin, smax, n = 30) {
  top <- ribbon_edge(ribbon_frame$votes[2], ribbon_frame$seats[1], vmax, smax, n)
  bot <- ribbon_edge(ribbon_frame$votes[2], ribbon_frame$seats[1], vmin, smin, n)
  data.frame(x = c(top$x, rev(bot$x)), y = c(top$y, rev(bot$y)))
}

# "N parties under 3%": the parties too small to label on either bar
under_text <- function(count, min_label) {
  pct <- format(100 * min_label, trim = TRUE)
  paste0(count, if (count == 1) " party" else " parties", " under ", pct, "%")
}

#' @noRd
GeomSeatVote <- ggplot2::ggproto("GeomSeatVote", ggplot2::Geom,
  required_aes = c("x", "y"),
  default_aes = ggplot2::aes(fill = "grey50",
                             colour = ggplot2::from_theme(paper_or_white(paper)),
                             alpha = NA, linewidth = 0.5,
                             size = ggplot2::from_theme(0.8 * fontsize),
                             family = ggplot2::from_theme(family),
                             ink = ggplot2::from_theme(ink),
                             paper = ggplot2::from_theme(paper_or_white(paper))),

  draw_key = function(data, params, size) {
    paper <- paper_or_white(rlang::`%||%`(data$paper, "white"))
    data$colour <- low_contrast_outline(rlang::`%||%`(data$fill, "grey50"),
                                        paper, paper,
                                        rlang::`%||%`(data$ink, "black"))
    ggplot2::draw_key_polygon(data, params, size)
  },

  draw_panel = function(self, data, panel_params, coord, style = "arrows",
                        indices = NULL, min_label = 0.03, labels = TRUE) {
    if (!isTRUE(coord$is_linear()) || inherits(coord, "CoordFlip")) {
      cli::cli_abort(paste0("geom_seat_vote(): needs a Cartesian coord, such ",
                            "as coord_cartesian()."), class = "ggpolsci_error_args", call = NULL)
    }
    if (nrow(data) == 0) return(grid::nullGrob())
    # lumped rows are gray whatever the scale says
    data$fill <- lumped_fill(data$fill, lumped_flag(data$lumped, nrow(data)))
    data <- seat_draw_colors(data)
    paper <- paper_or_white(data$paper)
    ink <- rlang::`%||%`(data$ink[1], "black")
    family <- rlang::`%||%`(data$family[1], "")
    if (is.na(family)) family <- ""
    fontsize <- data$size[1] * ggplot2::.pt
    thr <- 100 * min_label
    kids <- switch(style,
      arrows = vote_arrows(data, panel_params, coord, paper, ink, family,
                           fontsize),
      scatter = vote_scatter(data, panel_params, coord, paper, ink, family,
                             fontsize, thr),
      ribbon = vote_ribbon(data, panel_params, coord, paper, ink, family,
                           fontsize, thr, min_label, labels)
    )
    if (isFALSE(labels) && style != "ribbon") kids <- kids[-length(kids)]
    note <- data$index_label[1]
    if (!is.na(note)) {
      spot <- switch(style,
        arrows = list(x = 0.98, y = 0.03, hjust = 1, vjust = 0),
        scatter = list(x = 0.02, y = 0.98, hjust = 0, vjust = 1),
        ribbon = {
          p <- coord$transform(data.frame(x = mean(c(ribbon_frame$votes[1],
                                                     ribbon_frame$seats[2])),
                                          y = 103), panel_params)
          list(x = p$x, y = p$y, hjust = 0.5, vjust = 0.5)
        })
      kids <- c(kids, list(fit_labels_grob(
        spot$x, spot$y, list(note), hjust = spot$hjust, vjust = spot$vjust,
        room_w = 0.96, col = ink, fontsize = fontsize, family = family
      )))
    }
    do.call(grid::grobTree, kids)
  }
)

# Arrows from the votes to the seats, one row for each party
vote_arrows <- function(data, panel_params, coord, paper, ink, family,
                        fontsize) {
  from <- coord$transform(data.frame(x = data$x, y = data$y), panel_params)
  to <- coord$transform(data.frame(x = data$xend, y = data$y), panel_params)
  lwd <- data$linewidth * ggplot2::.pt
  # a thin arrow needs more contrast than a filled shape
  col <- role_colors(data$fill, "line", paper[1])
  # an arrow shorter than its head is just a head
  head <- grid::arrow(length = grid::unit(0.07, "inches"), type = "closed",
                      angle = 22)
  lines <- grid::segmentsGrob(from$x, from$y, to$x, to$y, arrow = head,
                              gp = grid::gpar(col = col, fill = col, lwd = lwd,
                                              lineend = "butt"))
  start <- grid::pointsGrob(from$x, from$y, pch = 21, size = grid::unit(4, "pt"),
                            gp = grid::gpar(col = col, fill = paper, lwd = lwd))
  right <- coord$transform(data.frame(x = pmax(data$x, data$xend), y = data$y),
                           panel_params)
  num <- function(v) formatC(v, digits = 1, format = "f")
  cand <- lapply(seq_len(nrow(data)), function(i) {
    c(paste0(data$label[i], "  ", num(data$x[i]), "% to ", num(data$xend[i]), "%"),
      paste0(data$label[i], "  ", num(data$xend[i]), "%"), data$label[i])
  })
  labels <- fit_labels_grob(right$x, right$y, cand, hjust = 0, vjust = 0.5,
                            col = ink, fontsize = fontsize, family = family,
                            dx = 6, bounded = TRUE)
  list(lines, start, labels)
}

# Seats against votes, with the 45-degree line of proportionality and a stem
# from each party to it
vote_scatter <- function(data, panel_params, coord, paper, ink, family,
                         fontsize, thr) {
  lim <- data$lim[1]
  d0 <- coord$transform(data.frame(x = c(0, lim), y = c(0, lim)), panel_params)
  diag_col <- mix_to_paper(ink, 0.45, paper[1])
  diagonal <- grid::linesGrob(d0$x, d0$y,
                              gp = grid::gpar(col = diag_col, lwd = 1,
                                              lty = 2))
  pt <- coord$transform(data.frame(x = data$x, y = data$y), panel_params)
  on <- coord$transform(data.frame(x = data$x, y = data$x), panel_params)
  col <- data$fill
  stems <- grid::segmentsGrob(pt$x, pt$y, on$x, on$y,
                              gp = grid::gpar(col = mix_to_paper(col, 0.35, paper),
                                              lwd = 1.2, lineend = "butt"))
  dots <- grid::pointsGrob(pt$x, pt$y, pch = 21, size = grid::unit(6, "pt"),
                           gp = grid::gpar(col = data$colour, fill = col,
                                           lwd = data$linewidth * ggplot2::.pt))
  big <- order(-pmax(data$x, data$y))
  big <- big[pmax(data$x, data$y)[big] >= thr]
  labels <- fit_labels_grob(pt$x[big], pt$y[big], as.list(data$label[big]),
                            hjust = 0, vjust = 0.5, col = ink,
                            fontsize = fontsize, family = family, dx = 6,
                            flip = TRUE, bounded = TRUE, avoid = TRUE)
  list(diagonal, stems, dots, labels)
}

# Ribbons between a bar of the votes and a bar of the seats
vote_ribbon <- function(data, panel_params, coord, paper, ink, family,
                        fontsize, thr, min_label, labels = TRUE) {
  n <- nrow(data)
  # the seats are numbers of seats, whole even between two states of an
  # animation, where a tween holds fractions
  ns <- round(data$n_seats)
  polys <- lapply(seq_len(n), function(i) {
    ribbon_polygon(data$vmin[i], data$vmax[i], data$smin[i], data$smax[i])
  })
  all_pts <- do.call(rbind, polys)
  pts <- coord$transform(all_pts, panel_params)
  # mixed toward the paper, not see-through
  ribbons <- grid::polygonGrob(pts$x, pts$y, id = rep(seq_len(n), each = nrow(polys[[1]])),
                               gp = grid::gpar(fill = mix_to_paper(data$fill, 0.55, paper),
                                               col = NA))
  bar <- function(x0, x1, lo, hi) {
    a <- coord$transform(data.frame(x = rep(x0, n), y = lo), panel_params)
    b <- coord$transform(data.frame(x = rep(x1, n), y = hi), panel_params)
    grid::rectGrob(a$x, a$y, width = b$x - a$x, height = b$y - a$y,
                   just = c("left", "bottom"), default.units = "npc",
                   gp = grid::gpar(fill = data$fill, col = data$colour,
                                   lwd = data$linewidth * ggplot2::.pt * 0.4))
  }
  bars <- list(bar(ribbon_frame$votes[1], ribbon_frame$votes[2], data$vmin, data$vmax),
               bar(ribbon_frame$seats[1], ribbon_frame$seats[2], data$smin, data$smax))
  num <- function(v) formatC(v, digits = 1, format = "f")
  # direct labels: the votes on the left, the seats on the right, the larger
  # parties first so a small one never pushes them out
  size_rank <- order(-pmax(data$vote, data$seat))
  s_ok <- size_rank[pmax(data$vote, data$seat)[size_rank] >= thr]
  v_ok <- size_rank[data$vote[size_rank] >= thr]
  left <- coord$transform(data.frame(x = rep(ribbon_frame$votes[1], length(v_ok)),
                                     y = data$y[v_ok]), panel_params)
  vote_labels <- fit_labels_grob(
    left$x, left$y,
    lapply(v_ok, function(i) c(paste0(data$label[i], " ", num(data$vote[i]), "%"),
                               data$label[i])),
    hjust = 1, vjust = 0.5, col = ink, fontsize = fontsize, family = family,
    dx = 4, room_w = (ribbon_frame$votes[1] / ribbon_frame$width) - 0.01,
    avoid = TRUE
  )
  mid_s <- (data$smin + data$smax) / 2
  right <- coord$transform(data.frame(x = rep(ribbon_frame$seats[2], length(s_ok)),
                                      y = mid_s[s_ok]), panel_params)
  seat_cand <- lapply(s_ok, function(i) {
    if (ns[i] == 0) {
      c(paste0(data$label[i], " 0 seats"), "0 seats")
    } else {
      c(paste0(data$label[i], " ", ns[i]), data$label[i])
    }
  })
  seat_labels <- fit_labels_grob(
    right$x, right$y, seat_cand, hjust = 0, vjust = 0.5, col = ink,
    fontsize = fontsize, family = family, dx = 4,
    room_w = (1 - ribbon_frame$seats[2] / ribbon_frame$width) - 0.01,
    avoid = TRUE
  )
  small <- sum(!data$lumped & pmax(data$vote, data$seat) < thr)
  extra <- list()
  if (small > 0) {
    spot <- coord$transform(data.frame(x = ribbon_frame$votes[1],
                                       y = ribbon_frame$below / 2), panel_params)
    extra <- list(fit_labels_grob(
      spot$x, spot$y, list(c(under_text(small, min_label))), hjust = 0,
      vjust = 0.5, col = ink, fontsize = fontsize, family = family,
      room_w = 0.5
    ))
  }
  if (isFALSE(labels)) return(c(list(ribbons), bars))
  c(list(ribbons), bars, list(vote_labels, seat_labels), extra)
}

#' Votes to seats: each party's share of the votes against its share of the seats
#'
#' A ggplot2 layer that compares, party by party, the share of the votes with
#' the share of the seats. Map `votes` to the votes (or the vote shares),
#' `seats` to the seats and `fill` to the party; all three are required. Every
#' party in the data is drawn, parties with no seats included: a party that
#' won 5% of the votes and no seat is an arrow that ends at 0.
#'
#' @section Styles:
#' * `style = "arrows"` (the default): one row for each party, with an arrow
#'   from its share of the votes to its share of the seats. Rows are sorted by
#'   the gap (seats minus votes, in percentage points), so the biggest winner
#'   of the system is on top and the biggest loser at the bottom. The y axis
#'   holds the rank, not a scale: the rows are labeled in the chart, so hide the
#'   axis (`theme(axis.text.y = element_blank())`).
#' * `style = "scatter"`: the share of the votes on x and of the seats on y,
#'   with the 45-degree line of proportionality and a stem from each party to
#'   the line. A party above the line has more seats than votes. Parties above
#'   `min_label` are named.
#' * `style = "ribbon"`: a bar of the votes on the left, a bar of the seats on
#'   the right and a ribbon from each party's share of the votes to its share
#'   of the seats. Both bars hold the parties in the same order, the order of
#'   the levels of `fill`. A party with no seats pinches to a point at the
#'   seats bar and is labeled "0 seats". Ribbons are mixed toward the paper
#'   of the theme, not made see-through. The x axis holds the layout, so
#'   replace its labels, for example
#'   `scale_x_continuous(breaks = c(1.55, 5.05), labels = c("Votes", "Seats"))`.
#'   Name the two bars in the caption, and say "shares, not transfers": a
#'   ribbon joins a party's share of the votes to its share of the seats, it
#'   does not follow voters.
#'
#' @section Shares:
#' Shares are of the sum of `votes` and of `seats` in each panel (or state of
#' an animation), a lumped row included. Map `votes` to the votes rather than
#' to rounded vote shares when you have them. Rows with missing votes or seats
#' are removed by ggplot2 (with `na.rm = TRUE` without a warning), so a party
#' that did not run in one election is left out of it.
#'
#' @section Lumped rows:
#' The hidden aesthetic `lumped` (`TRUE` for a pooled row such as "Others")
#' draws that row in a neutral gray, puts it last, and keeps it in the
#' denominators. A lumped row is never ranked by its gap and never a party.
#' A row named "Others" is not lumped unless `lumped` is mapped (unlike in
#' [largest_party()] and [election_indices()], which lump it by name).
#' It needs no scale and has no legend. Legend keys follow the fill scale.
#'
#' @section Labels:
#' Labels are drawn only when they fit, measured with grid when the chart is
#' drawn: a long label falls back to a short one, and a label that does not fit
#' at all is left out. In the ribbon style, parties under `min_label` (a share
#' of 0 to 1, 0.03 by default) on both bars are not labeled, and a line "N
#' parties under 3%" says how many there are.
#'
#' With `indices`, a line such as "Gallagher 23.6; ENP 4.7-4.9 votes, 2.2
#' seats" from [election_indices()] is added to the chart. The names are
#' `"gallagher"`, `"lh"`, `"enp"`, `"golosov"` and `"largest_seat_bonus"`.
#' With lumped rows, the effective number of parties is given as a range (the
#' lower bound treats the lumped rows as one party), as in
#' `election_indices(others = "bounds")`.
#'
#' @section Animation:
#' Each party keeps a `group` from its place among the levels of `fill`, so
#' `gganimate::transition_states()` moves the same party from one state to the
#' next. Use the same factor levels in every state.
#'
#' What this does not show: how many voters stood behind a seat, or where a
#' party's voters went. Vote shares are of the votes counted for the listed
#' parties; seats are the seats won, not the seats held later.
#'
#' @inheritParams ggplot2::layer
#' @inheritParams ggplot2::geom_point
#' @param ... Other arguments passed on to the layer, such as `linewidth`,
#'   `size` (the text size of the labels, in mm), `family` or `ink` and `paper`
#'   (the theme's, by default).
#' @param style `"arrows"` (the default), `"scatter"` or `"ribbon"`. See the
#'   section "Styles".
#' @param indices `NULL` (the default) or names of indices from
#'   [election_indices()] to print on the chart: `"gallagher"`, `"lh"`,
#'   `"enp"`, `"golosov"` or `"largest_seat_bonus"`.
#' @param labels `TRUE` (the default) names the parties; `FALSE` leaves out the
#'   party labels (and the note on the small parties), for an animation or a
#'   chart you label yourself.
#' @param min_label The share of the votes or the seats (0 to 1) below which a
#'   party is not named in the scatter and ribbon styles. 0.03 by default.
#' @return A ggplot2 layer, which `+` adds to a plot.
#' @seealso [election_indices()], [geom_seatbar()]
#' @examples
#' gb <- subset(elections_example, country == "GBR")
#' gb$party <- party_factor(gb$party, country = "GBR")
#'
#' # arrows from the share of the votes to the share of the seats
#' ggplot2::ggplot(gb, ggplot2::aes(votes = votes, seats = seats, fill = party,
#'                                  lumped = lumped)) +
#'   geom_seat_vote(indices = c("gallagher", "enp")) +
#'   scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
#'   ggplot2::labs(x = "Share (%)", y = NULL) +
#'   ggplot2::theme(axis.text.y = ggplot2::element_blank(),
#'                  axis.ticks.y = ggplot2::element_blank())
#'
#' # the same election as ribbons between two bars
#' ggplot2::ggplot(gb, ggplot2::aes(votes = votes, seats = seats, fill = party,
#'                                  lumped = lumped)) +
#'   geom_seat_vote(style = "ribbon") +
#'   scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
#'   ggplot2::scale_x_continuous(breaks = c(1.55, 5.05),
#'                               labels = c("Votes", "Seats")) +
#'   ggplot2::labs(x = NULL, y = "Share (%)",
#'                 caption = "Shares, not transfers.")
#' @export
geom_seat_vote <- function(mapping = NULL, data = NULL, ...,
                           style = c("arrows", "scatter", "ribbon"),
                           indices = NULL, min_label = 0.03, labels = TRUE, na.rm = FALSE,
                           show.legend = NA, inherit.aes = TRUE,
                           key_glyph = NULL) {
  style <- check_vote_style(style)
  indices <- check_vote_indices(indices)
  if (!(is.numeric(min_label) && length(min_label) == 1L && !is.na(min_label) &&
        min_label >= 0 && min_label < 1)) {
    cli::cli_abort("geom_seat_vote(): `min_label` must be a share from 0 to below 1.",
                   class = "ggpolsci_error_args", call = NULL)
  }
  if (!(is.logical(labels) && length(labels) == 1L && !is.na(labels))) {
    cli::cli_abort("geom_seat_vote(): `labels` must be TRUE or FALSE.",
                   class = "ggpolsci_error_args", call = NULL)
  }
  ggplot2::layer(
    geom = GeomSeatVote, stat = StatSeatVote, data = data, mapping = mapping,
    position = "identity", show.legend = show.legend, inherit.aes = inherit.aes,
    key_glyph = key_glyph,
    params = rlang::list2(style = style, indices = indices,
                          min_label = min_label, labels = labels, na.rm = na.rm, ...)
  )
}

check_vote_style <- function(style) {
  if (identical(style, c("arrows", "scatter", "ribbon"))) return("arrows")
  if (is.character(style) && length(style) == 1L && !is.na(style) &&
      style %in% c("arrows", "scatter", "ribbon")) {
    return(style)
  }
  cli::cli_abort(paste0("geom_seat_vote(): `style` must be \"arrows\", ",
                        "\"scatter\" or \"ribbon\"."), class = "ggpolsci_error_args", call = NULL)
}

check_vote_indices <- function(indices) {
  if (is.null(indices)) return(NULL)
  if (!(is.character(indices) && length(indices) >= 1L && !anyNA(indices) &&
        all(indices %in% vote_index_names))) {
    cli::cli_abort(c(paste0("geom_seat_vote(): `indices` must be names from ",
                            "election_indices()."),
                     i = paste0("Choose from ",
                                paste0("\"", vote_index_names, "\"",
                                       collapse = ", "), ".")),
                   class = "ggpolsci_error_args", call = NULL)
  }
  indices
}
