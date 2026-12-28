# Party names written on the seat charts and bars, and the shapes of the
# seats, so that a chart printed in black and white still says which party is
# which. Everything is measured when the chart is drawn: a name that has no
# room is left out. Nothing here is exported.

# The marks of `shapes = TRUE`: circle, triangle, square, triangle pointing
# down, diamond, all of about the same area, as corners around (0, 0) in units
# of the dot's radius. The next five parties get the same marks, hollow.
party_marks <- list(
  NULL,
  cbind(c(-1.08, 1.08, 0), c(-0.93, -0.93, 0.93)),
  cbind(c(-0.8, 0.8, 0.8, -0.8), c(-0.8, -0.8, 0.8, 0.8)),
  cbind(c(-1.08, 1.08, 0), c(0.93, 0.93, -0.93)),
  cbind(c(-1.1, 0, 1.1, 0), c(0, 1.1, 0, -1.1))
)

# The seats drawn with those marks; `gp` has one color and width per seat
seat_marks_grob <- function(data, panel_params, coord, vp, gp) {
  mark <- pmin(pmax(round(data$shape), 1), length(party_marks))
  of <- function(i) {
    pick <- lapply(unclass(gp), function(v) if (length(v) == nrow(data)) v[i] else v)
    do.call(grid::gpar, pick)
  }
  kids <- lapply(sort(unique(mark)), function(m) {
    i <- which(mark == m)
    if (is.null(party_marks[[m]])) {
      at <- coord$transform(data.frame(x = data$x[i], y = data$y[i]), panel_params)
      return(grid::circleGrob(at$x, at$y, grid::unit(0.92 * data$radius[i], "native"),
                              default.units = "npc", vp = vp, gp = of(i)))
    }
    k <- nrow(party_marks[[m]])
    r <- rep(data$radius[i], each = k)
    at <- coord$transform(data.frame(x = rep(data$x[i], each = k) + r * party_marks[[m]][, 1],
                                     y = rep(data$y[i], each = k) + r * party_marks[[m]][, 2]),
                          panel_params)
    grid::polygonGrob(at$x, at$y, id = rep(seq_along(i), each = k), default.units = "npc",
                      gp = of(i))
  })
  grid::gTree(children = do.call(grid::gList, kids))
}

# `labels` as "none", "outside" or "inside"
check_party_labels <- function(labels, type = "arc", fn = "geom_parliament") {
  if (isFALSE(labels)) return("none")
  if (isTRUE(labels)) return("outside")
  if (identical(labels, "none") || identical(labels, "outside")) return(labels)
  if (identical(labels, "inside") && identical(type, "arc")) return(labels)
  cli::cli_abort(c(paste0(fn, "(): `labels` must be TRUE, FALSE, \"outside\" or \"inside\"."),
                   i = "\"inside\" works only with `type = \"arc\"`."),
                 class = "ggpolsci_error_args", call = NULL)
}

check_flag <- function(x, name, fn) {
  if (is.logical(x) && length(x) == 1L && !is.na(x)) return(x)
  cli::cli_abort(paste0(fn, "(): `", name, "` must be TRUE or FALSE."),
                 class = "ggpolsci_error_args", call = NULL)
}

# The one of two inks (black or white) that stands out more from `fill` both in
# color and in gray: many programs print a strong red as a dark gray, where
# black is lost
ink_on <- function(fill, dark = "#000000", light = "#FFFFFF") {
  luma <- grDevices::gray(drop(c(0.2126, 0.7152, 0.0722) %*% grDevices::col2rgb(fill)) / 255)
  worst <- function(ink) pmin(contrast_ratio(fill, ink), contrast_ratio(luma, ink))
  ifelse(worst(light) >= worst(dark), light, dark)
}

# Names inside the segments of a bar, at the middle of each: the name with its
# seats, the name alone, then the same running up. `x0` to `y1` are the
# segments in npc. A segment that a majority tick crosses (`cut`, a list of
# npc positions) takes its name on the wider side of the tick.
segment_names_grob <- function(x0, x1, y0, y1, name, seats, fill, fontsize,
                               family = "", cut = NULL) {
  # a reversed scale turns the segments around; a missing name draws nothing
  x <- cbind(pmin(x0, x1), pmax(x0, x1))
  x0 <- x[, 1]
  x1 <- x[, 2]
  for (i in seq_along(cut)) {
    k <- cut[[i]][cut[[i]] > x0[i] & cut[[i]] < x1[i]]
    ends <- c(x0[i], sort(k), x1[i])
    w <- which.max(diff(ends))
    x0[i] <- ends[w]
    x1[i] <- ends[w + 1]
  }
  cand <- Map(function(a, b) if (is.na(a)) rep("", 4) else rep(c(paste(a, b), a), 2),
              as.character(name), round(seats))
  # a little less than the segment, so a name never touches its edges
  fit_labels_grob((x0 + x1) / 2, (y0 + y1) / 2, unname(cand),
                  rot = rep(list(c(0, 0, 90, 90)), length(x0)),
                  room_w = 0.94 * (x1 - x0), room_h = 0.94 * abs(y1 - y0),
                  col = ink_on(fill), fontsize = fontsize, family = family,
                  center = TRUE)
}

# The names around the seats of one panel. `data` has one row per seat, with
# the party's place `block` and its `name`; `ring` the wedges of a ghost ring,
# whose names go outside it with the seats of the election before.
party_names_grob <- function(data, ring, panel_params, coord, type, labels) {
  data <- data[!is.na(data$name), , drop = FALSE]
  if (nrow(data) == 0) return(grid::nullGrob())
  # one line of names: those of the seats `keep`, at the mean of `v`, next to
  # `edge` (a radius or a height), away from it in the direction `dir`
  one <- function(keep, v, edge, dir, arc = FALSE) {
    b <- sort(unique(data$block[keep]))
    if (length(b) == 0) return(NULL)
    list(name = as.character(data$name[match(b, data$block)]),
         n = tabulate(data$block, max(b))[b],
         at = as.numeric(tapply(v[keep], data$block[keep], mean)),
         edge = edge, dir = dir, arc = arc)
  }
  dot <- max(data$radius)
  near <- function(v, to) abs(v - to) < 1e-6
  row <- function(up, on = TRUE) {
    if (!any(on)) return(NULL)
    edge <- if (up) max(data$y[on]) else min(data$y[on])
    one(on & near(data$y, edge), data$x, edge + if (up) dot else -dot, if (up) 1 else -1)
  }
  if (type == "arc") {
    # a party with no seat in the row next to the names gets none: its name
    # would point at the seats of another party
    dist <- sqrt(data$x^2 + data$y^2)
    inside <- labels == "inside"
    edge <- if (inside) min(dist) else max(dist)
    sets <- list(one(near(dist, edge), atan2(data$y, data$x),
                     edge + if (inside) -dot else dot, if (inside) -1 else 1, arc = TRUE))
    if (!is.null(ring) && nrow(ring) > 0) {
      ring <- ring[!is.na(ring$name) & ring$name_seats > 0, , drop = FALSE]
      sets <- c(sets, list(list(name = as.character(ring$name), n = ring$name_seats,
                                at = (ring$ghost_a0 + ring$ghost_a1) / 2,
                                edge = max(ring$ghost_r1), dir = 1, arc = TRUE)))
    }
  } else if (type == "benches") {
    # on the outer side of each bench, and above the cross benches
    side <- as.character(data$side)
    up <- mean(data$y[side == "government"]) > 0
    sets <- list(row(up, side == "government"), row(!up, side == "opposition"),
                 row(TRUE, side == "cross"))
  } else {
    # above the top row and, for a party without a seat there, below the last
    top <- data$block %in% data$block[near(data$y, max(data$y))]
    sets <- list(row(TRUE), if (any(!top)) {
      low <- min(data$y)
      one(!top & near(data$y, low), data$x, low - dot, -1)
    })
  }
  family <- rlang::`%||%`(data$family[1], "")
  # the origin and the ends of the units of x and y, so that any linear coord works
  axes <- coord$transform(data.frame(x = c(0, 1, 0), y = c(0, 0, 1)), panel_params)
  grid::gTree(sets = Filter(Negate(is.null), sets), axes = axes,
              gp = grid::gpar(col = rlang::`%||%`(data$ink[1], "black"),
                              fontsize = data$size[1] * ggplot2::.pt,
                              fontfamily = if (is.na(family)) "" else family),
              cl = "ggpolsci_party_names")
}

# Room for one line of names above or below a grid or benches, in rows
names_room <- function(data) 0.085 * max(diff(range(data$x)), 4)

# Positions as near as possible to `at` (sorted) with at least `sep` between
# neighbors, all from `lo` to `hi`; NULL when they do not fit. With the
# separations taken off, that is an isotonic regression.
spread_apart <- function(at, sep, lo, hi) {
  add <- c(0, cumsum(sep))
  n <- length(at)
  if (anyNA(add) || lo > hi - add[n]) return(NULL)
  pmin(pmax(stats::isoreg(at - add)$yf, lo), hi - add[n]) + add
}

# The boxes of a set of names, in inches: centers, sizes, and the lines from
# the parties to the names that had to move. NULL when a name would leave the
# panel or touch another one or a box of `placed`. `grow` widens the spacing.
name_boxes <- function(set, text, axes, placed = NULL, grow = 1) {
  W <- grid::convertWidth(grid::unit(1, "npc"), "inches", valueOnly = TRUE)
  H <- grid::convertHeight(grid::unit(1, "npc"), "inches", valueOnly = TRUE)
  x0 <- axes$x[1] * W
  y0 <- axes$y[1] * H
  ux <- (axes$x[2] - axes$x[1]) * W
  uy <- (axes$y[3] - axes$y[1]) * H
  w <- grid::convertWidth(grid::stringWidth(text), "inches", valueOnly = TRUE)
  h <- grid::convertHeight(grid::unit(0.8, "lines"), "inches", valueOnly = TRUE)
  pad <- 0.05
  n <- length(text)
  half <- function(v) (v[-1] + v[-n]) / 2
  if (set$arc) {
    # the point at an angle, moved `out` inches away from the seats
    spot <- function(a, out) {
      dx <- set$edge * cos(a) * ux
      dy <- set$edge * sin(a) * uy
      len <- sqrt(dx^2 + dy^2)
      list(x = x0 + dx + set$dir * out * dx / len, y = y0 + dy + set$dir * out * dy / len,
           ext = (w * abs(dx) + h * abs(dy)) / len / 2)
    }
    pos <- set$at
    lo <- min(0.6 * h / abs(set$edge * uy), 1)
    for (k in 1:4) {
      out <- pad + spot(pos, 0)$ext
      if (set$dir < 0 && any(out >= set$edge * min(abs(ux), abs(uy)))) return(NULL)
      # two names on a circle are apart when they clear each other in x or in y
      m <- half(pos)
      turn <- function(need, unit, along) {
        2 * asin(pmin(need / (2 * abs(along) * (set$edge * abs(unit) + set$dir * half(out))), 1))
      }
      sep <- grow * pmin(turn(half(w) + 0.06, ux, sin(m)), turn(1.05 * h, uy, cos(m)))
      pos <- spread_apart(set$at, sep, lo, pi - lo)
      if (is.null(pos)) return(NULL)
    }
    at <- spot(pos, pad + spot(pos, 0)$ext)
    from <- spot(set$at, 0.02)
    to <- spot(pos, pad)
    moved <- sqrt((from$x - to$x)^2 + (from$y - to$y)^2) > 0.14
  } else {
    from <- list(x = x0 + set$at * ux, y = rep(y0 + set$edge * uy, n))
    x <- spread_apart(from$x, half(w) + 0.06, w[1] / 2, W - w[n] / 2)
    if (is.null(x)) return(NULL)
    dir <- set$dir * sign(uy)
    moved <- abs(x - from$x) > pmin(w / 2, 0.12)
    # more room for the lines to the names that moved
    if (any(moved)) pad <- 0.13
    at <- list(x = x, y = from$y + dir * (pad + h / 2))
    from$y <- from$y + dir * 0.01
    to <- list(x = x, y = at$y - dir * (h / 2 + 0.01))
  }
  box <- data.frame(x = at$x, y = at$y, w = w, h = h)
  if (any(at$x - w / 2 < -0.02 | at$x + w / 2 > W + 0.02 |
          at$y - h / 2 < -0.02 | at$y + h / 2 > H + 0.02)) return(NULL)
  all <- rbind(placed, box)
  hit <- abs(outer(all$x, all$x, "-")) < outer(all$w, all$w, "+") / 2 &
    abs(outer(all$y, all$y, "-")) < outer(all$h, all$h, "+") / 2
  if (sum(hit) > nrow(all)) return(NULL)
  list(box = box, line = data.frame(x0 = from$x, y0 = from$y, x1 = to$x,
                                    y1 = to$y)[moved, , drop = FALSE])
}

# Draw the names: all with their seats, or all without, or without the ones
# that do not fit by themselves and then the smallest parties, whichever is
# the first that fits
#' @exportS3Method grid::makeContent
makeContent.ggpolsci_party_names <- function(x) {
  kids <- list()
  placed <- NULL
  for (set in x$sets) {
    keep <- function(i) {
      for (v in c("name", "n", "at")) set[[v]] <<- set[[v]][i]
    }
    ux <- if (set$arc) 1 else x$axes$x[2] - x$axes$x[1]
    keep(order(set$at * ux))
    fit <- function(text) {
      for (grow in c(1, 1.2, 1.5)) {
        b <- name_boxes(set, text, x$axes, placed, grow)
        if (!is.null(b)) return(b)
      }
    }
    text <- paste(set$name, round(set$n))
    b <- fit(text)
    if (is.null(b)) {
      alone <- vapply(seq_along(set$at), function(i) {
        one <- set
        for (v in c("name", "n", "at")) one[[v]] <- one[[v]][i]
        !is.null(name_boxes(one, one$name, x$axes, placed))
      }, TRUE)
      keep(alone)
      while (length(set$at) > 0 && is.null(b <- fit(text <- set$name))) keep(-which.min(set$n))
    }
    if (is.null(b)) next
    placed <- rbind(placed, b$box)
    if (nrow(b$line) > 0) {
      kids <- c(kids, list(grid::segmentsGrob(b$line$x0, b$line$y0, b$line$x1, b$line$y1,
                                              default.units = "inches",
                                              gp = grid::gpar(lwd = 0.6))))
    }
    kids <- c(kids, list(grid::textGrob(text, b$box$x, b$box$y, default.units = "inches")))
  }
  grid::setChildren(x, do.call(grid::gList, kids))
}
