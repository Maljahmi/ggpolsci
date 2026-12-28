#' Plot the result of coalition_options()
#'
#' Draws the coalitions of a [coalition_options()] result as one ggplot, the
#' smallest coalition first (at the top). Both types mark the majority with the
#' two-tone line of the seat charts (ink dashes on a band of the theme's paper)
#' and write how many seats each coalition holds over it, such as `+12 over`.
#' The colors, the paper and the ink follow the theme. Set the look with the
#' `theme` argument, for example `theme = theme_polsci(paper = "grey10", ink =
#' "grey90")`: the plot applies it and then hides the grid lines that would
#' run through the dots and labels. Adding a complete theme to the plot
#' afterwards brings the grid back.
#'
#' @section Types:
#' * `"matrix"` (the default): one row for each coalition and one column for
#'   each party, from left to right. A member is a filled dot in the party's
#'   color; a party that is not a member is a hollow ring of the paper's color
#'   with a thin outline. An ink line joins the members of a row, so a gap in
#'   the line shows a party that is skipped. On the right, a seat bar of the
#'   members' seats, in party colors, has the majority line.
#' * `"bars"`: horizontal bars of the seats of each coalition, one segment
#'   for each member in party colors, with the majority line and the coalition
#'   labels on the axis. The name of the party and its seats are written in
#'   each segment that has room for them, so the bars read in black and white.
#'
#' @section Colors:
#' The party colors come from [party_table], looked up with
#' [party_colors()]. The country is the one given to [coalition_options()],
#' kept with the result; it is lost when a row subset or a dplyr verb makes a
#' new data frame, and then `country` here gives it again. Parties that are not
#' found are gray, with the usual message. In the seat bars, a party color
#' that hardly stands out from the paper (a WCAG contrast below 1.5, such as
#' the black of the CDU on a dark paper) is outlined in the ink, as in
#' [geom_seatbar()].
#'
#' @section What this does not do:
#' It shows the coalitions that `coalition_options()` found, nothing else:
#' not which are likely. With more than `n` coalitions, it shows the `n`
#' smallest (ties by label) and says so in the caption. A result with no
#' coalitions has nothing to plot, and the function stops.
#'
#' @param object A result of [coalition_options()].
#' @param type `"matrix"` (the default) or `"bars"`.
#' @param n The most coalitions to show, a whole number of 1 or more. The
#'   default is 15.
#' @param country The country (or the countries, as for [party_colors()]) used
#'   to find the party colors. `NULL` (the default) uses the one that
#'   [coalition_options()] kept in the result.
#' @param theme A complete ggplot2 theme, `theme_polsci()` by default. The
#'   paper and ink of the theme are those of the plot.
#' @param ... Not used.
#' @return A ggplot object.
#' @family coalitions
#' @seealso [coalition_options()], [geom_seatbar()]
#' @examples
#' de <- subset(elections_example, country == "DEU" & seats > 0)
#' co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
#'                         blocs = list("CDU/CSU" = c("CDU", "CSU")))
#' ggplot2::autoplot(co)
#' ggplot2::autoplot(co, type = "bars")
#' @exportS3Method ggplot2::autoplot
autoplot.ggpolsci_coalitions <- function(object, type = c("matrix", "bars"), n = 15,
                                         country = NULL, theme = theme_polsci(), ...) {
  fn <- "autoplot"
  type <- check_autoplot_type(type, c("matrix", "bars"))
  n <- check_autoplot_n(n)
  pd <- coalition_plot_data(object, n, country, fn)
  check_autoplot_theme(theme)
  if (type == "matrix") plot_coalition_matrix(pd, theme) else plot_coalition_bars(pd, theme)
}

# `type` out of the allowed types `ok`; the whole vector of defaults gives the first
check_autoplot_type <- function(type, ok) {
  if (identical(type, ok)) return(ok[1])
  if (is.character(type) && length(type) == 1L && !is.na(type) && type %in% ok) {
    return(type)
  }
  quoted <- paste0("\"", ok, "\"")
  opts <- if (length(ok) == 2L) paste(quoted, collapse = " or ") else
    paste0(paste(utils::head(quoted, -1), collapse = ", "), " or ", utils::tail(quoted, 1))
  cli::cli_abort(paste0("autoplot(): `type` must be ", opts, "."), call = NULL)
}

check_autoplot_theme <- function(theme) {
  if (!inherits(theme, "ggplot2::theme")) {
    cli::cli_abort("autoplot(): `theme` must be a complete ggplot2 theme, such as theme_polsci().",
                   call = NULL)
  }
  invisible(theme)
}

check_autoplot_n <- function(n) {
  ok <- is.numeric(n) && length(n) == 1L && is.finite(n) && abs(n - round(n)) < 1e-8 &&
    n >= 1
  if (!ok) {
    cli::cli_abort("autoplot(): `n` must be a whole number of 1 or more.", call = NULL)
  }
  as.integer(round(n))
}

# The coalitions to draw (the `n` smallest), their rows of members, the
# party order and the party colors
coalition_plot_data <- function(object, n, country, fn) {
  need_cols <- c("coalition", "label", "party", "seats", "total_seats", "chamber_seats",
                 "need", "seats_over_majority")
  miss <- setdiff(need_cols, names(object))
  if (length(miss) > 0) {
    msg <- paste0(fn, "(): the data lacks the columns of coalition_options(): ",
                  paste(miss, collapse = ", "), ".")
    cli::cli_abort("{msg}", call = NULL)
  }
  co <- as.data.frame(object)
  if (nrow(co) == 0) {
    msg <- paste0(fn, "(): the result has no coalitions to plot.")
    cli::cli_abort(msg, class = "ggpolsci_error_no_coalitions", call = NULL)
  }
  if (is.null(country)) country <- attr(object, "country")
  co$coalition <- droplevels(factor(co$coalition))
  all_levels <- levels(co$coalition)
  shown <- utils::head(all_levels, n)
  co <- co[co$coalition %in% shown, , drop = FALSE]
  co$coalition <- factor(as.character(co$coalition), levels = shown)
  co$party <- droplevels(factor(co$party))
  parties <- levels(co$party)
  # the rows come in coalition order, and the parties of a row in party order
  co <- co[order(as.integer(co$coalition), as.integer(co$party)), , drop = FALSE]
  k <- length(shown)
  first <- !duplicated(co$coalition)
  coal <- data.frame(
    coalition = shown,
    label = co$label[first],
    y = rev(seq_len(k)),
    total = co$total_seats[first],
    over = co$seats_over_majority[first],
    stringsAsFactors = FALSE
  )
  need <- co$need[1]
  chamber <- co$chamber_seats[1]
  cty <- plot_party_country(country, parties)
  colors <- coalition_party_colors(parties, cty, fn)
  co$y <- coal$y[match(as.character(co$coalition), coal$coalition)]
  co$col <- colors[as.character(co$party)]
  # the seat bar: each member after the ones to its left
  co$start <- stats::ave(co$seats, co$coalition, FUN = function(v) cumsum(v) - v)
  list(co = co, coal = coal, parties = parties, colors = colors, need = need,
       chamber = chamber, k = k, n_all = length(all_levels))
}

# Party colors; when there is no country and the names are ambiguous (made-up
# parties, or a result that lost its country), grays of different lightness
# and a message
coalition_party_colors <- function(parties, country, fn) {
  cols <- if (is.null(country)) {
    tryCatch(unname(party_colors(parties)), error = function(e) NULL)
  } else {
    unname(party_colors(parties, country = country))
  }
  if (is.null(cols)) {
    msg <- paste0(fn, "(): the party names match more than one party, or none could be ",
                  "read, so the parties are shades of gray. Pass `country =` to get party ",
                  "colors.")
    inform_once(msg, class = "ggpolsci_no_party_colors")
    cols <- grDevices::gray.colors(length(parties), start = 0.2, end = 0.8)
  }
  names(cols) <- parties
  cols
}

# `country` for the parties of the plot: a single set as it is, or one entry
# per party out of a list kept under the party names
plot_party_country <- function(country, parties) {
  if (is.null(country)) return(NULL)
  if (is.list(country) && !is.null(names(country)) && length(country) > 1L) {
    got <- country[parties]
    if (anyNA(names(got))) return(NULL)
    return(unname(got))
  }
  country
}

# "Dashed line: majority (316 of 630 seats). Showing the 15 smallest of 40."
coalition_caption <- function(pd) {
  txt <- paste0("Dashed line: majority, ", pd$need, " of ", pd$chamber, " seats.")
  if (pd$n_all > pd$k) {
    txt <- paste0(txt, " Showing the ", pd$k, " smallest of ", pd$n_all, " coalitions.")
  }
  txt
}

over_label <- function(over) {
  ifelse(over == 0, "exactly majority", paste0("+", format(over, trim = TRUE), " over"))
}

# The layers that the two types share: the seat bar of every row, the
# majority line and the "+n over" label
coalition_seat_layers <- function(pd, x0, scale, label_x, names = FALSE) {
  co <- pd$co
  rects <- data.frame(xmin = x0 + co$start * scale,
                      xmax = x0 + (co$start + co$seats) * scale,
                      ymin = co$y - 0.28, ymax = co$y + 0.28, fill = co$col,
                      stringsAsFactors = FALSE)
  map <- ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = .data$ymin,
                      ymax = .data$ymax, fill = .data$fill)
  if (names) {
    rects$name <- as.character(co$party)
    rects$name_seats <- co$seats
    map <- utils::modifyList(map, ggplot2::aes(name = .data$name, name_seats = .data$name_seats))
  }
  coal <- pd$coal
  tick <- data.frame(x = x0 + (pd$need - 0.5) * scale, ymin = coal$y - 0.4,
                     ymax = coal$y + 0.4)
  lab <- data.frame(x = label_x, y = coal$y, label = over_label(coal$over),
                    stringsAsFactors = FALSE)
  list(
    ggplot2::layer(
      geom = GeomCoalitionRect, stat = "identity", position = "identity",
      mapping = map, data = rects, inherit.aes = FALSE, show.legend = FALSE,
      params = list(linewidth = 0.2, tick = tick$x[1])),
    geom_coalition_tick(ggplot2::aes(x = .data$x, ymin = .data$ymin, ymax = .data$ymax), data = tick),
    ggplot2::geom_text(
      ggplot2::aes(x = .data$x, y = .data$y, label = .data$label,
                   size = ggplot2::from_theme(0.8 * fontsize)),
      data = lab, hjust = 0, inherit.aes = FALSE),
    ggplot2::scale_fill_identity()
  )
}

plot_coalition_matrix <- function(pd, theme) {
  P <- length(pd$parties)
  x0 <- P + 1
  width <- max(3, 0.8 * P)
  scale <- width / pd$chamber
  span <- x0 + width - 0.4
  label_x <- x0 + max(pd$coal$total, pd$need) * scale + 0.15
  right <- x0 + width + 0.12 * span
  co <- pd$co
  coal <- pd$coal
  co$x <- match(as.character(co$party), pd$parties)
  # all cells: member or not
  cells <- expand.grid(coalition = coal$coalition, party = pd$parties,
                       stringsAsFactors = FALSE)
  cells$x <- match(cells$party, pd$parties)
  cells$y <- coal$y[match(cells$coalition, coal$coalition)]
  key <- paste(cells$coalition, cells$party)
  cells$member <- key %in% paste(as.character(co$coalition), as.character(co$party))
  cells$col <- pd$colors[cells$party]
  join <- do.call(rbind, lapply(split(co, co$coalition), function(d) {
    data.frame(x = min(d$x), xend = max(d$x), y = d$y[1])
  }))
  join <- join[join$xend > join$x, , drop = FALSE]
  members <- cells[cells$member, , drop = FALSE]
  rings <- cells[!cells$member, , drop = FALSE]
  breaks <- c(seq_len(P), x0 + width / 2)
  labels <- c(pd$parties, "Seats")
  layers <- list(
    ggplot2::geom_segment(
      ggplot2::aes(x = .data$x, xend = .data$xend, y = .data$y, yend = .data$y,
                   colour = ggplot2::from_theme(ink)),
      data = join, linewidth = 0.5, inherit.aes = FALSE),
    ggplot2::geom_point(
      ggplot2::aes(x = .data$x, y = .data$y,
                   fill = ggplot2::from_theme(paper_or_white(paper)),
                   colour = ggplot2::from_theme(theme_mix(ink, paper, 0.7))),
      data = rings, shape = 21, size = 3.4, stroke = 0.5, inherit.aes = FALSE),
    ggplot2::geom_point(
      ggplot2::aes(x = .data$x, y = .data$y, fill = .data$col, colour = ggplot2::from_theme(ink)),
      data = members, shape = 21, size = 3.4, stroke = 0.5, inherit.aes = FALSE)
  )
  ggplot2::ggplot() + layers +
    coalition_seat_layers(pd, x0, scale, label_x) +
    ggplot2::scale_x_continuous(breaks = breaks, labels = labels, position = "top",
                                limits = c(0.4, right), expand = c(0, 0)) +
    ggplot2::scale_y_continuous(breaks = NULL,
                                expand = ggplot2::expansion(add = 0.6)) +
    ggplot2::labs(x = NULL, y = NULL, caption = coalition_caption(pd)) +
    theme +
    ggplot2::theme(panel.grid = ggplot2::element_blank(),
                   axis.ticks = ggplot2::element_blank())
}

plot_coalition_bars <- function(pd, theme) {
  coal <- pd$coal
  chamber <- pd$chamber
  label_x <- max(coal$total, pd$need) + 0.02 * chamber
  ggplot2::ggplot() +
    coalition_seat_layers(pd, 0, 1, label_x, names = TRUE) +
    ggplot2::scale_x_continuous(limits = c(0, chamber * 1.1), expand = c(0, 0),
                                breaks = function(lim) {
                                  b <- pretty(c(0, chamber))
                                  b[b <= chamber]
                                }) +
    ggplot2::scale_y_continuous(breaks = coal$y, labels = coal$label,
                                expand = ggplot2::expansion(add = 0.6)) +
    ggplot2::labs(x = "Seats", y = NULL, caption = coalition_caption(pd)) +
    theme +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                   panel.grid.minor = ggplot2::element_blank())
}

# The seat bar's segments: outlined in the paper, as in geom_seatbar(), or
# in the ink when the fill does not stand out from the paper (contrast below
# 1.5, such as a black party on a dark paper)
#' @noRd
GeomCoalitionRect <- ggplot2::ggproto("GeomCoalitionRect", ggplot2::GeomRect,
  optional_aes = c("name", "name_seats"),
  default_aes = ggplot2::aes(fill = "grey50",
                             colour = ggplot2::from_theme(paper_or_white(paper)),
                             alpha = NA, linewidth = 0.2,
                             linetype = ggplot2::from_theme(bordertype),
                             size = ggplot2::from_theme(0.8 * fontsize),
                             family = ggplot2::from_theme(family),
                             ink = ggplot2::from_theme(ink),
                             paper = ggplot2::from_theme(paper_or_white(paper))),
  draw_panel = function(self, data, panel_params, coord, tick = NULL) {
    rects <- ggplot2::ggproto_parent(ggplot2::GeomRect, self)$draw_panel(
      seat_draw_colors(data, fade = FALSE), panel_params, coord
    )
    if (is.null(data$name)) return(rects)
    # the names, clear of the majority line
    lo <- coord$transform(data.frame(x = data$xmin, y = data$ymin), panel_params)
    hi <- coord$transform(data.frame(x = data$xmax, y = data$ymax), panel_params)
    cut <- coord$transform(data.frame(x = tick, y = data$ymin), panel_params)$x
    grid::grobTree(rects, segment_names_grob(
      lo$x, hi$x, lo$y, hi$y, data$name, data$name_seats, data$fill,
      fontsize = data$size[1] * ggplot2::.pt, family = data$family[1], cut = as.list(cut)
    ))
  }
)

# The majority line of a seat bar: one two-tone segment for each row, drawn
# with the line of the seat charts
geom_coalition_tick <- function(mapping = NULL, data = NULL, ...) {
  ggplot2::layer(geom = GeomCoalitionTick, mapping = mapping, data = data,
                 stat = "identity", position = "identity", show.legend = FALSE,
                 inherit.aes = FALSE, params = list(...))
}

#' @noRd
GeomCoalitionTick <- ggplot2::ggproto("GeomCoalitionTick", ggplot2::Geom,
  required_aes = c("x", "ymin", "ymax"),
  default_aes = ggplot2::aes(ink = ggplot2::from_theme(ink),
                             paper = ggplot2::from_theme(paper_or_white(paper))),
  draw_panel = function(data, panel_params, coord) {
    bottom <- coord$transform(data.frame(x = data$x, y = data$ymin), panel_params)
    top <- coord$transform(data.frame(x = data$x, y = data$ymax), panel_params)
    majority_line(bottom$x, bottom$y, data[1, ], segments = TRUE,
                  x1 = top$x, y1 = top$y)
  }
)
