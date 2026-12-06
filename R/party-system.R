#' The size of the party system over time
#'
#' Prepares the data of the party-system chart (see
#' [autoplot.ggpolsci_party_system()]): for one country, the effective number
#' of parties of votes and of seats at every election, and the number of
#' parties that won votes. It loops over the elections of the window and
#' calls [election_indices()] for each, so the effective number of parties is
#' the one of Laakso and Taagepera (1979) and nothing is computed twice.
#'
#' @section What is counted:
#' * Lumped rows (`lumped = TRUE`, the small parties that ParlGov puts into
#'   "none", "no-seat", "one-seat" and "etc") are dropped, as in
#'   `election_indices(others = "drop")`. The shares are shares of the votes
#'   and the seats that remain, so the effective number is a slight
#'   undercount: the lumped parties would add a little to it.
#' * `n_parties` is the number of parties with a vote share above 0 (a bloc is
#'   one party).
#' * Seat rows that ParlGov splits for one parliamentary group, such as the
#'   CDU and the CSU or Fidesz and the KDNP, are two parties here, and they
#'   raise the effective number of parties of seats (and of votes) unless you
#'   join them with `blocs =`.
#'
#' @section Missing figures:
#' ParlGov codes some elections with seats and no vote shares (Hungary and
#' Denmark have such rows), and splits some parties over several rows (the
#' British Conservatives and their allies, for example). The rows of one party
#' are found as in [party_history()] (the Party Facts ID, then the ParlGov ID,
#' then the name) and added; a bloc is one party. A party with seats and no
#' vote share counts as 0 votes, and a party with votes and no seats counts as
#' 0 seats. `enp_votes` and `n_parties` are `NA` only when the election has
#' no vote share at all, and `enp_seats` only when it has no seat count at all.
#' Neither is an error, and the chart breaks the line there.
#'
#' @param data A data frame like [parlgov_elections]: one row per party and
#'   election with the columns `country`, `election_date`, `party_name_short`,
#'   `vote_share` and `seats`. It may have `lumped`, `partyfacts_id` and
#'   `party_id_parlgov`.
#' @param country One country code, such as `"DEU"`.
#'   A single string given as `data` (with `country` missing) is the country.
#' @param from,to The start and the end of the window: a year (a number) or a
#'   Date, or `NULL` for no limit.
#' @param blocs Optional named list of parties that run as one, with the party
#'   names as in `party_name_short`, for example
#'   `list("CDU/CSU" = c("CDU", "CSU"))`. Their votes and seats are added
#'   within each election, as in [party_history()].
#' @return A data frame of class `ggpolsci_party_system` with one row per
#'   election: `country`, `election_date`, `enp_votes`, `enp_seats` and
#'   `n_parties`. The attributes `country` and `blocs` describe how it was made.
#' @references
#' Laakso, M. and Taagepera, R. (1979). "Effective" number of parties: A
#' measure with application to West Europe. *Comparative Political Studies*
#' 12(1), 3-27.
#' \doi{10.1177/001041407901200101}
#' @family party system
#' @seealso [autoplot.ggpolsci_party_system()], [election_indices()],
#'   [party_history()]
#' @examples
#' party_system(country = "GBR", from = 1945)
#'
#' # Germany, with the CDU and the CSU as one party
#' party_system(country = "DEU", from = 1949,
#'              blocs = list("CDU/CSU" = c("CDU", "CSU")))
#' @export
party_system <- function(data = ggpolsci::parlgov_elections, country, from = NULL, to = NULL,
                         blocs = NULL) {
  fn <- "party_system"
  bad <- function(msg) {
    cli::cli_abort("{paste0(fn, '(): ', msg)}", class = "ggpolsci_error_party_system_args",
                   call = NULL)
  }
  if (missing(country) && is.character(data) && length(data) == 1L) {
    country <- data
    data <- ggpolsci::parlgov_elections
  }
  if (!is.data.frame(data)) bad("`data` must be a data frame.")
  need <- c("country", "election_date", "party_name_short", "vote_share", "seats")
  miss <- setdiff(need, names(data))
  if (length(miss) > 0) {
    bad(paste0("`data` lacks the column", if (length(miss) > 1) "s " else " ",
               paste0("`", miss, "`", collapse = ", "), "."))
  }
  if (missing(country) || !is.character(country) || length(country) != 1L || is.na(country)) {
    bad("`country` must be one country code, such as \"DEU\".")
  }
  if (!inherits(data$election_date, "Date")) bad("`election_date` must be a Date.")
  lo <- history_bound(from, "from", "01-01", bad)
  hi <- history_bound(to, "to", "12-31", bad)

  d <- as.data.frame(data)
  in_country <- !is.na(d$country) & d$country == country
  if (!any(in_country)) {
    bad(paste0("`data` has no rows for country \"", country, "\"."))
  }
  rng <- range(d$election_date[in_country], na.rm = TRUE)
  keep <- in_country & !is.na(d$election_date)
  if (!is.null(lo)) keep <- keep & d$election_date >= lo
  if (!is.null(hi)) keep <- keep & d$election_date <= hi
  if (!any(keep)) {
    bad(paste0("there are no elections of ", country, " in the window; the data has ",
               format(rng[1]), " to ", format(rng[2]), "."))
  }
  d <- d[keep, , drop = FALSE]
  if ("lumped" %in% names(d)) d <- d[!(d$lumped %in% TRUE), , drop = FALSE]
  elections <- sort(unique(d$election_date))
  if (nrow(d) == 0) bad("no row of the window has a party.")

  nm <- as.character(d$party_name_short)
  pg <- if ("party_id_parlgov" %in% names(d)) d$party_id_parlgov else rep(NA, nrow(d))
  pf <- if ("partyfacts_id" %in% names(d)) d$partyfacts_id else rep(NA, nrow(d))
  key <- ifelse(!is.na(pf), paste0("pf:", pf),
                ifelse(!is.na(pg), paste0("pg:", pg), paste0("nm:", nm)))
  blocs <- history_blocs(blocs, nm, bad)
  for (b in names(blocs)) {
    ks <- unique(key[nm %in% blocs[[b]]])
    key[key %in% ks] <- paste0("bloc:", b)
  }

  rows <- lapply(elections, function(dt) {
    i <- which(d$election_date == dt)
    system_one(key[i], as.numeric(d$vote_share[i]), as.numeric(d$seats[i]))
  })
  out <- do.call(rbind, rows)
  res <- data.frame(country = country, election_date = elections, out,
                    stringsAsFactors = FALSE)
  rownames(res) <- NULL
  attr(res, "country") <- country
  attr(res, "blocs") <- blocs
  class(res) <- c("ggpolsci_party_system", "data.frame")
  res
}

# The numbers of one election: the rows are summed by party (a bloc is one
# party; a figure is missing only when every row of the party has none), then
# election_indices() gives the effective numbers. A party with seats and no
# votes counts as 0 votes, one with votes and no seats as 0 seats; a side is
# NA only when the whole election has no figure on it. The indices need
# figures that are not missing, so a missing side is replaced by 1 for that
# call and its answer is set to NA.
system_one <- function(key, votes, seats) {
  g <- match(key, unique(key))
  tot <- function(x) {
    as.numeric(tapply(x, g, function(z) if (all(is.na(z))) NA_real_ else sum(z, na.rm = TRUE)))
  }
  v <- tot(votes)
  s <- tot(seats)
  n <- length(v)
  v_ok <- !all(is.na(v)) && sum(v, na.rm = TRUE) > 0
  s_ok <- !all(is.na(s)) && sum(s, na.rm = TRUE) > 0
  v[is.na(v)] <- 0
  s[is.na(s)] <- 0
  tab <- data.frame(party = paste0("p", seq_len(n)),
                    votes = if (v_ok) v else rep(1, n),
                    seats = if (s_ok) s else rep(1, n), stringsAsFactors = FALSE)
  ix <- election_indices(tab, party, votes, seats, others = "drop")
  data.frame(enp_votes = if (v_ok) ix$enp_votes else NA_real_,
             enp_seats = if (s_ok) ix$enp_seats else NA_real_,
             n_parties = if (v_ok) sum(v > 0) else NA_integer_,
             stringsAsFactors = FALSE)
}

#' @export
print.ggpolsci_party_system <- function(x, ...) {
  if (!all(c("election_date", "enp_votes") %in% names(x))) return(NextMethod())
  n <- nrow(x)
  yrs <- range(as.integer(format(x$election_date, "%Y")))
  years <- if (yrs[1] == yrs[2]) yrs[1] else paste0(yrs[1], "-", yrs[2])
  msg <- paste0("Party system: ", attr(x, "country"), ", ", years, ", ", n,
                if (n == 1) " election" else " elections")
  cli::cat_line(cli::format_inline("{msg}"))
  print(as.data.frame(x), ...)
  invisible(x)
}
