#' @noRd
StatSeatbar <- ggplot2::ggproto("StatSeatbar", StatParliament,
  # `y` picks the bar (one bar when it is not mapped); `total` is the number
  # of seats in the chamber, which sets the majority. Without optional_aes,
  # ggplot2 would drop `total` with "Ignoring unknown aesthetics".
  optional_aes = c("y", "total"),

  setup_data = function(data, params) {
    if (is.null(data$y)) data$y <- rep(1, nrow(data))
    # text and logical parties get radix-sorted levels, as in geom_parliament()
    if (is.character(data$fill) || is.logical(data$fill)) {
      data$fill <- factor(data$fill,
                          levels = sort(unique(data$fill), method = "radix"))
    }
    ok <- !is.na(data$seats) & !is.na(data$fill)
    if (any(ok)) {
      bar <- as.numeric(data$y[ok])
      check_seats_by_panel(data$seats[ok], data$PANEL[ok], "geom_seatbar",
                           bar = bar)
      inform_repeated_parties(data$fill[ok], data$PANEL[ok], "geom_seatbar",
                              bar = bar)
      check_seatbar_totals(data$seats[ok], data$PANEL[ok], bar,
                           data$total[ok], params$majority)
    }
    data
  },

  compute_panel = function(data, scales, majority = FALSE, share = FALSE) {
    fill <- data$fill
    lev <- if (is.factor(fill)) levels(fill) else sort(unique(fill), method = "radix")
    idx <- match(as.character(fill), as.character(lev))
    ybar <- as.numeric(data$y)
    extra <- setdiff(names(data), c("seats", "fill", "PANEL", "group", "x", "y",
                                    "total"))
    pieces <- lapply(sort(unique(ybar), method = "radix"), function(b) {
      rows <- which(ybar == b)
      counts <- tapply(data$seats[rows], factor(idx[rows], levels = seq_along(lev)),
                       sum)
      counts[is.na(counts)] <- 0
      counts <- round(as.numeric(counts))
      keep <- which(counts > 0)
      if (length(keep) == 0) return(NULL)
      bar_seats <- sum(counts)
      total <- if (is.null(data$total)) bar_seats else data$total[rows[1]]
      need <- if (isFALSE(majority)) NA_real_ else majority_seats(majority, total)
      ends <- cumsum(counts)
      first <- rows[match(keep, idx[rows])]
      out <- data.frame(xmin = (ends - counts)[keep], xmax = ends[keep],
                        y = b, group = keep, bar_seats = bar_seats,
                        total = total, need = need)
      for (col in extra) out[[col]] <- data[[col]][first]
      out
    })
    out <- do.call(rbind, pieces)
    if (is.null(out)) return(data.frame())
    out$fill <- if (is.factor(fill)) {
      factor(lev[out$group], levels = levels(fill))
    } else {
      lev[out$group]
    }
    if (isTRUE(share)) {
      out$xmin <- 100 * out$xmin / out$total
      out$xmax <- 100 * out$xmax / out$total
    }
    # bars are sized from the spacing of the bars, as in geom_tile(), so a
    # Date or a widely spaced numeric `y` gets bars of a visible height
    res <- ggplot2::resolution(out$y, zero = FALSE, discrete = TRUE)
    out$ymin <- out$y - 0.45 * res
    out$ymax <- out$y + 0.45 * res
    if (!isFALSE(majority)) {
      # columns the geom ignores; the position scales train on them, so the
      # label and the tick stay inside the panel
      tick <- seatbar_tick_x(out$need, out$total, isTRUE(share))
      if (seatbar_shared_need(out)) {
        out$yend <- max(out$ymax) + 0.7 * res
        out$xend <- max(c(out$xmax, tick))
      } else {
        # each bar's label starts at its tick or its end, whichever is
        # further right, and needs room after that
        end <- pmax(out$xmax, tick)
        bar_end <- stats::ave(end, out$y, FUN = max)
        out$xend <- bar_end + 0.45 * max(bar_end)
      }
    }
    out
  }
)

# Errors about the totals: whole numbers of 1 or more, one total per bar, no
# smaller than the bar's seats, and a threshold no larger than the total
check_seatbar_totals <- function(seats, panel, bar, total, majority) {
  key <- paste(as.integer(panel), bar, sep = "\r")
  bar_seats <- tapply(seats, key, sum)
  if (is.null(total)) {
    tot <- bar_seats
  } else {
    ok <- is.numeric(total) && !anyNA(total) && all(is.finite(total)) &&
      all(total >= 1) && all(abs(total - round(total)) < 1e-8)
    if (!ok) {
      cli::cli_abort(paste0("geom_seatbar(): `total` must be whole numbers of 1 ",
                            "or more, with no missing values."), call = NULL)
    }
    varies <- tapply(total, key, function(v) length(unique(v)) > 1)
    if (any(varies)) {
      cli::cli_abort(c(paste0("geom_seatbar(): `total` varies inside one bar."),
                       i = "Give every row of a bar the same `total`."),
                     call = NULL)
    }
    tot <- tapply(total, key, function(v) v[1])
    low <- which(tot < bar_seats[names(tot)])
    if (length(low) > 0) {
      # name the bar by its place from the bottom (and its panel, if several)
      r <- match(names(tot)[low[1]], key)
      in_panel <- as.integer(panel) == as.integer(panel[r])
      place <- match(bar[r], sort(unique(bar[in_panel]), method = "radix"))
      where <- paste0("bar ", place, " (counted from the bottom)")
      if (length(unique(as.integer(panel))) > 1) {
        where <- paste0(where, " of panel ", as.integer(panel[r]))
      }
      msg <- paste0("geom_seatbar(): `total` (", tot[[low[1]]], ") is below the ",
                    bar_seats[[names(tot)[low[1]]]], " seats of ", where, ".")
      cli::cli_abort(c("{msg}", i = "`total` is the number of seats in the chamber."),
                     call = NULL)
    }
  }
  if (!is.null(majority) && !isFALSE(majority)) {
    for (k in seq_along(tot)) {
      need <- majority_seats(majority, tot[[k]])
      if (need > tot[[k]]) {
        msg <- paste0("geom_seatbar(): `majority` is ", need, " seats, more ",
                      "than the ", tot[[k]], " seats in a bar.")
        cli::cli_abort("{msg}", call = NULL)
      }
    }
  }
  invisible(NULL)
}

# Where the majority tick goes: in the middle of the seat that reaches the
# majority, in seats or (share = TRUE) in percent of the total
seatbar_tick_x <- function(need, total, share) {
  if (isTRUE(share)) 100 * (need - 0.5) / total else need - 0.5
}

# TRUE when every bar of a panel has the same need and total, so one label
# above the top bar says it for all
seatbar_shared_need <- function(bars) {
  length(unique(bars$need)) == 1L && length(unique(bars$total)) == 1L
}

#' @noRd
GeomSeatbar <- ggplot2::ggproto("GeomSeatbar", ggplot2::GeomRect,
  # a thin white outline keeps neighboring parties apart; size is the text size
  # of the majority label
  default_aes = ggplot2::aes(fill = "grey50", colour = "white", alpha = NA,
                             linewidth = 0.2,
                             linetype = ggplot2::from_theme(bordertype),
                             size = ggplot2::from_theme(0.8 * fontsize)),

  draw_panel = function(self, data, panel_params, coord, majority = FALSE,
                        share = FALSE) {
    rects <- ggplot2::ggproto_parent(ggplot2::GeomRect, self)$draw_panel(
      data, panel_params, coord
    )
    if (nrow(data) == 0 || is.null(data$need) || all(is.na(data$need))) {
      return(rects)
    }
    if (!isTRUE(coord$is_linear())) {
      cli::cli_abort(paste0("geom_seatbar(): needs a Cartesian coord, such as ",
                            "coord_cartesian()."), call = NULL)
    }
    if (inherits(coord, "CoordFlip")) {
      cli::cli_abort(paste0("geom_seatbar(): does not work with coord_flip(). ",
                            "Use coord_cartesian()."), call = NULL)
    }
    ys <- unique(data$y)
    bars <- data.frame(
      y = ys,
      ymin = vapply(ys, function(b) min(data$ymin[data$y == b]), 0),
      ymax = vapply(ys, function(b) max(data$ymax[data$y == b]), 0),
      xmax = vapply(ys, function(b) max(data$xmax[data$y == b]), 0),
      need = vapply(ys, function(b) data$need[data$y == b][1], 0),
      total = vapply(ys, function(b) data$total[data$y == b][1], 0)
    )
    tx <- seatbar_tick_x(bars$need, bars$total, share)
    # the tick sticks out past the bar by 0.1 of a bar spacing (a bar is 0.9
    # of it), so it reads as a line laid over the bars but stops at the next
    # bar
    over <- (bars$ymax - bars$ymin) * 0.1 / 0.9
    ends <- coord$transform(data.frame(x = tx, xend = tx, y = bars$ymin - over,
                                       yend = bars$ymax + over), panel_params)
    # a two-tone tick: dark dashes over a thin white line of the same width,
    # so it shows on dark and light colors and hides nothing beside it
    light <- grid::segmentsGrob(ends$x, ends$y, ends$xend, ends$yend,
                                gp = grid::gpar(col = "white", lwd = 1.2))
    seg <- grid::segmentsGrob(ends$x, ends$y, ends$xend, ends$yend,
                              gp = grid::gpar(col = "grey20", lty = 2, lwd = 1.2))
    gp <- grid::gpar(col = "grey20", fontsize = data$size[1] * ggplot2::.pt)
    text <- majority_label(bars$need, bars$total, majority)
    label <- if (seatbar_shared_need(bars)) {
      # one label above the top bar, beside the top of the tick. The offsets
      # are in points, so the label never touches the tick, however tall the
      # figure is: 4 pt to the side when the label ends or starts at the tick,
      # 3 pt above it when the label is centered on the tick
      top <- which.max(bars$ymax)
      spot <- coord$transform(data.frame(x = tx[1], y = bars$ymax[top] + over[top]),
                              panel_params)
      hjust <- if (spot$x > 0.75) 1 else if (spot$x < 0.25) 0 else 0.5
      dx <- c(-4, 0, 4)[match(hjust, c(1, 0.5, 0))]
      dy <- if (hjust == 0.5) 3 else 1
      grid::textGrob(text[1],
                     x = grid::unit(spot$x, "npc") + grid::unit(dx, "pt"),
                     y = grid::unit(spot$y, "npc") + grid::unit(dy, "pt"),
                     hjust = hjust, vjust = 0, gp = gp)
    } else {
      # each bar gets its own label at its right end
      spot <- coord$transform(data.frame(x = pmax(bars$xmax, tx),
                                         y = (bars$ymin + bars$ymax) / 2),
                              panel_params)
      grid::textGrob(text, x = grid::unit(spot$x, "npc") + grid::unit(4, "pt"),
                     y = grid::unit(spot$y, "npc"), hjust = 0, vjust = 0.5,
                     gp = gp)
    }
    grid::grobTree(rects, light, seg, label)
  }
)

#' Seat bars: one stacked bar of seats per parliament or coalition
#'
#' A ggplot2 layer that draws seats as a stacked bar, from left to right in the
#' order of the parties. Map `seats` to the number of seats and `fill` to the
#' party; both are required. Map `y` to draw one bar for each election,
#' chamber or coalition, and `total` to the number of seats in the chamber.
#'
#' @section Aesthetics:
#' * `seats` (required): the number of seats of each party, whole numbers of 0
#'   or more.
#' * `fill` (required): the party.
#' * `y` (optional): which bar a row belongs to: text, a factor, or numbers
#'   such as years or dates. Without it, all rows go in one bar. As in
#'   [ggplot2::geom_tile()], each bar is 0.9 of the smallest gap between bars
#'   tall, so bars at dates five years apart are drawn as tall as bars at 1,
#'   2 and 3.
#' * `total` (optional): the number of seats in the chamber, the same for every
#'   row of a bar, and at least the seats of the bar.
#'
#' Parties stack from left to right in the order of the levels of `fill`, as
#' in [geom_parliament()]. Rows with the same party in the same bar are added
#' up, with one message. To show separate bars, map `y`.
#'
#' @section Why `total` matters:
#' A majority is more than half of the seats of the chamber, not of the seats
#' in the bar. A coalition of the SPD (120 seats) and the CDU/CSU (208 seats)
#' holds 328 seats of 630 in the German Bundestag. Half of the bar's own seats
#' is 165, which would be wrong; the majority is 316 of 630. Map `total` to the
#' size of the chamber to get the right majority. Without `total`, the bar's
#' own seats count as the total, which suits a bar that shows a whole chamber.
#'
#' @section Majority tick:
#' With `majority = TRUE`, a dashed tick crosses each bar in the middle of the
#' seat that reaches the majority, at `need - 0.5` seats. The tick is dark
#' dashes over a thin white line, so it shows on dark and light colors alike.
#' A label such as "Majority: 316 of 630" sits above the top bar when every
#' bar has the same majority and total. When they differ, each bar gets its
#' own label at its right end. A number of seats or a share (as in
#' [geom_parliament()]) sets another threshold, labeled "Threshold", for
#' example "Threshold: 420 of 630" for `majority = 2/3`: only
#' `majority = TRUE` is labeled "Majority". A threshold above a bar's total is
#' an error. The label is 0.8 times the theme's text size; set `size` to
#' change it.
#'
#' One seat of 650 is too thin to see on a bar 3.5 inches wide, whatever the
#' tick looks like. To show whether a bar just reaches the majority, label
#' its end with the seats, for example "328 (+12)" from `total_seats` and
#' `seats_over_majority` of [coalition_options()].
#'
#' @section Axis titles and small parties:
#' The layer sets no axis titles: the x axis has none, and the y axis shows
#' the name of the column mapped to `y`. Set both with [ggplot2::labs()], for
#' example `labs(x = "Seats", y = NULL)`, or `x = "Share of seats (%)"` with
#' `share = TRUE`.
#'
#' A party with 1 seat of 630 is narrower than the white outline between
#' parties, so it does not show in the bar. Name such parties in a label, or
#' draw the bars with `colour = NA`.
#'
#' @section Share axis:
#' With `share = TRUE`, every bar runs from 0 to its seats as a percent of its
#' total, so bars of chambers of different sizes can be compared. The tick sits
#' at `100 * (need - 0.5) / total`. Without `total`, a bar always runs to 100.
#' Each bar still gets its own majority, so two chambers of different sizes
#' have ticks at nearly, but not exactly, the same place. When each bar gets
#' its own label, the x scale extends past 100 to make room for the labels,
#' so set the breaks (for example
#' `ggplot2::scale_x_continuous(breaks = seq(0, 100, by = 25))`) to keep the
#' ticks at 0 to 100.
#'
#' @inheritParams ggplot2::geom_point
#' @param ... Other arguments passed on to the layer, such as `colour` (the
#'   outline, white by default; `NA` for none), `linewidth` (0.2 by default),
#'   `alpha` or `size` (the text size of the label, in mm). The layer
#'   arguments `na.rm`, `show.legend` and `inherit.aes` work as in other
#'   layers.
#' @param majority `TRUE` draws a dashed tick where a majority (more than half
#'   of the total) is reached, with a label such as "Majority: 316 of 630". A
#'   number of seats, or a share between 0 and 1 (not 1) such as `2/3`, sets
#'   another threshold, labeled "Threshold". `FALSE` (the default) draws no
#'   tick.
#' @param share `TRUE` draws every bar as a percent of its total, from 0 to
#'   100. `FALSE` (the default) draws seats.
#' @return A ggplot2 layer, which `+` adds to a plot.
#' @seealso [geom_parliament()]
#' @examples
#' # two coalitions in the Bundestag of 2025 (630 seats); the parties are in
#' # left-right order, and SPD + B90/Gr (205 seats) falls short of the tick
#' coal <- data.frame(
#'   party = factor(c("SPD", "CDU/CSU", "B90/Gr", "SPD"),
#'                  levels = c("B90/Gr", "SPD", "CDU/CSU")),
#'   seats = c(120, 208, 85, 120),
#'   option = c("SPD + CDU/CSU", "SPD + CDU/CSU", "B90/Gr + SPD", "B90/Gr + SPD"),
#'   chamber = 630
#' )
#' ggplot2::ggplot(coal, ggplot2::aes(seats = seats, fill = party, y = option,
#'                                    total = chamber)) +
#'   geom_seatbar(majority = TRUE) +
#'   ggplot2::labs(x = "Seats", y = NULL, fill = "Party")
#'
#' # two chambers of different sizes as shares of their seats (made-up
#' # numbers); each bar gets its own label, so keep the breaks at 0 to 100
#' two <- data.frame(
#'   chamber = rep(c("Chamber A", "Chamber B"), each = 2),
#'   party = factor(rep(c("Left", "Right"), 2), levels = c("Left", "Right")),
#'   seats = c(330, 320, 300, 330)
#' )
#' ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, y = chamber)) +
#'   geom_seatbar(majority = TRUE, share = TRUE) +
#'   ggplot2::scale_x_continuous(breaks = seq(0, 100, by = 25)) +
#'   ggplot2::labs(x = "Share of seats (%)", y = NULL, fill = "Party")
#' @export
geom_seatbar <- function(mapping = NULL, data = NULL, ..., majority = FALSE,
                         share = FALSE) {
  majority <- check_majority(majority, fn = "geom_seatbar")
  if (!(is.logical(share) && length(share) == 1L && !is.na(share))) {
    cli::cli_abort("geom_seatbar(): `share` must be TRUE or FALSE.", call = NULL)
  }
  dots <- rlang::list2(...)
  pick <- function(name, default) {
    if (name %in% names(dots)) dots[[name]] else default
  }
  na.rm <- pick("na.rm", FALSE)
  show.legend <- pick("show.legend", NA)
  inherit.aes <- pick("inherit.aes", TRUE)
  dots[intersect(names(dots), c("na.rm", "show.legend", "inherit.aes"))] <- NULL
  ggplot2::layer(
    geom = GeomSeatbar, stat = StatSeatbar, data = data, mapping = mapping,
    position = "identity", show.legend = show.legend, inherit.aes = inherit.aes,
    params = c(list(majority = majority, share = share, na.rm = na.rm), dots)
  )
}
