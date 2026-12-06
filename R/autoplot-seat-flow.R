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
#'   the left and now on the right, with the same party order on both sides
#'   (the party with most seats at the bottom). A ribbon joins the blocks for
#'   each pair of parties. Ribbons of seats a party held are faint, in the
#'   party's color; ribbons of seats that changed hands are drawn in the color
#'   of the party that took the seat. Among those, the seats in redrawn
#'   districts are outlined in the ink, so a reader can see how many of the
#'   changes may be due to new maps. Ribbons of new seats and of abolished
#'   seats are not changes of hands: they are drawn in the neutral shade of
#'   "New seat" or "Abolished", fainter, with no outline. Blocks of 2% of the
#'   seats or more are labeled with the party and its seats, and each pair of
#'   parties with seats that changed hands has a count on its ribbon (such as
#'   "11 Rep to Dem, 7 redrawn"); the counts are left out when there are too
#'   many to fit.
#' * `"matrix"`: a table of the party before (rows) by the party now
#'   (columns), with the seats in each cell. Seats that changed hands are
#'   filled in the color of the party that took them; seats that were held (the
#'   diagonal) are in a muted fill. Better than the flow when there are many
#'   parties.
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
#' @param ... Not used.
#' @return A ggplot object.
#' @family seat flow
#' @seealso [seat_flow()]
#' @examples
#' flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
#'                   country = "USA", redrawn = redrawn)
#' ggplot2::autoplot(flow)
#' ggplot2::autoplot(flow, type = "matrix")
#' @exportS3Method ggplot2::autoplot
autoplot.ggpolsci_seat_flow <- function(object, type = c("flow", "matrix"), country = NULL,
                                        labels = TRUE, theme = theme_polsci(), ...) {
  type <- check_autoplot_type(type, c("flow", "matrix"))
  check_autoplot_theme(theme)
  if (!(is.logical(labels) && length(labels) == 1L && !is.na(labels))) {
    cli::cli_abort("autoplot(): `labels` must be TRUE or FALSE.",
                   class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  pd <- seat_flow_plot_data(object, country, theme)
  if (type == "flow") plot_seat_flow(pd, labels, theme) else plot_seat_flow_matrix(pd, theme)
}

# The data of both types: the flow table, the colors, and the theme's ink and paper
seat_flow_plot_data <- function(object, country, theme) {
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
  list(fl = fl, cats = cats, colors = colors, ink = ink, paper = paper,
       n = sum(fl$seats[fl$to != "Abolished"]), changed = sum(fl$seats[ch]),
       changed_redrawn = sum(fl$redrawn[ch]), redrawn_given = flow_redrawn_given(object))
}

seat_flow_caption <- function(pd, type = c("flow", "matrix")) {
  type <- match.arg(type)
  txt <- if (type == "flow") {
    "Seats, not voters: each ribbon is the seats that went from one party to another."
  } else {
    "Seats, not voters: each cell counts the seats that went from the row party to the column party."
  }
  if (pd$changed > 0) {
    redr <- if (pd$redrawn_given) {
      paste0(" (", pd$changed_redrawn, " in redrawn districts",
             if (type == "flow") ", outlined", ")")
    } else {
      ""
    }
    paste0(txt, " ", pd$changed, if (pd$changed == 1) " seat" else " seats", " changed hands",
           redr, ".")
  } else {
    paste0(txt, " No seat changed hands.")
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
seat_flow_counts <- function(fl, changed, pd, height) {
  ch <- fl[changed, , drop = FALSE]
  if (nrow(ch) == 0) return(NULL)
  txt <- paste0(ch$seats, " ", ch$from, " to ", ch$to)
  if (pd$redrawn_given) {
    txt <- paste0(txt, ifelse(ch$redrawn > 0, paste0(", ", ch$redrawn, " redrawn"), ""))
  }
  # the middle of the ribbon, where its two ends are halfway
  y <- ((ch$lo + ch$seats / 2) + (ch$ro + ch$seats / 2)) / 2
  gap <- 0.07 * height
  dd <- history_dodge(y, rep(1.5, nrow(ch)), rep(1, nrow(ch)), gap, 0.04 * height, 0.96 * height)
  if (!dd$fits) return(NULL)
  data.frame(x = 1.5, y = dd$y, label = txt, stringsAsFactors = FALSE)
}

plot_seat_flow <- function(pd, labels, theme) {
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
  lb <- seat_flow_blocks(left_seats, cats, gap, height)
  rb <- seat_flow_blocks(right_seats, cats, gap, height)
  # slots in each block: the ribbons of a block go in the order of the party
  # at the other end, so that they cross as little as possible
  fl$li <- match(fl$from, cats)
  fl$ri <- match(fl$to, cats)
  fl$lo <- NA_real_
  fl$ro <- NA_real_
  for (p in cats) {
    e <- which(fl$from == p)
    e <- e[order(fl$ri[e])]
    base <- lb$ymin[match(p, lb$cat)]
    fl$lo[e] <- base + cumsum(fl$seats[e]) - fl$seats[e]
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
  changed <- flow_changed(fl)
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
      if (plain > 0) {
        new_rows[[length(new_rows) + 1L]] <- seat_flow_ribbon(
          x0, x1, r$lo, r$lo + plain, r$ro, r$ro + plain, paste0("c", i), col)
      }
      if (r$redrawn > 0) {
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
    poly(plain, 0.9) +
    poly(redr, 0.9, colour = pd$ink, linewidth = 0.4) +
    ggplot2::geom_rect(
      ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = .data$ymin,
                   ymax = .data$ymax, fill = .data$col),
      data = blocks, colour = pd$paper, linewidth = 0.2, inherit.aes = FALSE) +
    ggplot2::scale_fill_identity()
  if (labels) {
    blocks$label <- paste(blocks$cat, blocks$seats)
    lab <- blocks[blocks$seats >= 0.02 * pd$n, , drop = FALSE]
    lab$x <- ifelse(lab$side == "L", lab$xmin - 0.02, lab$xmax + 0.02)
    lab$y <- (lab$ymin + lab$ymax) / 2
    lab$h <- ifelse(lab$side == "L", 1, 0)
    p <- p + ggplot2::geom_text(
      ggplot2::aes(x = .data$x, y = .data$y, label = .data$label, hjust = .data$h,
                   size = ggplot2::from_theme(0.8 * fontsize)),
      data = lab, inherit.aes = FALSE)
    cnt <- seat_flow_counts(fl, changed, pd, height)
    if (!is.null(cnt)) {
      p <- p + ggplot2::geom_label(
        ggplot2::aes(x = .data$x, y = .data$y, label = .data$label,
                     size = ggplot2::from_theme(0.8 * fontsize)),
        data = cnt, fill = pd$paper, colour = pd$ink, alpha = 0.9, border.colour = NA,
        label.padding = grid::unit(0.15, "lines"), inherit.aes = FALSE)
    }
  }
  p +
    ggplot2::scale_x_continuous(breaks = c(1, 2), labels = c("Before", "Now"),
                                limits = c(0.55, 2.45), expand = c(0, 0)) +
    ggplot2::scale_y_continuous(breaks = NULL, expand = ggplot2::expansion(mult = 0.02)) +
    ggplot2::labs(x = NULL, y = NULL, caption = seat_flow_caption(pd, "flow")) +
    theme +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.ticks = ggplot2::element_blank())
}

plot_seat_flow_matrix <- function(pd, theme) {
  fl <- pd$fl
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
  grid$text <- ifelse(contrast_ratio(seen, pd$ink) >= contrast_ratio(seen, pd$paper),
                      pd$ink, pd$paper)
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
    ggplot2::labs(x = "Now", y = "Before", caption = seat_flow_caption(pd, "matrix")) +
    theme +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.ticks = ggplot2::element_blank())
}
