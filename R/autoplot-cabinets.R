#' Plot the result of cabinet_timeline()
#'
#' Draws a [cabinet_timeline()] result as a cabinet timeline: one block for
#' each cabinet, from the day it took office to the day the next one did, cut
#' into the parties of its coalition in proportion to their seats after the
#' last election. The prime minister's party is first, at the bottom of the
#' block. The paper, the ink and the text follow the theme. Set the look with
#' the `theme` argument.
#'
#' @section Colors and caretaker cabinets:
#' The colors come from [party_table], matched by Party Facts ID with
#' [scale_fill_party()]; a party with no ID, or one that is not in the table
#' (many parties before 2000), is gray, with no "not found" message. A caretaker cabinet is
#' drawn lighter, and the legend says so. The legend names the parties that
#' have a color, up to the 14 that filled the most of the chart. A blank
#' stretch is a time for which ParlGov has no cabinet, such as 1945 to 1949 in
#' Germany.
#'
#' @section Labels:
#' Each party is named inside its part of the block when the part is big enough
#' for the name (the width of a label assumes a panel about 480 pt wide), so
#' the chart reads in black and white. Short cabinets are left without labels
#' rather than with labels that spill over. The caption says the data ends in mid-2024
#' (the ParlGov 2024 Release).
#'
#' @param object A result of [cabinet_timeline()].
#' @param labels Whether to name each party where its name fits (default
#'   `TRUE`).
#' @param theme A complete ggplot2 theme, or `NULL` (the default) for
#'   `theme_polsci()`.
#' @param ... Not used.
#' @return A ggplot object.
#' @family cabinets
#' @seealso [cabinet_timeline()], [parlgov_cabinets]
#' @examples
#' ggplot2::autoplot(cabinet_timeline(country = "DEU", from = 1990, to = 2024))
#'
#' ggplot2::autoplot(cabinet_timeline(country = "NLD", from = 2000, to = 2024),
#'                   labels = FALSE)
#' @exportS3Method ggplot2::autoplot
autoplot.ggpolsci_cabinets <- function(object, labels = TRUE, theme = NULL, ...) {
  if (!(is.logical(labels) && length(labels) == 1L && !is.na(labels))) {
    cli::cli_abort("autoplot(): `labels` must be TRUE or FALSE.",
                   class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  if (is.null(theme)) theme <- theme_polsci()
  check_autoplot_theme(theme)
  need <- c("country", "cabinet_id", "start_date", "end_date", "caretaker", "prime_minister",
            "party_name_short", "seats")
  miss <- setdiff(need, names(object))
  if (length(miss) > 0) {
    msg <- paste0("autoplot(): the data lacks the columns of cabinet_timeline(): ",
                  paste(miss, collapse = ", "), ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  d <- as.data.frame(object)
  if (nrow(d) == 0) {
    cli::cli_abort("autoplot(): the data has no rows.", class = "ggpolsci_error_autoplot_args",
                   call = NULL)
  }
  paper <- paper_or_white(theme$rect$fill)
  if (length(paper) != 1L) paper <- "white"
  ink <- theme$text$colour
  if (is.null(ink) || length(ink) != 1L || is.na(ink)) ink <- "black"
  win <- attr(object, "window")
  lo <- if (is.null(win) || is.na(win[["from"]])) min(d$start_date) else win[["from"]]
  hi <- if (is.null(win) || is.na(win[["to"]])) max(d$end_date) else win[["to"]]
  d <- cabinet_blocks(d, lo, hi)
  d$pf <- if ("partyfacts_id" %in% names(d)) d$partyfacts_id else NA_integer_

  # the colors, to pick the ink of a label and to name the parties of the legend
  pids <- unique(d$pf[!is.na(d$pf)])
  base <- stats::setNames(rep("#999999", length(pids)), pids)
  if (length(pids) > 0) {
    idx <- match_parties(pids, by = "partyfacts", fn = "autoplot", on_ambiguous = "mark")
    base[] <- colors_from_rows(idx, 0)
    ex <- cabinet_extra_colors(as.character(pids))
    base[names(ex)] <- ex
  }
  ids <- as.character(unique(d$pf[order(d$xmin, d$ymin)]))
  ids <- ids[!is.na(ids)]
  short <- stats::setNames(d$party_name_short[!is.na(d$pf)], d$pf[!is.na(d$pf)])
  short <- short[!duplicated(names(short))]
  d$fill_id <- ifelse(is.na(d$pf), NA_character_, as.character(d$pf))
  d$state <- factor(ifelse(d$caretaker %in% TRUE, "Caretaker cabinet", "Cabinet"),
                    levels = c("Cabinet", "Caretaker cabinet"))
  care <- any(d$caretaker %in% TRUE)
  # the legend: the colored parties with the largest area, in order of time
  area <- tapply(as.numeric(d$xmax - d$xmin) * (d$ymax - d$ymin), d$fill_id, sum)
  area <- area[names(area) %in% names(base)[base != "#999999"]]
  keys <- intersect(ids, names(utils::head(sort(area, decreasing = TRUE), 14L)))

  p <- ggplot2::ggplot(d) +
    ggplot2::geom_rect(
      ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = .data$ymin, ymax = .data$ymax,
                   fill = .data$fill_id, alpha = .data$state),
      colour = paper, linewidth = 0.25) +
    scale_fill_party(by = "partyfacts", name = NULL, check = FALSE,
                     limits = ids, breaks = keys, labels = function(x) unname(short[x]),
                     extra = cabinet_scale_extra(ids),
                     guide = if (length(keys) > 0) ggplot2::guide_legend(order = 1) else "none") +
    ggplot2::scale_alpha_manual(values = c(Cabinet = 1, "Caretaker cabinet" = 0.4),
                                breaks = if (care) "Caretaker cabinet" else NULL,
                                name = NULL,
                                guide = if (care) {
                                  ggplot2::guide_legend(order = 2,
                                                        override.aes = list(fill = ink))
                                } else "none")

  if (labels) {
    size_pt <- 0.85 * ggplot2::calc_element("text", ggplot2::theme_grey() + theme)$size
    panel_pt <- 480
    span <- max(as.numeric(hi) - as.numeric(lo), 1)
    need_days <- (nchar(d$party_name_short) + 1) * size_pt * 0.6 / panel_pt * span
    width <- as.numeric(d$xmax) - as.numeric(d$xmin)
    lab <- d[width >= need_days & (d$ymax - d$ymin) >= 0.06, , drop = FALSE]
    if (nrow(lab) > 0) {
      fill <- base[as.character(lab$pf)]
      fill[is.na(fill)] <- "#999999"
      seen <- cabinet_seen(fill, lab$caretaker %in% TRUE, paper)
      lab$ink <- ink_on(seen, ink, paper)
      lab$x <- as.Date((as.numeric(lab$xmin) + as.numeric(lab$xmax)) / 2, origin = "1970-01-01")
      lab$y <- (lab$ymin + lab$ymax) / 2
      p <- p + ggplot2::geom_text(
        ggplot2::aes(x = .data$x, y = .data$y, label = .data$party_name_short,
                     colour = I(.data$ink),
                     size = ggplot2::from_theme(0.85 * fontsize)),
        data = lab, inherit.aes = FALSE)
    }
  }
  p +
    ggplot2::scale_x_date(limits = c(lo, hi), date_labels = "%Y",
                          expand = ggplot2::expansion(mult = 0.01)) +
    ggplot2::scale_y_continuous(breaks = NULL, expand = c(0, 0)) +
    ggplot2::labs(x = NULL, y = "Share of the cabinet's seats",
                  caption = wrap_caption(paste0(
                    "Cabinets and their parties by seats after the last election. ",
                    "ParlGov 2024 Release: the data ends in mid-2024.",
                    if (anyNA(d$pf) || any(base == "#999999")) " Gray: a party with no color in the table.",
                    if (cabinet_gap(d)) " Blank: no cabinet in the data."))) +
    theme +
    ggplot2::theme(panel.grid = ggplot2::element_blank(), axis.ticks.y = ggplot2::element_blank())
}

# The blocks to draw: the x-span of each cabinet cut at the window, and the
# y-span of each party in proportion to its seats (the prime minister's party
# first, at the bottom). Rows come in the order of cabinet_timeline().
cabinet_blocks <- function(d, lo, hi) {
  d <- d[order(d$start_date, d$cabinet_id, !(d$prime_minister %in% TRUE), -d$seats,
               method = "radix", na.last = TRUE), , drop = FALSE]
  d$xmin <- pmax(d$start_date, lo)
  d$xmax <- pmin(d$end_date, hi)
  d <- d[d$xmax > d$xmin, , drop = FALSE]
  cab <- paste(d$country, d$cabinet_id)
  w <- stats::ave(d$seats, cab, FUN = function(s) {
    if (anyNA(s) || sum(s) <= 0) rep(1, length(s)) else as.numeric(s)
  })
  total <- stats::ave(w, cab, FUN = sum)
  d$ymax <- stats::ave(w / total, cab, FUN = cumsum)
  d$ymin <- d$ymax - w / total
  d
}

# Whether the blocks leave a stretch of the time between them empty
cabinet_gap <- function(d) {
  s <- sort(unique(d$xmin))
  any(s[-1] > sort(unique(d$xmax))[-length(s)])
}

# The color of a block as it looks on the paper: a caretaker block is lighter
cabinet_seen <- function(col, caretaker, paper) {
  col <- unname(col)
  out <- col
  p <- grDevices::col2rgb(paper)[, 1]
  for (i in which(!is.na(col) & caretaker)) {
    rgb <- grDevices::col2rgb(col[i])[, 1]
    mix <- 0.4 * rgb + 0.6 * p
    out[i] <- grDevices::rgb(mix[1], mix[2], mix[3], maxColorValue = 255)
  }
  out
}

# ParlGov's joint party "CDU+CSU" has Party Facts ID 211, which the party table
# does not have (it has the CDU and the CSU); it takes the color of the CDU, as
# a bloc takes the color of its first member in party_history()
cabinet_extra_colors <- function(ids) {
  tb <- pc_table()
  if (!("211" %in% ids) || 211L %in% tb$partyfacts_id) return(NULL)
  col <- tb$color[match(1375L, tb$partyfacts_id)]
  if (is.na(col)) NULL else c("211" = col)
}
# The extra colors of the fill scale: the joint party above, and gray for every
# party that the table does not have, so that the scale does not list them in
# a "not found" message (gray is what the help page promises for them)
cabinet_scale_extra <- function(ids) {
  ex <- cabinet_extra_colors(ids)
  ids <- ids[!is.na(ids)]
  known <- as.character(pc_table()$partyfacts_id)
  rest <- setdiff(ids, c(known, names(ex)))
  if (length(rest) > 0) ex <- c(ex, stats::setNames(rep("#999999", length(rest)), rest))
  ex
}
