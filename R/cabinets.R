#' The cabinets of one country over time
#'
#' Prepares the data of the cabinet timeline (see
#' [autoplot.ggpolsci_cabinets()]): for one country, each cabinet that was in
#' office in the window, with the parties of its coalition, the seats each
#' party had after the last election, and the cabinet's dates. The result is
#' tidy data (one row per cabinet party) that you can also plot yourself.
#'
#' A cabinet is kept when it was in office on some day of the window, that
#' is, when it ends after `from` and starts on or before `to`. The cabinets
#' keep their full dates; the chart cuts them at the window. Within a
#' cabinet the prime minister's party comes first, then the others by seats
#' (most first).
#'
#' @param data A data frame like [parlgov_cabinets]: one row per cabinet party
#'   with the columns `country`, `cabinet_id`, `cabinet_name`, `start_date`,
#'   `end_date`, `caretaker`, `prime_minister`, `party_name_short` and `seats`.
#'   It may have `partyfacts_id`, which the chart uses for colors.
#' @param country One country code, such as `"DEU"`.
#'   A single string given as `data` (with `country` missing) is the country.
#' @param from,to The start and the end of the window: a year (a number) or a
#'   Date, or `NULL` for no limit.
#' @return A data frame of class `ggpolsci_cabinets` with the columns of
#'   `data`, in the order of cabinet and party described above. The attributes
#'   `country` and `window` (the two dates of `from` and `to`, `NA` where
#'   there is no limit) describe how it was made.
#' @family cabinets
#' @seealso [autoplot.ggpolsci_cabinets()], [parlgov_cabinets]
#' @examples
#' cabinet_timeline(country = "DEU", from = 1990)
#'
#' cabinet_timeline(country = "NLD", from = 2000, to = 2024)
#' @export
cabinet_timeline <- function(data = ggpolsci::parlgov_cabinets, country, from = NULL, to = NULL) {
  fn <- "cabinet_timeline"
  bad <- function(msg) {
    cli::cli_abort("{paste0(fn, '(): ', msg)}", class = "ggpolsci_error_cabinets_args",
                   call = NULL)
  }
  if (missing(country) && is.character(data) && length(data) == 1L) {
    country <- data
    data <- ggpolsci::parlgov_cabinets
  }
  if (!is.data.frame(data)) bad("`data` must be a data frame.")
  need <- c("country", "cabinet_id", "cabinet_name", "start_date", "end_date", "caretaker",
            "prime_minister", "party_name_short", "seats")
  miss <- setdiff(need, names(data))
  if (length(miss) > 0) {
    bad(paste0("`data` lacks the column", if (length(miss) > 1) "s " else " ",
               paste0("`", miss, "`", collapse = ", "), "."))
  }
  if (missing(country) || !is.character(country) || length(country) != 1L || is.na(country)) {
    bad("`country` must be one country code, such as \"DEU\".")
  }
  if (!inherits(data$start_date, "Date") || !inherits(data$end_date, "Date")) {
    bad("`start_date` and `end_date` must be Dates.")
  }
  lo <- history_bound(from, "from", "01-01", bad)
  hi <- history_bound(to, "to", "12-31", bad)
  if (!is.null(lo) && !is.null(hi) && lo > hi) bad("`from` is after `to`.")

  d <- as.data.frame(data)
  in_country <- !is.na(d$country) & d$country == country
  if (!any(in_country)) bad(paste0("`data` has no rows for country \"", country, "\"."))
  rng <- c(min(d$start_date[in_country], na.rm = TRUE), max(d$end_date[in_country], na.rm = TRUE))
  keep <- in_country & !is.na(d$start_date) & !is.na(d$end_date)
  if (!is.null(lo)) keep <- keep & d$end_date > lo
  if (!is.null(hi)) keep <- keep & d$start_date <= hi
  if (!any(keep)) {
    bad(paste0("there are no cabinets of ", country, " in the window; the data has ",
               format(rng[1]), " to ", format(rng[2]), "."))
  }
  d <- d[keep, , drop = FALSE]
  o <- order(d$start_date, d$cabinet_id, !(d$prime_minister %in% TRUE), -d$seats,
             method = "radix", na.last = TRUE)
  d <- d[o, , drop = FALSE]
  rownames(d) <- NULL
  attr(d, "country") <- country
  attr(d, "window") <- c(from = if (is.null(lo)) as.Date(NA) else lo,
                         to = if (is.null(hi)) as.Date(NA) else hi)
  class(d) <- c("ggpolsci_cabinets", "data.frame")
  d
}

#' @export
print.ggpolsci_cabinets <- function(x, ...) {
  if (!all(c("cabinet_id", "start_date") %in% names(x))) return(NextMethod())
  n <- length(unique(paste(x$country, x$cabinet_id)))
  yrs <- range(as.integer(format(c(x$start_date, x$end_date), "%Y")))
  years <- if (yrs[1] == yrs[2]) yrs[1] else paste0(yrs[1], "-", yrs[2])
  msg <- paste0("Cabinets: ", attr(x, "country"), ", ", years, ", ", n,
                if (n == 1) " cabinet" else " cabinets")
  cli::cat_line(cli::format_inline("{msg}"))
  print(as.data.frame(x), ...)
  invisible(x)
}
