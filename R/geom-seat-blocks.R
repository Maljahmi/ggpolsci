# Region blocks: a Marimekko of seats. Each region is a column as wide as its
# seats; inside it, each party is a block as tall as its share of the region,
# so the area of a block is the party's seats in the region.

#' @noRd
StatSeatBlocks <- ggplot2::ggproto("StatSeatBlocks", ggplot2::Stat,
  required_aes = c("x|y", "fill", "weight"),
  optional_aes = "lumped",

  setup_data = function(data, params) {
    data$fill <- fill_in_data_order(data$fill)
    ok <- !is.na(data$weight) & !is.na(data$fill)
    if (any(ok)) check_seats(data$weight[ok], "geom_seat_blocks")
    data
  },

  compute_panel = function(data, scales, orientation = "x", order = "seats",
                           party_order = "data", country = NULL) {
    by_frame(data, function(d) {
      blocks_panel(d, scales, orientation, order, party_order, country)
    })
  }
)

# The blocks of one panel (or one state of an animated panel): one row for
# each region and party with seats
blocks_panel <- function(data, scales, orientation, order, party_order,
                         country) {
  flipped <- identical(orientation, "y")
  pos <- if (flipped) data$y else data$x
  sc <- if (flipped) scales$y else scales$x
  if (!is.null(sc) && isTRUE(sc$is_discrete())) {
    lim <- sc$get_limits()
    reg_id <- as.integer(pos)
    reg_name <- lim[reg_id]
    n_reg <- length(lim)
  } else {
    u <- sort(unique(pos))
    reg_id <- match(pos, u)
    reg_name <- as.character(pos)
    n_reg <- length(u)
  }
  fill <- data$fill
  lev <- levels(fill)
  n_lev <- length(lev)
  idx <- as.integer(fill)
  lumped_row <- lumped_flag(data$lumped, nrow(data))
  key <- paste(reg_id, idx)
  first <- !duplicated(key)
  seats <- as.numeric(tapply(data$weight, factor(key, levels = unique(key)), sum))
  cells <- data.frame(reg = reg_id[first], idx = idx[first], n = seats,
                      region = reg_name[first],
                      lumped = as.logical(tapply(lumped_row,
                                                 factor(key, levels = unique(key)),
                                                 any)),
                      stringsAsFactors = FALSE)
  cells <- cells[cells$n > 0, , drop = FALSE]
  if (nrow(cells) == 0) return(data.frame())
  regs <- sort(unique(cells$reg))
  total <- vapply(regs, function(r) sum(cells$n[cells$reg == r]), 0)
  lead <- vapply(regs, function(r) {
    d <- cells[cells$reg == r & !cells$lumped, , drop = FALSE]
    if (nrow(d) == 0) 0 else max(d$n) / sum(cells$n[cells$reg == r])
  }, 0)
  o <- switch(order,
    seats = base::order(-total, regs),
    lead_share = base::order(-lead, -total, regs),
    data = seq_along(regs))
  cols <- stack_spans(total, order = o, from = if (flipped) "end" else "start")
  # the order of the parties inside a column: the levels, or left to right;
  # a lumped party is always last
  rank <- seq_len(n_lev)
  if (identical(party_order, "left_right")) {
    present <- sort(unique(cells$idx))
    ordered <- order_left_right(lev[present], country = country)
    rank[present] <- match(lev[present], ordered)
    rank[-present] <- n_lev + seq_len(n_lev - length(present))
  }
  cells$rank <- rank[cells$idx] + n_lev * as.integer(cells$lumped)
  cells <- cells[base::order(cells$reg, cells$rank), , drop = FALSE]
  cells$region_seats <- total[match(cells$reg, regs)]
  cells$share <- cells$n / cells$region_seats
  cells$lo <- stats::ave(cells$share, cells$reg, FUN = function(v) cumsum(v) - v)
  cells$hi <- cells$lo + cells$share
  cols_start <- cols$start[match(cells$reg, regs)]
  cols_end <- cols$end[match(cells$reg, regs)]
  out <- data.frame(
    fill = factor(lev[cells$idx], levels = lev),
    # stable: the region's place among the regions and the party's among the
    # parties, never a row number
    group = (cells$reg - 1) * n_lev + cells$idx,
    region = cells$region, party = lev[cells$idx], lumped = cells$lumped,
    n = cells$n, share = cells$share, region_seats = cells$region_seats,
    stringsAsFactors = FALSE
  )
  if (flipped) {
    out$xmin <- cells$lo
    out$xmax <- cells$hi
    out$ymin <- cols_start
    out$ymax <- cols_end
    # room on the left for the names of the regions
    out$xend <- -0.45
  } else {
    out$xmin <- cols_start
    out$xmax <- cols_end
    out$ymin <- cells$lo
    out$ymax <- cells$hi
    # room above for the names and totals of the regions
    out$yend <- 1.3
  }
  out$x <- (out$xmin + out$xmax) / 2
  out$y <- (out$ymin + out$ymax) / 2
  out
}

#' @noRd
GeomSeatBlocks <- ggplot2::ggproto("GeomSeatBlocks", ggplot2::GeomRect,
  default_aes = ggplot2::aes(fill = "grey50",
                             colour = ggplot2::from_theme(paper_or_white(paper)),
                             alpha = NA, linewidth = 0.2,
                             linetype = ggplot2::from_theme(bordertype),
                             size = ggplot2::from_theme(0.8 * fontsize),
                             family = ggplot2::from_theme(family),
                             ink = ggplot2::from_theme(ink),
                             paper = ggplot2::from_theme(paper_or_white(paper))),

  draw_key = function(data, params, size) {
    paper <- paper_or_white(rlang::`%||%`(data$paper, "white"))
    data$colour <- low_contrast_outline(rlang::`%||%`(data$fill, "grey50"),
                                        rlang::`%||%`(data$colour, paper), paper,
                                        rlang::`%||%`(data$ink, "black"))
    ggplot2::draw_key_polygon(data, params, size)
  },

  draw_panel = function(self, data, panel_params, coord, orientation = "x",
                        min_label = 0.01, labels = "count") {
    if (!isTRUE(coord$is_linear()) || inherits(coord, "CoordFlip")) {
      cli::cli_abort(paste0("geom_seat_blocks(): needs a Cartesian coord, ",
                            "such as coord_cartesian()."), class = "ggpolsci_error_args", call = NULL)
    }
    if (nrow(data) == 0) return(grid::nullGrob())
    # lumped rows are gray whatever the scale says
    data$fill <- lumped_fill(data$fill, lumped_flag(data$lumped, nrow(data)))
    data <- seat_draw_colors(data)
    rects <- ggplot2::ggproto_parent(ggplot2::GeomRect, self)$draw_panel(
      data, panel_params, coord
    )
    flipped <- identical(orientation, "y")
    ink <- rlang::`%||%`(data$ink[1], "black")
    family <- rlang::`%||%`(data$family[1], "")
    if (is.na(family)) family <- ""
    fontsize <- data$size[1] * ggplot2::.pt
    lo <- coord$transform(data.frame(x = data$xmin, y = data$ymin), panel_params)
    hi <- coord$transform(data.frame(x = data$xmax, y = data$ymax), panel_params)
    kids <- list(rects)
    # labels in the blocks that are big enough, in black or white, whichever
    # stands out more from the fill
    # (whole numbers, also between two states of an animation)
    n_seats <- round(data$n)
    grand <- sum(data$region_seats[!duplicated(data$region)])
    big <- which(data$n >= min_label * grand)
    if (labels != "none" && length(big) > 0) {
      cand <- lapply(big, function(i) {
        what <- if (labels == "count") {
          as.character(n_seats[i])
        } else {
          paste0(round(100 * data$share[i]), "%")
        }
        name <- data$party[i]
        c(paste(name, what), paste(name, what), name, name)
      })
      kids <- c(kids, list(fit_labels_grob(
        (lo$x[big] + hi$x[big]) / 2, (lo$y[big] + hi$y[big]) / 2, cand,
        rot = rep(list(c(0, 90, 0, 90)), length(big)), center = TRUE,
        room_w = 0.9 * abs(hi$x[big] - lo$x[big]), room_h = abs(hi$y[big] - lo$y[big]),
        col = ink_on(data$fill[big]),
        fontsize = fontsize, family = family
      )))
    }
    # the name and the seat total of each region: above its column, or to the
    # left of its row
    cols <- !duplicated(data$region)
    nm <- data$region[cols]
    tot <- round(data$region_seats[cols])
    if (flipped) {
      edge <- coord$transform(data.frame(x = rep(0, sum(cols)),
                                         y = (data$ymin[cols] + data$ymax[cols]) / 2),
                              panel_params)
      # a thin row (a small region) keeps its name: room of at least 3% of the panel
      h <- pmax(abs(hi$y - lo$y)[cols], 0.03)
      head <- fit_labels_grob(
        edge$x, edge$y,
        lapply(seq_along(nm), function(i) c(paste(nm[i], tot[i]), as.character(tot[i]))),
        hjust = 1, vjust = 0.5, room_h = h, col = ink, fontsize = fontsize,
        family = family, dx = 4, bounded = TRUE
      )
    } else {
      top <- coord$transform(data.frame(x = (data$xmin[cols] + data$xmax[cols]) / 2,
                                        y = rep(1, sum(cols))), panel_params)
      w <- abs(hi$x - lo$x)[cols]
      head <- fit_labels_grob(
        top$x, top$y,
        lapply(seq_along(nm), function(i) {
          c(paste(nm[i], tot[i]), paste(nm[i], tot[i]), as.character(tot[i]))
        }),
        rot = lapply(seq_along(nm), function(i) c(0, 90, 0)),
        hjust = 0.5, vjust = 0, room_w = w, col = ink, fontsize = fontsize,
        family = family, dy = 3, bounded = TRUE
      )
    }
    do.call(grid::grobTree, c(kids, list(head)))
  }
)

#' Region blocks: seats by region and party, area equal to seats
#'
#' A ggplot2 layer that draws a Marimekko of the seats of a parliament: one
#' column for each region, as wide as the region's seats, and inside it one
#' block for each party, as tall as the party's share of the region's seats.
#' The area of a block is therefore the party's seats in the region, and the
#' area of a column its seats. Map `x` to the region (or `y`, with
#' `orientation = "y"`), `fill` to the party and `weight` to the seats of the
#' party in the region. One row is one party in one region; a party with no
#' seats in a region has no block.
#'
#' @section Area is seats:
#' The width of a column is its seats and the height of a block its share,
#' both on the data scale (seats on the long axis, a share from 0 to 1 on the
#' other), so `(xmax - xmin) * (ymax - ymin)` of every block in
#' [ggplot2::layer_data()] is the party's seats in the region. The layer
#' draws seats, not voters: a region of 18 seats is narrow, whatever its
#' population. Blocks are outlined in the paper of the theme, with no gaps.
#'
#' @section Order:
#' `order` sets the order of the regions: `"seats"` (the default) puts the
#' regions with most seats first, `"lead_share"` the regions where the leading
#' party has the highest share of the seats first, and `"data"` keeps the
#' order of the region scale (the order of the data for text, the levels for a
#' factor). The leading party is never a lumped row. `party_order` sets the
#' order of the blocks in a column, from the bottom (or the left): `"data"`
#' follows the levels of `fill`, and `"left_right"` follows the left-right
#' score of the party table (use `country` to say which country's parties
#' these are). A lumped party comes last.
#'
#' @section Labels:
#' A block whose seats are at least `min_label` of all the seats gets a label
#' if the label fits in the block (measured with grid when the chart is drawn):
#' the party and its seats (`labels = "count"`) or its share of the region
#' (`"share"`). A block too narrow for that has the text running up, then the
#' name alone; a block with no room for its name has no label. The names make the chart readable in
#' black and white. Above each
#' column (or to the left of each row, with `orientation = "y"`) sits the
#' name of the region and its seat total, written on the side or cut down to
#' the total when the column is narrow. A column too narrow for even the total
#' is not labeled: use `orientation = "y"` on a narrow page, or read the
#' totals from the data. The hidden aesthetic `lumped` draws a pooled row in
#' gray, as in [geom_seat_vote()].
#'
#' @section Axes:
#' The region is a position on a discrete axis, but the columns are placed by
#' their seats, so the discrete labels would not line up with them. The layer
#' names each region itself: hide the labels of the axis (for example
#' `theme(axis.text.x = element_blank(), axis.ticks.x = element_blank(),
#' panel.grid.major.x = element_blank())`), and set
#' `scale_y_continuous(expand = c(0, 0), breaks = seq(0, 1, by = 0.25))`: the
#' share axis runs to 1.3 to make room above the columns for their names, so
#' set its breaks to keep it to 0 to 1, and `expand = c(0, 0)` for blocks that
#' fill the panel.
#' With `orientation = "y"` the share axis reaches below 0 to make room for the
#' labels, so set its breaks.
#'
#' What this does not show: how many voters live in a region, or how the
#' seats were won. Width is seats, not voters. The chart has no uncertainty
#' and no time; compare two elections with two charts.
#'
#' @inheritParams ggplot2::layer
#' @inheritParams ggplot2::geom_point
#' @param ... Other arguments passed on to the layer, such as `colour` (the
#'   outline, the paper by default), `linewidth`, `size` (the text size of the
#'   labels, in mm) or `family`.
#' @param orientation `"x"` (the default) draws columns, with `x` the region;
#'   `"y"` draws rows, with `y` the region, for narrow pages.
#' @param order How to order the regions: `"seats"` (the default),
#'   `"lead_share"` or `"data"`. See the section "Order".
#' @param party_order How to order the blocks of a column: `"data"` (the
#'   default) or `"left_right"`.
#' @param country ISO 3166 alpha-3 code of the country of the parties, used by
#'   `party_order = "left_right"`.
#' @param min_label The share of all the seats (0 to 1) a block needs to be
#'   labeled. 0.01 by default.
#' @param labels What a block says: `"count"` (the default, its seats),
#'   `"share"` (its share of the region) or `"none"`.
#' @return A ggplot2 layer, which `+` adds to a plot.
#' @seealso [geom_seat_vote()], [geom_seatbar()], [districts_example]
#' @examples
#' # the House of Commons of 2024 by region: constituencies won, by party
#' uk <- as.data.frame(table(region = districts_example$region,
#'                           party = districts_example$winner),
#'                     responseName = "seats")
#' uk <- uk[uk$seats > 0, ]
#' ggplot2::ggplot(uk, ggplot2::aes(x = region, weight = seats, fill = party)) +
#'   geom_seat_blocks() +
#'   ggplot2::scale_fill_manual(values = c(Lab = "#E4003B", Con = "#0087DC",
#'                                         LD = "#FAA61A", SNP = "#B8A700",
#'                                         Reform = "#12B6CF"),
#'                              na.value = "grey70") +
#'   ggplot2::scale_y_continuous(expand = c(0, 0), breaks = seq(0, 1, by = 0.25)) +
#'   ggplot2::labs(x = NULL, y = NULL, fill = "Party") +
#'   ggplot2::theme(axis.text.x = ggplot2::element_blank(),
#'                  axis.ticks.x = ggplot2::element_blank(),
#'                  panel.grid.major.x = ggplot2::element_blank())
#' @export
geom_seat_blocks <- function(mapping = NULL, data = NULL, ...,
                             orientation = "x",
                             order = c("seats", "lead_share", "data"),
                             party_order = c("data", "left_right"),
                             country = NULL, min_label = 0.01,
                             labels = c("count", "share", "none"),
                             na.rm = FALSE, show.legend = NA,
                             inherit.aes = TRUE, key_glyph = NULL) {
  orientation <- check_blocks_choice(orientation, c("x", "y"), "orientation")
  order <- check_blocks_choice(order, c("seats", "lead_share", "data"), "order")
  party_order <- check_blocks_choice(party_order, c("data", "left_right"),
                                     "party_order")
  labels <- check_blocks_choice(labels, c("count", "share", "none"), "labels")
  if (!(is.numeric(min_label) && length(min_label) == 1L && !is.na(min_label) &&
        min_label >= 0 && min_label < 1)) {
    cli::cli_abort("geom_seat_blocks(): `min_label` must be a share from 0 to below 1.",
                   class = "ggpolsci_error_args", call = NULL)
  }
  ggplot2::layer(
    geom = GeomSeatBlocks, stat = StatSeatBlocks, data = data, mapping = mapping,
    position = "identity", show.legend = show.legend, inherit.aes = inherit.aes,
    key_glyph = key_glyph,
    params = rlang::list2(orientation = orientation, order = order,
                          party_order = party_order, country = country,
                          min_label = min_label, labels = labels,
                          na.rm = na.rm, ...)
  )
}

# One of `choices`: the first when the whole vector is passed
check_blocks_choice <- function(x, choices, name) {
  if (identical(x, choices)) return(choices[1])
  if (is.character(x) && length(x) == 1L && !is.na(x) && x %in% choices) return(x)
  cli::cli_abort(paste0("geom_seat_blocks(): `", name, "` must be ",
                        paste0("\"", choices, "\"", collapse = ", "), "."),
                 class = "ggpolsci_error_args", call = NULL)
}
