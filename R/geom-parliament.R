#' Seat positions for a half-circle seat chart
#'
#' Places one dot per seat on rows of a half circle, from the left end of the
#' arc to the right end. Seats go to parties in the order of `seats`, so the
#' first party sits on the far left.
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
#' @param rows The number of rows: one whole number of 1 or more. The default
#'   depends on the total number of seats.
#' @return A data frame with one row per seat and columns `party` (the names of
#'   `seats`, or the position of the party if `seats` has no names), `x`, `y`
#'   and `row` (1 is the inner row). The half circle has a radius of 1 and its
#'   center is at (0, 0).
#' @seealso [geom_parliament()]
#' @examples
#' parliament_layout(c(Left = 40, Center = 20, Right = 40))
#' @export
parliament_layout <- function(seats, rows = NULL) {
  seats <- check_seats(seats, "parliament_layout")
  lay <- seat_layout(sum(seats), rows, "parliament_layout")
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
  list(x = x, y = y, row = row, dot = dot)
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

  compute_panel = function(data, scales, rows = NULL) {
    fill <- data$fill
    lev <- if (is.factor(fill)) levels(fill) else sort(unique(fill), method = "radix")
    idx <- match(as.character(fill), as.character(lev))
    counts <- tapply(data$seats, factor(idx, levels = seq_along(lev)), sum)
    counts[is.na(counts)] <- 0
    counts <- round(as.numeric(counts))
    if (sum(counts) < 1) return(data.frame())
    lay <- seat_layout(sum(counts), rows, "geom_parliament")
    group <- rep(seq_along(counts), times = counts)
    out_fill <- if (is.factor(fill)) {
      factor(lev[group], levels = levels(fill))
    } else {
      lev[group]
    }
    out <- data.frame(
      x = lay$x, y = lay$y, fill = out_fill, group = group, row = lay$row,
      radius = lay$dot,
      xmin = lay$x - lay$dot, xmax = lay$x + lay$dot,
      ymin = lay$y - lay$dot, ymax = lay$y + lay$dot,
      stringsAsFactors = FALSE
    )
    # other mapped aesthetics (colour, alpha, ...) come from each party's first row
    extra <- setdiff(names(data), c("seats", "fill", "PANEL", "group", "x", "y"))
    first <- match(seq_along(lev), idx)
    for (col in extra) {
      out[[col]] <- data[[col]][first[group]]
    }
    out
  }
)

# Seats must be whole numbers of 0 or more; panels with seat rows need a seat
check_seats_by_panel <- function(seats, panel) {
  check_seats(seats, "geom_parliament")
  totals <- tapply(seats, droplevels(panel), sum)
  if (any(totals < 1)) {
    cli::cli_abort(c("geom_parliament(): a panel has no seats.",
                     i = "Each panel needs at least one seat."), call = NULL)
  }
  invisible(NULL)
}

# One message when a party has more than one row in a panel (seats are added up)
inform_repeated_parties <- function(fill, panel) {
  key <- paste(as.integer(panel), as.character(fill), sep = "\r")
  rep_key <- names(which(table(key) > 1))
  if (length(rep_key) == 0) return(invisible(NULL))
  who <- unique(as.character(fill)[key %in% rep_key])
  shown <- utils::head(who, 5)
  more <- length(who) - length(shown)
  names_txt <- paste(shown, collapse = ", ")
  if (more > 0) names_txt <- paste0(names_txt, ", and ", more, " more")
  msg <- paste0("geom_parliament(): added up the seats of parties with more ",
                "than one row in a panel: ", names_txt, ". To show separate ",
                "elections or chambers, use facet_wrap().")
  cli::cli_inform("{msg}", class = "ggpolsci_repeated_party")
  invisible(NULL)
}

draw_key_parliament <- function(data, params, size) {
  fill <- rlang::`%||%`(data$fill, "grey50")
  grid::circleGrob(
    r = grid::unit(0.38, "snpc"),
    gp = grid::gpar(col = rlang::`%||%`(data$colour, NA),
                    fill = ggplot2::alpha(fill, rlang::`%||%`(data$alpha, NA)),
                    lwd = rlang::`%||%`(data$linewidth, 0.5) * ggplot2::.pt)
  )
}

#' @noRd
GeomParliament <- ggplot2::ggproto("GeomParliament", ggplot2::Geom,
  required_aes = c("x", "y"),
  default_aes = ggplot2::aes(fill = "grey50", colour = NA, alpha = NA,
                             linewidth = 0.5),
  draw_key = draw_key_parliament,

  draw_panel = function(data, panel_params, coord, majority = FALSE) {
    if (!isTRUE(coord$is_linear())) {
      cli::cli_abort(paste0("geom_parliament(): needs a Cartesian coord, ",
                            "such as coord_cartesian() or coord_fixed()."),
                     call = NULL)
    }
    if (nrow(data) == 0) return(grid::nullGrob())
    xr <- panel_params$x.range
    yr <- panel_params$y.range
    pos <- coord$transform(data, panel_params)
    # radius in units of the panel's data ranges, so dots stay round
    vp <- grid::viewport(xscale = c(0, diff(xr)), yscale = c(0, diff(yr)))
    dots <- grid::circleGrob(
      x = grid::unit(pos$x, "npc"), y = grid::unit(pos$y, "npc"),
      r = grid::unit(data$radius, "native"), vp = vp,
      gp = grid::gpar(fill = ggplot2::alpha(data$fill, data$alpha),
                      col = data$colour, lwd = data$linewidth * ggplot2::.pt)
    )
    if (!isTRUE(majority)) return(dots)
    top <- max(data$y) + max(data$radius)
    line <- coord$transform(data.frame(x = c(0, 0), y = c(0, top)), panel_params)
    seg <- grid::segmentsGrob(line$x[1], line$y[1], line$x[2], line$y[2],
                              gp = grid::gpar(col = "grey30", lty = 2, lwd = 1))
    grid::grobTree(dots, seg)
  }
)

#' Seat charts: one dot per seat on a half circle
#'
#' A ggplot2 layer that draws one dot for each seat of a parliament, on rows of
#' a half circle. Map `seats` to the number of seats and `fill` to the party;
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
#' `coord_polar()` is an error. With facets, keep the scales fixed: free scales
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
#' @inheritParams ggplot2::geom_point
#' @param ... Other arguments passed on to the layer, such as `colour` (the dot
#'   outline) or `alpha`. The layer arguments `na.rm` (default `FALSE`),
#'   `show.legend` (default `NA`), `inherit.aes` (default `TRUE`) and
#'   `key_glyph` (default `NULL`) work as in other layers.
#' @param rows The number of rows of dots: one whole number of 1 or more. The
#'   default depends on the total number of seats; see [parliament_layout()].
#' @param majority If `TRUE`, draw a dashed vertical line at the middle of the
#'   half circle. The line marks the middle: as many seats lie left of it as
#'   right of it. In each row with an odd number of seats, one seat sits on the
#'   line; these are the middle seats. Parties seated together from the left
#'   edge have a majority only if they hold more than half of all seats, so a
#'   group that ends on the line may or may not have one. Count its seats.
#' @return A list of a ggplot2 layer and a coord, which `+` adds to a plot.
#' @seealso [parliament_layout()], [party_factor()], [scale_fill_party()]
#' @examples
#' seats <- data.frame(party = c("A", "B", "C"), n = c(40, 20, 40))
#' ggplot2::ggplot(seats, ggplot2::aes(seats = n, fill = party)) +
#'   geom_parliament(majority = TRUE) +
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
                            majority = FALSE) {
  rows <- check_rows(rows, "geom_parliament")
  if (!is.logical(majority) || length(majority) != 1L || is.na(majority)) {
    cli::cli_abort("geom_parliament(): `majority` must be TRUE or FALSE.",
                   call = NULL)
  }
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
    params = c(list(rows = rows, majority = majority, na.rm = na.rm), dots)
  )
  list(layer, ggplot2::coord_cartesian(ratio = 1, default = TRUE))
}
