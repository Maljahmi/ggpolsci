#' Plot the result of seat_flow()
#'
#' Draws a [seat_flow()] result as one ggplot. The chart shows seats, not
#' voters: it says who won each seat before and now, not that voters changed
#' their vote. The colors, the paper and the ink follow the theme. Set the
#' look with the `theme` argument; the plot applies it and then hides the grid
#' lines. Adding a complete theme afterwards brings the grid back.
#'
#' @section Types:
#' * `"flow"` (the default): two columns of party blocks, the seats before on
#'   the left and now on the right. The parties are in the same order on both
#'   sides, the order in which the ribbons cross least (with up to 6 parties
#'   every order is tried; ties keep the party with most seats at the bottom).
#'   "Other", the independents, the Speaker, "New seat" and "Abolished" stay
#'   at the top. A ribbon joins the blocks for each pair of parties. Ribbons of
#'   seats a party held are pale, in the party's color; ribbons of seats that
#'   changed hands are drawn in the color of the party that took the seat.
#'   Changes of fewer than 1.5% of the seats are fainter and have no label, so
#'   that the large moves stand out; the caption says so. Among those, the seats in redrawn
#'   districts are outlined in the ink, so a reader can see how many of the
#'   changes may be due to new maps. Ribbons of new seats and of abolished
#'   seats are not changes of hands: they are drawn in the neutral shade of
#'   "New seat" or "Abolished", fainter, with no outline. Each block is labeled
#'   with the party and its seats (when the labels of a side cannot all fit,
#'   only its blocks of 2% of the seats or more). The ribbons carry labels on
#'   their middle: "Rep to Dem 11 (7 redrawn)" in bold for seats that changed
#'   hands, and "Dem kept 204" in plain text for held seats of 1.5% of the
#'   seats or more. When they cannot all fit, the held labels go first, then
#'   all of them.
#' * `"matrix"`: a table of the party before (rows) by the party now
#'   (columns), with the seats in each cell. Seats that changed hands are
#'   filled in the color of the party that took them; seats that were held (the
#'   diagonal) are in a muted fill. Better than the flow when there are many
#'   parties.
#'
#' @section Views:
#' `view = "changed"` draws only the seats that changed hands: the left side is
#' the party that lost each seat and the right side the party that won it, so
#' the two sides may have different orders (each is sorted to make the ribbons
#' cross less). It shows where the changes went without the large ribbons of
#' seats that stayed put. With no seat that changed hands, the full flow is
#' drawn, with a message. [seat_flow_widget()] draws both views in one
#' interactive chart, with buttons to switch.
#'
#' @section Colors:
#' The party colors come from [party_table], looked up with [party_colors()].
#' The country is the one given to [seat_flow()], kept with the result (it is
#' lost when a row subset or a dplyr verb makes a new data frame, and then
#' `country` here gives it again). Parties that are not found are gray, with
#' the usual message. "New seat", "Abolished", "Other", "Independent", "Ind"
#' and "Speaker" are not parties: they get fixed shades of the theme's ink, and
#' no message.
#'
#' @section Redrawn districts:
#' With `redrawn` in [seat_flow()], the flow outlines the seats that changed
#' hands in redrawn districts (the seats held in them are not outlined) and the
#' caption counts them. Without `redrawn`, the caption says nothing about
#' redrawn districts. A flip in a redrawn district is the
#' same district number under a new map, and may follow the map more than the
#' voters. In [us_house_2024] these are AL, GA, LA, NC and NY; in Georgia
#' GA-06 and GA-07 were renumbered.
#'
#' @param object A result of [seat_flow()].
#' @param type `"flow"` (the default) or `"matrix"`.
#' @param country The country used to find the party colors. `NULL` (the
#'   default) uses the one that [seat_flow()] kept in the result.
#' @param labels Whether the flow labels its blocks with the party and its
#'   seats, and its ribbons with their counts (default `TRUE`). Not used by the
#'   matrix.
#' @param theme A complete ggplot2 theme, `theme_polsci()` by default. The
#'   paper and ink of the theme are those of the plot.
#' @param view `"all"` (the default) for all the seats, or `"changed"` for only
#'   the seats that changed hands. See the Views section. Not used by the
#'   matrix.
#' @param periods The labels of the two elections, before and now, such as
#'   `c("2019", "2024")`. The default is `c("Before", "Now")`.
#' @param lump Parties with fewer seats than this, both before and now, are
#'   drawn together as "Other" (default 0: none). It keeps a flow with many
#'   small parties readable. A seat that went from one of them to another
#'   still counts as a change of hands.
#' @param ... Not used.
#' @return A ggplot object.
#' @family seat flow
#' @seealso [seat_flow()]
#' @examples
#' flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
#'                   country = "USA", redrawn = redrawn)
#' ggplot2::autoplot(flow)
#' ggplot2::autoplot(flow, periods = c("2022", "2024"))
#' ggplot2::autoplot(flow, view = "changed", periods = c("2022", "2024"))
#' ggplot2::autoplot(flow, type = "matrix")
#' @exportS3Method ggplot2::autoplot
autoplot.ggpolsci_seat_flow <- function(object, type = c("flow", "matrix"), country = NULL,
                                        labels = TRUE, theme = theme_polsci(),
                                        view = c("all", "changed"), periods = c("Before", "Now"),
                                        lump = 0, ...) {
  type <- check_autoplot_type(type, c("flow", "matrix"))
  check_autoplot_theme(theme)
  if (!(is.logical(labels) && length(labels) == 1L && !is.na(labels))) {
    cli::cli_abort("autoplot(): `labels` must be TRUE or FALSE.",
                   class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  view <- check_seat_flow_view(view, "autoplot")
  check_seat_flow_periods(periods, "autoplot")
  check_seat_flow_lump(lump, "autoplot")
  pd <- seat_flow_plot_data(object, country, theme, lump)
  if (type == "matrix") return(plot_seat_flow_matrix(pd, theme, periods))
  if (view == "changed") pd <- seat_flow_changed_only(pd, "autoplot")
  if (identical(pd$view, "changed")) {
    sides <- seat_flow_order_sides(pd$fl, pd$cats)
    pd$cats <- sides$left
    pd$cats_right <- sides$right
  } else {
    pd$cats <- seat_flow_order(pd$fl, pd$cats)
  }
  plot_seat_flow(pd, labels, theme, periods)
}

check_seat_flow_view <- function(view, fn) {
  ok <- c("all", "changed")
  if (identical(view, ok)) return("all")
  if (!(is.character(view) && length(view) == 1L && !is.na(view) && view %in% ok)) {
    msg <- paste0(fn, "(): `view` must be \"all\" or \"changed\".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  view
}

check_seat_flow_periods <- function(periods, fn) {
  if (!(is.character(periods) && length(periods) == 2L && !anyNA(periods))) {
    msg <- paste0(fn, "(): `periods` must be two labels, such as c(\"2019\", \"2024\").")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  invisible(periods)
}

check_seat_flow_lump <- function(lump, fn) {
  if (!(is.numeric(lump) && length(lump) == 1L && !is.na(lump) && lump >= 0)) {
    msg <- paste0(fn, "(): `lump` must be one number, 0 or more.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  invisible(lump)
}

# Parties with fewer than `lump` seats both before and now become "Other".
# "New seat" and "Abolished" are never lumped. The rows are summed again by
# party before, party now and whether the seat was held, so a seat that went
# from one small party to another stays a change of hands.
seat_flow_lump <- function(fl, lump) {
  if (lump <= 0) return(fl)
  cats <- unique(c(fl$from, fl$to))
  can <- setdiff(cats, c("New seat", "Abolished", "Other"))
  before <- vapply(can, function(p) sum(fl$seats[fl$from == p]), 0)
  now <- vapply(can, function(p) sum(fl$seats[fl$to == p]), 0)
  small <- can[before < lump & now < lump]
  if (length(small) == 0) return(fl)
  fl$from[fl$from %in% small] <- "Other"
  fl$to[fl$to %in% small] <- "Other"
  key <- paste(fl$from, fl$to, fl$held, sep = "\r")
  keys <- unique(key)
  i <- match(keys, key)
  data.frame(from = fl$from[i], to = fl$to[i],
             seats = as.integer(vapply(keys, function(k) sum(fl$seats[key == k]), 0)),
             held = fl$held[i],
             redrawn = as.integer(vapply(keys, function(k) sum(fl$redrawn[key == k]), 0)),
             stringsAsFactors = FALSE, row.names = NULL)
}

# The view of the seats that changed hands: the other rows are dropped. With
# no seat that changed hands there is nothing to draw, and the full flow is
# drawn instead, with a message.
seat_flow_changed_only <- function(pd, fn) {
  keep <- flow_changed(pd$fl)
  if (!any(keep)) {
    cli::cli_inform(paste0(fn, "(): no seat changed hands, so the flow shows all seats."),
                    class = "ggpolsci_message_flow_view")
    return(pd)
  }
  pd$fl <- pd$fl[keep, , drop = FALSE]
  pd$cats <- pd$cats[pd$cats %in% c(pd$fl$from, pd$fl$to)]
  pd$view <- "changed"
  pd
}

# The weight of the ribbons that cross for one order of the categories (the
# same order on both sides; within a block the ribbons go in the order of the
# party at the other end): the sum, over each pair of ribbons that cross, of
# the product of their seats
seat_flow_crossings <- function(fl, ord, ord_right = ord) {
  if (nrow(fl) < 2) return(0)
  center <- function(side, other) {
    pos <- numeric(nrow(fl))
    top <- 0
    own <- if (side == "from") ord else ord_right
    far <- if (side == "from") ord_right else ord
    for (p in own) {
      e <- which(fl[[side]] == p)
      e <- e[order(match(fl[[other]][e], far))]
      pos[e] <- top + cumsum(fl$seats[e]) - fl$seats[e] / 2
      top <- top + sum(fl$seats[e])
    }
    pos
  }
  a <- center("from", "to")
  b <- center("to", "from")
  cross <- outer(a, a, "-") * outer(b, b, "-") < 0
  sum(outer(fl$seats, fl$seats) * cross) / 2
}

# The order of the categories that makes the ribbons cross least. The parties
# move; "Other", the independents, the Speaker, "New seat" and "Abolished"
# stay at the top. Up to 6 parties every order is tried; with more, two
# neighbors are swapped while that helps. The order by seats (most at the
# bottom) is kept unless another one crosses less.
seat_flow_order <- function(fl, cats) {
  neutral <- c("Other", "Independent", "Ind", "Speaker", "New seat", "Abolished")
  real <- cats[!cats %in% neutral]
  rest <- cats[cats %in% neutral]
  k <- length(real)
  if (k < 3) return(cats)
  cost <- function(o) seat_flow_crossings(fl, c(o, rest))
  best <- real
  best_cost <- cost(real)
  if (k <= 6) {
    for (o in seat_flow_perms(real)) {
      if (best_cost == 0) break
      cc <- cost(o)
      if (cc < best_cost - 1e-9) {
        best <- o
        best_cost <- cc
      }
    }
  } else {
    repeat {
      better <- FALSE
      for (i in seq_len(k - 1)) {
        o <- best
        o[c(i, i + 1)] <- o[c(i + 1, i)]
        cc <- cost(o)
        if (cc < best_cost - 1e-9) {
          best <- o
          best_cost <- cc
          better <- TRUE
        }
      }
      if (!better) break
    }
  }
  c(best, rest)
}

# The orders of the two sides when they may differ (the view of the seats that
# changed hands, where the left side is the party that lost a seat and the
# right side the party that won it): starting from the best common order, each
# side in turn is sorted by the mean height of the ribbons at its other end
# (weighted by seats), while that makes the ribbons cross less.
seat_flow_order_sides <- function(fl, cats) {
  neutral <- c("Other", "Independent", "Ind", "Speaker", "New seat", "Abolished")
  left <- seat_flow_order(fl, cats)
  right <- left
  best <- seat_flow_crossings(fl, left, right)
  center <- function(side, other, own, far) {
    pos <- numeric(nrow(fl))
    top <- 0
    for (p in own) {
      e <- which(fl[[side]] == p)
      e <- e[order(match(fl[[other]][e], far))]
      pos[e] <- top + cumsum(fl$seats[e]) - fl$seats[e] / 2
      top <- top + sum(fl$seats[e])
    }
    pos
  }
  resort <- function(own, side, other, far) {
    pos <- center(other, side, far, own)
    real <- own[!own %in% neutral]
    bary <- vapply(real, function(p) {
      e <- fl[[side]] == p
      if (!any(e)) return(Inf)
      sum(pos[e] * fl$seats[e]) / sum(fl$seats[e])
    }, 0)
    c(real[order(bary, seq_along(real))], own[own %in% neutral])
  }
  for (round in 1:3) {
    better <- FALSE
    r2 <- resort(right, "to", "from", left)
    c2 <- seat_flow_crossings(fl, left, r2)
    if (c2 < best - 1e-9) {
      right <- r2
      best <- c2
      better <- TRUE
    }
    l2 <- resort(left, "from", "to", right)
    c2 <- seat_flow_crossings(fl, l2, right)
    if (c2 < best - 1e-9) {
      left <- l2
      best <- c2
      better <- TRUE
    }
    if (!better) break
  }
  list(left = left, right = right)
}

seat_flow_perms <- function(v) {
  if (length(v) <= 1) return(list(v))
  out <- list()
  for (i in seq_along(v)) {
    for (p in seat_flow_perms(v[-i])) out[[length(out) + 1L]] <- c(v[i], p)
  }
  out
}

# The data of both types: the flow table, the colors, and the theme's ink and paper
seat_flow_plot_data <- function(object, country, theme, lump = 0) {
  fn <- "autoplot"
  need_cols <- c("from", "to", "seats", "held", "redrawn")
  miss <- setdiff(need_cols, names(object))
  if (length(miss) > 0) {
    msg <- paste0(fn, "(): the data lacks the columns of seat_flow(): ",
                  paste(miss, collapse = ", "), ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  fl <- as.data.frame(object)[, need_cols]
  fl <- fl[fl$seats > 0, , drop = FALSE]
  fl <- seat_flow_lump(fl, lump)
  if (is.null(country)) country <- attr(object, "country")
  ink <- theme$text$colour
  paper <- paper_or_white(theme$rect$fill)
  if (is.null(ink) || length(ink) != 1L || is.na(ink)) ink <- "black"
  if (length(paper) != 1L) paper <- "white"
  cats <- unique(c(fl$from, fl$to))
  neutral <- c("New seat", "Abolished", "Other", "Independent", "Ind", "Speaker")
  real <- setdiff(cats, neutral)
  colors <- character()
  if (length(real) > 0) {
    cty <- plot_party_country(country, real)
    colors <- coalition_party_colors(real, cty, fn)
  }
  fixed <- c("New seat" = theme_mix(ink, paper, 0.55), "Abolished" = theme_mix(ink, paper, 0.4),
             "Other" = theme_mix(ink, paper, 0.7), "Independent" = theme_mix(ink, paper, 0.7),
             "Ind" = theme_mix(ink, paper, 0.7), "Speaker" = theme_mix(ink, paper, 0.7))
  colors <- c(colors, fixed[setdiff(cats, real)])
  # the party order on both sides: most seats first (at the bottom), then
  # "Other", the independents and the Speaker, "New seat" and "Abolished"
  total <- vapply(cats, function(p) sum(fl$seats[fl$from == p]) + sum(fl$seats[fl$to == p]), 0)
  cats <- cats[order(cats %in% neutral, match(cats, c("Other", "Independent", "Ind", "Speaker", "New seat", "Abolished"), 0L),
                     -total, seq_along(cats))]
  ch <- flow_changed(fl)
  list(fl = fl, cats = cats, colors = colors, ink = ink, paper = paper, view = "all",
       n = sum(fl$seats[fl$to != "Abolished"]), changed = sum(fl$seats[ch]),
       changed_redrawn = sum(fl$redrawn[ch]), redrawn_given = flow_redrawn_given(object))
}

seat_flow_caption <- function(pd, type = c("flow", "matrix"), faint = 0) {
  type <- match.arg(type)
  txt <- if (type == "flow") {
    paste0("Seats, not voters: each ribbon is the seats that went from one party to another.",
           if (identical(pd$view, "changed")) " Seats that a party kept are left out.")
  } else {
    "Seats, not voters: each cell counts the seats that went from the row party to the column party. Diagonal: seats a party kept."
  }
  txt <- wrap_caption(txt)
  if (pd$changed > 0) {
    redr <- if (pd$redrawn_given) {
      paste0(" (", pd$changed_redrawn, " in redrawn districts",
             if (type == "flow") ", outlined", ")")
    } else {
      ""
    }
    paste0(txt, "\n", pd$changed, if (pd$changed == 1) " seat" else " seats", " changed hands",
           redr, ".",
           if (faint > 0) paste0(" Faint ribbons: changes of fewer than ", faint, " seats."))
  } else {
    paste0(txt, "\nNo seat changed hands.")
  }
}

# The blocks of one side: the seats of each category, stacked from the bottom
# with a gap between them and centered on `height`
seat_flow_blocks <- function(seats, cats, gap, height) {
  seats <- seats[cats][!is.na(seats[cats]) & seats[cats] > 0]
  k <- length(seats)
  lo <- (cumsum(seats) - seats) + (seq_len(k) - 1) * gap
  used <- sum(seats) + max(k - 1, 0) * gap
  off <- (height - used) / 2
  data.frame(cat = names(seats), seats = as.numeric(seats), ymin = lo + off,
             ymax = lo + off + seats, stringsAsFactors = FALSE)
}

# The labels of the blocks of each side: every block, spread apart so that
# they do not overlap. A side whose labels cannot all fit labels only its
# blocks of 2% of the seats on the chart or more, at their middle.
seat_flow_block_labels <- function(blocks, height) {
  out <- list()
  for (sd in c("L", "R")) {
    b <- blocks[blocks$side == sd, , drop = FALSE]
    if (nrow(b) == 0) next
    k <- nrow(b)
    dd <- history_dodge(b$y, rep(1, k), rep(1, k), 0.04 * height, 0, height)
    if (dd$fits) {
      b$y <- dd$y
    } else {
      b <- b[b$seats >= 0.02 * sum(b$seats), , drop = FALSE]
    }
    out[[sd]] <- b
  }
  do.call(rbind, out)
}

# The ribbon of one slot: the top and bottom edges join the right edge of a
# left block to the left edge of a right block
seat_flow_ribbon <- function(x0, x1, l0, l1, r0, r1, id, col) {
  top <- ribbon_edge(x0, x1, l1, r1)
  bot <- ribbon_edge(x0, x1, l0, r0)
  data.frame(x = c(top$x, rev(bot$x)), y = c(top$y, rev(bot$y)), id = id, col = col,
             stringsAsFactors = FALSE)
}

# The count labels of the ribbons of seats that changed hands, at the middle of
# the chart, spread apart so that they do not overlap. NULL when there are none
# or when they cannot fit.
# The labels of the ribbons, on the middle of each ribbon: "Rep to Dem 11" for
# the seats that changed hands (with "(7 redrawn)" when redrawn was given) and
# "Dem kept 204" for the seats a party held. Faint ribbons have no label. The
# labels are spread apart so that they do not overlap; when they cannot fit,
# the labels of held seats go first, then all of them (NULL).
seat_flow_counts <- function(fl, changed, small, pd, height) {
  lab_ch <- changed & !small
  lab_held <- fl$held & fl$seats >= max(0.015 * pd$n, 1)
  txt <- character(nrow(fl))
  txt[lab_ch] <- paste0(fl$from[lab_ch], " to ", fl$to[lab_ch], " ", fl$seats[lab_ch])
  if (pd$redrawn_given) {
    r <- lab_ch & fl$redrawn > 0
    txt[r] <- paste0(txt[r], " (", fl$redrawn[r], " redrawn)")
  }
  txt[lab_held] <- paste0(fl$from[lab_held], " kept ", fl$seats[lab_held])
  # the middle of the ribbon, where its two ends are halfway
  y <- ((fl$lo + fl$seats / 2) + (fl$ro + fl$seats / 2)) / 2
  gap <- 0.07 * height
  try_fit <- function(keep) {
    if (!any(keep)) return(NULL)
    n <- sum(keep)
    dd <- history_dodge(y[keep], rep(1.5, n), rep(1, n), gap, 0.04 * height, 0.96 * height)
    if (!dd$fits) return(NULL)
    data.frame(x = 1.5, y = dd$y, label = txt[keep], held = fl$held[keep],
               stringsAsFactors = FALSE)
  }
  out <- try_fit(lab_ch | lab_held)
  if (is.null(out)) out <- try_fit(lab_ch)
  out
}

plot_seat_flow <- function(pd, labels, theme, periods = c("Before", "Now")) {
  fl <- pd$fl
  cats <- pd$cats
  w <- 0.12
  total <- sum(fl$seats)
  gap <- 0.012 * total
  left_seats <- tapply(fl$seats, fl$from, sum)
  right_seats <- tapply(fl$seats, fl$to, sum)
  hl <- sum(left_seats) + (length(left_seats) - 1) * gap
  hr <- sum(right_seats) + (length(right_seats) - 1) * gap
  height <- max(hl, hr)
  cats_right <- if (is.null(pd$cats_right)) cats else pd$cats_right
  lb <- seat_flow_blocks(left_seats, cats, gap, height)
  rb <- seat_flow_blocks(right_seats, cats_right, gap, height)
  # slots in each block: the ribbons of a block go in the order of the party
  # at the other end, so that they cross as little as possible
  fl$li <- match(fl$from, cats)
  fl$ri <- match(fl$to, cats_right)
  fl$lo <- NA_real_
  fl$ro <- NA_real_
  for (p in cats) {
    e <- which(fl$from == p)
    e <- e[order(fl$ri[e])]
    base <- lb$ymin[match(p, lb$cat)]
    fl$lo[e] <- base + cumsum(fl$seats[e]) - fl$seats[e]
  }
  for (p in cats_right) {
    e <- which(fl$to == p)
    e <- e[order(fl$li[e])]
    base <- rb$ymin[match(p, rb$cat)]
    fl$ro[e] <- base + cumsum(fl$seats[e]) - fl$seats[e]
  }
  x0 <- 1 + w / 2
  x1 <- 2 - w / 2
  held_rows <- list()
  neutral_rows <- list()
  new_rows <- list()
  red_rows <- list()
  faint_rows <- list()
  red_faint_rows <- list()
  changed <- flow_changed(fl)
  # changes of under 1.5% of the seats are faint and have no label, so that
  # the large moves stand out
  small <- changed & fl$seats < 0.015 * pd$n
  faint_n <- if (any(small)) ceiling(0.015 * pd$n) else 0
  for (i in seq_len(nrow(fl))) {
    r <- fl[i, ]
    if (r$held) {
      held_rows[[length(held_rows) + 1L]] <- seat_flow_ribbon(
        x0, x1, r$lo, r$lo + r$seats, r$ro, r$ro + r$seats, paste0("h", i),
        pd$colors[[r$from]])
    } else if (!changed[i]) {
      # a new or an abolished seat did not change hands: its neutral shade, no outline
      shade <- if (r$from == "New seat") "New seat" else "Abolished"
      neutral_rows[[length(neutral_rows) + 1L]] <- seat_flow_ribbon(
        x0, x1, r$lo, r$lo + r$seats, r$ro, r$ro + r$seats, paste0("n", i),
        pd$colors[[shade]])
    } else {
      col <- pd$colors[[r$to]]
      # not redrawn below, redrawn above, in the same order at both ends
      plain <- r$seats - r$redrawn
      if (plain > 0 && small[i]) {
        faint_rows[[length(faint_rows) + 1L]] <- seat_flow_ribbon(
          x0, x1, r$lo, r$lo + plain, r$ro, r$ro + plain, paste0("f", i), col)
      } else if (plain > 0) {
        new_rows[[length(new_rows) + 1L]] <- seat_flow_ribbon(
          x0, x1, r$lo, r$lo + plain, r$ro, r$ro + plain, paste0("c", i), col)
      }
      if (r$redrawn > 0 && small[i]) {
        red_faint_rows[[length(red_faint_rows) + 1L]] <- seat_flow_ribbon(
          x0, x1, r$lo + plain, r$lo + r$seats, r$ro + plain, r$ro + r$seats,
          paste0("q", i), col)
      } else if (r$redrawn > 0) {
        red_rows[[length(red_rows) + 1L]] <- seat_flow_ribbon(
          x0, x1, r$lo + plain, r$lo + r$seats, r$ro + plain, r$ro + r$seats,
          paste0("r", i), col)
      }
    }
  }
  bind <- function(l) if (length(l) == 0) NULL else do.call(rbind, l)
  held <- bind(held_rows)
  neut <- bind(neutral_rows)
  plain <- bind(new_rows)
  redr <- bind(red_rows)
  faint <- bind(faint_rows)
  redf <- bind(red_faint_rows)
  blocks <- rbind(
    data.frame(lb, xmin = 1 - w / 2, xmax = 1 + w / 2, side = "L", stringsAsFactors = FALSE),
    data.frame(rb, xmin = 2 - w / 2, xmax = 2 + w / 2, side = "R", stringsAsFactors = FALSE)
  )
  blocks$col <- pd$colors[blocks$cat]
  poly <- function(d, alpha, colour = NA, linewidth = 0.5) {
    if (is.null(d)) return(NULL)
    ggplot2::geom_polygon(ggplot2::aes(x = .data$x, y = .data$y, group = .data$id,
                                       fill = .data$col),
                          data = d, alpha = alpha, colour = colour, linewidth = linewidth,
                          inherit.aes = FALSE)
  }
  p <- ggplot2::ggplot() +
    poly(held, 0.25) +
    poly(neut, 0.5) +
    poly(faint, 0.45) +
    poly(plain, 0.9) +
    poly(redf, 0.45, colour = pd$ink, linewidth = 0.4) +
    poly(redr, 0.9, colour = pd$ink, linewidth = 0.4) +
    ggplot2::geom_rect(
      ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = .data$ymin,
                   ymax = .data$ymax, fill = .data$col),
      data = blocks, colour = pd$paper, linewidth = 0.2, inherit.aes = FALSE) +
    ggplot2::scale_fill_identity()
  if (labels) {
    blocks$label <- paste(blocks$cat, blocks$seats)
    blocks$y <- (blocks$ymin + blocks$ymax) / 2
    lab <- seat_flow_block_labels(blocks, height)
    lab$x <- ifelse(lab$side == "L", lab$xmin - 0.02, lab$xmax + 0.02)
    lab$h <- ifelse(lab$side == "L", 1, 0)
    p <- p + ggplot2::geom_text(
      ggplot2::aes(x = .data$x, y = .data$y, label = .data$label, hjust = .data$h,
                   size = ggplot2::from_theme(0.8 * fontsize)),
      data = lab, inherit.aes = FALSE)
    cnt <- seat_flow_counts(fl, changed, small, pd, height)
    if (!is.null(cnt)) {
      cnt$face <- ifelse(cnt$held, "plain", "bold")
      p <- p + ggplot2::geom_label(
        ggplot2::aes(x = .data$x, y = .data$y, label = .data$label, fontface = .data$face,
                     size = ggplot2::from_theme(0.8 * fontsize)),
        data = cnt, fill = pd$paper, colour = pd$ink, alpha = 0.9, border.colour = NA,
        label.padding = grid::unit(0.15, "lines"), inherit.aes = FALSE)
    }
  }
  xlab <- if (identical(pd$view, "changed")) {
    paste0(periods, c("\nlost by", "\nwon by"))
  } else {
    periods
  }
  p +
    ggplot2::scale_x_continuous(breaks = c(1, 2), labels = xlab,
                                limits = c(0.55, 2.45), expand = c(0, 0)) +
    ggplot2::scale_y_continuous(breaks = NULL, expand = ggplot2::expansion(mult = 0.02)) +
    ggplot2::labs(x = NULL, y = NULL, caption = seat_flow_caption(pd, "flow", faint_n)) +
    theme +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.ticks = ggplot2::element_blank())
}

plot_seat_flow_matrix <- function(pd, theme, periods = c("Before", "Now")) {
  fl <- pd$fl
  # one row per pair of parties: after lump, "Other" to "Other" can have a
  # held row and a changed row
  pair <- paste(fl$from, fl$to, sep = "\r")
  first <- !duplicated(pair)
  fl$seats[first] <- vapply(pair[first], function(k) sum(fl$seats[pair == k]), 0)
  fl <- fl[first, , drop = FALSE]
  cats <- pd$cats
  froms <- cats[cats %in% fl$from]
  tos <- cats[cats %in% fl$to]
  grid <- expand.grid(from = froms, to = tos, stringsAsFactors = FALSE)
  m <- match(paste(grid$from, grid$to, sep = "
"), paste(fl$from, fl$to, sep = "
"))
  grid$seats <- fl$seats[m]
  grid$held <- grid$from == grid$to
  zero <- is.na(grid$seats)
  edge <- pd$paper
  light <- theme_mix(pd$ink, pd$paper, 0.88)
  grid$fill <- ifelse(grid$held, light, pd$colors[grid$to])
  grid$alpha <- ifelse(grid$held, 1, 0.8)
  grid$fill[zero] <- theme_mix(pd$ink, pd$paper, 0.96)
  grid$alpha[zero] <- 1
  # the fill as seen on the paper, to pick the label color with more contrast
  seen <- vapply(seq_len(nrow(grid)), function(i) {
    rgb_hex(mix_color(grid$fill[i], pd$paper, 1 - grid$alpha[i]))
  }, "")
  grid$text <- ink_on(seen, pd$ink, pd$paper)
  grid$label <- ifelse(zero, "", as.character(grid$seats))
  grid$yy <- factor(grid$from, levels = rev(froms))
  grid$xx <- factor(grid$to, levels = tos)
  ggplot2::ggplot(grid, ggplot2::aes(x = .data$xx, y = .data$yy)) +
    ggplot2::geom_tile(ggplot2::aes(fill = .data$fill, alpha = .data$alpha),
                       colour = edge, linewidth = 0.8) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label, colour = .data$text,
                                    size = ggplot2::from_theme(fontsize))) +
    ggplot2::scale_fill_identity() +
    ggplot2::scale_alpha_identity() +
    ggplot2::scale_colour_identity() +
    ggplot2::scale_x_discrete(position = "top", expand = c(0, 0)) +
    ggplot2::scale_y_discrete(expand = c(0, 0)) +
    ggplot2::labs(x = periods[2], y = periods[1], caption = seat_flow_caption(pd, "matrix")) +
    theme +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.title.x.top = ggplot2::element_text(margin = ggplot2::margin(b = 6)),
                   axis.ticks = ggplot2::element_blank())
}
