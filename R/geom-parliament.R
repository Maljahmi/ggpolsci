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
                   class = "ggpolsci_error_args", call = NULL)
  }
  out <- round(seats)
  if (sum(out) < 1) {
    msg <- paste0(fn, "(): needs at least one seat.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  out
}

# "arc" (the default, when the whole choice vector is passed), "grid" or,
# for the layers, "benches"
check_type <- function(type, fn, allowed = c("arc", "grid")) {
  if (identical(type, allowed)) return("arc")
  if (is.character(type) && length(type) == 1L && !is.na(type) &&
      type %in% allowed) {
    return(type)
  }
  words <- paste0("\"", allowed, "\"")
  msg <- paste0(fn, "(): `type` must be ",
                paste(utils::head(words, -1), collapse = ", "), " or ",
                utils::tail(words, 1), ".")
  cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
}

# TRUE or FALSE; TRUE only with type = "benches"
check_flip <- function(flip, type, fn) {
  if (!(is.logical(flip) && length(flip) == 1L && !is.na(flip))) {
    msg <- paste0(fn, "(): `flip` must be TRUE or FALSE.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  if (flip && !identical(type, "benches")) {
    msg <- paste0(fn, "(): `flip` works only with `type = \"benches\"`.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  flip
}

check_rows <- function(rows, fn) {
  if (is.null(rows)) return(NULL)
  ok <- is.numeric(rows) && length(rows) == 1L && is.finite(rows) &&
    rows >= 1 && abs(rows - round(rows)) < 1e-8
  if (!ok) {
    msg <- paste0(fn, "(): `rows` must be one whole number of 1 or more.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  round(rows)
}

# More rows than seats would leave rows with no seat: an error
check_rows_seats <- function(rows, n_total, fn) {
  if (is.null(rows) || rows <= n_total) return(invisible(NULL))
  where <- if (identical(fn, "parliament_layout")) "" else " in a panel"
  msg <- paste0(fn, "(): `rows` is ", rows, ", more than the ", n_total,
                " seats", where, ".")
  cli::cli_abort(c("{msg}", i = "Use fewer rows, or leave `rows` unset."),
                 class = "ggpolsci_error_rows", call = NULL)
}

# Positions for n_total seats on the half circle, sorted from the left end of
# the arc, inner rows first within the same angle. Also returns the dot radius.
seat_layout <- function(n_total, rows = NULL, fn = "parliament_layout") {
  R <- check_rows(rows, fn)
  check_rows_seats(R, n_total, fn)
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
  check_rows_seats(R, n_total, fn)
  if (is.null(R)) R <- max(1, ceiling(sqrt(n_total / 2)))
  k <- seq_len(n_total)
  pos <- (k - 1) %% R + 1
  list(x = ceiling(k / R), y = R + 1 - pos, row = pos, dot = 0.45)
}

# The majority line on a grid, in data units: it runs down the right edge of
# the column of the seat that reaches the majority, down to that seat, steps
# left by one column and runs on to the bottom edge of the lowest seat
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

# Westminster benches: the Speaker at the left end, facing the chamber; the
# government on the Speaker's right (below; above with `flip`), the
# opposition facing it across an aisle, and the cross benches at the far
# end, facing the Speaker. Both long benches have the same length: `rows`
# is the depth of the deeper one (by default about the square root of a
# quarter of its seats), and the shallower one is as deep as its seats
# need. Each bench fills column by column from the Speaker's end, each
# column from the aisle out, so the parties of a side sit together in the
# order given. `counts` and `side` have one entry per party. Returns the
# party (its index), x, y and row of each seat, and the half side of a
# square.
benches_layout <- function(counts, side, rows = NULL, flip = FALSE,
                           fn = "geom_parliament") {
  R <- check_rows(rows, fn)
  seats_of <- function(s) {
    idx <- which(side == s)
    rep(idx, times = counts[idx])
  }
  gov <- seats_of("government")
  opp <- seats_of("opposition")
  cross <- seats_of("cross")
  speaker <- seats_of("speaker")
  B <- max(length(gov), length(opp))
  if (!is.null(R) && R > max(B, 1)) {
    msg <- paste0(fn, "(): `rows` is ", R, ", more than the ", B,
                  " seats of the larger bench.")
    cli::cli_abort(c("{msg}", i = "Use fewer rows, or leave `rows` unset."),
                   class = "ggpolsci_error_rows", call = NULL)
  }
  D <- if (is.null(R)) max(1, ceiling(sqrt(B / 4))) else R
  L <- max(1, ceiling(B / D))
  gov_sign <- if (flip) 1 else -1
  bench <- function(party, sign) {
    n <- length(party)
    if (n == 0) return(NULL)
    d <- ceiling(n / L)
    k <- seq_len(n)
    r <- (k - 1) %% d + 1
    data.frame(party = party, x = ceiling(k / d), y = sign * (1.5 + r - 1),
               row = r)
  }
  depth <- function(n) if (n == 0) 0 else ceiling(n / L)
  block <- function(party, height, x0, dir) {
    n <- length(party)
    if (n == 0) return(NULL)
    k <- seq_len(n)
    pos <- (k - 1) %% height + 1
    col <- ceiling(k / height)
    data.frame(party = party, x = x0 + dir * (col - 1),
               y = (height + 1) / 2 - pos, row = col)
  }
  span <- max(2, depth(length(gov)) + depth(length(opp)) + 2)
  n_cross <- length(cross)
  h_cross <- min(n_cross, max(2, ceiling(sqrt(2 * n_cross))), span)
  lay <- rbind(
    bench(gov, gov_sign),
    bench(opp, -gov_sign),
    block(cross, max(1, h_cross), L + 2, 1),
    block(speaker, min(3, max(1, length(speaker))), -1, -1)
  )
  lay <- lay[order(lay$party), , drop = FALSE]
  rownames(lay) <- NULL
  list(party = lay$party, x = lay$x, y = lay$y, row = lay$row, dot = 0.45)
}

#' @noRd
StatParliament <- ggplot2::ggproto("StatParliament", ggplot2::Stat,
  # `id` seats one dot per row (see the section "One dot per seat")
  required_aes = c("seats|id", "fill"),
  non_missing_aes = "seats",
  # `status` fades parties that are not in the cabinet; `side` places them
  # on the benches. Without optional_aes, ggplot2 would drop them with
  # "Ignoring unknown aesthetics".
  optional_aes = c("status", "side", "seats_prev", "id", "rank", "marginal", "label"),

  setup_data = function(data, params) {
    data$fill <- fill_in_data_order(data$fill)
    if (isTRUE(params$shapes)) {
      # one mark per party with seats, the same in every panel
      has <- !is.na(data$fill) & !(data[["seats"]] %in% 0)
      key <- if (is.factor(data$fill)) as.integer(data$fill) else as.character(data$fill)
      data$mark <- match(key, sort(unique(key[has]), method = "radix"))
    }
    if (!is.null(data$id)) data <- seat_ids_setup(data, params)
    if (!is.null(data$marginal)) data$marginal <- check_marginal(data$marginal)
    ok <- !is.na(data$seats) & !is.na(data$fill)
    if (any(ok)) {
      # an animated chart counts the seats of each state apart
      panel <- panel_with_frame(data)
      check_seats_by_panel(data$seats[ok], panel[ok])
      if (is.null(data$id_pos)) inform_repeated_parties(data$fill[ok], panel[ok])
      if (!is.null(data$status)) status_fade(data$status[ok])
      if (identical(params$type, "benches")) {
        check_side(data$side[ok], data$fill[ok], panel[ok], "geom_parliament")
      }
      if (!is.null(params$ghost) && !identical(params$ghost, "none")) {
        check_seats_prev(data$seats_prev, panel, ok)
      }
    }
    data
  },

  compute_panel = function(data, scales, rows = NULL, type = "arc",
                           majority = FALSE, non_voting = 0, flip = FALSE,
                           ghost = "none", labels = "none", shapes = FALSE) {
    by_frame(data, function(d) {
      parliament_panel(d, rows, type, majority, non_voting, flip, ghost,
                       labels, shapes)
    })
  }
)

# The seats of one panel (or one state of an animated panel)
parliament_panel <- function(data, rows = NULL, type = "arc", majority = FALSE,
                             non_voting = 0, flip = FALSE, ghost = "none",
                             labels = "none", shapes = FALSE) {
  fill <- data$fill
  lev <- if (is.factor(fill)) levels(fill) else sort(unique(fill), method = "radix")
  idx <- match(as.character(fill), as.character(lev))
  # one dot per seat: the seat's slot comes from its block and its rank
  per_seat <- !is.null(data$id_pos)
  seat_order <- NULL
  if (per_seat) {
    rk <- if (is.null(data$rank)) seq_along(idx) else data$rank
    seat_order <- order(idx, rk, seq_along(idx), method = "radix")
    data$seats <- rep(1, nrow(data))
  }
  counts <- tapply(data$seats, factor(idx, levels = seq_along(lev)), sum)
  counts[is.na(counts)] <- 0
  counts <- round(as.numeric(counts))
  if (sum(counts) < 1) return(data.frame())
  # each party's first row gives its other aesthetics (side, status, ...)
  first <- match(seq_along(lev), idx)
  if (identical(type, "benches")) {
    side <- as.character(data$side)[first]
    lay <- benches_layout(counts, side, rows, flip)
    group <- lay$party
  } else {
    lay <- if (identical(type, "grid")) {
      grid_layout(sum(counts), rows, "geom_parliament")
    } else {
      seat_layout(sum(counts), rows, "geom_parliament")
    }
    group <- rep(seq_along(counts), times = counts)
  }
  # the block (party) of each slot; with `id`, the group is the seat's own key
  block <- group
  if (per_seat) group <- data$id_pos[seat_order]
  out_fill <- if (is.factor(fill)) {
    factor(lev[block], levels = levels(fill))
  } else {
    lev[block]
  }
  # `group` is the party's place among the parties (a stable key, so an
  # animation moves each party's seats, not row numbers)
  out <- data.frame(
    x = lay$x, y = lay$y, fill = out_fill, group = group, row = lay$row,
    seat = seq_along(group), radius = lay$dot,
    xmin = lay$x - lay$dot, xmax = lay$x + lay$dot,
    ymin = lay$y - lay$dot, ymax = lay$y + lay$dot,
    stringsAsFactors = FALSE
  )
  # room under the grid or the benches for the majority label, and at least
  # 5 columns of width, so the label is not cut in a narrow grid
  if (type %in% c("grid", "benches") && !isFALSE(majority)) {
    out$ymin <- min(out$y) - 1.5
    mid <- (min(out$x) + max(out$x)) / 2
    out$xmin <- pmin(out$xmin, mid - 2.5)
    out$xmax <- pmax(out$xmax, mid + 2.5)
  }
  # other mapped aesthetics (colour, alpha, ...) come from each party's first row
  extra <- setdiff(names(data), c("seats", "fill", "PANEL", "group", "x", "y",
                                  "seat", "id", "id_pos", "rank", "label", "mark"))
  for (col in extra) {
    # with `id`, each seat keeps the values of its own row
    out[[col]] <- if (per_seat) data[[col]][seat_order] else data[[col]][first[group]]
  }
  # the fade toward the paper, as a number, so it tweens in an animation
  if (!is.null(out$status)) out$fade <- status_fade(out$status)
  # the majority as numbers; the geom rounds them when it writes the label,
  # so the frames between two states of an animation show whole seats
  if (!isFALSE(majority)) {
    voting <- length(group) - non_voting
    out$total <- voting
    out$need <- if (voting >= 1) majority_seats(majority, voting) else NA_real_
    if (identical(type, "benches")) {
      out$government <- sum(counts[which(as.character(data$side)[first] ==
                                           "government")])
    }
  }
  if (shapes) {
    mark <- data$mark[first][block] - 1
    out$shape <- mark %% 5 + 1
    # hollow marks: the parties out of the cabinet instead of a fade, or else
    # the sixth to the tenth party
    hollow <- if (is.null(out$fade)) as.numeric(mark %/% 5 %% 2) else out$fade / status_amounts[["opposition"]]
    out$fade <- NULL
    out$marginal <- pmax(rlang::`%||%`(out$marginal, 0), hollow)
  }
  if (!identical(ghost, "none")) {
    out <- add_ghost_rows(out, data, idx, lev, first, max(lay$dot))
  }
  if (labels != "none") {
    # the name of each party: `aes(label = )` or the level of `fill`
    text <- as.character(if (is.null(data$label)) lev else data$label[first])
    out$block <- match(as.character(out$fill), as.character(lev))
    out$name <- text[out$block]
    # room for the names outside the seats
    if (type != "arc") {
      room <- names_room(out)
      out$ymax <- pmax(out$ymax, max(out$y) + room)
      out$ymin <- pmin(out$ymin, min(out$y) - if (isFALSE(majority)) room else room + 1.5)
    } else if (labels == "outside" || !is.null(out$ghost)) {
      r <- max(out$xmax, out$ymax, out$ghost_r1, na.rm = TRUE)
      out$xmin <- -r - 0.27
      out$xmax <- r + 0.27
      out$ymax <- r + 0.13
    }
    # and for the majority label, which then hangs under the half circle
    if (labels == "inside" && !isFALSE(majority)) out$ymin <- pmin(out$ymin, -0.17)
  }
  out
}

# The previous election as a ring outside the arc: one row per party (every
# level of `fill`, in seat order, so a party with seats before and none now
# keeps its wedge), with the wedge from angle `ghost_a0` to `ghost_a1`
# between radii `ghost_r0` and `ghost_r1`. A wedge's angle is the party's
# share of the previous total (its own total: the chamber may have changed
# size), laid out from the left end of the half circle as the seats are.
# The wedges compare the sizes of blocks; no wedge belongs to a seat. All
# columns are numbers, so the ring tweens in an animation; `group` is the
# party's place after the seats' groups, so it is stable too.
# The outer radius of the ghost ring, given the outer radius of the seats;
# the brackets of geom_parliament_bracket(ghost = ) start outside it
ghost_outer_radius <- function(outer, dot) outer + max(0.025, dot) + 0.06

add_ghost_rows <- function(out, data, idx, lev, first, dot) {
  prev <- data$seats_prev
  prev[is.na(prev)] <- 0
  prev <- tapply(prev, factor(idx, levels = seq_along(lev)), sum)
  prev[is.na(prev)] <- 0
  prev <- as.numeric(prev)
  span <- stack_spans(prev)
  a0 <- span_angle(span$start, sum(prev))
  a1 <- span_angle(span$end, sum(prev))
  outer <- max(sqrt(out$x^2 + out$y^2)) + dot
  r1 <- ghost_outer_radius(outer, dot)
  r0 <- r1 - 0.06
  mid <- (a0 + a1) / 2
  k <- seq_along(lev)
  fill <- out$fill
  ring <- data.frame(
    x = (r0 + r1) / 2 * cos(mid), y = (r0 + r1) / 2 * sin(mid),
    fill = if (is.factor(fill)) factor(lev, levels = levels(fill)) else lev,
    group = length(lev) + k, row = NA_real_, seat = NA_real_, radius = NA_real_,
    xmin = -r1, xmax = r1, ymin = 0, ymax = r1,
    stringsAsFactors = FALSE
  )
  extra <- setdiff(names(out), names(ring))
  for (col in extra) {
    ring[[col]] <- if (col %in% names(data)) data[[col]][first[k]] else out[[col]][1]
  }
  ring$fade <- NULL
  ring$ghost_a0 <- a0
  ring$ghost_a1 <- a1
  ring$ghost_r0 <- r0
  ring$ghost_r1 <- r1
  ring$ghost <- TRUE
  ring$name_seats <- prev
  out$name_seats <- NA_real_
  out$ghost <- FALSE
  out$ghost_a0 <- NA_real_
  out$ghost_a1 <- NA_real_
  out$ghost_r0 <- NA_real_
  out$ghost_r1 <- NA_real_
  if (!is.null(out$fade)) ring$fade <- 0
  ring <- ring[names(out)]
  rbind(out, ring)
}

# With a ghost ring, `seats_prev` must be mapped, with whole numbers of 0 or
# more (NA is a party with no seats before), and each panel needs a
# previous seat
check_seats_prev <- function(prev, panel, ok) {
  if (is.null(prev)) {
    cli::cli_abort(c(paste0("geom_parliament(): a `ghost` ring needs ",
                            "`seats_prev` mapped: the seats of each party at ",
                            "the previous election."),
                     i = "Map it with `aes(seats_prev = )`."),
                   class = "ggpolsci_error_ghost", call = NULL)
  }
  p <- prev[ok]
  bad <- !is.na(p) & (!is.finite(p) | p < 0 | abs(p - round(p)) > 1e-8)
  if (!is.numeric(p) || any(bad)) {
    cli::cli_abort(c(paste0("geom_parliament(): `seats_prev` must be whole ",
                            "numbers of 0 or more."),
                     i = "NA counts as a party with no seats before."),
                   class = "ggpolsci_error_ghost", call = NULL)
  }
  p[is.na(p)] <- 0
  totals <- tapply(p, droplevels(as.factor(panel[ok])), sum)
  if (any(totals < 1)) {
    cli::cli_abort(c(paste0("geom_parliament(): `seats_prev` has no seats in ",
                            "a panel, so there is no ring to draw."),
                     i = "Use `ghost = \"none\"` for a chart without a ring."),
                   class = "ggpolsci_error_ghost", call = NULL)
  }
  invisible(NULL)
}

# "none", "ring" or "ticks"; a ring or ticks only on the arc
check_ghost <- function(ghost, type, fn = "geom_parliament") {
  if (identical(ghost, c("none", "ring", "ticks"))) return("none")
  if (!(is.character(ghost) && length(ghost) == 1L && !is.na(ghost) &&
        ghost %in% c("none", "ring", "ticks"))) {
    msg <- paste0(fn, "(): `ghost` must be \"none\", \"ring\" or \"ticks\".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_ghost", call = NULL)
  }
  if (ghost != "none" && !identical(type, "arc")) {
    msg <- paste0(fn, "(): `ghost = \"", ghost, "\"` works only with ",
                  "`type = \"arc\"`.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_ghost", call = NULL)
  }
  ghost
}

# Text and logical parties become a factor whose levels are in the order the
# parties first appear in the data, so the seats and the legend both follow
# the data (and agree in every locale). A factor keeps its levels.
fill_in_data_order <- function(fill) {
  if (!(is.character(fill) || is.logical(fill))) return(fill)
  factor(fill, levels = unique(fill[!is.na(fill)]))
}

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
                   class = "ggpolsci_error_args", call = NULL)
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

# The theme's paper, for outlines and the band under the majority line: white
# when the paper is NA or fully transparent (as in theme_void())
paper_or_white <- function(paper) {
  if (length(paper) == 0) return("white")
  paper <- as.character(paper)
  none <- is.na(paper)
  none[!none] <- grDevices::col2rgb(paper[!none], alpha = TRUE)[4, ] == 0
  paper[none] <- "white"
  paper
}

draw_key_parliament <- function(data, params, size) {
  fill <- rlang::`%||%`(data$fill, "grey50")
  # keys are never faded; a key that does not stand out from the paper gets
  # the ink outline, as its seats do
  colour <- low_contrast_outline(fill, rlang::`%||%`(data$colour, "white"),
                                 paper_or_white(rlang::`%||%`(data$paper, "white")),
                                 rlang::`%||%`(data$ink, "black"))
  gp <- grid::gpar(col = colour,
                   fill = ggplot2::alpha(fill, rlang::`%||%`(data$alpha, NA)),
                   lwd = rlang::`%||%`(data$linewidth, 0.2) * ggplot2::.pt)
  # with `shapes`, a key is a plain square of the color: it cannot know the shape
  if (isTRUE(params$type %in% c("grid", "benches")) || isTRUE(params$shapes)) {
    return(grid::rectGrob(width = grid::unit(0.76, "snpc"),
                          height = grid::unit(0.76, "snpc"), gp = gp))
  }
  grid::circleGrob(r = grid::unit(0.38, "snpc"), gp = gp)
}

#' @noRd
GeomParliament <- ggplot2::ggproto("GeomParliament", ggplot2::Geom,
  required_aes = c("x", "y"),
  # the outline is the theme's paper, so neighboring dots stay apart, also
  # when two parties have like colors or turn the same gray. `ink` and
  # `paper` color the majority line (ink dashes on a paper band) and `ink`
  # its label; `size` and `family` are the label's text size (a little
  # smaller than the theme's text) and font
  default_aes = ggplot2::aes(fill = "grey50",
                             colour = ggplot2::from_theme(paper_or_white(paper)),
                             alpha = NA, linewidth = 0.2,
                             size = ggplot2::from_theme(0.8 * fontsize),
                             family = ggplot2::from_theme(family),
                             ink = ggplot2::from_theme(ink),
                             paper = ggplot2::from_theme(paper_or_white(paper))),
  draw_key = draw_key_parliament,

  draw_panel = function(data, panel_params, coord, majority = FALSE,
                        type = "arc", majority_label = NULL, non_voting = 0,
                        flip = FALSE, ghost = "none",
                        majority_style = "ticks", labels = "none",
                        shapes = FALSE) {
    if (!isTRUE(coord$is_linear())) {
      cli::cli_abort(paste0("geom_parliament(): needs a Cartesian coord, ",
                            "such as coord_cartesian() or coord_fixed()."),
                     class = "ggpolsci_error_args", call = NULL)
    }
    if (inherits(coord, "CoordFlip")) {
      cli::cli_abort(paste0("geom_parliament(): does not work with ",
                            "coord_flip(). Use coord_cartesian() or ",
                            "coord_fixed()."), class = "ggpolsci_error_args", call = NULL)
    }
    if (nrow(data) == 0) return(grid::nullGrob())
    # the ghost ring has rows of its own, one per party, drawn under the seats
    ring <- NULL
    if (!is.null(data$ghost)) {
      is_ring <- data$ghost %in% TRUE
      ring <- data[is_ring, , drop = FALSE]
      data <- data[!is_ring, , drop = FALSE]
      if (nrow(data) == 0) return(grid::nullGrob())
    }
    ring_grob <- ghost_grob(ring, panel_params, coord, ghost)
    xr <- panel_params$x.range
    yr <- panel_params$y.range
    pos <- coord$transform(data, panel_params)
    # radius in units of the panel's data ranges, so dots stay round
    vp <- grid::viewport(xscale = c(0, diff(xr)), yscale = c(0, diff(yr)))
    # parties out of the cabinet fade toward the paper; fills that do not
    # stand out from the paper get an ink outline
    look <- seat_draw_colors(data)
    lwd <- data$linewidth
    if (!is.null(look$marginal)) {
      # a ring: the fill goes to the paper and the outline to the seat's color
      mg <- look$marginal
      mg[is.na(mg)] <- 0
      solid <- look$fill
      look$fill <- mix_to_paper(solid, mg, data$paper)
      # the ring's edge is the seat's color, or the ink where that color is
      # too close to the paper to show (a pale party on white)
      edge <- solid
      pale <- !is.na(solid) &
        contrast_ratio(solid, paper_or_white(data$paper)) < 1.5
      if (any(pale)) edge[pale] <- rep_len(as.character(data$ink), length(edge))[pale]
      look$colour <- mix_to_paper(look$colour, mg, edge)
      lwd <- lwd + 0.4 * mg
    }
    gp <- grid::gpar(fill = ggplot2::alpha(look$fill, data$alpha),
                     col = look$colour, lwd = lwd * ggplot2::.pt)
    dots <- if (!is.null(data$shape)) {
      seat_marks_grob(data, panel_params, coord, vp, gp)
    } else if (type %in% c("grid", "benches")) {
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
    out <- if (isFALSE(majority)) {
      dots
    } else {
      grid::grobTree(dots, majority_grob(data, panel_params, coord, majority,
                                         type, majority_label, non_voting,
                                         majority_style, labels = labels))
    }
    if (labels != "none") {
      out <- grid::grobTree(out, party_names_grob(data, ring, panel_params, coord, type, labels))
    }
    # the ring goes under the seats; without one the grobs are as before
    if (inherits(ring_grob, "null")) return(out)
    grid::grobTree(ring_grob, out)
  }
)

# Per-seat mode (`aes(id = )`): one row is one seat. Returns the data with
# `id_pos`, the place of each id among all the ids of the layer (a seat
# missing from one state of an animation does not shift the others), and
# `seats` of 1. Errors: a repeated id in a panel or state, seats that are not
# 1, a `rank` that is not a number, another type than "arc" or "grid", and
# different numbers of seats in the states of an animation.
seat_ids_setup <- function(data, params) {
  fail <- function(msg, ...) {
    cli::cli_abort(c(paste0("geom_parliament(): ", msg), ...),
                   class = "ggpolsci_error_ids", call = NULL)
  }
  if (identical(params$type, "benches")) {
    fail("`id` works with `type = \"arc\"` and `\"grid\"`, not `\"benches\"`.")
  }
  if (!is.null(params$ghost) && !identical(params$ghost, "none")) {
    fail("a `ghost` ring is not supported with `id` yet.",
         i = "Use per-party rows (`seats` and `seats_prev`) for a ghost ring.")
  }
  if (anyNA(data[["id"]])) fail("`id` has missing values.", i = "Every seat needs a key.")
  # `[[` and not `$`: `data$seats` would partly match `seats_prev`
  s <- data[["seats"]]
  if (!is.null(s) && !all(is.na(s) | s == 1)) {
    fail("with `id`, each row is one seat, so `seats` must be 1 (or left out).")
  }
  data$seats <- rep(1, nrow(data))
  if (!is.null(data[["rank"]]) && (!is.numeric(data[["rank"]]) || anyNA(data[["rank"]]))) {
    fail("`rank` must be numbers with none missing.")
  }
  panel <- panel_with_frame(data)
  key <- paste(as.integer(panel), as.character(data[["id"]]), sep = "\n")
  if (anyDuplicated(key)) {
    who <- unique(as.character(data$id)[duplicated(key)])
    fail(paste0("`id` must be one row per seat in each panel and state; ",
                paste(utils::head(who, 3), collapse = ", "), " is repeated."))
  }
  marker <- frame_marker(data$group)
  if (length(marker) > 0 && any(marker != "")) {
    totals <- tapply(rep(1, nrow(data)), list(as.integer(data$PANEL), marker), sum)
    same <- apply(totals, 1, function(v) length(unique(v[!is.na(v)])) <= 1)
    if (!all(same)) {
      fail("each state of an animation must have the same seats.",
           i = "A seat that is vacant in a state needs a row, with a level such as \"Vacant\" as its party.")
    }
  }
  ids <- unique(as.character(data$id))
  data$id_pos <- match(as.character(data$id), ids)
  data
}

# `marginal` as numbers from 0 to 1 (TRUE is 1); anything else is an error
check_marginal <- function(x) {
  v <- if (is.logical(x)) as.numeric(x) else x
  if (!is.numeric(v) || anyNA(v) || any(v < 0 | v > 1)) {
    cli::cli_abort(c("geom_parliament(): `marginal` must be TRUE or FALSE, or numbers from 0 to 1.",
                     i = "0 is a solid dot and 1 a ring. Missing values are not allowed."),
                   class = "ggpolsci_error_marginal", call = NULL)
  }
  as.numeric(v)
}

# The ghost ring: with "ring", one wedge per party with previous seats, in
# its color mixed 0.65 of the way toward the paper (outlined like the
# seats); with "ticks", only short ink ticks at the boundaries between the
# previous parties, for small print
ghost_grob <- function(ring, panel_params, coord, ghost) {
  if (is.null(ring) || nrow(ring) == 0 || identical(ghost, "none")) {
    return(grid::nullGrob())
  }
  ring <- ring[order(-ring$ghost_a0, -ring$ghost_a1), , drop = FALSE]
  has <- (ring$ghost_a0 - ring$ghost_a1) > 1e-9
  ring <- ring[has, , drop = FALSE]
  if (nrow(ring) == 0) return(grid::nullGrob())
  if (identical(ghost, "ticks")) {
    at <- ring$ghost_a1[ring$ghost_a1 > 1e-9]
    if (length(at) == 0) return(grid::nullGrob())
    r0 <- ring$ghost_r0[1]
    r1 <- ring$ghost_r1[1]
    ends <- coord$transform(data.frame(x = c(r0 * cos(at), r1 * cos(at)),
                                       y = c(r0 * sin(at), r1 * sin(at))),
                            panel_params)
    n <- length(at)
    seg <- grid::segmentsGrob(ends$x[seq_len(n)], ends$y[seq_len(n)],
                              ends$x[n + seq_len(n)], ends$y[n + seq_len(n)],
                              default.units = "npc",
                              gp = grid::gpar(col = rlang::`%||%`(ring$ink[1], "black"),
                                              lwd = 1, lineend = "butt"))
    return(grid::gTree(children = grid::gList(seg), cl = "ggpolsci_ghost_ticks"))
  }
  pts <- lapply(seq_len(nrow(ring)), function(i) {
    arc_polygon(ring$ghost_r0[i], ring$ghost_r1[i], ring$ghost_a0[i],
                ring$ghost_a1[i])
  })
  n_pts <- vapply(pts, nrow, 0L)
  pts <- coord$transform(do.call(rbind, pts), panel_params)
  ring$fade <- 0.65
  look <- seat_draw_colors(ring)
  # a wedge too pale to show gets a gray outline
  paper <- paper_or_white(rlang::`%||%`(ring$paper, "white"))
  pale <- !is.na(look$fill) & !is.na(look$colour) & contrast_ratio(look$fill, paper) < 1.5
  look$colour[pale] <- mix_to_paper(rlang::`%||%`(ring$ink, "black"), 0.65, paper)[pale]
  poly <- grid::polygonGrob(
    pts$x, pts$y, id = rep(seq_len(nrow(ring)), times = n_pts),
    default.units = "npc",
    gp = grid::gpar(fill = ggplot2::alpha(look$fill, ring$alpha),
                    col = look$colour, lwd = ring$linewidth * ggplot2::.pt,
                    linejoin = "mitre")
  )
  grid::gTree(children = grid::gList(poly), cl = "ggpolsci_ghost_ring")
}

# Seats needed: more than half for TRUE, at least that share for a share
# below 1, or the number itself
majority_seats <- function(majority, total) {
  if (isTRUE(majority)) return(floor(total / 2) + 1)
  if (majority < 1) return(max(1, ceiling(majority * total - 1e-9)))
  round(majority)
}

# Seats that vote: the seats less `non_voting`, which must leave at least one
voting_seats <- function(total, non_voting, fn, unit = "panel") {
  voting <- total - non_voting
  if (any(voting < 1)) {
    msg <- paste0(fn, "(): `non_voting` is ", non_voting, ", which leaves no ",
                  "voting seats in a ", unit, " of ", min(total), " seats.")
    cli::cli_abort(c("{msg}", i = "`non_voting` is a number of seats."),
                   class = "ggpolsci_error_non_voting", call = NULL)
  }
  voting
}

# Where the majority line goes in one panel: the seat that reaches the
# majority, counted in seat order from the left end of the arc, the line's
# angle and its inner and outer ends (in data units from the center). The
# grid uses only `need`, `total`, `at` and `label`; it ignores `angle`,
# `inner` and `outer`, which are for the half circle. `total` is the voting
# seats: all seats less `non_voting`.
majority_spec <- function(data, majority, fn = "geom_parliament",
                          majority_label = NULL, non_voting = 0) {
  seats <- round(max(data$seat))
  total <- voting_seats(seats, non_voting, fn)
  need <- majority_seats(majority, total)
  if (need > total) {
    msg <- paste0(fn, "(): `majority` is ", need, " seats, more ",
                  "than the ", total, if (non_voting > 0) " voting", " seats ",
                  "in a panel.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  # between two states of an animation the seat numbers are tweened: the
  # count of seats is rounded above, so the label shows whole seats, and the
  # line goes through the seat nearest the need
  at <- which.min(abs(data$seat - need))
  dist <- sqrt(data$x^2 + data$y^2)
  dot <- max(data$radius)
  list(need = need, total = total, at = at,
       angle = atan2(data$y[at], data$x[at]),
       inner = max(0, min(dist, 0.4) - dot), outer = max(dist) + dot,
       label = majority_text(need, total, majority, majority_label, non_voting,
                             fn))
}

# The label text, one per need. By default "Majority: 316 of 630" for
# `majority = TRUE` and "Threshold: ..." for any other value, so that 2/3 is
# not read as a simple majority; with non-voting seats, "Majority: 320 of 639
# voting seats". `label` may be a template with {need} and {total}, a
# function of need and total, or FALSE for no label (NULL is returned). The
# arc, the grid and the seat bar share this rule.
majority_text <- function(need, total, majority, label = NULL, non_voting = 0,
                          fn = "geom_parliament") {
  if (isFALSE(label)) return(NULL)
  if (is.null(label)) {
    word <- if (!isTRUE(majority)) "Threshold" else "Majority"
    return(paste0(word, ": ", need, " of ", total,
                  if (non_voting > 0) " voting seats" else ""))
  }
  if (is.character(label)) {
    out <- vapply(seq_along(need), function(i) {
      txt <- gsub("{need}", need[i], label, fixed = TRUE)
      gsub("{total}", total[i], txt, fixed = TRUE)
    }, character(1))
    return(out)
  }
  vapply(seq_along(need), function(i) {
    txt <- label(need[i], total[i])
    if (!(is.character(txt) && length(txt) == 1L && !is.na(txt))) {
      msg <- paste0(fn, "(): the `majority_label` function must return one ",
                    "string.")
      cli::cli_abort(c("{msg}", i = paste0("It is called with the seats ",
                                            "needed and the total.")),
                     class = "ggpolsci_error_majority_label", call = NULL)
    }
    txt
  }, character(1))
}

# A dashed line through the seat that reaches the majority, and a label such
# as "Majority: 326 of 650" at the bottom of the half circle
majority_grob <- function(data, panel_params, coord, majority, type = "arc",
                          majority_label = NULL, non_voting = 0,
                          majority_style = "ticks", labels = "none") {
  m <- majority_spec(data, majority, majority_label = majority_label,
                     non_voting = non_voting)
  if (identical(type, "benches")) {
    return(benches_majority_grob(data, panel_params, coord, m, majority,
                                 majority_label, labels))
  }
  if (identical(type, "grid")) {
    return(grid_majority_grob(data, panel_params, coord, m, labels))
  }
  dist <- sqrt(data$x^2 + data$y^2)
  dot <- max(data$radius)
  rin <- min(dist) - dot
  rout <- max(dist) + dot
  b <- arc_majority_bounds(data, m$need)
  # the label sits in the empty middle; the room is the inner row's width
  base <- min(data$y) - dot
  side <- 0.75 * rin
  label_x <- 0
  if (is.null(b)) {
    # no row is split (every seat is needed): the old line through the seat
    ends <- coord$transform(data.frame(x = c(m$inner, m$outer) * cos(m$angle),
                                       y = c(m$inner, m$outer) * sin(m$angle)),
                            panel_params)
    line <- majority_line(ends$x, ends$y, data[m$at, ], segments = TRUE)
  } else if (identical(majority_style, "line")) {
    # a dashed line through the gaps between seat `need` and the next one,
    # row by row, from inside the inner row to outside the outer row
    pts <- coord$transform(arc_majority_steps(b, rin, rout), panel_params)
    line <- majority_line(pts$x, pts$y, data[m$at, ])
  } else {
    # two ticks, outside the outer row and inside the inner row, at the gap
    # between seat `need` and the next one; the label hangs under the inner one
    ai <- b$a[1]
    ao <- b$a[nrow(b)]
    tick <- 0.08
    r0 <- c(max(rin - 0.01 - tick, 0.02), rout + 0.005)
    r1 <- c(rin - 0.01, rout + 0.005 + 0.6 * tick)
    ang <- c(ai, ao)
    p0 <- coord$transform(data.frame(x = r0 * cos(ang), y = r0 * sin(ang)),
                          panel_params)
    p1 <- coord$transform(data.frame(x = r1 * cos(ang), y = r1 * sin(ang)),
                          panel_params)
    # only the tick on the side without names
    if (labels != "none") {
      i <- if (labels == "inside") 2 else 1
      p0 <- p0[i, ]
      p1 <- p1[i, ]
    }
    line <- majority_ticks(p0$x, p0$y, p1$x, p1$y, data[m$at, ])
    under <- max(r0[1] - 0.04, 0)
    base <- under * sin(ai)
    label_x <- max(min(under * cos(ai), side), -side)
  }
  if (is.null(m$label)) return(line)
  # names inside the inner row take the middle, so the label goes under it
  if (labels == "inside") {
    spot <- coord$transform(data.frame(x = 0, y = -dot - 0.05), panel_params)
    return(grid::grobTree(line, majority_label_grob(m$label, spot$x, spot$y, room = 0.98,
                                                    style = data[m$at, ], vjust = 1)))
  }
  spot <- coord$transform(data.frame(x = c(label_x, -side, side), y = base),
                          panel_params)
  # under the inner tick the label hangs down from the tick's end
  hang <- if (!is.null(b) && identical(majority_style, "ticks")) 1 else NULL
  label <- majority_label_grob(m$label, spot$x[1], spot$y[1],
                               room = abs(spot$x[3] - spot$x[2]),
                               style = data[m$at, ], vjust = hang)
  grid::grobTree(line, label)
}

# The path of the dashed line between the seats, in data units: in each row a
# stroke along the row's gap angle, and between rows a step along the empty
# ring halfway between them, so it never crosses a seat. `b` is from
# arc_majority_bounds(); `rin` and `rout` are the inner and outer edges.
arc_majority_steps <- function(b, rin, rout) {
  n <- nrow(b)
  mids <- if (n > 1) (b$r[-1] + b$r[-n]) / 2 else numeric()
  lo <- c(rin, mids)
  hi <- c(mids, rout)
  pts <- list()
  for (k in seq_len(n)) {
    pts[[length(pts) + 1]] <- data.frame(r = c(lo[k], hi[k]), a = b$a[k])
    if (k < n) {
      a <- seq(b$a[k], b$a[k + 1], length.out = 8)
      pts[[length(pts) + 1]] <- data.frame(r = hi[k], a = a)
    }
  }
  p <- do.call(rbind, pts)
  data.frame(x = p$r * cos(p$a), y = p$r * sin(p$a))
}

# Rows of an arc where seat `need` and the next one sit side by side: each
# row's radius `r` and the angle `a` halfway between the last seat counted
# and the first one not counted, inner row first. NULL if no row is split.
arc_majority_bounds <- function(data, need) {
  dist <- round(sqrt(data$x^2 + data$y^2), 6)
  ang <- atan2(data$y, data$x)
  rows <- sort(unique(dist))
  out <- lapply(rows, function(r) {
    i <- dist == r
    left <- ang[i & data$seat <= need]
    right <- ang[i & data$seat > need]
    if (!length(left) || !length(right)) return(NULL)
    data.frame(r = r, a = (min(left) + max(right)) / 2)
  })
  out <- do.call(rbind, out)
  if (is.null(out) || !nrow(out)) NULL else out
}

# Majority ticks: solid ink strokes on a wider paper band, from (x0, y0) to
# (x1, y1). Classed like the line, so themes and tests find both.
majority_ticks <- function(x0, y0, x1, y1, style) {
  ink <- rlang::`%||%`(style$ink[1], "black")
  paper <- paper_or_white(rlang::`%||%`(style$paper[1], "white"))
  band <- grid::segmentsGrob(x0, y0, x1, y1,
                             gp = grid::gpar(col = paper, lwd = 3.5, lineend = "butt"))
  tick <- grid::segmentsGrob(x0, y0, x1, y1,
                             gp = grid::gpar(col = ink, lty = 1, lwd = 1.8, lineend = "butt"))
  grid::gTree(children = grid::gList(band, tick),
              cl = c("ggpolsci_majority_ticks", "ggpolsci_majority_line"))
}

# The two-tone majority line of every chart: ink dashes over a band of the
# paper, so it shows on dark and light colors alike. `style` is one row of
# layer data, with `ink` and `paper`. Returns a gTree of the band and the
# dashes.
majority_line <- function(x, y, style, segments = FALSE, x1 = NULL, y1 = NULL) {
  ink <- rlang::`%||%`(style$ink[1], "black")
  paper <- paper_or_white(rlang::`%||%`(style$paper[1], "white"))
  # on a bar the band is as thin as the line: a wide one would read as a gap
  # and cut the segment under it in two
  band_gp <- grid::gpar(col = paper, lwd = if (segments) 1.2 else 3.5, lineend = "butt")
  dash_gp <- grid::gpar(col = ink, lty = 2, lwd = 1.2, lineend = "butt")
  if (segments) {
    if (is.null(x1)) {
      x1 <- x[2]
      y1 <- y[2]
      x <- x[1]
      y <- y[1]
    }
    band <- grid::segmentsGrob(x, y, x1, y1, gp = band_gp)
    dash <- grid::segmentsGrob(x, y, x1, y1, gp = dash_gp)
  } else {
    band <- grid::polylineGrob(x, y, gp = band_gp)
    dash <- grid::polylineGrob(x, y, gp = dash_gp)
  }
  grid::gTree(children = grid::gList(band, dash), cl = "ggpolsci_majority_line")
}

# The label of the arc and the grid: drawn on one line, or on two when one
# line is wider than the room (see makeContent below). `style` gives the ink,
# the font family and the text size (in mm, as in geom_text()). `down` moves it
# down by that many lines, to clear party names in the same place.
majority_label_grob <- function(text, x, y, room, style, vjust = NULL, down = 0) {
  family <- rlang::`%||%`(style$family[1], "")
  grid::gTree(
    text = text, x = x, y = y, room = room, vjust = vjust, down = down,
    col = rlang::`%||%`(style$ink[1], "black"),
    paper = paper_or_white(rlang::`%||%`(style$paper[1], "white")),
    family = if (is.na(family)) "" else family,
    fontsize = style$size[1] * ggplot2::.pt, cl = "ggpolsci_majority_label"
  )
}

# The majority line and label on a grid: a stepped dashed line between the seat
# that reaches the majority and the next one, and the label centered under the
# grid. The number of rows is the top y (seat 1 is in the top row).
grid_majority_grob <- function(data, panel_params, coord, m, labels = "none") {
  path <- grid_majority_path(max(data$seat), max(data$y), m$need)
  pts <- coord$transform(path, panel_params)
  line <- majority_line(pts$x, pts$y, data[m$at, ])
  if (is.null(m$label)) return(line)
  spot <- coord$transform(data.frame(x = (min(data$x) + max(data$x)) / 2,
                                     y = min(data$y) - 0.7), panel_params)
  # on two lines when one line is wider than the panel
  label <- majority_label_grob(m$label, spot$x, spot$y, room = 0.98,
                               style = data[m$at, ], vjust = 1,
                               down = if (labels == "none") 0 else 1.9)
  grid::grobTree(line, label)
}

# The benches have no majority line: a label under them, such as
# "Government 411, majority of 183", says it
benches_majority_grob <- function(data, panel_params, coord, m, majority,
                                  majority_label, labels = "none") {
  gov <- if (is.numeric(data$government)) round(data$government[1]) else 0
  text <- side_majority_text(gov, m$need, m$total, majority, majority_label,
                             style = "benches")
  if (is.null(text)) return(grid::nullGrob())
  spot <- coord$transform(data.frame(x = (min(data$x) + max(data$x)) / 2,
                                     y = min(data$y) - 0.7), panel_params)
  majority_label_grob(text, spot$x, spot$y, room = 0.98, style = data[m$at, ],
                      vjust = 1, down = if (labels == "none") 0 else 1.9)
}

# The label of the benches and of the tug-of-war bar, from the government's
# seats, the seats needed and the voting seats. By default, for the benches,
# "Government 411, majority of 183" (the government's seats less all the
# other voting seats) or "Government 300, 20 short of a majority"; for the
# bar, "Majority +85" or "20 short". A threshold (`majority` a number)
# reads "Government 420, threshold 434: 14 short" and "Threshold +6". A
# template may hold {need}, {total}, {government} and {over} (seats over
# the need, below 0 when short); a function gets need and total.
side_majority_text <- function(gov, need, total, majority, label = NULL,
                               style = c("benches", "tug"),
                               fn = "geom_parliament") {
  style <- match.arg(style)
  if (isFALSE(label)) return(NULL)
  over <- gov - need
  if (is.null(label)) {
    simple <- isTRUE(majority)
    if (style == "benches") {
      head <- paste0("Government ", gov, ", ")
      if (simple) {
        return(ifelse(over >= 0, paste0(head, "majority of ", 2 * gov - total),
                      paste0(head, -over, " short of a majority")))
      }
      return(ifelse(over >= 0, paste0(head, "threshold ", need, ": ", over, " over"),
                    paste0(head, "threshold ", need, ": ", -over, " short")))
    }
    word <- if (simple) "Majority" else "Threshold"
    return(ifelse(over >= 0, paste0(word, " +", over), paste0(-over, " short")))
  }
  txt <- majority_text(need, total, majority, label, fn = fn)
  if (is.character(label)) {
    txt <- vapply(seq_along(txt), function(i) {
      t <- gsub("{government}", gov[i], txt[i], fixed = TRUE)
      gsub("{over}", over[i], t, fixed = TRUE)
    }, character(1))
  }
  txt
}

# Draw the label on one line, or on two ("Majority:" above "326 of 650") when
# one line is wider than the room: the middle of the half circle, or the
# width of the panel under a grid. `vjust` is 0 (above y) unless given.
#' @exportS3Method grid::makeContent
makeContent.ggpolsci_majority_label <- function(x) {
  gp <- grid::gpar(col = rlang::`%||%`(x$col, "black"), fontsize = x$fontsize,
                   fontfamily = rlang::`%||%`(x$family, ""))
  wide <- grid::convertWidth(grid::grobWidth(grid::textGrob(x$text, gp = gp)),
                             "inches", valueOnly = TRUE)
  room <- grid::convertWidth(grid::unit(x$room, "npc"), "inches",
                             valueOnly = TRUE)
  text <- if (wide <= room) x$text else sub(": ", ":\n", x$text, fixed = TRUE)
  vjust <- if (is.null(x$vjust)) 0 else x$vjust
  ypos <- grid::unit(x$y, "npc") - grid::unit(rlang::`%||%`(x$down, 0) * x$fontsize, "pt")
  kids <- list()
  if (vjust == 1) {
    # a label under a grid hangs from its anchor; when the room under the
    # seats is smaller than the text (a small or wide figure, theme_void()),
    # it moves up until it is whole inside the panel, on a band of the paper
    tg <- grid::textGrob(text, gp = gp)
    high <- grid::convertHeight(grid::grobHeight(tg), "inches", valueOnly = TRUE)
    wide <- grid::convertWidth(grid::grobWidth(tg), "inches", valueOnly = TRUE)
    y_in <- grid::convertHeight(ypos, "inches", valueOnly = TRUE)
    pad <- 0.03
    if (y_in - high < pad) {
      y_in <- high + pad
      ypos <- grid::unit(y_in, "inches")
      kids[[1]] <- grid::rectGrob(
        x = grid::unit(x$x, "npc"), y = ypos + grid::unit(pad / 2, "inches"),
        width = grid::unit(wide + 2 * pad, "inches"),
        height = grid::unit(high + pad, "inches"), just = c("centre", "top"),
        gp = grid::gpar(col = NA, fill = rlang::`%||%`(x$paper, "white")))
    }
  }
  kids[[length(kids) + 1L]] <- grid::textGrob(
    text, x = grid::unit(x$x, "npc"), y = ypos, hjust = 0.5, vjust = vjust, gp = gp)
  grid::setChildren(x, do.call(grid::gList, kids))
}

#' Seat charts: one mark per seat on a half circle or a grid
#'
#' A ggplot2 layer that draws one dot for each seat of a parliament, on rows of
#' a half circle, or one square per seat in a grid (`type = "grid"`). Map
#' `seats` to the number of seats and `fill` to the party;
#' both are required. Map `status` to fade the parties out of the cabinet
#' (see the section "Government status"), and `side` to place the parties on
#' Westminster benches (`type = "benches"`; see the section "Benches").
#' Rows with a missing party or missing seats are dropped
#' with ggplot2's "Removed n rows" warning. `stat_parliament()` computes the
#' seat positions (`x`, `y`, `seat`, `row` and the dot `radius`) for another
#' geom, such as `geom = "point"` or `geom = "text"`.
#'
#' @section Seat order:
#' Parties are seated from left to right in the order of the levels of the
#' `fill` column. A text column keeps the order in which the parties first
#' appear in the data, and the legend follows the same order as the seats. To
#' seat parties by ideology, make the party column with [party_factor()], as in
#' the example below. `scale_fill_party(order = "left_right")` sorts only the
#' legend, not the seats. The colors and the legend come from the usual fill
#' scale, for example [scale_fill_party()].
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
#' @section One dot per seat:
#' Map `id` and each row is one seat (`seats` is 1, or left out). `id` is a
#' key that never changes, such as a constituency code, and it becomes the
#' `group` of the seat, so a seat keeps its identity from one panel or one
#' state of an animation to the next (the key is the position of the id among
#' all the ids of the layer, so a seat absent from one state does not shift
#' the others). Other mapped aesthetics come from the seat's own row, not from
#' the party's first row. A repeated `id` in a panel or state, `seats` other
#' than 1, `type = "benches"`, a `ghost` ring (not supported with `id` yet:
#' use per-party rows with `seats` and `seats_prev` for a ghost ring), and
#' states with different numbers of seats are
#' errors of class `ggpolsci_error_ids`; a seat that is vacant in one state
#' needs a row of its own, with a level such as "Vacant".
#'
#' Seats go to parties in the order of the levels of `fill`. Inside a party,
#' `rank` (numbers, lowest first; by default the order of the rows) orders the
#' seats, and seat k of the chamber takes slot k of [parliament_layout()]. A
#' useful rank puts the closest seats of each party at the edge toward the
#' party they would lose to, so seats that flip move a short way: for example
#' `ifelse(party_on_the_left, -margin, margin)`.
#'
#' `marginal` (numbers from 0 to 1, or `TRUE` and `FALSE`) draws a seat as a
#' ring: 0 is solid, 1 a ring with the fill mixed to the paper and the
#' outline in the seat's color (the ink, where that color is too pale to show
#' against the paper). The shape carries the information, so the
#' chart reads in grayscale. It is a number so that it tweens in an animation.
#' You choose the cut, for example `marginal = margin < 5`; label the unit of
#' the margin (points of the valid votes, not votes). Seats are laid out by
#' party block, not by place, and a swing is a what-if, not a forecast: say so
#' on the chart. See [seats_at_swing()] with `by = "district"` for the winner
#' of each seat at a swing, and the article "A living parliament".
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
#' seats are dropped without one (they keep their wedge in a ghost ring; see
#' the section "Ghost parliament"). Vote shares given by mistake (fractions) are
#' an error, and so are more `rows` than a panel has seats.
#'
#' Other mapped aesthetics, such as `colour`, `alpha` or `linewidth`, are
#' taken from each party's first row in the panel.
#'
#' @section Majority line:
#' `majority = TRUE` marks where a majority is reached. A majority is more
#' than half of the seats: `floor(seats / 2) + 1`, so 326 of 650. Count that
#' many seats in seat order, from the left end of the arc. On the half
#' circle, `majority_style = "ticks"` (the default) draws two short ticks at
#' the gap after the last of them, one outside the outer row and one inside
#' the inner row, with a label such as "Majority: 326 of 650" under the inner
#' tick; nothing is drawn over the seats. `majority_style = "line"` draws a
#' dashed line that runs through the gaps between seats across all the rows,
#' with the label at the bottom of the half circle. Seats are
#' ordered by angle, so the mark is at the middle when a middle seat reaches
#' the majority, and just right of it otherwise. Seats at the same angle count
#' from the inner row out, so the label tells you how far to count: parties
#' seated together from the left edge have a majority when they hold at least
#' that many seats.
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
#' `non_voting` takes seats that do not vote, such as a Speaker or members who
#' do not take their seats, out of the count before the majority is worked
#' out. In the House of Commons, 650 seats less the Speaker, the three deputy
#' speakers and Sinn Fein's 7 members who do not take their seats is
#' `non_voting = 11`: a majority is more than half of the 639 voting seats, and
#' the label reads "Majority: 320 of 639 voting seats" (a threshold reads
#' "Threshold: ... voting seats"). The line still counts seats from the left
#' end, so seat the non-voting members at the right end, for example as the last
#' level of `fill`. The deputy speakers belong to a party's row, so they cannot
#' sit at the right end: the line can then be off by up to their number of
#' seats.
#'
#' `majority_label` changes the label. A text with `{need}` and `{total}` has
#' them replaced by the numbers (`total` is the voting seats), for example
#' `majority_label = "{need} seats for a majority"`. A function gets the two
#' numbers and returns one string. `FALSE` draws the line with no label.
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
#' @section Government status:
#' Map `status` to show who governs: `TRUE` for parties in the cabinet and
#' `FALSE` for the rest, or a factor (or text) with the values `"cabinet"`,
#' `"support"` (such as confidence-and-supply partners) and `"opposition"`.
#' Cabinet seats keep the party color. Support seats are mixed 0.35 of the
#' way toward the theme's paper, and opposition seats 0.65 of the way, so
#' they still show their party but step back. Mixing (not transparency)
#' prints the same on screen, in a PDF and on paper. Every party needs a
#' status: `NA` or another value is an error of class
#' `ggpolsci_error_status`. The legend keys are not faded, so the legend
#' still names the parties in their own colors.
#'
#' The readability check of [scale_fill_party()] looks at the party colors,
#' not at the faded ones: faded seats are meant to be paler, and the check
#' does not flag them.
#'
#' @section Benches:
#' `type = "benches"` draws the chamber in the Westminster style: the
#' Speaker at the left end, the government and the opposition on two long
#' benches facing each other across an aisle, and the cross benches at the
#' far end, facing the Speaker. Map `side` to `"government"`,
#' `"opposition"`, `"cross"` or `"speaker"` for every party. Nothing is
#' guessed: without `side`, or with a missing or other value, or with two
#' sides for one party, the layer stops with an error of class
#' `ggpolsci_error_side`.
#'
#' * The two long benches have the same length. Their depth is set by their
#'   seats: `rows` is the depth of the larger side (by default about the
#'   square root of a quarter of its seats), and the smaller side is only as
#'   deep as its seats need.
#' * The government sits on the Speaker's right. The Speaker faces down the
#'   chamber, toward the right of the chart, so the government is below the
#'   aisle; `flip = TRUE` puts it above.
#' * The parties of a side sit together, in the order of the levels of
#'   `fill`, and fill their bench column by column from the Speaker's end,
#'   each column from the aisle out.
#' * The seats are squares, as in the grid, and so are the legend keys.
#' * With `majority`, there is no line: a label under the benches says, for
#'   example, "Government 411, majority of 183". The majority is the
#'   government's seats less all the other voting seats (`non_voting` seats
#'   do not count): twice its seats minus the voting seats, so it is not its
#'   seats minus the whole opposition when some members do not vote; when the government is short, the label reads, for
#'   example, "Government 300, 20 short of a majority". A threshold reads
#'   "Government 420, threshold 434: 14 short". A `majority_label` template
#'   may also hold `{government}` (the government's seats) and `{over}` (its
#'   seats over the need, below 0 when short).
#' * Seats with `side = "speaker"` are counted like any other seat. To take
#'   them out of the majority, count them in `non_voting`.
#'
#' What this does not show: how members vote. The benches show where the
#' parties sit, as given in `side`; they say nothing about rebels, free
#' votes or parties that vote with the other side.
#'
#' @section Ghost parliament:
#' `ghost = "ring"` adds the previous election as a thin ring outside the
#' half circle. Map `seats_prev` to each party's seats at the previous
#' election. The ring has one wedge per party, in the same party order as
#' the seats, and each wedge's angle is the party's share of the previous
#' total: the ring compares the sizes of blocks, so it stays right when the
#' chamber changed size (the Bundestag had 736 seats after 2021 and 630
#' after 2025). The wedges are the party colors mixed 0.65 of the way
#' toward the theme's paper, outlined like the seats.
#'
#' * No wedge belongs to a seat: the seat in a given place now is not the
#'   seat that was in that place before, so do not read a dot against the
#'   ring beside it.
#' * A party with seats before and none now keeps its wedge: keep its row
#'   in the data with `seats = 0`. `seats_prev` of `NA` counts as no seats
#'   before (a new party). Seats of repeated rows are added up.
#' * `ghost = "ticks"` draws only short ink ticks at the boundaries between
#'   the previous parties, with no colors: for small print and grayscale.
#' * The ring works on the half circle only (`type = "arc"`). Without
#'   `seats_prev`, or with a panel with no previous seats, the layer stops
#'   with an error of class `ggpolsci_error_ghost`.
#' * [ggplot2::layer_data()] has one more row per party for the ring, with
#'   `ghost = TRUE`.
#'
#' Say what the ring is in the caption: the previous total and the basis of
#' the previous seats (the `basis_prev` column of [elections_example]), as
#' in the example below. UK seats of 2019 are on the old boundaries, so they
#' are not the "notional" change the press reports.
#'
#' What this does not show: where seats moved. The ring and the dots compare
#' each party's share then and now; they say nothing about which seats
#' changed hands, or about voters moving between parties.
#'
#' @section Party names, shapes and black and white:
#' Many party colors print as nearly the same gray. `labels = TRUE` writes
#' each party's name and seats next to its seats: around the half circle,
#' above the grid (below it for a party with seats only in the bottom row), or
#' on the outer side of the benches. The chart then needs no legend: add
#' `guide = "none"` to the fill scale. The name is the level of `fill`; map
#' `label` to write another text, for example when `fill` is an ID.
#'
#' Names are measured when the chart is drawn. They keep their distance, with
#' a thin line to the seats when a name has to move; when they do not all fit,
#' they go without the seat counts, and then without the smallest parties. A
#' party with no seat in the row beside the names gets none, because its name
#' would point at another party's seats. With many small parties, lump them
#' first with [party_lump()], or keep the legend.
#'
#' `labels = "inside"` puts the names inside the half circle, which leaves
#' the outside free for [geom_parliament_bracket()]. With a ghost ring, the
#' names of the seats are always inside and those of the ring outside, with
#' the seats of the previous election. The majority tick is then outside and
#' its label under the half circle; with names outside, only the inner tick
#' is drawn.
#'
#' `shapes = TRUE` gives each party a mark of its own, so the edge between two
#' parties shows without color: circle, triangle, square, triangle pointing
#' down and diamond, then the same five hollow (the marks come back with the
#' eleventh party). A party keeps its mark in every facet. With `status`, the
#' parties out of the cabinet are hollow instead of faded, so who governs shows
#' in black and white too. The legend keys are plain squares of the color, so
#' use `labels = TRUE` with it.
#'
#' @section Same name in ggpol:
#' The ggpol package also has a function called `geom_parliament()`. If you
#' load both packages, the one attached last hides the other. Call
#' `ggpolsci::geom_parliament()` to be sure you get this one.
#'
#' @section Theme, outline and majority line:
#' The chart takes its look from the theme, through the `paper`, `ink` and
#' `family` of [ggplot2::theme()]'s `geom` element (ggplot2 4.0). Each dot
#' has a thin outline (`linewidth = 0.2`) in the paper color, and so has the
#' legend key, so on any background the outline reads as a small gap. It keeps
#' neighboring dots apart where two parties meet, also when their colors look
#' alike or print as the same gray, and it stays thin enough for a 650-seat
#' chart 3.5 inches wide. When the paper is `NA` or transparent, as in
#' [ggplot2::theme_void()], the outline is white. A party color that hardly
#' stands out from the paper (a WCAG contrast below 1.5, such as the black of
#' the CDU on a dark paper, or a pale yellow on white) gets a hairline outline
#' in the ink instead, on its seats and its legend key, so its seats keep
#' their shape. The majority line is ink
#' dashes over a wider band of the paper, so it shows on dark and light colors
#' alike, and the label is in the ink color and the theme's font. For a dark
#' chart, use for example `theme_polsci(ink = "grey90", paper = "grey10")`.
#'
#' To set them for one layer, give `colour` (the outline; `NA` for none, or
#' `"grey25"` for a dark one around pale colors), `ink`, `paper` (the band) or
#' `family` to the layer.
#'
#' @inheritParams ggplot2::layer
#' @inheritParams ggplot2::geom_point
#' @param ... Other arguments passed on to the layer, such as `colour` (the dot
#'   outline, the theme's paper by default; `NA` for none), `linewidth` (the
#'   outline width, 0.2 by default), `alpha`, `size` (the text size of the
#'   majority label, in mm as in [ggplot2::geom_text()]), `family` (its font),
#'   `ink` (the color of the label and of the dashes of the line) or `paper`
#'   (the color of the band under the dashes).
#' @param rows The number of rows of dots or squares: one whole number of 1
#'   or more, and no more than the seats. The default depends on the total
#'   number of seats; see [parliament_layout()].
#' @param majority `TRUE` marks where a majority (more than
#'   half of the seats) is reached, with a label such as "Majority: 326 of
#'   650". A number of seats, or a share between 0 and 1 (not 1) such as
#'   `2/3`, sets another threshold, labeled "Threshold". `FALSE` (the default)
#'   draws no line. See the section "Majority line".
#' @param majority_label The label of the majority line. `NULL` (the default)
#'   gives "Majority: N of M", or "Threshold: N of M" for a number. A text
#'   with `{need}` and `{total}`, a function of `need` and `total` that
#'   returns one string, or `FALSE` for no label.
#' @param majority_style How the half circle marks the majority: `"ticks"`
#'   (the default), two short ticks outside the seats, or `"line"`, a dashed
#'   line through the gaps between seats. The grid always draws its stepped
#'   line and the benches a label.
#' @param non_voting The number of seats that do not vote (0 by default). They
#'   are taken out of the total before the majority is worked out, and the
#'   default label reads "Majority: N of M voting seats".
#' @param type `"arc"` (the default) draws dots on a half circle; `"grid"`
#'   draws squares in a grid; `"benches"` draws the Westminster benches and
#'   needs `side` mapped. See the sections "Grid" and "Benches".
#' @param flip Only for `type = "benches"`: `TRUE` puts the government above
#'   the aisle. `FALSE` (the default) puts it below, on the Speaker's right.
#' @param ghost `"none"` (the default) draws no ring; `"ring"` draws the
#'   previous election from `aes(seats_prev = )` as a ring of faded wedges
#'   outside the half circle; `"ticks"` marks only its boundaries. See the
#'   section "Ghost parliament".
#' @param labels `TRUE` (or `"outside"`) writes each party's name and seats
#'   beside its seats, `"inside"` writes them inside the half circle, and
#'   `FALSE` (the default) writes none. See the section "Party names, shapes
#'   and black and white".
#' @param shapes `TRUE` draws the seats of each party with a mark of its own.
#'   `FALSE` (the default) draws dots, or squares in a grid.
#' @param geom The geom that draws the seats: `"parliament"` (the default)
#'   or another geom, such as `"point"`.
#' @return A list of a ggplot2 layer and a coord, which `+` adds to a plot.
#' @seealso [parliament_layout()], [party_factor()], [scale_fill_party()]
#' @examples
#' # five parties typed in: the seats are drawn in the order of the rows
#' uk <- data.frame(party = c("Lab", "Con", "LD", "SNP", "GP"),
#'                  seats = c(411, 121, 72, 9, 4))
#' ggplot2::ggplot(uk, ggplot2::aes(seats = seats, fill = party)) +
#'   geom_parliament(majority = TRUE) +
#'   scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
#'   theme_seats()
#'
#' # party_factor() puts the parties in left-to-right order, so the seats run left to right
#' ggplot2::ggplot(uk, ggplot2::aes(seats = seats,
#'                                  fill = party_factor(party, country = "GBR"))) +
#'   geom_parliament(majority = TRUE) +
#'   scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
#'   theme_seats()
#'
#' seats <- data.frame(party = c("A", "B", "C"), n = c(40, 20, 40))
#'
#' # the same seats on a grid, on a dark theme
#' ggplot2::ggplot(seats, ggplot2::aes(seats = n, fill = party)) +
#'   geom_parliament(type = "grid", majority = TRUE) +
#'   theme_polsci(ink = "grey90", paper = "grey10")
#'
#' # the seats as points, from stat_parliament()
#' ggplot2::ggplot(seats, ggplot2::aes(seats = n, fill = party)) +
#'   stat_parliament(geom = "point", shape = 21, size = 3) +
#'   theme_seats()
#'
#' # Germany, 2025: the cabinet (CDU, CSU and SPD) in full color, the other
#' # parties faded toward the paper
#' de <- subset(elections_example, country == "DEU" & seats > 0)
#' de$cabinet <- de$party %in% c("CDU", "CSU", "SPD")
#' ggplot2::ggplot(de, ggplot2::aes(seats = seats, status = cabinet,
#'                                  fill = party_factor(party, country = "DEU"))) +
#'   geom_parliament(majority = TRUE) +
#'   scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
#'   theme_seats()
#'
#' # United Kingdom, 2024, on Westminster benches: Labour governs, the
#' # Speaker sits at the head, and 11 seats do not vote (the Speaker, the
#' # three deputy speakers and the 7 members of Sinn Fein)
#' uk <- subset(elections_example, country == "GBR" & seats > 0)
#' uk$side <- ifelse(uk$party == "Lab", "government",
#'                   ifelse(uk$party == "Speaker", "speaker", "opposition"))
#' ggplot2::ggplot(uk, ggplot2::aes(seats = seats, side = side,
#'                                  fill = party_factor(party, country = "GBR"))) +
#'   geom_parliament(type = "benches", majority = TRUE, non_voting = 11) +
#'   scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
#'   theme_seats()
#'
#' # Germany, 2025, with the seats of 2021 as a ring: the FDP (92 seats in
#' # 2021, none in 2025) keeps its row with seats = 0, so its wedge shows
#' de <- subset(elections_example, country == "DEU" & !lumped &
#'                (seats > 0 | seats_prev %in% 1:1000))
#' prev_total <- sum(de$seats_prev, na.rm = TRUE)
#' ggplot2::ggplot(de, ggplot2::aes(seats = seats, seats_prev = seats_prev,
#'                                  fill = party_factor(party, country = "DEU"))) +
#'   geom_parliament(ghost = "ring", majority = TRUE) +
#'   scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
#'   ggplot2::labs(caption = paste0("Ring: seats after the 2021 election\n(",
#'                                  prev_total, " seats; ",
#'                                  unique(de$basis_prev), " results)")) +
#'   theme_seats()
#'
#' # For black and white: names beside the seats, and a shape for each party
#' de <- subset(de, seats > 0)
#' ggplot2::ggplot(de, ggplot2::aes(seats = seats,
#'                                  fill = party_factor(party, country = "DEU"))) +
#'   geom_parliament(majority = TRUE, labels = TRUE, shapes = TRUE) +
#'   scale_fill_party(country = "DEU", check = FALSE, guide = "none") +
#'   theme_seats()
#'
#' # The majority as a dashed line through the gaps between seats
#' ggplot2::ggplot(de, ggplot2::aes(seats = seats,
#'                                  fill = party_factor(party, country = "DEU"))) +
#'   geom_parliament(majority = TRUE, majority_style = "line") +
#'   scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
#'   theme_seats()
#' @export
geom_parliament <- function(mapping = NULL, data = NULL, ..., rows = NULL,
                            majority = FALSE, majority_label = NULL,
                            majority_style = c("ticks", "line"),
                            non_voting = 0,
                            type = c("arc", "grid", "benches"),
                            flip = FALSE,
                            ghost = c("none", "ring", "ticks"),
                            labels = FALSE, shapes = FALSE,
                            na.rm = FALSE, show.legend = NA,
                            inherit.aes = TRUE, key_glyph = NULL) {
  type <- check_type(type, "geom_parliament", c("arc", "grid", "benches"))
  flip <- check_flip(flip, type, "geom_parliament")
  ghost <- check_ghost(ghost, type)
  labels <- check_party_labels(labels, type)
  # the names of a ghost ring are outside it, so those of the seats go inside
  if (labels != "none" && ghost != "none") labels <- "inside"
  shapes <- check_flag(shapes, "shapes", "geom_parliament")
  rows <- check_rows(rows, "geom_parliament")
  majority <- check_majority(majority)
  majority_label <- check_majority_label(majority_label)
  majority_style <- check_majority_style(majority_style)
  non_voting <- check_non_voting(non_voting)
  layer <- ggplot2::layer(
    geom = GeomParliament, stat = StatParliament, data = data,
    mapping = mapping, position = "identity", show.legend = show.legend,
    inherit.aes = inherit.aes, key_glyph = key_glyph,
    params = rlang::list2(rows = rows, majority = majority,
                          majority_label = majority_label,
                          majority_style = majority_style,
                          non_voting = non_voting, type = type, flip = flip,
                          ghost = ghost, labels = labels, shapes = shapes,
                          na.rm = na.rm, ...)
  )
  list(layer, ggplot2::coord_cartesian(ratio = 1, default = TRUE))
}

#' @rdname geom_parliament
#' @export
stat_parliament <- function(mapping = NULL, data = NULL, geom = "parliament",
                            position = "identity", ..., rows = NULL,
                            type = c("arc", "grid", "benches"), flip = FALSE,
                            na.rm = FALSE, show.legend = NA,
                            inherit.aes = TRUE, key_glyph = NULL) {
  type <- check_type(type, "stat_parliament", c("arc", "grid", "benches"))
  flip <- check_flip(flip, type, "stat_parliament")
  rows <- check_rows(rows, "stat_parliament")
  # arguments that reach the layer through `...` get the same checks
  dots <- list(...)
  if ("majority" %in% names(dots)) check_majority(dots$majority, "stat_parliament")
  if ("majority_label" %in% names(dots)) {
    check_majority_label(dots$majority_label, "stat_parliament")
  }
  if ("non_voting" %in% names(dots)) check_non_voting(dots$non_voting, "stat_parliament")
  if ("majority_style" %in% names(dots)) {
    dots$majority_style <- check_majority_style(dots$majority_style, "stat_parliament")
  }
  if ("ghost" %in% names(dots)) dots$ghost <- check_ghost(dots$ghost, type, "stat_parliament")
  if ("labels" %in% names(dots)) {
    dots$labels <- check_party_labels(dots$labels, type, "stat_parliament")
    if (dots$labels != "none" && !identical(rlang::`%||%`(dots$ghost, "none"), "none")) {
      dots$labels <- "inside"
    }
  }
  if ("shapes" %in% names(dots)) check_flag(dots$shapes, "shapes", "stat_parliament")
  if (identical(geom, "parliament")) geom <- GeomParliament
  layer <- ggplot2::layer(
    geom = geom, stat = StatParliament, data = data, mapping = mapping,
    position = position, show.legend = show.legend,
    inherit.aes = inherit.aes, key_glyph = key_glyph,
    params = rlang::list2(rows = rows, type = type, flip = flip,
                          na.rm = na.rm, !!!dots)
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
                   class = "ggpolsci_error_args", call = NULL)
  }
  if (majority == 1) {
    msg <- paste0(fn, "(): `majority = 1` would be one seat, not all seats.")
    cli::cli_abort(c("{msg}",
                     i = paste0("Use `majority = TRUE` for a majority, a ",
                                "number of seats, or a share below 1 such as ",
                                "`2/3`.")),
                   class = "ggpolsci_error_args", call = NULL)
  }
  as.numeric(majority)
}

# NULL, FALSE, one string or a function
check_majority_label <- function(label, fn = "geom_parliament") {
  ok <- is.null(label) || isFALSE(label) || is.function(label) ||
    (is.character(label) && length(label) == 1L && !is.na(label))
  if (!ok) {
    msg <- paste0(fn, "(): `majority_label` must be NULL, FALSE, one string ",
                  "or a function.")
    cli::cli_abort(c("{msg}", i = paste0("A string may hold {{need}} and ",
                                          "{{total}}, such as \"{{need}} of ",
                                          "{{total}}\".")),
                   class = "ggpolsci_error_majority_label", call = NULL)
  }
  label
}

# "ticks" (the default) or "line"
check_majority_style <- function(style, fn = "geom_parliament") {
  choices <- c("ticks", "line")
  if (identical(style, choices)) return("ticks")
  if (!(is.character(style) && length(style) == 1L && style %in% choices)) {
    msg <- paste0(fn, "(): `majority_style` must be \"ticks\" or \"line\".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  style
}

# One whole number of 0 or more
check_non_voting <- function(non_voting, fn = "geom_parliament") {
  ok <- is.numeric(non_voting) && length(non_voting) == 1L &&
    is.finite(non_voting) && non_voting >= 0 &&
    abs(non_voting - round(non_voting)) < 1e-8
  if (!ok) {
    msg <- paste0(fn, "(): `non_voting` must be one whole number of 0 or more.")
    cli::cli_abort(c("{msg}", i = "It is the number of seats that do not vote."),
                   class = "ggpolsci_error_non_voting", call = NULL)
  }
  round(as.numeric(non_voting))
}
