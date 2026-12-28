# Helpers shared by the seat charts: the fade toward the paper for parties
# that are not in the cabinet (`status`), the ink outline of fills that do
# not stand out from the paper, the `side` of a party (benches and the
# tug-of-war bar) and the split of a layer into the states of an animation.
# Nothing here is exported.

# A color `amount` of the way from `col` to `paper` in sRGB (0 gives `col`,
# 1 gives the paper), as hex. `NA` stays `NA`, the alpha of `col` is kept,
# and an `NA` or transparent paper counts as white. All arguments are
# recycled.
mix_to_paper <- function(col, amount, paper = "white") {
  n <- if (length(col) == 0 || length(amount) == 0 || length(paper) == 0) {
    0L
  } else {
    max(length(col), length(amount), length(paper))
  }
  col <- rep_len(as.character(col), n)
  amount <- rep_len(as.numeric(amount), n)
  paper <- paper_or_white(rep_len(paper, n))
  out <- col
  ok <- !is.na(col) & !is.na(amount)
  if (!any(ok)) return(out)
  a <- farver::decode_colour(col[ok], alpha = TRUE)
  b <- farver::decode_colour(paper[ok])
  m <- a[, 1:3, drop = FALSE] + (b - a[, 1:3, drop = FALSE]) * amount[ok]
  m <- round_half_up(pmin(pmax(m, 0), 255))
  alpha <- a[, 4]
  hex <- farver::encode_colour(m)
  see_through <- !is.na(alpha) & alpha < 1
  if (any(see_through)) {
    hex[see_through] <- farver::encode_colour(m[see_through, , drop = FALSE],
                                              alpha = alpha[see_through])
  }
  out[ok] <- hex
  out
}

# The fade of each status (R12): the cabinet keeps its color, support
# partners are mixed 0.35 of the way to the paper, the opposition 0.65.
status_amounts <- c(cabinet = 0, support = 0.35, opposition = 0.65)

# The fade of each value of `status`: TRUE is the cabinet and FALSE the
# opposition; text or a factor takes "cabinet", "support" or "opposition".
# Anything else, and NA, is an error.
status_fade <- function(status, fn = "geom_parliament") {
  if (is.logical(status)) {
    bad <- is.na(status)
    out <- ifelse(status, status_amounts[["cabinet"]],
                  status_amounts[["opposition"]])
  } else if (is.character(status) || is.factor(status)) {
    s <- as.character(status)
    bad <- is.na(s) | !(s %in% names(status_amounts))
    out <- unname(status_amounts[s])
  } else {
    bad <- rep(TRUE, length(status))
    out <- rep(NA_real_, length(status))
  }
  if (any(bad)) {
    shown <- unique(as.character(status[bad]))
    shown[is.na(shown)] <- "NA"
    msg <- paste0(fn, "(): `status` must be TRUE or FALSE, or \"cabinet\", ",
                  "\"support\" or \"opposition\"; it has ",
                  paste(utils::head(shown, 3), collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = paste0("TRUE is the cabinet and FALSE the ",
                                          "opposition. Every party needs a ",
                                          "status.")),
                   class = "ggpolsci_error_status", call = NULL)
  }
  as.numeric(out)
}

# The sides of a parliament, in the words of `aes(side = )`
side_levels <- c("government", "opposition", "cross", "speaker")

# Check `side`: every value one of side_levels, none missing, and one side
# for each party of a panel (and bar). `key` is the panel (and bar) of each
# row. Returns the sides as text.
check_side <- function(side, fill, key, fn) {
  if (is.null(side)) {
    msg <- paste0(fn, "(): needs `side` mapped: \"government\", ",
                  "\"opposition\", \"cross\" or \"speaker\" for each party.")
    cli::cli_abort(c("{msg}", i = "The side of a party is never guessed."),
                   class = "ggpolsci_error_side", call = NULL)
  }
  s <- as.character(side)
  bad <- is.na(s) | !(s %in% side_levels)
  if (any(bad)) {
    shown <- unique(s[bad])
    shown[is.na(shown)] <- "NA"
    msg <- paste0(fn, "(): `side` must be \"government\", \"opposition\", ",
                  "\"cross\" or \"speaker\"; it has ",
                  paste(utils::head(shown, 3), collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "The side of a party is never guessed."),
                   class = "ggpolsci_error_side", call = NULL)
  }
  party_key <- paste(key, as.character(fill), sep = "\r")
  n_sides <- tapply(s, party_key, function(v) length(unique(v)))
  if (any(n_sides > 1)) {
    who <- unique(as.character(fill)[party_key %in% names(n_sides)[n_sides > 1]])
    msg <- paste0(fn, "(): a party has more than one `side`: ",
                  paste(utils::head(who, 3), collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "Give each party one side."),
                   class = "ggpolsci_error_side", call = NULL)
  }
  s
}

# The fill and outline a seat is drawn with. A party color whose WCAG
# contrast with the paper is below 1.5 gets an ink outline in place of the
# paper one (a black party on a dark paper); an outline the user set to
# another color, or NA, is kept. Parties with a `fade` (from `status`) are
# then mixed toward the paper, outline and all. The contrast is that of the
# party's own color, so faded seats, which are pale by design, do not get
# outlines of their own. Legend keys are never faded.
seat_draw_colors <- function(data, fade = TRUE) {
  if (nrow(data) == 0 || is.null(data$fill)) return(data)
  paper <- paper_or_white(rlang::`%||%`(data$paper, rep("white", nrow(data))))
  ink <- rlang::`%||%`(data$ink, "black")
  outline <- low_contrast_outline(data$fill, data$colour, paper, ink)
  if (fade && !is.null(data$fade)) {
    solid <- data$fill
    data$fill <- mix_to_paper(data$fill, data$fade, paper)
    inked <- !is.na(outline) & !is.na(data$colour) &
      as.character(outline) != as.character(rep_len(data$colour, nrow(data)))
    if (any(inked)) {
      outline[inked] <- mix_to_paper(outline[inked], data$fade[inked],
                                     paper[inked])
    }
    # a faded seat keeps an edge of its own color, or it is lost on the paper
    edge <- data$fade > 0 & !inked & !is.na(outline) & !is.na(solid)
    outline[edge] <- mix_to_paper(solid[edge], data$fade[edge] / 2, paper[edge])
  }
  data$colour <- outline
  data
}

# The ink for outlines of fills below `min` contrast with the paper, where
# the outline is the paper itself (the default)
low_contrast_outline <- function(fill, colour, paper, ink, min = 1.5) {
  n <- length(fill)
  if (n == 0 || is.null(colour)) return(colour)
  colour <- rep_len(colour, n)
  paper <- rep_len(paper, n)
  ink <- rep_len(as.character(ink), n)
  fill_chr <- as.character(fill)
  col_chr <- as.character(colour)
  ok <- !is.na(fill_chr) & !is.na(col_chr) & !is.na(ink)
  if (!any(ok)) return(colour)
  same <- rep(FALSE, n)
  same[ok] <- same_color(col_chr[ok], paper[ok])
  low <- rep(FALSE, n)
  low[same] <- contrast_ratio(fill_chr[same], paper[same]) < min
  colour[low] <- ink[low]
  colour
}

# Whether two colors have the same RGB values (alpha is ignored)
same_color <- function(a, b) {
  da <- farver::decode_colour(a)
  db <- farver::decode_colour(b)
  out <- rowSums(abs(da - db)) == 0
  out[is.na(out)] <- FALSE
  out
}

# The state of each row of a layer that gganimate animates: gganimate adds
# "<state>" to `group` before the stat. "" when there is none.
frame_marker <- function(group) {
  if (is.null(group)) return(character(0))
  g <- as.character(group)
  out <- rep("", length(g))
  has <- !is.na(g) & grepl("<.*>", g)
  out[has] <- sub("^.*(<.*>).*$", "\\1", g[has])
  out
}

# Run `fun` on each state of the data on its own, and mark the rows it
# returns with their state, so an animated chart counts the seats of each
# state apart. Data with no states goes to `fun` as it is.
by_frame <- function(data, fun) {
  marker <- frame_marker(data$group)
  if (length(marker) == 0 || all(marker == "")) return(fun(data))
  pieces <- lapply(unique(marker), function(m) {
    out <- fun(data[marker == m, , drop = FALSE])
    if (nrow(out) > 0) out$group <- paste0(out$group, m)
    out
  })
  pieces <- pieces[vapply(pieces, nrow, 0L) > 0]
  if (length(pieces) == 0) return(data.frame())
  do.call(rbind, pieces)
}

# The panel of each row, with its animation state when there is one, for the
# checks that count seats by panel
panel_with_frame <- function(data) {
  marker <- frame_marker(data$group)
  if (length(marker) == 0 || all(marker == "")) return(data$PANEL)
  factor(paste(as.integer(data$PANEL), marker, sep = "\r"))
}

# Cumulative intervals: `values` laid end to end in the order `order` (a
# permutation of their positions; NULL keeps the order given), with `gap`
# between neighbors, from 0 up (`from = "start"`) or from the far end down
# (`from = "end"`). Returns a data frame with `start` and `end` for each
# value, in the order of `values`. Used as lengths (bars, ribbons, blocks)
# or, scaled to the half circle, as angles (rings, brackets).
stack_spans <- function(values, order = NULL, gap = 0,
                        from = c("start", "end")) {
  from <- match.arg(from)
  values <- as.numeric(values)
  n <- length(values)
  if (n == 0) return(data.frame(start = numeric(0), end = numeric(0)))
  ord <- if (is.null(order)) seq_len(n) else as.integer(order)
  v <- values[ord]
  end <- cumsum(v) + gap * (seq_len(n) - 1)
  start <- end - v
  if (from == "end") {
    width <- sum(v) + gap * (n - 1)
    flipped <- width - start
    start <- width - end
    end <- flipped
  }
  out <- data.frame(start = numeric(n), end = numeric(n))
  out$start[ord] <- start
  out$end[ord] <- end
  out
}

# The angle on the half circle of a position `pos` along `total`: pi (the
# left end) at 0 and 0 (the right end) at `total`, so spans from
# stack_spans() run from left to right, as the seats do
span_angle <- function(pos, total) {
  pi * (1 - pos / total)
}

# An annular sector from angle `a0` to `a1` between radii `r0` and `r1`
# (centered at 0, 0), as a polygon of exactly 2 * n points: n along the
# outer edge from a0 to a1, then n back along the inner edge. The count
# does not depend on the span, so the polygon tweens point by point in an
# animation (and a span of 0 is a thin line, not an error).
arc_polygon <- function(r0, r1, a0, a1, n = 40) {
  t <- seq(a0, a1, length.out = n)
  data.frame(x = c(r1 * cos(t), r0 * cos(rev(t))),
             y = c(r1 * sin(t), r0 * sin(rev(t))))
}

# The gray of a lumped row ("Others", a pooled remainder): a neutral that is
# not a party color. A lumped row is never the largest party or the winner,
# whatever its size, but it stays in every denominator.
lumped_gray <- "#9A9A9A"

# The hidden aesthetic `lumped` as TRUE or FALSE for each of `n` rows: no
# column and NA both mean FALSE
lumped_flag <- function(x, n) {
  if (is.null(x)) return(rep(FALSE, n))
  out <- as.logical(x)
  out[is.na(out)] <- FALSE
  out
}

# Fills with the neutral gray where `lumped` holds
lumped_fill <- function(fill, lumped) {
  fill <- as.character(fill)
  fill[lumped] <- lumped_gray
  fill
}

# The first of `candidates` (text, longest first) that fits in a box of
# `width` by `height` inches, measured with grid in the font of `gp`, as its
# place in `candidates`; NA when none fits. With `rot` of 90 the text runs
# up, so its width is measured against `height`. `rot` is one number or one
# for each candidate.
fit_pick <- function(candidates, width, height = Inf, gp = grid::gpar(),
                     rot = 0) {
  rot <- rep_len(rot, length(candidates))
  for (i in seq_along(candidates)) {
    if (is.na(candidates[i]) || !nzchar(candidates[i])) next
    tg <- grid::textGrob(candidates[i], gp = gp)
    w <- grid::convertWidth(grid::grobWidth(tg), "inches", valueOnly = TRUE)
    h <- grid::convertHeight(grid::grobHeight(tg), "inches", valueOnly = TRUE)
    if (rot[i] == 90) {
      tmp <- w
      w <- h
      h <- tmp
    }
    if (w <= width + 1e-9 && h <= height + 1e-9) return(i)
  }
  NA_integer_
}

# Labels that are measured when the chart is drawn, so each is drawn only if
# it fits, at any size of the figure. One entry of `cand` (a list of text,
# longest first) and `rot` (a list of 0 or 90, one for each candidate) per
# label, placed at `x`, `y` (npc). `room_w` and `room_h` (npc, NA for no
# limit) are the box the label may fill; with `bounded` the label also has
# to stay inside the panel, starting `dx` points from its anchor. With
# `flip`, a label that does not fit to one side of its anchor tries the other.
# With `avoid`, a label that would touch one placed before it (the labels
# are taken in order, so put the important ones first) is left out. With
# `center`, text that runs up is centered on its anchor, not started there.
fit_labels_grob <- function(x, y, cand, rot = NULL, hjust = 0.5, vjust = 0.5,
                            room_w = NA_real_, room_h = NA_real_,
                            col = "black", fontsize = 8, family = "",
                            dx = 0, dy = 0, flip = FALSE, bounded = FALSE,
                            avoid = FALSE, center = FALSE) {
  n <- length(x)
  if (is.null(rot)) rot <- lapply(cand, function(v) rep(0, length(v)))
  grid::gTree(
    x = x, y = y, cand = cand, rot = rot, hjust = rep_len(hjust, n),
    vjust = rep_len(vjust, n), room_w = rep_len(room_w, n),
    room_h = rep_len(room_h, n), col = rep_len(col, n),
    fontsize = rep_len(fontsize, n), family = rep_len(family, n),
    dx = dx, dy = dy, flip = flip, bounded = bounded, avoid = avoid,
    center = center,
    cl = "ggpolsci_fit_labels"
  )
}

#' @exportS3Method grid::makeContent
makeContent.ggpolsci_fit_labels <- function(x) {
  W <- grid::convertWidth(grid::unit(1, "npc"), "inches", valueOnly = TRUE)
  H <- grid::convertHeight(grid::unit(1, "npc"), "inches", valueOnly = TRUE)
  kids <- list()
  placed <- list()
  for (i in seq_along(x$x)) {
    if (is.na(x$x[i]) || is.na(x$y[i])) next
    gp <- grid::gpar(col = x$col[i], fontsize = x$fontsize[i],
                     fontfamily = x$family[i])
    try_side <- function(hj, sign) {
      rw <- if (is.na(x$room_w[i])) Inf else x$room_w[i] * W
      rh <- if (is.na(x$room_h[i])) Inf else x$room_h[i] * H
      if (x$bounded) {
        edge <- if (hj == 0) (1 - x$x[i]) * W
                else if (hj == 1) x$x[i] * W
                else 2 * min(x$x[i], 1 - x$x[i]) * W
        rw <- min(rw, edge - abs(x$dx) / 72.27)
        if (any(x$rot[[i]] == 90)) {
          rh <- min(rh, (1 - x$y[i]) * H - abs(x$dy) / 72.27)
        }
      }
      k <- fit_pick(x$cand[[i]], rw, rh, gp, x$rot[[i]])
      if (is.na(k)) return(NULL)
      list(k = k, hj = hj, sign = sign)
    }
    pick <- try_side(x$hjust[i], 1)
    if (is.null(pick) && isTRUE(x$flip)) pick <- try_side(1 - x$hjust[i], -1)
    if (is.null(pick)) next
    r <- x$rot[[i]][pick$k]
    hj <- pick$hj
    vj <- x$vjust[i]
    if (r == 90) {
      hj <- if (isTRUE(x$center)) 0.5 else 0
      vj <- 0.5
    }
    tg <- grid::textGrob(x$cand[[i]][pick$k], gp = gp)
    w <- grid::convertWidth(grid::grobWidth(tg), "inches", valueOnly = TRUE)
    h <- grid::convertHeight(grid::grobHeight(tg), "inches", valueOnly = TRUE)
    if (r == 90) {
      tmp <- w
      w <- h
      h <- tmp
    }
    # the offset points away from the anchor, to the side the text runs
    off <- if (hj == 0) x$dx else if (hj == 1) -x$dx else 0
    ax <- x$x[i] * W + off / 72.27
    ay <- x$y[i] * H + x$dy / 72.27
    box <- c(if (r == 90) ax - w / 2 else ax - w * hj,
             if (r == 90) ay - h * hj else ay - h * vj, w, h)
    if (isTRUE(x$avoid)) {
      hit <- any(vapply(placed, function(b) {
        box[1] < b[1] + b[3] && b[1] < box[1] + box[3] &&
          box[2] < b[2] + b[4] && b[2] < box[2] + box[4]
      }, TRUE))
      if (hit) next
    }
    placed[[length(placed) + 1]] <- box
    kids <- c(kids, list(grid::textGrob(
      x$cand[[i]][pick$k],
      x = grid::unit(x$x[i], "npc") + grid::unit(off, "pt"),
      y = grid::unit(x$y[i], "npc") + grid::unit(x$dy, "pt"),
      hjust = hj, vjust = vj, rot = r, gp = gp
    )))
  }
  grid::setChildren(x, do.call(grid::gList, kids))
}
