#' Seat positions for a half-circle or grid seat chart
#'
#' Places one dot per seat on rows of a half circle, from the left end of the
#' arc to the right end, or one square per seat in a grid (see the section
#' Grid). Seats go to parties in the order of `seats`, so the first party sits
#' on the far left.
#'
#' The number of rows grows with the number of seats (5 rows for 100 seats, 10
#' for 350, 13 for 650). Each row is a half circle with a radius between 0.4
#' and 1, and the seats are shared between rows in proportion to the row's
#' length. Seats that do not divide evenly go to the rows with the largest
#' remainders, outer rows first. Seats are then sorted by angle, so a party
#' fills a wedge from the inner row to the outer row.
#'
#' @param seats A vector of whole numbers of 0 or more, one per party, in
#'   the order the parties should sit from left to right. The total must be at
#'   least 1.
#' @param rows The number of rows of dots or squares: one whole number of 1 or
#'   more. The default depends on the total number of seats.
#' @param type `"arc"` (the default) for a half circle, or `"grid"` for a grid
#'   of squares. See the section "Grid".
#' @section Grid:
#' With `type = "grid"`, the seats sit in a grid of squares instead of a half
#' circle. The grid has `rows` rows (by default `ceiling(sqrt(seats / 2))`,
#' which makes it about twice as wide as it is tall). Seats are placed column
#' by column from the left, each column from the top down, so a party fills
#' whole columns and then part of one.
#'
#' @return A data frame with one row per seat and columns `party` (the names of
#'   `seats`, or the position of the party if `seats` has no names), `x`, `y`
#'   and `row` (1 is the inner row). The half circle has a radius of 1 and its
#'   center is at (0, 0). For the grid, `x` is the column (1 is the left
#'   column), `y` counts up from 1 at the bottom row, and `row` counts down
#'   from 1 at the top row.
#' @seealso [geom_parliament()]
#' @examples
#' parliament_layout(c(Left = 40, Center = 20, Right = 40))
#' parliament_layout(c(Left = 40, Center = 20, Right = 40), type = "grid")
#' @export
parliament_layout <- function(seats, rows = NULL, type = c("arc", "grid")) {
  type <- check_type(type, "parliament_layout")
  seats <- check_seats(seats, "parliament_layout")
  lay <- if (type == "grid") {
    grid_layout(sum(seats), rows, "parliament_layout")
  } else {
    seat_layout(sum(seats), rows, "parliament_layout")
  }
  party <- names(seats)
  if (is.null(party)) party <- seq_along(seats)
  data.frame(party = rep(party, times = seats), x = lay$x, y = lay$y,
             row = lay$row, stringsAsFactors = FALSE)
}

# Check a vector of seat counts; return it as a numeric vector (names kept)
check_seats <- function(seats, fn) {
  ok <- is.numeric(seats) && !anyNA(seats) && all(is.finite(seats)) &&
    all(seats >= 0) && all(abs(seats - round(seats)) < 1e-8)
  if (!ok) {
    msg <- paste0(fn, "(): seats must be whole numbers of 0 or more.")
    cli::cli_abort(c("{msg}", i = "Pass seat counts, not vote shares."),
                   call = NULL)
  }
  out <- round(seats)
  if (sum(out) < 1) {
    msg <- paste0(fn, "(): needs at least one seat.")
    cli::cli_abort("{msg}", call = NULL)
  }
  out
}

# "arc" (the default, when the whole choice vector is passed) or "grid"
check_type <- function(type, fn) {
  if (identical(type, c("arc", "grid"))) return("arc")
  if (is.character(type) && length(type) == 1L && !is.na(type) &&
      type %in% c("arc", "grid")) {
    return(type)
  }
  msg <- paste0(fn, "(): `type` must be \"arc\" or \"grid\".")
  cli::cli_abort("{msg}", call = NULL)
}

check_rows <- function(rows, fn) {
  if (is.null(rows)) return(NULL)
  ok <- is.numeric(rows) && length(rows) == 1L && is.finite(rows) &&
    rows >= 1 && abs(rows - round(rows)) < 1e-8
  if (!ok) {
    msg <- paste0(fn, "(): `rows` must be one whole number of 1 or more.")
    cli::cli_abort("{msg}", call = NULL)
  }
  round(rows)
}

# Positions for n_total seats on the half circle, sorted from the left end of
# the arc, inner rows first within the same angle. Also returns the dot radius.
seat_layout <- function(n_total, rows = NULL, fn = "parliament_layout") {
  R <- check_rows(rows, fn)
  if (is.null(R)) R <- max(1, ceiling(sqrt(n_total / 4)))
  r <- if (R == 1) 1 else 0.4 + 0.6 * (seq_len(R) - 1) / (R - 1)
  share <- n_total * r / sum(r)
  n <- floor(share + 1e-9)
  left <- n_total - sum(n)
  if (left > 0) {
    rem <- round(share - n, 9)
    pick <- order(-rem, -seq_len(R))[seq_len(left)]
    n[pick] <- n[pick] + 1
  }
  row <- rep(seq_len(R), times = n)
  radius <- r[row]
  theta <- unlist(lapply(n, function(k) {
    if (k == 0) numeric(0) else if (k == 1) pi / 2 else pi * (1 - (seq_len(k) - 1) / (k - 1))
  }))
  ord <- order(-round(theta, 10), radius)
  theta <- theta[ord]
  radius <- radius[ord]
  row <- row[ord]
  x <- radius * cos(theta)
  x[abs(x) < 1e-12] <- 0
  y <- radius * sin(theta)
  y[abs(y) < 1e-12] <- 0
  gap <- pi * sum(r) / n_total
  dot <- 0.45 * (if (R == 1) gap else min(0.6 / (R - 1), gap))
  # 1 or 2 seats would get dots as wide as the half circle; keep them no
  # larger than the dots of 3 seats, which is the layout's smallest case here
  dot <- min(dot, 0.45 * pi / 3)
  list(x = x, y = y, row = row, dot = dot)
}

# Positions for n_total seats on a grid of squares: column by column from the
# left, each column from the top down. x is the column, y counts up from the
# bottom row, row counts down from the top. dot is half the side of a square.
grid_layout <- function(n_total, rows = NULL, fn = "parliament_layout") {
  R <- check_rows(rows, fn)
  if (is.null(R)) R <- max(1, ceiling(sqrt(n_total / 2)))
  k <- seq_len(n_total)
  pos <- (k - 1) %% R + 1
  list(x = ceiling(k / R), y = R + 1 - pos, row = pos, dot = 0.45)
}

# The majority line on a grid, in data units: it runs down the right edge of
# the column of the seat that reaches the majority, down to that seat, steps
# left by one column and runs on to the bottom edge of the lowest seat (above
# the bottom row when there are fewer seats than rows)
grid_majority_path <- function(n_total, rows, need) {
  col <- ceiling(need / rows)
  pos <- (need - 1) %% rows + 1
  xr <- col + 0.5
  top <- rows + 0.5
  bottom <- rows - min(rows, n_total) + 0.5
  if (pos == rows) {
    return(data.frame(x = c(xr, xr), y = c(top, bottom)))
  }
  yb <- top - pos
  data.frame(x = c(xr, xr, xr - 1, xr - 1), y = c(top, yb, yb, bottom))
}

#' @noRd
StatParliament <- ggplot2::ggproto("StatParliament", ggplot2::Stat,
  required_aes = c("seats", "fill"),
  non_missing_aes = "seats",

  setup_data = function(data, params) {
    # text and logical parties get radix-sorted levels, so the legend and the
    # seats agree in every locale
    if (is.character(data$fill) || is.logical(data$fill)) {
      data$fill <- factor(data$fill,
                          levels = sort(unique(data$fill), method = "radix"))
    }
    ok <- !is.na(data$seats) & !is.na(data$fill)
    if (any(ok)) {
      check_seats_by_panel(data$seats[ok], data$PANEL[ok])
      inform_repeated_parties(data$fill[ok], data$PANEL[ok])
    }
    data
  },

  compute_panel = function(data, scales, rows = NULL, type = "arc",
                           majority = FALSE) {
    fill <- data$fill
    lev <- if (is.factor(fill)) levels(fill) else sort(unique(fill), method = "radix")
    idx <- match(as.character(fill), as.character(lev))
    counts <- tapply(data$seats, factor(idx, levels = seq_along(lev)), sum)
    counts[is.na(counts)] <- 0
    counts <- round(as.numeric(counts))
    if (sum(counts) < 1) return(data.frame())
    lay <- if (identical(type, "grid")) {
      grid_layout(sum(counts), rows, "geom_parliament")
    } else {
      seat_layout(sum(counts), rows, "geom_parliament")
    }
    group <- rep(seq_along(counts), times = counts)
    out_fill <- if (is.factor(fill)) {
      factor(lev[group], levels = levels(fill))
    } else {
      lev[group]
    }
    out <- data.frame(
      x = lay$x, y = lay$y, fill = out_fill, group = group, row = lay$row,
      seat = seq_along(group), radius = lay$dot,
      xmin = lay$x - lay$dot, xmax = lay$x + lay$dot,
      ymin = lay$y - lay$dot, ymax = lay$y + lay$dot,
      stringsAsFactors = FALSE
    )
    # room under the grid for the majority label, and at least 5 columns of
    # width, so the label is not cut in a narrow grid
    if (identical(type, "grid") && !isFALSE(majority)) {
      out$ymin <- min(out$y) - 1.5
      mid <- (min(out$x) + max(out$x)) / 2
      out$xmin <- pmin(out$xmin, mid - 2.5)
      out$xmax <- pmax(out$xmax, mid + 2.5)
    }
    # other mapped aesthetics (colour, alpha, ...) come from each party's first row
    extra <- setdiff(names(data), c("seats", "fill", "PANEL", "group", "x", "y",
                                       "seat"))
    first <- match(seq_along(lev), idx)
    for (col in extra) {
      out[[col]] <- data[[col]][first[group]]
    }
    out
  }
)

# Seats must be whole numbers of 0 or more; panels with seat rows need a seat
check_seats_by_panel <- function(seats, panel, fn = "geom_parliament",
                                 bar = NULL) {
  check_seats(seats, fn)
  if (is.null(bar)) {
    totals <- tapply(seats, droplevels(panel), sum)
    unit <- "panel"
  } else {
    totals <- tapply(seats, paste(as.integer(panel), bar, sep = "\r"), sum)
    unit <- "bar"
  }
  if (any(totals < 1)) {
    msg <- paste0(fn, "(): a ", unit, " has no seats.")
    cli::cli_abort(c("{msg}", i = paste0("Each ", unit, " needs at least one seat.")),
                   call = NULL)
  }
  invisible(NULL)
}

# One message when a party has more than one row in a panel (seats are added
# up). With `bar`, the count is per panel and bar.
inform_repeated_parties <- function(fill, panel, fn = "geom_parliament",
                                    bar = NULL) {
  key <- paste(as.integer(panel), as.character(fill), sep = "\r")
  if (!is.null(bar)) key <- paste(key, bar, sep = "\r")
  rep_key <- names(which(table(key) > 1))
  if (length(rep_key) == 0) return(invisible(NULL))
  who <- unique(as.character(fill)[key %in% rep_key])
  shown <- utils::head(who, 5)
  more <- length(who) - length(shown)
  names_txt <- paste(shown, collapse = ", ")
  if (more > 0) names_txt <- paste0(names_txt, ", and ", more, " more")
  msg <- if (is.null(bar)) {
    paste0(fn, "(): added up the seats of parties with more than one row in a ",
           "panel: ", names_txt, ". To show separate elections or chambers, ",
           "use facet_wrap().")
  } else {
    paste0(fn, "(): added up the seats of parties with more than one row in a ",
           "bar: ", names_txt, ". To show separate bars, map `y`.")
  }
  cli::cli_inform("{msg}", class = "ggpolsci_repeated_party")
  invisible(NULL)
}

draw_key_parliament <- function(data, params, size) {
  fill <- rlang::`%||%`(data$fill, "grey50")
  gp <- grid::gpar(col = rlang::`%||%`(data$colour, "white"),
                   fill = ggplot2::alpha(fill, rlang::`%||%`(data$alpha, NA)),
                   lwd = rlang::`%||%`(data$linewidth, 0.2) * ggplot2::.pt)
  if (identical(params$type, "grid")) {
    return(grid::rectGrob(width = grid::unit(0.76, "snpc"),
                          height = grid::unit(0.76, "snpc"), gp = gp))
  }
  grid::circleGrob(r = grid::unit(0.38, "snpc"), gp = gp)
}

#' @noRd
GeomParliament <- ggplot2::ggproto("GeomParliament", ggplot2::Geom,
  required_aes = c("x", "y"),
  # a thin white outline keeps neighboring dots apart, also when two parties
  # have like colors or turn the same gray; size is the text size of the
  # majority label, a little smaller than the theme's text
  default_aes = ggplot2::aes(fill = "grey50", colour = "white", alpha = NA,
                             linewidth = 0.2,
                             size = ggplot2::from_theme(0.8 * fontsize)),
  draw_key = draw_key_parliament,

  draw_panel = function(data, panel_params, coord, majority = FALSE,
                        type = "arc") {
    if (!isTRUE(coord$is_linear())) {
      cli::cli_abort(paste0("geom_parliament(): needs a Cartesian coord, ",
                            "such as coord_cartesian() or coord_fixed()."),
                     call = NULL)
    }
    if (inherits(coord, "CoordFlip")) {
      cli::cli_abort(paste0("geom_parliament(): does not work with ",
                            "coord_flip(). Use coord_cartesian() or ",
                            "coord_fixed()."), call = NULL)
    }
    if (nrow(data) == 0) return(grid::nullGrob())
    xr <- panel_params$x.range
    yr <- panel_params$y.range
    pos <- coord$transform(data, panel_params)
    # radius in units of the panel's data ranges, so dots stay round
    vp <- grid::viewport(xscale = c(0, diff(xr)), yscale = c(0, diff(yr)))
    gp <- grid::gpar(fill = ggplot2::alpha(data$fill, data$alpha),
                     col = data$colour, lwd = data$linewidth * ggplot2::.pt)
    dots <- if (identical(type, "grid")) {
      grid::rectGrob(
        x = grid::unit(pos$x, "npc"), y = grid::unit(pos$y, "npc"),
        width = grid::unit(2 * data$radius, "native"),
        height = grid::unit(2 * data$radius, "native"), vp = vp, gp = gp
      )
    } else {
      grid::circleGrob(
        x = grid::unit(pos$x, "npc"), y = grid::unit(pos$y, "npc"),
        r = grid::unit(data$radius, "native"), vp = vp, gp = gp
      )
    }
    if (isFALSE(majority)) return(dots)
    grid::grobTree(dots, majority_grob(data, panel_params, coord, majority, type))
  }
)

# Seats needed: more than half for TRUE, at least that share for a share
# below 1, or the number itself
majority_seats <- function(majority, total) {
  if (isTRUE(majority)) return(floor(total / 2) + 1)
  if (majority < 1) return(max(1, ceiling(majority * total - 1e-9)))
  round(majority)
}

# Where the majority line goes in one panel: the seat that reaches the
# majority, counted in seat order from the left end of the arc, the line's
# angle and its inner and outer ends (in data units from the center). The
# grid uses only `need`, `total`, `at` and `label`; it ignores `angle`,
# `inner` and `outer`, which are for the half circle. Only `majority = TRUE`
# is labeled "Majority"; any other threshold is labeled "Threshold".
majority_spec <- function(data, majority, fn = "geom_parliament") {
  total <- max(data$seat)
  need <- majority_seats(majority, total)
  if (need > total) {
    msg <- paste0(fn, "(): `majority` is ", need, " seats, more ",
                  "than the ", total, " seats in a panel.")
    cli::cli_abort("{msg}", call = NULL)
  }
  at <- which(data$seat == need)[1]
  dist <- sqrt(data$x^2 + data$y^2)
  dot <- max(data$radius)
  list(need = need, total = total, at = at,
       angle = atan2(data$y[at], data$x[at]),
       inner = max(0, min(dist, 0.4) - dot), outer = max(dist) + dot,
       label = majority_label(need, total, majority))
}

# "Majority: 316 of 630" for `majority = TRUE`, and "Threshold: ..." for any
# other value, so that 2/3 is not read as a simple majority; the arc, the
# grid and the seat bar share this rule
majority_label <- function(need, total, majority) {
  word <- if (isTRUE(majority)) "Majority" else "Threshold"
  paste0(word, ": ", need, " of ", total)
}

# A dashed line through the seat that reaches the majority, and a label such
# as "Majority: 326 of 650" at the bottom of the half circle
majority_grob <- function(data, panel_params, coord, majority, type = "arc") {
  m <- majority_spec(data, majority)
  if (identical(type, "grid")) {
    return(grid_majority_grob(data, panel_params, coord, m))
  }
  dist <- sqrt(data$x^2 + data$y^2)
  dot <- max(data$radius)
  ends <- coord$transform(data.frame(x = c(m$inner, m$outer) * cos(m$angle),
                                     y = c(m$inner, m$outer) * sin(m$angle)),
                          panel_params)
  # a white band under the dashes keeps the line visible on dark colors
  band <- grid::segmentsGrob(ends$x[1], ends$y[1], ends$x[2], ends$y[2],
                             gp = grid::gpar(col = "white", lwd = 3.5))
  seg <- grid::segmentsGrob(ends$x[1], ends$y[1], ends$x[2], ends$y[2],
                            gp = grid::gpar(col = "grey20", lty = 2, lwd = 1.2))
  # the label sits in the empty middle; the room is the inner row's width
  base <- min(data$y) - dot
  side <- 0.75 * (min(dist) - dot)
  spot <- coord$transform(data.frame(x = c(0, -side, side), y = base),
                          panel_params)
  label <- grid::gTree(
    text = m$label, x = spot$x[1], y = spot$y[1],
    room = abs(spot$x[3] - spot$x[2]),
    fontsize = data$size[m$at] * ggplot2::.pt, cl = "ggpolsci_majority_label"
  )
  grid::grobTree(band, seg, label)
}

# The majority line and label on a grid: a stepped dashed line between the seat
# that reaches the majority and the next one, and the label centered under the
# grid. The number of rows is the top y (seat 1 is in the top row).
grid_majority_grob <- function(data, panel_params, coord, m) {
  path <- grid_majority_path(max(data$seat), max(data$y), m$need)
  pts <- coord$transform(path, panel_params)
  band <- grid::polylineGrob(pts$x, pts$y,
                             gp = grid::gpar(col = "white", lwd = 3.5))
  line <- grid::polylineGrob(pts$x, pts$y,
                             gp = grid::gpar(col = "grey20", lty = 2, lwd = 1.2))
  spot <- coord$transform(data.frame(x = (min(data$x) + max(data$x)) / 2,
                                     y = min(data$y) - 0.7), panel_params)
  # on two lines when one line is wider than the panel
  label <- grid::gTree(
    text = m$label, x = spot$x, y = spot$y, room = 0.98, vjust = 1,
    fontsize = data$size[m$at] * ggplot2::.pt, cl = "ggpolsci_majority_label"
  )
  grid::grobTree(band, line, label)
}

# Draw the label on one line, or on two ("Majority:" above "326 of 650") when
# one line is wider than the room: the middle of the half circle, or the
# width of the panel under a grid. `vjust` is 0 (above y) unless given.
#' @exportS3Method grid::makeContent
makeContent.ggpolsci_majority_label <- function(x) {
  gp <- grid::gpar(col = "grey20", fontsize = x$fontsize)
  wide <- grid::convertWidth(grid::grobWidth(grid::textGrob(x$text, gp = gp)),
                             "inches", valueOnly = TRUE)
  room <- grid::convertWidth(grid::unit(x$room, "npc"), "inches",
                             valueOnly = TRUE)
  text <- if (wide <= room) x$text else sub(": ", ":\n", x$text, fixed = TRUE)
  vjust <- if (is.null(x$vjust)) 0 else x$vjust
  grid::setChildren(x, grid::gList(grid::textGrob(
    text, x = grid::unit(x$x, "npc"), y = grid::unit(x$y, "npc"),
    hjust = 0.5, vjust = vjust, gp = gp
  )))
}

#' Seat charts: one mark per seat on a half circle or a grid
#'
#' A ggplot2 layer that draws one dot for each seat of a parliament, on rows of
#' a half circle, or one square per seat in a grid (`type = "grid"`). Map
#' `seats` to the number of seats and `fill` to the party;
#' both are required. (ggplot2's own messages call the layer
#' `stat_parliament()`.) Rows with a missing party or missing seats are dropped
#' with ggplot2's "Removed n rows" warning.
#'
#' @section Seat order:
#' Parties are seated from left to right in the order of the levels of the
#' `fill` column. A text column is sorted alphabetically with capital letters
#' first, and the legend follows the same order. To seat parties by ideology,
#' make the party column with [party_factor()], as in the example below.
#' `scale_fill_party(order = "left_right")` sorts only the legend, not the
#' seats. The colors and the legend come from the usual fill scale, for example
#' [scale_fill_party()].
#'
#' @section Size and coord:
#' The dots are sized in data units, so they grow and shrink with the figure,
#' and every dot sits whole inside its panel. The layer sets a fixed aspect
#' ratio (as [ggplot2::geom_sf()] does). To use another coord, add it after
#' `geom_parliament()`; one added before it is replaced, with ggplot2's message
#' about a coord already present. A coord without `ratio = 1` stretches the
#' half circle; the dots stay round and do not overlap. The coord must be
#' Cartesian, such as [ggplot2::coord_cartesian()] or [ggplot2::coord_fixed()];
#' `coord_polar()` and `coord_flip()` are errors. With facets, keep the scales fixed: free scales
#' need a coord without a fixed ratio, which stretches the half circle.
#'
#' @section Facets, repeated rows and checks:
#' Each panel of a faceted chart is laid out on its own, with its own number of
#' rows. Panels with no seat rows are drawn empty. Seats of rows with the same
#' party in one panel are added up, and one message names those parties. To
#' show separate elections or chambers, use [ggplot2::facet_wrap()]. Use
#' [parliament_layout()] to get the positions without a plot.
#'
#' Seats must be whole numbers of 0 or more, and a panel with seat rows needs
#' at least one seat. `NA` seats are dropped with a warning, and parties with 0
#' seats are dropped without one. Vote shares given by mistake (fractions) are
#' an error.
#'
#' Other mapped aesthetics, such as `colour`, `alpha` or `linewidth`, are
#' taken from each party's first row in the panel.
#'
#' @section Majority line:
#' `majority = TRUE` marks where a majority is reached. A majority is more
#' than half of the seats: `floor(seats / 2) + 1`, so 326 of 650. Count that
#' many seats in seat order, from the left end of the arc; a dashed line
#' across the rows runs through the last of them, and a label such as
#' "Majority: 326 of 650" sits at the bottom of the half circle. Seats are
#' ordered by angle, so the line is at the middle when a middle seat reaches
#' the majority, and just right of it otherwise. Seats at the same angle count
#' from the inner row out, so when several seats sit on the line, the label
#' tells you how far to count: parties seated together from the left edge have
#' a majority when they hold at least that many seats.
#'
#' A number sets another threshold: a number of seats (`majority = 434`) or a
#' share between 0 and 1 (not 1), rounded up to whole seats (`majority = 2/3`
#' gives 434 of 650). Its label says "Threshold", for example
#' "Threshold: 434 of 650", so that a two-thirds line is not read as a simple
#' majority; only `majority = TRUE` is labeled "Majority". `majority = 1` is an error,
#' because it would mean one seat, not all seats. With facets, each panel gets
#' its own line and label. A threshold above a panel's seats is an error. The label is
#' 0.8 times the theme's text size; set `size` to change it.
#'
#' @section Grid:
#' `type = "grid"` draws the seats as squares in a grid instead of dots on a
#' half circle. The grid has `ceiling(sqrt(seats / 2))` rows by default, and
#' seats fill it column by column from the left, each column from the top down.
#' The legend keys are squares too. With `majority`, a dashed line steps between
#' the seat that reaches the majority and the next one, and the label sits
#' centered under the grid, on two lines when one is too wide. Each panel of a
#' faceted chart gets its own grid.
#'
#' @section Same name in ggpol:
#' The ggpol package also has a function called `geom_parliament()`. If you
#' load both packages, the one attached last hides the other. Call
#' `ggpolsci::geom_parliament()` to be sure you get this one.
#'
#' @section Dot outline:
#' Each dot has a thin white outline (`colour = "white"`, `linewidth = 0.2`),
#' and so has the legend key. It keeps neighboring dots apart where two
#' parties meet, also when their colors look alike or print as the same gray,
#' and it stays thin enough for a 650-seat chart 3.5 inches wide. On a white
#' background the outline looks like a small gap. On a gray or dark
#' background, set `colour` to the background color. Use `colour = NA` for no
#' outline, or `colour = "grey25"` for a dark one around pale colors.
#'
#' @inheritParams ggplot2::geom_point
#' @param ... Other arguments passed on to the layer, such as `colour` (the dot
#'   outline, white by default; `NA` for none), `linewidth` (the outline width,
#'   0.2 by default), `alpha` or `size` (the text size of the majority label,
#'   in mm as in [ggplot2::geom_text()]). The layer arguments `na.rm` (default `FALSE`),
#'   `show.legend` (default `NA`), `inherit.aes` (default `TRUE`) and
#'   `key_glyph` (default `NULL`) work as in other layers.
#' @param rows The number of rows of dots or squares: one whole number of 1
#'   or more. The default depends on the total number of seats; see
#'   [parliament_layout()].
#' @param majority `TRUE` draws a dashed line where a majority (more than
#'   half of the seats) is reached, with a label such as "Majority: 326 of
#'   650". A number of seats, or a share between 0 and 1 (not 1) such as
#'   `2/3`, sets another threshold, labeled "Threshold". `FALSE` (the default)
#'   draws no line. See the section "Majority line".
#' @param type `"arc"` (the default) draws dots on a half circle; `"grid"`
#'   draws squares in a grid. See the section "Grid".
#' @return A list of a ggplot2 layer and a coord, which `+` adds to a plot.
#' @seealso [parliament_layout()], [party_factor()], [scale_fill_party()]
#' @examples
#' seats <- data.frame(party = c("A", "B", "C"), n = c(40, 20, 40))
#' ggplot2::ggplot(seats, ggplot2::aes(seats = n, fill = party)) +
#'   geom_parliament(majority = TRUE) +
#'   ggplot2::theme_void()
#'
#' # the same seats on a grid
#' ggplot2::ggplot(seats, ggplot2::aes(seats = n, fill = party)) +
#'   geom_parliament(type = "grid", majority = TRUE) +
#'   ggplot2::theme_void()
#' @examplesIf exists("party_table")
#' # United Kingdom, 2024 (selected parties)
#' uk <- data.frame(party = c("Lab", "Con", "LD", "SNP", "GP"),
#'                  n = c(411, 121, 72, 9, 4))
#' ggplot2::ggplot(uk, ggplot2::aes(seats = n,
#'                                  fill = party_factor(party, country = "GBR"))) +
#'   geom_parliament(majority = TRUE) +
#'   scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
#'   ggplot2::theme_void()
#' @export
geom_parliament <- function(mapping = NULL, data = NULL, ..., rows = NULL,
                            majority = FALSE, type = c("arc", "grid")) {
  type <- check_type(type, "geom_parliament")
  rows <- check_rows(rows, "geom_parliament")
  majority <- check_majority(majority)
  dots <- rlang::list2(...)
  pick <- function(name, default) {
    if (name %in% names(dots)) dots[[name]] else default
  }
  na.rm <- pick("na.rm", FALSE)
  show.legend <- pick("show.legend", NA)
  inherit.aes <- pick("inherit.aes", TRUE)
  key_glyph <- pick("key_glyph", NULL)
  dots[intersect(names(dots), c("na.rm", "show.legend", "inherit.aes",
                                "key_glyph"))] <- NULL
  layer <- ggplot2::layer(
    geom = GeomParliament, stat = StatParliament, data = data,
    mapping = mapping, position = "identity", show.legend = show.legend,
    inherit.aes = inherit.aes, key_glyph = key_glyph,
    params = c(list(rows = rows, majority = majority, type = type,
                    na.rm = na.rm), dots)
  )
  list(layer, ggplot2::coord_cartesian(ratio = 1, default = TRUE))
}

# TRUE, FALSE, a whole number of seats (2 or more) or a share between 0 and 1
# (not 1)
check_majority <- function(majority, fn = "geom_parliament") {
  if (is.logical(majority) && length(majority) == 1L && !is.na(majority)) {
    return(majority)
  }
  ok <- is.numeric(majority) && length(majority) == 1L &&
    is.finite(majority) && majority > 0 &&
    (majority < 1 || abs(majority - round(majority)) < 1e-8)
  if (!ok) {
    msg <- paste0(fn, "(): `majority` must be TRUE, FALSE, a number of seats ",
                  "or a share between 0 and 1 (not 1).")
    cli::cli_abort(c("{msg}",
                     i = "For a two-thirds majority, use `majority = 2/3`."),
                   call = NULL)
  }
  if (majority == 1) {
    msg <- paste0(fn, "(): `majority = 1` would be one seat, not all seats.")
    cli::cli_abort(c("{msg}",
                     i = paste0("Use `majority = TRUE` for a majority, a ",
                                "number of seats, or a share below 1 such as ",
                                "`2/3`.")),
                   call = NULL)
  }
  as.numeric(majority)
}
