#' @include geom-parliament.R
NULL

#' @noRd
StatSeatbar <- ggplot2::ggproto("StatSeatbar", StatParliament,
  # `y` picks the bar (one bar when it is not mapped); `total` is the number
  # of seats in the chamber, which sets the majority. Without optional_aes,
  # ggplot2 would drop `total` with "Ignoring unknown aesthetics".
  # `status` fades parties out of the cabinet and `side` places them in the
  # tug-of-war layout
  optional_aes = c("y", "total", "status", "side", "label"),

  setup_data = function(data, params) {
    if (is.null(data$y)) data$y <- rep(1, nrow(data))
    # text and logical parties keep the order of the data, as in
    # geom_parliament()
    data$fill <- fill_in_data_order(data$fill)
    ok <- !is.na(data$seats) & !is.na(data$fill)
    if (any(ok)) {
      # an animated chart counts the seats of each state apart
      panel <- panel_with_frame(data)
      bar <- as.numeric(data$y[ok])
      check_seats_by_panel(data$seats[ok], panel[ok], "geom_seatbar",
                           bar = bar)
      inform_repeated_parties(data$fill[ok], panel[ok], "geom_seatbar",
                              bar = bar)
      check_seatbar_totals(data$seats[ok], panel[ok], bar,
                           data$total[ok], params$majority,
                           rlang::`%||%`(params$non_voting, 0))
      if (!is.null(data$status)) status_fade(data$status[ok], "geom_seatbar")
      if (identical(params$layout, "tug")) {
        check_side(data$side[ok], data$fill[ok],
                   paste(as.integer(panel[ok]), bar, sep = "\r"), "geom_seatbar")
      }
    }
    data
  },

  compute_panel = function(data, scales, majority = FALSE, share = FALSE,
                           non_voting = 0, layout = "stack", labels = FALSE) {
    by_frame(data, function(d) {
      seatbar_panel(d, majority, share, non_voting, layout, labels)
    })
  }
)

# The bars of one panel (or one state of an animated panel)
seatbar_panel <- function(data, majority = FALSE, share = FALSE,
                          non_voting = 0, layout = "stack", labels = FALSE) {
  fill <- data$fill
  lev <- if (is.factor(fill)) levels(fill) else sort(unique(fill), method = "radix")
  idx <- match(as.character(fill), as.character(lev))
  ybar <- as.numeric(data$y)
  tug <- identical(layout, "tug")
  extra <- setdiff(names(data), c("seats", "fill", "PANEL", "group", "x", "y",
                                  "total", "voting", "label"))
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
    voting <- total - non_voting
    need <- if (isFALSE(majority)) NA_real_ else majority_seats(majority, voting)
    first <- rows[match(keep, idx[rows])]
    if (tug) {
      span <- tug_spans(counts[keep], as.character(data$side[first]), total)
      start <- span$start
      end <- span$end
    } else {
      ends <- cumsum(counts)
      start <- (ends - counts)[keep]
      end <- ends[keep]
    }
    # `group` is the party's place among the parties: a stable key, so an
    # animation moves each party's segment, not row numbers
    out <- data.frame(xmin = start, xmax = end,
                      y = b, group = keep, bar_seats = bar_seats,
                      total = total, voting = voting, need = need)
    if (tug) out$government <- span$government
    if (labels) {
      # the name of each party: `aes(label = )` or the level of `fill`
      out$name <- as.character(if (is.null(data$label)) lev[keep] else data$label[first])
      out$name_seats <- counts[keep]
    }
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
  # the fade toward the paper, as a number, so it tweens in an animation
  if (!is.null(out$status)) out$fade <- status_fade(out$status, "geom_seatbar")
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
    if (tug) {
      # each bar's label sits after the end of the chamber
      bar_end <- if (isTRUE(share)) rep(100, nrow(out)) else out$total
      out$xend <- bar_end + 0.4 * max(bar_end)
    } else if (seatbar_shared_need(out)) {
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

# Where the parties of one tug-of-war bar sit: the government from the left
# end, the opposition up to the right end (both in the order of the
# parties), and the cross benches and the Speaker centered in the gap
# between them. `counts` and `side` have one entry per party.
tug_spans <- function(counts, side, total) {
  start <- end <- numeric(length(counts))
  gov <- which(side == "government")
  opp <- which(side == "opposition")
  mid <- which(side %in% c("cross", "speaker"))
  G <- sum(counts[gov])
  O <- sum(counts[opp])
  M <- sum(counts[mid])
  place <- function(i, from) {
    e <- from + cumsum(counts[i])
    start[i] <<- e - counts[i]
    end[i] <<- e
  }
  if (length(gov) > 0) place(gov, 0)
  if (length(opp) > 0) place(opp, total - O)
  if (length(mid) > 0) place(mid, G + (total - O - G - M) / 2)
  list(start = start, end = end, government = G)
}

# Errors about the totals: whole numbers of 1 or more, one total per bar, no
# smaller than the bar's seats, at least one voting seat, and a threshold no
# larger than the voting seats
check_seatbar_totals <- function(seats, panel, bar, total, majority,
                                 non_voting = 0) {
  key <- paste(as.integer(panel), bar, sep = "\r")
  bar_seats <- tapply(seats, key, sum)
  if (is.null(total)) {
    tot <- bar_seats
  } else {
    ok <- is.numeric(total) && !anyNA(total) && all(is.finite(total)) &&
      all(total >= 1) && all(abs(total - round(total)) < 1e-8)
    if (!ok) {
      cli::cli_abort(paste0("geom_seatbar(): `total` must be whole numbers of 1 ",
                            "or more, with no missing values."), class = "ggpolsci_error_args", call = NULL)
    }
    varies <- tapply(total, key, function(v) length(unique(v)) > 1)
    if (any(varies)) {
      cli::cli_abort(c(paste0("geom_seatbar(): `total` varies inside one bar."),
                       i = "Give every row of a bar the same `total`."),
                     class = "ggpolsci_error_args", call = NULL)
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
                     class = "ggpolsci_error_args", call = NULL)
    }
  }
  if (!is.null(majority) && !isFALSE(majority)) {
    voting <- voting_seats(as.numeric(tot), non_voting, "geom_seatbar",
                           unit = "bar")
    for (k in seq_along(voting)) {
      need <- majority_seats(majority, voting[[k]])
      if (need > voting[[k]]) {
        msg <- paste0("geom_seatbar(): `majority` is ", need, " seats, more ",
                      "than the ", voting[[k]], if (non_voting > 0) " voting",
                      " seats in a bar.")
        cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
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

# The party names in the segments, clear of the majority ticks
seatbar_names <- function(data, panel_params, coord, share, layout) {
  at <- function(x, y) coord$transform(data.frame(x = x, y = y), panel_params)
  lo <- at(data$xmin, data$ymin)
  hi <- at(data$xmax, data$ymax)
  cut <- NULL
  if (!is.null(data$need) && !anyNA(data$need)) {
    left <- seatbar_tick_x(data$need, data$total, share)
    ticks <- list(left)
    if (layout == "tug") ticks[[2]] <- (if (isTRUE(share)) 100 else data$total) - left
    cut <- do.call(Map, c(list(f = c), lapply(ticks, function(t) at(t, data$y)$x)))
  }
  segment_names_grob(lo$x, hi$x, lo$y, hi$y, data$name, data$name_seats, data$fill,
                     fontsize = data$size[1] * ggplot2::.pt,
                     family = rlang::`%||%`(data$family[1], ""), cut = cut)
}

# The tug-of-war marks: a two-tone tick at `need` seats from each end of
# every bar, and a label after the bar's end, "Majority +n" or "n short",
# from the government's seats. Positions use the stat's numbers as they
# are (so the ticks glide in an animation); the label rounds them.
tug_grob <- function(rects, bars, data, panel_params, coord, majority, share,
                     majority_label) {
  left <- bars$need - 0.5
  right <- bars$total - bars$need + 0.5
  if (isTRUE(share)) {
    left <- 100 * left / bars$total
    right <- 100 * right / bars$total
  }
  over <- (bars$ymax - bars$ymin) * 0.1 / 0.9
  tick_x <- c(left, right)
  ends <- coord$transform(data.frame(x = tick_x, xend = tick_x,
                                     y = rep(bars$ymin - over, 2),
                                     yend = rep(bars$ymax + over, 2)),
                          panel_params)
  line <- majority_line(ends$x, ends$y, data[1, ], segments = TRUE,
                        x1 = ends$xend, y1 = ends$yend)
  text <- side_majority_text(round(bars$government), round(bars$need),
                             round(bars$voting), majority, majority_label,
                             style = "tug", fn = "geom_seatbar")
  if (is.null(text)) return(grid::grobTree(rects, line))
  family <- rlang::`%||%`(data$family[1], "")
  gp <- grid::gpar(col = rlang::`%||%`(data$ink[1], "black"),
                   fontfamily = if (is.na(family)) "" else family,
                   fontsize = data$size[1] * ggplot2::.pt)
  end_x <- if (isTRUE(share)) rep(100, nrow(bars)) else bars$total
  spot <- coord$transform(data.frame(x = end_x, y = (bars$ymin + bars$ymax) / 2),
                          panel_params)
  label <- grid::textGrob(text, x = grid::unit(spot$x, "npc") + grid::unit(4, "pt"),
                          y = grid::unit(spot$y, "npc"), hjust = 0, vjust = 0.5,
                          gp = gp)
  grid::grobTree(rects, line, label)
}

#' @noRd
GeomSeatbar <- ggplot2::ggproto("GeomSeatbar", ggplot2::GeomRect,
  # the outline is the theme's paper, so neighboring parties stay apart; the
  # tick is ink dashes on a paper band, and size, family and ink style the
  # label, as in geom_parliament()
  default_aes = ggplot2::aes(fill = "grey50",
                             colour = ggplot2::from_theme(paper_or_white(paper)),
                             alpha = NA, linewidth = 0.2,
                             linetype = ggplot2::from_theme(bordertype),
                             size = ggplot2::from_theme(0.8 * fontsize),
                             family = ggplot2::from_theme(family),
                             ink = ggplot2::from_theme(ink),
                             paper = ggplot2::from_theme(paper_or_white(paper))),

  # keys are never faded; a key that does not stand out from the paper gets
  # the ink outline, as its segment does
  draw_key = function(data, params, size) {
    data$colour <- low_contrast_outline(
      rlang::`%||%`(data$fill, "grey50"), data$colour,
      paper_or_white(rlang::`%||%`(data$paper, "white")),
      rlang::`%||%`(data$ink, "black")
    )
    ggplot2::draw_key_polygon(data, params, size)
  },

  draw_panel = function(self, data, panel_params, coord, majority = FALSE,
                        share = FALSE, majority_label = NULL, non_voting = 0,
                        layout = "stack", labels = FALSE) {
    # parties out of the cabinet fade toward the paper; fills that do not
    # stand out from the paper get an ink outline
    look <- seat_draw_colors(data)
    rects <- ggplot2::ggproto_parent(ggplot2::GeomRect, self)$draw_panel(
      look, panel_params, coord
    )
    if (labels && nrow(data) > 0) {
      rects <- grid::grobTree(rects, seatbar_names(look, panel_params, coord, share, layout))
    }
    if (nrow(data) == 0 || is.null(data$need) || all(is.na(data$need))) {
      return(rects)
    }
    if (!isTRUE(coord$is_linear())) {
      cli::cli_abort(paste0("geom_seatbar(): needs a Cartesian coord, such as ",
                            "coord_cartesian()."), class = "ggpolsci_error_args", call = NULL)
    }
    if (inherits(coord, "CoordFlip")) {
      cli::cli_abort(paste0("geom_seatbar(): does not work with coord_flip(). ",
                            "Use coord_cartesian()."), class = "ggpolsci_error_args", call = NULL)
    }
    ys <- unique(data$y)
    first <- match(ys, data$y)
    bars <- data.frame(
      y = ys,
      ymin = vapply(ys, function(b) min(data$ymin[data$y == b]), 0),
      ymax = vapply(ys, function(b) max(data$ymax[data$y == b]), 0),
      xmax = vapply(ys, function(b) max(data$xmax[data$y == b]), 0),
      need = data$need[first],
      total = data$total[first],
      voting = rlang::`%||%`(data$voting, data$total)[first]
    )
    if (identical(layout, "tug")) {
      bars$government <- rlang::`%||%`(data$government, rep(0, nrow(data)))[first]
      return(tug_grob(rects, bars, data, panel_params, coord, majority, share,
                      majority_label))
    }
    tx <- seatbar_tick_x(bars$need, bars$total, share)
    # the tick sticks out past the bar by 0.1 of a bar spacing (a bar is 0.9
    # of it), so it reads as a line laid over the bars but stops at the next
    # bar
    over <- (bars$ymax - bars$ymin) * 0.1 / 0.9
    ends <- coord$transform(data.frame(x = tx, xend = tx, y = bars$ymin - over,
                                       yend = bars$ymax + over), panel_params)
    # the two-tone line of every seat chart: ink dashes on a paper band
    line <- majority_line(ends$x, ends$y, data[1, ], segments = TRUE,
                          x1 = ends$xend, y1 = ends$yend)
    # the stat's numbers are rounded for the label: between two states of
    # an animation they are tweened, and a label must show whole seats
    text <- majority_text(round(bars$need), round(bars$voting), majority,
                          majority_label, non_voting, fn = "geom_seatbar")
    if (is.null(text)) return(grid::grobTree(rects, line))
    family <- rlang::`%||%`(data$family[1], "")
    gp <- grid::gpar(col = rlang::`%||%`(data$ink[1], "black"),
                     fontfamily = if (is.na(family)) "" else family,
                     fontsize = data$size[1] * ggplot2::.pt)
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
    grid::grobTree(rects, line, label)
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
#' * `status` (optional): `TRUE` for parties in the cabinet and `FALSE` for
#'   the rest, or `"cabinet"`, `"support"` and `"opposition"`. Support
#'   segments are mixed 0.35 of the way toward the theme's paper and
#'   opposition segments 0.65, as in [geom_parliament()] (see its section
#'   "Government status"); the legend keys are not faded, and the
#'   readability check of the party scales does not look at faded colors.
#' * `label` (optional): the text of `labels = TRUE`, when it is not the party
#'   of `fill`.
#' * `side` (required for `layout = "tug"`): `"government"`,
#'   `"opposition"`, `"cross"` or `"speaker"`, one for each party of a bar.
#'
#' Parties stack from left to right in the order of the levels of `fill`, as
#' in [geom_parliament()]: a text column keeps the order of the data, and the
#' legend follows the same order. The bars are always horizontal, so
#' `orientation` is an error. Rows with the same party in the same bar are added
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
#' seat that reaches the majority, at `need - 0.5` seats. The tick is the
#' line of [geom_parliament()]: ink dashes with the paper between them, from
#' the theme, so it shows on dark and light colors alike.
#' A label such as "Majority: 316 of 630" sits above the top bar when every
#' bar has the same majority and total. When they differ, each bar gets its
#' own label at its right end. A number of seats or a share (as in
#' [geom_parliament()]) sets another threshold, labeled "Threshold", for
#' example "Threshold: 420 of 630" for `majority = 2/3`: only
#' `majority = TRUE` is labeled "Majority". A threshold above a bar's total is
#' an error. The label is 0.8 times the theme's text size, in the theme's ink
#' and font; set `size`, `ink` or `family` to change it. `majority_label` and
#' `non_voting` work as in [geom_parliament()]: with `non_voting`, the seats
#' that do not vote are taken out of `total` before the majority is worked
#' out, and the label reads, for example, "Majority: 320 of 639 voting
#' seats" for 650 seats with `non_voting = 11`.
#'
#' One seat of 650 is too thin to see on a bar 3.5 inches wide, whatever the
#' tick looks like. To show whether a bar just reaches the majority, label
#' its end with the seats, for example "328 (+12)" from `total_seats` and
#' `seats_over_majority` of [coalition_options()].
#'
#' @section Tug of war:
#' `layout = "tug"` pulls the two sides apart. The government stacks from
#' the left end of the bar and the opposition from the right end, each in
#' the order of the levels of `fill`, and the gap between them holds the
#' cross benches and the Speaker (centered in it) and any seats that the
#' data leaves out of `total` (vacancies, abstainers). Map `side` for every
#' party; it is never guessed, and a missing or unknown value is an error of
#' class `ggpolsci_error_side`.
#'
#' With `majority`, two ticks cross each bar, at `need` seats from the left
#' end and at `need` seats from the right end, so either side can be read
#' against its own tick. For a simple majority the two ticks nearly meet in
#' the middle. A label after the end of the bar says how the government
#' stands: "Majority +12" when it has 12 seats more than it needs, or
#' "23 short" when it needs 23 more (a threshold reads "Threshold +6"). A
#' `majority_label` template may hold `{need}`, `{total}`, `{government}`
#' and `{over}` (the government's seats over the need, below 0 when short).
#' The x axis runs past the chamber to make room for the label, so set the
#' breaks (as in the section "Share axis") to keep the axis to the chamber.
#'
#' Each party keeps its own segment, keyed by the party, so a tug-of-war of
#' one coalition per state animates with `gganimate::transition_states()`;
#' between two states, the labels show whole seats.
#'
#' What this does not show: how members vote. The tug of war is a picture
#' of two sides; parties that cross the floor, abstain or support the
#' government from outside (use `status` for them) are not in it.
#'
#' @section Party names:
#' Many party colors print as nearly the same gray. `labels = TRUE` writes the
#' name and the seats of each party in its segment, running up when the
#' segment is narrow, or the name alone. A name with no room is left out, and
#' a name stays clear of the majority tick. The name is the level of `fill`;
#' map `label` to write another text.
#'
#' @section Outline:
#' Segments are outlined in the theme's paper. A party color that hardly
#' stands out from the paper (a WCAG contrast below 1.5, such as the black of
#' the CDU on a dark paper) gets a hairline outline in the ink instead, on
#' its segments and its legend key.
#'
#' @section Axis titles and small parties:
#' The layer sets no axis titles: the x axis has none, and the y axis shows
#' the name of the column mapped to `y`. Set both with [ggplot2::labs()], for
#' example `labs(x = "Seats", y = NULL)`, or `x = "Share of seats (%)"` with
#' `share = TRUE`.
#'
#' A party with 1 seat of 630 is narrower than the outline between parties,
#' so it does not show in the bar. Name such parties in a label, or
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
#'
#' @inheritParams ggplot2::layer
#' @inheritParams ggplot2::geom_point
#' @inheritParams geom_parliament
#' @param ... Other arguments passed on to the layer, such as `colour` (the
#'   outline, the theme's paper by default; `NA` for none), `linewidth` (0.2
#'   by default), `alpha`, `size` (the text size of the label, in mm),
#'   `family`, `ink` or `paper`, as in [geom_parliament()].
#' @param majority `TRUE` draws a dashed tick where a majority (more than half
#'   of the total) is reached, with a label such as "Majority: 316 of 630". A
#'   number of seats, or a share between 0 and 1 (not 1) such as `2/3`, sets
#'   another threshold, labeled "Threshold". `FALSE` (the default) draws no
#'   tick.
#' @param non_voting The number of seats of each bar's total that do not vote
#'   (0 by default). They are taken out of the total before the majority is
#'   worked out, and the default label reads "Majority: N of M voting
#'   seats".
#' @param share `TRUE` draws every bar as a percent of its total, from 0 to
#'   100. `FALSE` (the default) draws seats.
#' @param layout `"stack"` (the default) stacks the parties from the left;
#'   `"tug"` stacks the government from the left and the opposition from the
#'   right, and needs `side` mapped. See the section "Tug of war".
#' @param labels `TRUE` writes the name and seats of each party in its
#'   segment, where they fit. `FALSE` (the default) writes none.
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
#'   geom_seatbar(majority = TRUE, labels = TRUE) +
#'   scale_fill_party(country = "DEU", name = "Party", check = FALSE,
#'                    extra = c("CDU/CSU" = "black")) +
#'   ggplot2::labs(x = "Seats", y = NULL)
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
#'
#' # a tug of war: two possible governments in the Bundestag of 2025, the
#' # government from the left and the opposition from the right
#' de <- subset(elections_example, country == "DEU" & seats > 0)
#' de$party <- party_factor(de$party, country = "DEU")
#' two <- rbind(
#'   transform(de, option = "CDU/CSU + SPD",
#'             side = ifelse(party %in% c("CDU", "CSU", "SPD"),
#'                           "government", "opposition")),
#'   transform(de, option = "CDU/CSU + B90/Gr",
#'             side = ifelse(party %in% c("CDU", "CSU", "B90/Gr"),
#'                           "government", "opposition"))
#' )
#' ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, side = side,
#'                                   y = option)) +
#'   geom_seatbar(layout = "tug", majority = TRUE, labels = TRUE) +
#'   scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
#'   ggplot2::scale_x_continuous(breaks = seq(0, 600, by = 200)) +
#'   ggplot2::labs(x = "Seats", y = NULL)
#' @export
geom_seatbar <- function(mapping = NULL, data = NULL, ..., majority = FALSE,
                         majority_label = NULL, non_voting = 0, share = FALSE,
                         layout = c("stack", "tug"), labels = FALSE,
                         na.rm = FALSE, show.legend = NA, inherit.aes = TRUE,
                         key_glyph = NULL) {
  layout <- check_seatbar_layout(layout)
  majority <- check_majority(majority, fn = "geom_seatbar")
  majority_label <- check_majority_label(majority_label, fn = "geom_seatbar")
  non_voting <- check_non_voting(non_voting, fn = "geom_seatbar")
  if (!(is.logical(share) && length(share) == 1L && !is.na(share))) {
    cli::cli_abort("geom_seatbar(): `share` must be TRUE or FALSE.", class = "ggpolsci_error_args", call = NULL)
  }
  labels <- check_flag(labels, "labels", "geom_seatbar")
  dots <- rlang::list2(...)
  if ("orientation" %in% names(dots)) {
    cli::cli_abort(c(paste0("geom_seatbar(): the bars are always horizontal, ",
                            "so `orientation` cannot be set."),
                     i = "Map `y` to pick the bar of each row."),
                   class = "ggpolsci_error_orientation", call = NULL)
  }
  ggplot2::layer(
    geom = GeomSeatbar, stat = StatSeatbar, data = data, mapping = mapping,
    position = "identity", show.legend = show.legend, inherit.aes = inherit.aes,
    key_glyph = key_glyph,
    params = rlang::list2(majority = majority, majority_label = majority_label,
                          non_voting = non_voting, share = share,
                          layout = layout, labels = labels, na.rm = na.rm, ...)
  )
}

# "stack" (the default, when the whole choice vector is passed) or "tug"
check_seatbar_layout <- function(layout) {
  if (identical(layout, c("stack", "tug"))) return("stack")
  if (is.character(layout) && length(layout) == 1L && !is.na(layout) &&
      layout %in% c("stack", "tug")) {
    return(layout)
  }
  cli::cli_abort("geom_seatbar(): `layout` must be \"stack\" or \"tug\".",
                 class = "ggpolsci_error_args", call = NULL)
}
