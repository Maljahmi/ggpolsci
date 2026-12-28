#' Plot the result of party_system()
#'
#' Draws a [party_system()] result as the effective number of parties over
#' time: a line with a point at each election for the votes, the seats or
#' both. The axis starts at 1, the value of a one-party system. The paper, the
#' ink and the text follow the theme. Set the look with the `theme` argument.
#'
#' A line breaks where an election has no figure (ParlGov has some elections
#' with seats and no vote shares). The caption says that the small parties
#' ParlGov lumps together are left out, so the numbers are a slight undercount
#' of the effective number of parties.
#'
#' @param object A result of [party_system()].
#' @param value What to draw: `"both"` (the default), `"votes"` or `"seats"`.
#' @param theme A complete ggplot2 theme, or `NULL` (the default) for
#'   `theme_polsci()`.
#' @param ... Not used.
#' @return A ggplot object.
#' @family party system
#' @seealso [party_system()]
#' @examples
#' ggplot2::autoplot(party_system(country = "GBR", from = 1945))
#'
#' # Seats of the Bundestag, with the CDU and the CSU as one party; split
#' # rows would raise the number of parties
#' de <- party_system(country = "DEU", from = 1949,
#'                    blocs = list("CDU/CSU" = c("CDU", "CSU")))
#' ggplot2::autoplot(de, value = "seats")
#' @exportS3Method ggplot2::autoplot
autoplot.ggpolsci_party_system <- function(object, value = c("both", "votes", "seats"),
                                           theme = NULL, ...) {
  fn <- "autoplot"
  value <- tryCatch(pick_option(value, c("both", "votes", "seats"), "value", fn),
                    ggpolsci_error_args = function(e) {
                      cli::cli_abort("autoplot(): `value` must be \"both\", \"votes\" or \"seats\".",
                                     class = "ggpolsci_error_autoplot_args", call = NULL)
                    })
  if (is.null(theme)) theme <- theme_polsci()
  check_autoplot_theme(theme)
  need <- c("election_date", "enp_votes", "enp_seats")
  miss <- setdiff(need, names(object))
  if (length(miss) > 0) {
    msg <- paste0("autoplot(): the data lacks the columns of party_system(): ",
                  paste(miss, collapse = ", "), ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  df <- as.data.frame(object)
  if (nrow(df) == 0) {
    cli::cli_abort("autoplot(): the data has no rows.", class = "ggpolsci_error_autoplot_args",
                   call = NULL)
  }
  paper <- paper_or_white(theme$rect$fill)
  if (length(paper) != 1L) paper <- "white"
  series <- c(votes = "Votes", seats = "Seats")
  use <- if (value == "both") names(series) else value
  cols <- role_colors(c(votes = "#0072B2", seats = "#D55E00"), "line", paper)
  long <- do.call(rbind, lapply(use, function(u) {
    data.frame(election_date = df$election_date, value = df[[paste0("enp_", u)]],
               series = factor(series[[u]], levels = unname(series[use])),
               stringsAsFactors = FALSE)
  }))
  if (all(is.na(long$value))) {
    cli::cli_abort("autoplot(): there is no figure to draw.", class = "ggpolsci_error_autoplot_args",
                   call = NULL)
  }
  ymax <- max(long$value, na.rm = TRUE)
  ymax <- max(ceiling(ymax * 1.05), 2)
  shown <- stats::setNames(cols[use], series[use])
  shapes <- stats::setNames(c(votes = 16, seats = 17)[use], series[use])
  guide <- if (length(use) > 1L) ggplot2::guide_legend(title = NULL) else "none"
  ggplot2::ggplot(long, ggplot2::aes(x = .data$election_date, y = .data$value,
                                     colour = .data$series, shape = .data$series,
                                     group = .data$series)) +
    ggplot2::geom_line(linewidth = 0.7, na.rm = TRUE) +
    ggplot2::geom_point(size = 1.8, na.rm = TRUE) +
    ggplot2::scale_colour_manual(values = shown, name = NULL, guide = guide) +
    ggplot2::scale_shape_manual(values = shapes, name = NULL, guide = guide) +
    ggplot2::scale_x_date(date_labels = "%Y", expand = ggplot2::expansion(mult = 0.02)) +
    ggplot2::scale_y_continuous(limits = c(1, ymax), expand = c(0, 0)) +
    ggplot2::labs(x = NULL,
                  y = "Effective number of parties",
                  caption = wrap_caption(paste0(
                    "Effective number of parties (Laakso and Taagepera 1979); ",
                    "small parties ParlGov lumps together are left out."))) +
    theme
}
