#' Interactive seat flow for HTML reports
#'
#' Draws a [seat_flow()] result as an interactive chart for R Markdown, Quarto,
#' the RStudio viewer or a web page. It is the flow of
#' [autoplot()][autoplot.ggpolsci_seat_flow] with three additions:
#'
#' * Hover (or tap) a party to fade the other ribbons and see a summary: the
#'   seats it kept, won and lost, with the largest moves, and its net change.
#' * Hover a ribbon to see its exact count, including the small ones that have
#'   no label.
#' * Two buttons switch between all the seats and only the seats that changed
#'   hands.
#'
#' The chart shows seats, not voters, like the static one: the party order,
#' the colors, the faint ribbons of small changes and the outlines of seats in
#' redrawn districts are the same. The colors, the paper and the ink come from
#' `theme`. The widget needs the htmlwidgets package, and no other JavaScript
#' library.
#'
#' @inheritParams autoplot.ggpolsci_seat_flow
#' @param view The view shown first: `"all"` (the default) or `"changed"`. The
#'   buttons switch between them.
#' @param width,height The size of the widget, as CSS (such as `"100%"` or
#'   `"600px"`) or a number of pixels. The default fills the width of the page,
#'   with the height that keeps the chart's shape.
#' @param elementId The id of the widget's HTML element. `NULL` (the default)
#'   lets htmlwidgets choose one.
#' @return An htmlwidget. Print it to see it.
#' @family seat flow
#' @seealso [seat_flow()], [autoplot.ggpolsci_seat_flow()]
#' @examples
#' flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
#'                   country = "USA", redrawn = redrawn)
#' if (requireNamespace("htmlwidgets", quietly = TRUE)) {
#'   seat_flow_widget(flow, periods = c("2022", "2024"))
#' }
#' @export
seat_flow_widget <- function(object, country = NULL, view = c("all", "changed"),
                             periods = c("Before", "Now"), lump = 0, theme = theme_polsci(),
                             width = NULL, height = NULL, elementId = NULL) {
  fn <- "seat_flow_widget"
  rlang::check_installed("htmlwidgets", reason = "to draw the interactive seat flow.")
  if (!inherits(object, "ggpolsci_seat_flow")) {
    msg <- paste0(fn, "(): `object` must be a result of seat_flow().")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  check_autoplot_theme(theme)
  view <- check_seat_flow_view(view, fn)
  check_seat_flow_periods(periods, fn)
  check_seat_flow_lump(lump, fn)
  pd <- seat_flow_plot_data(object, country, theme, lump)
  fl <- pd$fl
  changed <- flow_changed(fl)
  kind <- ifelse(fl$held, "held", ifelse(changed, "changed",
                 ifelse(fl$from == "New seat", "new", "abolished")))
  small <- changed & fl$seats < 0.015 * pd$n
  faint_n <- if (any(small)) ceiling(0.015 * pd$n) else 0
  # the browser draws from the top down, ggplot2 from the bottom up: the
  # orders are reversed so that both charts look the same
  order_all <- rev(seat_flow_order(fl, pd$cats))
  order_left <- order_all
  order_right <- order_all
  pd_changed <- pd
  if (any(changed)) {
    pd_changed$fl <- fl[changed, , drop = FALSE]
    pd_changed$view <- "changed"
    cats_ch <- pd$cats[pd$cats %in% c(pd_changed$fl$from, pd_changed$fl$to)]
    sides <- seat_flow_order_sides(pd_changed$fl, cats_ch)
    order_left <- rev(sides$left)
    order_right <- rev(sides$right)
  }
  one_line <- function(x) gsub("\n", " ", x, fixed = TRUE)
  x <- list(
    rows = data.frame(from = fl$from, to = fl$to, seats = fl$seats, redrawn = fl$redrawn,
                      kind = kind, small = small, stringsAsFactors = FALSE),
    order_all = as.list(order_all),
    order_changed_left = as.list(order_left),
    order_changed_right = as.list(order_right),
    colors = as.list(pd$colors),
    ink = seat_flow_hex(pd$ink),
    paper = seat_flow_hex(pd$paper),
    periods = as.list(periods),
    view = view,
    n = pd$n,
    changed = pd$changed,
    redrawn_given = pd$redrawn_given,
    label_min = max(0.015 * pd$n, 1),
    title_all = if (pd$changed > 0) {
      paste0(pd$changed, " of ", pd$n, " seats changed hands")
    } else {
      "No seat changed hands"
    },
    title_changed = paste0("Where the ", pd$changed,
                           if (pd$changed == 1) " seat that changed hands went"
                           else " seats that changed hands went"),
    caption_all = one_line(seat_flow_caption(pd, "flow", faint_n)),
    caption_changed = one_line(seat_flow_caption(pd_changed, "flow", faint_n)),
    aria = paste0("Seat flow from ", periods[1], " to ", periods[2], ": ", pd$changed, " of ",
                  pd$n, " seats changed hands.")
  )
  x$colors <- lapply(x$colors, seat_flow_hex)
  htmlwidgets::createWidget(
    "seatflow", x, width = width, height = height, package = "ggpolsci",
    elementId = elementId,
    sizingPolicy = htmlwidgets::sizingPolicy(
      defaultWidth = "100%", defaultHeight = "auto", padding = 0,
      browser.fill = FALSE, viewer.fill = FALSE, knitr.figure = FALSE,
      knitr.defaultWidth = "100%", knitr.defaultHeight = "auto"
    )
  )
}

# A color as "#RRGGBB" for the browser
seat_flow_hex <- function(col) {
  m <- grDevices::col2rgb(col)
  grDevices::rgb(m[1, ], m[2, ], m[3, ], maxColorValue = 255)
}
