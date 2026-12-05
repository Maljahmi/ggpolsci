#' How each party did over many elections
#'
#' Prepares the data of the party lifelines chart (see
#' [autoplot.ggpolsci_history()]): for one country, each party's vote share (or
#' seat share) at every election, with the rows put in order so that a line
#' breaks where the party has no figure. The result is tidy data that you can
#' also plot yourself.
#'
#' The steps are these.
#'
#' 1. The rows of `country` in the window `from` to `to` are kept. Rows that
#'    ParlGov marks as lumped (`lumped = TRUE`, when the column is there: "none",
#'    "no-seat", "one-seat", "etc") are dropped, because they stand for many
#'    small parties and not for one; without this they could rank among the top
#'    parties.
#' 2. A party is its Party Facts ID. A row with no Party Facts ID is a party
#'    by its `party_id_parlgov` (when the column is there), and otherwise by its
#'    short name, so parties with no ID never merge into one line. Rows that
#'    share a Party Facts ID are one party even when they are separate lists:
#'    Bulgaria's VMRO and BNO|BN in 2021, and Germany's BWB and LBT from 1920
#'    to 1932, each become one line, and their values are added.
#' 3. The rows are summed by election and party, and a value is `NA` only if
#'    every row of it is `NA`. ParlGov sometimes puts the votes and the seats of
#'    one party on two rows (the British Conservatives in 1950 to 1966); summing
#'    puts them back on one line. The size of the chamber (`seats_total`) is
#'    the same for every row of an election, so it is taken once. The same
#'    happens to the British Conservatives' allies: from 1950 to 1966 ParlGov
#'    puts the joint vote of the Conservatives and the National Liberals (NLP)
#'    on one row ("CNL", which has the Conservatives' Party Facts ID) but
#'    splits the seats between "Con" and "NLP". The vote line of the
#'    Conservatives then includes the National Liberals and the seat line does
#'    not. To count them in both, join the three with
#'    `blocs = list(Con = c("Con", "CNL", "NLP"))`.
#' 4. The parties in `blocs` are joined into one party for each election,
#'    before the parties are ranked.
#' 5. The value is `vote_share` as it is (in percent), or `100 * seats /
#'    seats_total` for `value = "seat_share"`.
#' 6. The `top` parties with the highest peak value in the window are kept. The
#'    others are dropped, not lumped into "Other": a line for "all the rest"
#'    would mix different parties over time.
#' 7. Inside each kept party's own first-to-last stretch, every election of
#'    the country in the window at which the party has no figure gets a row
#'    with `value = NA`, so that the line breaks. The `segment` column counts
#'    the stretches of a line: it goes up after a row with no figure, and when
#'    the country had no election for more than `max_gap` years, so a line
#'    does not run across a dictatorship or a war.
#'
#' @section What a gap means:
#' A gap is "no figure in ParlGov", not "did not stand". ParlGov may leave a
#' party's vote share out, may lump a small party
#' into "no seat" or "etc", and may know a party only from some of its
#' elections. A gap can also be a stretch with no election for more than
#' `max_gap` years: Germany from 1933 to 1949, Austria from 1930 to 1945 and
#' the United Kingdom from 1935 to 1945. For most countries the line then breaks
#' because of the war or the dictatorship, and not because of the party.
#'
#' @section Names and ParlGov coverage:
#' The name of a party (the column `party`) is its short name in
#' [party_table] when the Party Facts ID is in the table, and otherwise its
#' latest ParlGov short name. ParlGov joins the names of a party that was
#' renamed with `|` (for example "PDS|Li"); only the last part is used then.
#'
#' [parlgov_elections] ends between 2018 and 2023, depending on the country.
#' To draw a newer election, add its rows to the data with the same columns
#' and give the result as `data`, as in the example below. The source is
#' "ParlGov" when every election of the country in the window is in
#' [parlgov_elections] (compared by date). When only some are, it is
#' "ParlGov" and the years that are not are kept in the `added_years`
#' attribute, and the chart says "Source: ParlGov; 2024 from other data." When
#' none is, there is no source, and you should add your own with
#' [ggplot2::labs()].
#'
#' @param data A data frame with one row per party and election. It needs
#'   `country`, `election_date` (a `Date`), `partyfacts_id`, `party_name_short`
#'   and `vote_share`; `value = "seat_share"` also needs `seats` and
#'   `seats_total`. `party_id_parlgov` is used for parties with no Party Facts
#'   ID when it is there. The default is [parlgov_elections]. An error names
#'   every missing column.
#' @param country One country, as an ISO 3166 alpha-3 code such as `"GBR"`.
#' @param from,to The first and the last election to include, as years
#'   (numbers) or `Date`s; both are inclusive. `NULL` (the default) leaves the
#'   window open at that end.
#' @param top The number of parties to keep, by their highest value in the
#'   window (default 6). If it is more than the number of parties, all are
#'   kept.
#' @param value `"vote_share"` (the default) or `"seat_share"`.
#' @param max_gap The longest time, in years, between two elections of the
#'   country that a line may cross (default 7).
#' @param blocs Optional named list of parties that run as one, with the party
#'   names as they are written in `party_name_short`, as in
#'   [coalition_options()]: `list("CDU/CSU" = c("CDU", "CSU"))`. A bloc is
#'   one line, with the bloc name as its name.
#' @return A data frame of class `ggpolsci_history` with one row for each party
#'   and election, sorted by the party's highest value (largest first) and then
#'   by date: `country`, `election_date`, `party` (the name), `partyfacts_id`
#'   (`NA` for a bloc and for a party with no ID), `group` (the key of the
#'   party: it is different for every line), `value` (percent; `NA` where the
#'   line breaks) and `segment` (the stretch of the line). Attributes:
#'   `country`, `value` (`"vote_share"` or `"seat_share"`), `source`
#'   (`"ParlGov"` when the elections of the window are in [parlgov_elections],
#'   else `NULL`), `added_years` (the years of the elections that are not in
#'   [parlgov_elections]; empty when all are), `max_gap` and `blocs`.
#' @family party history
#' @seealso [autoplot.ggpolsci_history()], [parlgov_elections]
#' @examples
#' party_history(country = "GBR", from = 1945)
#'
#' # Germany, with the CDU and the CSU as one line
#' party_history(country = "DEU", from = 1949,
#'               blocs = list("CDU/CSU" = c("CDU", "CSU")))
#'
#' # A newer election: bind its rows to ParlGov's (here the UK in 2024)
#' cols <- c("country", "election_date", "partyfacts_id", "party_name_short", "vote_share")
#' uk24 <- subset(elections_example, country == "GBR")
#' uk24$party_name_short <- uk24$party
#' newer <- rbind(parlgov_elections[, cols], uk24[, cols])
#' tail(party_history(newer, "GBR", from = 2010, top = 3))
#' @export
party_history <- function(data = ggpolsci::parlgov_elections, country, from = NULL, to = NULL,
                          top = 6, value = c("vote_share", "seat_share"), max_gap = 7,
                          blocs = NULL) {
  fn <- "party_history"
  bad <- function(msg) {
    cli::cli_abort("{paste0(fn, '(): ', msg)}", class = "ggpolsci_error_history_args",
                   call = NULL)
  }
  value <- history_value(value, bad)
  if (!is.data.frame(data)) bad("`data` must be a data frame.")
  need <- c("country", "election_date", "partyfacts_id", "party_name_short", "vote_share")
  if (value == "seat_share") need <- c(need, "seats", "seats_total")
  miss <- setdiff(need, names(data))
  if (length(miss) > 0) {
    bad(paste0("`data` lacks the column", if (length(miss) > 1) "s " else " ",
               paste0("`", miss, "`", collapse = ", "), "."))
  }
  if (missing(country) || !is.character(country) || length(country) != 1L || is.na(country)) {
    bad("`country` must be one country code, such as \"GBR\".")
  }
  top <- history_whole(top, "top", 1, bad)
  if (!(is.numeric(max_gap) && length(max_gap) == 1L && is.finite(max_gap) && max_gap >= 0)) {
    bad("`max_gap` must be a number of years, 0 or more.")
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
  elections <- sort(unique(d$election_date))
  # ParlGov, or ParlGov with elections added: compare the dates of the window
  # with those of the country in parlgov_elections
  pg_all <- ggpolsci::parlgov_elections
  pg_dates <- unique(pg_all$election_date[!is.na(pg_all$country) & pg_all$country == country])
  in_pg <- elections %in% pg_dates
  is_parlgov <- any(in_pg)
  added_years <- as.integer(format(elections[!in_pg], "%Y"))
  # lumped rows ("none", "etc", ...) are not parties
  if ("lumped" %in% names(d)) d <- d[!(d$lumped %in% TRUE), , drop = FALSE]
  if (nrow(d) == 0) bad("no row of the window has a party.")

  # the party of each row
  pg <- if ("party_id_parlgov" %in% names(d)) d$party_id_parlgov else rep(NA, nrow(d))
  nm <- as.character(d$party_name_short)
  key <- ifelse(!is.na(d$partyfacts_id), paste0("pf:", d$partyfacts_id),
                ifelse(!is.na(pg), paste0("pg:", pg),
                       ifelse(!is.na(nm), paste0("nm:", nm), NA_character_)))
  has_key <- !is.na(key)
  d <- d[has_key, , drop = FALSE]
  key <- key[has_key]
  pg <- pg[has_key]
  nm <- nm[has_key]
  if (length(key) == 0) bad("no row of the window has a party.")

  # the latest short name of each party, before blocs
  ord_time <- order(d$election_date, decreasing = TRUE)
  latest <- function(k) {
    i <- ord_time[key[ord_time] == k & !is.na(nm[ord_time])]
    if (length(i) == 0) NA_character_ else nm[i[1]]
  }
  keys_all <- unique(key)
  short <- vapply(keys_all, latest, "")
  pf_of <- ifelse(startsWith(keys_all, "pf:"), sub("^pf:", "", keys_all), NA_character_)

  # blocs: every party that has a member's name is joined
  blocs <- history_blocs(blocs, nm, bad)
  bloc_key <- character()
  for (b in names(blocs)) {
    ks <- unique(key[nm %in% blocs[[b]]])
    clash <- ks[ks %in% names(bloc_key)]
    if (length(clash) > 0) {
      bad(paste0("a party can be in one bloc only; check `blocs` for ",
                 paste(blocs[[b]], collapse = ", "), "."))
    }
    bloc_key[ks] <- paste0("bloc:", b)
  }
  if (length(bloc_key) > 0) {
    joined <- key %in% names(bloc_key)
    key[joined] <- bloc_key[key[joined]]
  }

  # one row for each election and party
  cell <- paste(as.integer(d$election_date), key, sep = "\r")
  g <- match(cell, unique(cell))
  sum_na <- function(v) {
    as.numeric(tapply(v, g, function(z) if (all(is.na(z))) NA_real_ else sum(z, na.rm = TRUE)))
  }
  first_row <- !duplicated(g)
  cells <- data.frame(election_date = d$election_date[first_row], key = key[first_row],
                      stringsAsFactors = FALSE)
  if (value == "vote_share") {
    cells$value <- sum_na(as.numeric(d$vote_share))
  } else {
    seats <- sum_na(as.numeric(d$seats))
    total_by_date <- vapply(elections, function(dt) {
      v <- as.numeric(d$seats_total[d$election_date == dt])
      v <- v[!is.na(v)]
      if (length(v) == 0) NA_real_ else v[1]
    }, 0)
    total <- total_by_date[match(cells$election_date, elections)]
    cells$value <- ifelse(is.na(seats) | is.na(total) | total <= 0, NA_real_,
                          100 * seats / total)
  }
  cells <- cells[!is.na(cells$value), , drop = FALSE]
  if (nrow(cells) == 0) bad("no party has a value in the window.")

  # the parties with the highest peaks
  peak <- tapply(cells$value, cells$key, max)
  keys <- names(peak)[order(-as.numeric(peak), match(names(peak), unique(cells$key)))]
  keys <- utils::head(keys, top)
  peak <- peak[keys]

  # the rows, with the gaps filled and the segments counted
  years_between <- c(Inf, diff(as.numeric(elections)) / 365.25)
  rows <- lapply(keys, function(k) {
    ck <- cells[cells$key == k, , drop = FALSE]
    span <- elections >= min(ck$election_date) & elections <= max(ck$election_date)
    dts <- elections[span]
    val <- ck$value[match(dts, ck$election_date)]
    gap <- years_between[span]
    gap[1] <- 0
    brk <- c(FALSE, is.na(val[-length(val)])) | gap > max_gap
    data.frame(election_date = dts, group = k, value = val, segment = cumsum(brk) + 1L,
               stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)

  # names
  is_bloc <- startsWith(keys, "bloc:")
  is_pf <- startsWith(keys, "pf:")
  ids <- ifelse(is_pf, sub("^pf:", "", keys), NA_character_)
  ids_int <- suppressWarnings(as.integer(ids))
  nice <- rep(NA_character_, length(keys))
  if (any(is_pf)) {
    lab <- label_party(by = "partyfacts")(ids_int[is_pf])
    nice[is_pf] <- ifelse(lab == as.character(ids_int[is_pf]), NA_character_, lab)
  }
  fallback <- short[match(keys, keys_all)]
  fallback <- sub("^.*[|]", "", fallback)
  names_out <- ifelse(is_bloc, sub("^bloc:", "", keys),
                      ifelse(!is.na(nice), nice, fallback))
  names_out[is.na(names_out)] <- sub("^[a-z]+:", "", keys[is.na(names_out)])

  m <- match(out$group, keys)
  res <- data.frame(
    country = country,
    election_date = out$election_date,
    party = names_out[m],
    partyfacts_id = ids_int[m],
    group = out$group,
    value = out$value,
    segment = as.integer(out$segment),
    stringsAsFactors = FALSE
  )
  res <- res[order(m, res$election_date), , drop = FALSE]
  rownames(res) <- NULL
  attr(res, "country") <- country
  attr(res, "value") <- value
  attr(res, "source") <- if (is_parlgov) "ParlGov" else NULL
  attr(res, "added_years") <- added_years
  attr(res, "max_gap") <- max_gap
  attr(res, "blocs") <- blocs
  class(res) <- c("ggpolsci_history", "data.frame")
  res
}

history_value <- function(value, bad) {
  ok <- c("vote_share", "seat_share")
  if (identical(value, ok)) return(ok[1])
  if (is.character(value) && length(value) == 1L && !is.na(value) && value %in% ok) return(value)
  bad("`value` must be \"vote_share\" or \"seat_share\".")
}

history_whole <- function(x, arg, min, bad) {
  ok <- is.numeric(x) && length(x) == 1L && is.finite(x) && abs(x - round(x)) < 1e-8 && x >= min
  if (!ok) bad(paste0("`", arg, "` must be a whole number of ", min, " or more."))
  as.integer(round(x))
}

# `from` or `to` as a Date: a year (the first or the last day of it) or a Date
history_bound <- function(x, arg, tail, bad) {
  if (is.null(x)) return(NULL)
  if (inherits(x, "Date") && length(x) == 1L && !is.na(x)) return(x)
  if (is.numeric(x) && length(x) == 1L && is.finite(x) && abs(x - round(x)) < 1e-8) {
    return(as.Date(sprintf("%04d-%s", as.integer(round(x)), tail)))
  }
  bad(paste0("`", arg, "` must be a year (a number) or a Date."))
}

# `blocs` as in coalition_options(): a named list of short names found in the
# window; the members are not repeated
history_blocs <- function(blocs, names_in_data, bad) {
  if (is.null(blocs)) return(list())
  nm <- names(blocs)
  ok <- is.list(blocs) && length(blocs) > 0 && !is.null(nm) && !anyNA(nm) &&
    all(nzchar(trimws(nm))) && !anyDuplicated(nm) &&
    all(vapply(blocs, function(b) {
      (is.character(b) || is.factor(b)) && length(b) > 0 && !anyNA(b)
    }, logical(1)))
  if (!ok) {
    bad("`blocs` must be a list of party names with a different name for each bloc, such as `list(\"CDU/CSU\" = c(\"CDU\", \"CSU\"))`.")
  }
  blocs <- lapply(blocs, function(b) unique(as.character(b)))
  members <- unlist(blocs, use.names = FALSE)
  miss <- setdiff(members, names_in_data)
  if (length(miss) > 0) {
    bad(paste0("`blocs` has parties that are not in the window: ", paste(miss, collapse = ", "),
               ". Use the names as they are written in `party_name_short`."))
  }
  twice <- unique(members[duplicated(members)])
  if (length(twice) > 0) {
    bad(paste0("a party can be in one bloc only: ", paste(twice, collapse = ", "), "."))
  }
  blocs
}

#' @export
print.ggpolsci_history <- function(x, ...) {
  # a column subset is not a party history any more: print it as a data frame
  if (!all(c("group", "election_date") %in% names(x))) return(NextMethod())
  n <- length(unique(x$group))
  yrs <- range(as.integer(format(x$election_date, "%Y")))
  years <- if (yrs[1] == yrs[2]) yrs[1] else paste0(yrs[1], "-", yrs[2])
  what <- if (identical(attr(x, "value"), "seat_share")) "seat share" else "vote share"
  msg <- paste0("Party history: ", attr(x, "country"), ", ", years, ", ", n,
                if (n == 1) " party, " else " parties, ", what)
  cli::cat_line(cli::format_inline("{msg}"))
  print(as.data.frame(x), ...)
  invisible(x)
}
