#' Party-system indices from votes and seats
#'
#' Computes the usual summary numbers of an election from a table with one row
#' per party: the effective number of parties of votes and of seats, the
#' Golosov index, the Gallagher and Loosemore-Hanby disproportionality
#' indices, and the seat bonus of the largest party. One row of results comes
#' back for each group of `by`.
#'
#' @section Shares:
#' Vote shares are shares of `valid_votes` when you give it, otherwise of the
#' sum of `votes` in the group. Seat shares are shares of the sum of `seats`
#' in the group. With `valid_votes`, the shares of the listed parties add up
#' to less than 1 when some votes are not listed, and the indices use them as
#' they are. `valid_votes` must be the same in every row of a group.
#'
#' @section Indices:
#' With vote shares \eqn{v_i} and seat shares \eqn{s_i} (both in percent where
#' a percent sign is noted):
#' * `enp_votes`, `enp_seats`: the effective number of parties of Laakso and
#'   Taagepera (1979), \eqn{1 / \sum p_i^2}, for vote shares and for seat
#'   shares.
#' * `golosov`: the index of Golosov (2010) on vote shares,
#'   \eqn{\sum_i p_i / (p_i + p_1^2 - p_i^2)}, where \eqn{p_1} is the share of
#'   the largest party.
#' * `gallagher`: the least-squares index of Gallagher (1991),
#'   \eqn{\sqrt{\tfrac{1}{2} \sum (v_i - s_i)^2}}, in percentage points.
#' * `lh`: the index of Loosemore and Hanby (1971),
#'   \eqn{\tfrac{1}{2} \sum |v_i - s_i|}, in percentage points.
#' * `largest_party`: the party with the most votes (a tie goes to the party
#'   with more seats, then to the first row), and for it:
#'   `largest_seat_bonus`, its seat share minus its vote share in percentage
#'   points, and `advantage_ratio`, its seat share divided by its vote share.
#'
#' The formulas are also stored in the attribute `formulas` of the result.
#'
#' @section Lumped rows:
#' Many data sets give small parties as one row ("Others"). That row is not a
#' party, so any index that counts parties would be wrong. A row is lumped when
#' the column `lumped` of `data` is `TRUE`; if `data` has no `lumped` column,
#' when its party is named "Others" or "Other" (any case); and also when it
#' is flagged in the `lumped` attribute of a `party` column made by
#' [party_lump()]. `others`
#' says what to do:
#' * `"error"` (the default): stop, with class `ggpolsci_error_lumped_party`.
#' * `"bounds"`: give the effective number of parties as a range, after
#'   the idea of Taagepera (1997) for incomplete data. The lower bound treats
#'   the lumped rows of a group as one party. The upper bound splits them into
#'   parties so small that they add nothing to \eqn{\sum p_i^2}, so it is
#'   the number of the named parties alone. This upper bound is a simple,
#'   loose one, not the bound of Taagepera's paper. The result has the columns
#'   `enp_votes_lower`, `enp_votes_upper`, `enp_seats_lower` and
#'   `enp_seats_upper` in place of `enp_votes` and `enp_seats`. `golosov`,
#'   `gallagher` and `lh` have no bounds here: they treat each lumped row as
#'   one party (and `golosov` takes the largest share over all rows, a lumped
#'   row included). The largest party is never a lumped row.
#' * `"drop"`: remove the lumped rows and compute everything on the rest, with
#'   shares of the votes and seats that remain (`valid_votes` is not used). A
#'   message (class `ggpolsci_message_lumped_dropped`, once per session) says so.
#'
#' When `valid_votes` is more than the votes listed for an election, the
#' difference (votes of parties that are not in `data`) counts as one more
#' lumped row: `others = "error"` stops with class
#' `ggpolsci_error_lumped_party`, `"bounds"` treats it as one party for the
#' lower bound and as negligible parties for the upper bound, and `"drop"`
#' does not use `valid_votes`.
#'
#' This function does not decide which small parties to lump (see
#' [party_lump()]), does not merge parties that are one party under two names
#' (the UK row "Independent", for example, counts as one party; the CDU and the
#' CSU are two parties here unless you add up their rows first, as in the
#' example), and does not
#' correct for votes that are not listed beyond the rule above.
#'
#' @param data A data frame with one row per party and election.
#' @param party,votes,seats Columns of `data` (bare names): the party, its
#'   votes and its seats. Votes and seats must be numbers, not missing and not
#'   negative.
#' @param valid_votes A column of `data`: the valid votes of the election, or
#'   `NULL` to use the sum of `votes`.
#' @param others What to do with lumped rows: `"error"`, `"bounds"` or
#'   `"drop"`. See the section on lumped rows.
#' @param by Columns that name the elections in `data`, such as
#'   `c(country, election_date)` (bare names or strings), or `NULL` when `data`
#'   holds one election.
#' @return A data frame with one row per group, with the `by` columns first,
#'   then the indices above. The attributes `formulas` (the formulas, as
#'   text), `others` (the setting used) and `shares_of` (`"valid_votes"` or
#'   `"sum of votes"`) describe how it was made.
#' @references
#' Gallagher, M. (1991). Proportionality, disproportionality and electoral
#' systems. *Electoral Studies* 10(1), 33-51.
#' \doi{10.1016/0261-3794(91)90004-C}
#'
#' Golosov, G. V. (2010). The effective number of parties: A new approach.
#' *Party Politics* 16(2), 171-192.
#' \doi{10.1177/1354068809339538}
#'
#' Laakso, M. and Taagepera, R. (1979). "Effective" number of parties: A
#' measure with application to West Europe. *Comparative Political Studies*
#' 12(1), 3-27.
#' \doi{10.1177/001041407901200101}
#'
#' Loosemore, J. and Hanby, V. J. (1971). The theoretical limits of maximum
#' distortion: Some analytic expressions for electoral systems. *British
#' Journal of Political Science* 1(4), 467-477.
#' \doi{10.1017/S000712340000925X}
#'
#' Taagepera, R. (1997). Effective number of parties for incomplete data.
#' *Electoral Studies* 16(2), 145-151.
#' \doi{10.1016/S0261-3794(97)00003-6}
#' @family election tools
#' @seealso [party_lump()] to group small parties, [party_change()] for change
#'   between two elections.
#' @examples
#' de <- elections_example[elections_example$country == "DEU", ]
#' # the CDU and the CSU run as one party in the Bundestag, and the effective
#' # number of parties conventionally counts them as one: add up their rows
#' union <- de$party %in% c("CDU", "CSU")
#' one <- de[union, ][1, ]
#' one$party <- "CDU/CSU"
#' one$votes <- sum(de$votes[union])
#' one$seats <- sum(de$seats[union])
#' de <- rbind(de[!union, ], one)
#' # DE 2025 lists small parties as "Others", so give the range
#' election_indices(de, party, votes, seats, valid_votes, others = "bounds")
#' # or leave the lumped row out
#' election_indices(de, party, votes, seats, others = "drop")
#' # several elections at once
#' election_indices(elections_example, party, votes, seats, valid_votes,
#'                  others = "bounds", by = c(country, election_date))
#' @export
election_indices <- function(data, party, votes, seats, valid_votes = NULL,
                             others = c("error", "bounds", "drop"), by = NULL) {
  fn <- "election_indices"
  if (!is.data.frame(data)) {
    cli::cli_abort("election_indices(): `data` must be a data frame.", class = "ggpolsci_error_args", call = NULL)
  }
  others <- pick_option(others, c("error", "bounds", "drop"), "others", fn)
  n <- nrow(data)
  p <- index_column(rlang::enquo(party), data, "party", fn)
  v <- index_numbers(index_column(rlang::enquo(votes), data, "votes", fn), "votes", fn)
  s <- index_numbers(index_column(rlang::enquo(seats), data, "seats", fn), "seats", fn)
  vv_quo <- rlang::enquo(valid_votes)
  vv <- NULL
  if (!rlang::quo_is_null(vv_quo)) {
    vv <- index_numbers(index_column(vv_quo, data, "valid_votes", fn), "valid_votes", fn)
  }
  by_cols <- by_names(rlang::enquo(by), data, fn)
  lump <- lumped_flags(data, p)

  if (any(lump) && others == "error") {
    shown <- unique(as.character(p[lump]))
    msg <- paste0(fn, "(): ", sum(lump), " lumped row", if (sum(lump) > 1) "s" else "",
                  " (", paste(utils::head(shown, 5), collapse = ", "),
                  if (length(shown) > 5) ", ..." else "",
                  "), which cannot be counted as parties.")
    cli::cli_abort(c("{msg}",
                     i = "Use `others = \"bounds\"` for a range of the effective number of parties.",
                     i = "Use `others = \"drop\"` to leave the lumped rows out."),
                   class = "ggpolsci_error_lumped_party", call = NULL)
  }

  grp <- if (is.null(by_cols)) rep(1L, n) else {
    key <- do.call(paste, c(unname(as.list(data[by_cols])), sep = "\r"))
    match(key, unique(key))
  }
  groups <- sort(unique(grp))
  rows <- lapply(groups, function(g) {
    i <- which(grp == g)
    one_election_indices(p[i], v[i], s[i], if (is.null(vv)) NULL else vv[i],
                         lump[i], others, fn)
  })
  out <- do.call(rbind, rows)
  if (!is.null(by_cols)) {
    first <- vapply(groups, function(g) which(grp == g)[1], 1L)
    out <- cbind(data[first, by_cols, drop = FALSE], out)
  }
  rownames(out) <- NULL
  if (others == "drop" && any(lump)) {
    inform_once(paste0(fn, "(): ", sum(lump), " lumped row", if (sum(lump) > 1) "s were" else " was",
                       " left out (`others = \"drop\"`); shares are of the votes and seats that remain."),
                class = "ggpolsci_message_lumped_dropped")
  }
  attr(out, "formulas") <- index_formulas()
  attr(out, "others") <- others
  attr(out, "shares_of") <- if (is.null(vv) || others == "drop") "sum of votes" else "valid_votes"
  out
}

index_formulas <- function() {
  c(enp = "1 / sum(p^2)  (Laakso and Taagepera 1979), for vote shares and seat shares",
    golosov = "sum(p / (p + p1^2 - p^2)), p1 the largest vote share  (Golosov 2010)",
    gallagher = "sqrt(0.5 * sum((v - s)^2)), shares in percent  (Gallagher 1991)",
    lh = "0.5 * sum(abs(v - s)), shares in percent  (Loosemore and Hanby 1971)",
    largest_seat_bonus = "seat share minus vote share of the party with the most votes, in percentage points",
    advantage_ratio = "seat share divided by vote share of the party with the most votes",
    enp_bounds = "lower: lumped rows as one party; upper: lumped rows split into negligible parties (after Taagepera 1997; simpler and looser)")
}

# The indices of one election
one_election_indices <- function(p, v, s, vv, lump, others, fn) {
  if (others == "drop") {
    keep <- !lump
    p <- p[keep]; v <- v[keep]; s <- s[keep]; lump <- lump[keep]; vv <- NULL
  }
  total <- if (is.null(vv)) sum(v) else {
    u <- unique(vv)
    if (length(u) != 1L) {
      cli::cli_abort(paste0(fn, "(): `valid_votes` must be the same in every row of an election."),
                     class = "ggpolsci_error_valid_votes", call = NULL)
    }
    u
  }
  if (!is.finite(total) || total <= 0 || sum(s) <= 0 || sum(v) <= 0) {
    cli::cli_abort(paste0(fn, "(): an election has no votes or no seats to compute shares from."),
                   class = "ggpolsci_error_votes", call = NULL)
  }
  if (sum(v) > total * (1 + 1e-8)) {
    cli::cli_abort(paste0(fn, "(): the votes of the parties add up to more than `valid_votes`."),
                   class = "ggpolsci_error_valid_votes", call = NULL)
  }
  sv <- v / total
  ss <- s / sum(s)
  named <- !lump
  # votes that are not listed count as one more lumped row
  resid <- total - sum(v)
  if (resid > 1e-8 * total) {
    if (others == "error") {
      msg <- paste0(fn, "(): `valid_votes` is more than the listed votes by ",
                    format(resid, big.mark = ",", scientific = FALSE),
                    " (", round(100 * resid / total, 1), "%), which cannot be counted as a party.")
      cli::cli_abort(c("{msg}",
                       i = "Use `others = \"bounds\"` for a range of the effective number of parties.",
                       i = "Use `others = \"drop\"` to leave them out."),
                     class = "ggpolsci_error_lumped_party", call = NULL)
    }
    sv <- c(sv, resid / total)
    ss <- c(ss, 0)
    named <- c(named, FALSE)
    lump <- c(lump, TRUE)
    v <- c(v, resid)
    s <- c(s, 0)
    p <- c(as.character(p), "(unlisted)")
  }
  enp_part <- function(x, which) {
    sq_named <- sum(x[named]^2)
    sq_lumped <- sum(x[lump])^2
    switch(which, point = 1 / (sq_named + sum(x[lump]^2)),
           lower = 1 / (sq_named + sq_lumped), upper = 1 / sq_named)
  }
  gol <- function(x) {
    p1 <- max(x, 0)
    if (p1 == 0) return(NA_real_)
    sum(x / (x + p1^2 - x^2))
  }
  cand <- which(named)
  if (length(cand) == 0L) {
    largest <- NA_integer_
  } else {
    top <- cand[v[cand] == max(v[cand])]
    largest <- top[order(-s[top], top)][1]
  }
  res <- if (others == "bounds") {
    data.frame(enp_votes_lower = enp_part(sv, "lower"), enp_votes_upper = enp_part(sv, "upper"),
               enp_seats_lower = enp_part(ss, "lower"), enp_seats_upper = enp_part(ss, "upper"))
  } else {
    data.frame(enp_votes = enp_part(sv, "point"), enp_seats = enp_part(ss, "point"))
  }
  res$golosov <- gol(sv)
  res$gallagher <- sqrt(0.5 * sum((100 * (sv - ss))^2))
  res$lh <- 0.5 * sum(abs(100 * (sv - ss)))
  res$largest_party <- if (is.na(largest)) NA_character_ else as.character(p[largest])
  res$largest_seat_bonus <- if (is.na(largest)) NA_real_ else 100 * (ss[largest] - sv[largest])
  res$advantage_ratio <- if (is.na(largest)) NA_real_ else ss[largest] / sv[largest]
  res
}

# One of `choices`, from an argument that is either the whole vector (the
# default, so the first) or one value
pick_option <- function(x, choices, arg, fn) {
  if (identical(as.character(x), choices)) return(choices[1])
  if (is.character(x) && length(x) == 1L && !is.na(x) && x %in% choices) return(x)
  msg <- paste0(fn, "(): `", arg, "` must be one of ",
                paste0("\"", choices, "\"", collapse = ", "), ".")
  cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
}

# A column given as a bare name (or a string that names a column), as a vector
index_column <- function(quo, data, arg, fn) {
  if (rlang::quo_is_missing(quo)) {
    cli::cli_abort(paste0(fn, "(): `", arg, "` is missing."), class = "ggpolsci_error_args", call = NULL)
  }
  expr <- rlang::quo_get_expr(quo)
  v <- if (is.character(expr) && length(expr) == 1L && expr %in% names(data)) {
    data[[expr]]
  } else {
    rlang::eval_tidy(quo, data)
  }
  if (length(v) != nrow(data)) {
    msg <- paste0(fn, "(): `", arg, "` must have one value per row of `data` (",
                  nrow(data), "), not ", length(v), ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  v
}

# Numbers that are not missing or negative
index_numbers <- function(x, arg, fn) {
  if (!is.numeric(x) || anyNA(x) || any(!is.finite(x)) || any(x < 0)) {
    msg <- paste0(fn, "(): `", arg, "` must be numbers that are not missing or negative.")
    cli::cli_abort(c("{msg}", i = "Remove rows of parties that did not run, or use 0."),
                   class = "ggpolsci_error_votes", call = NULL)
  }
  as.numeric(x)
}

# The `by` argument: bare names, c() of names, or strings; NULL for none
by_names <- function(quo, data, fn) {
  expr <- rlang::quo_get_expr(quo)
  if (is.null(expr)) return(NULL)
  one <- function(e) {
    if (is.character(e)) e else if (is.symbol(e)) as.character(e) else NA_character_
  }
  nm <- if (is.call(expr) && identical(expr[[1]], as.name("c"))) {
    vapply(as.list(expr)[-1], one, "")
  } else if (is.character(expr)) {
    expr
  } else {
    one(expr)
  }
  if (anyNA(nm) || !all(nm %in% names(data))) {
    bad <- if (anyNA(nm)) "something that is not a column name" else
      paste(setdiff(nm, names(data)), collapse = ", ")
    msg <- paste0(fn, "(): `by` must name columns of `data`; not found: ", bad, ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  nm
}

# Rows that are a lumped group, not a party
lumped_flags <- function(data, party) {
  n <- nrow(data)
  if ("lumped" %in% names(data)) {
    flag <- data[["lumped"]]
    if (!is.logical(flag)) {
      cli::cli_abort("The `lumped` column of `data` must be TRUE or FALSE.", class = "ggpolsci_error_args", call = NULL)
    }
    flag[is.na(flag)] <- FALSE
  } else {
    nm <- tolower(trimws(as.character(party)))
    flag <- !is.na(nm) & nm %in% c("others", "other")
  }
  att <- attr(party, "lumped", exact = TRUE)
  if (is.logical(att) && length(att) == n) flag <- flag | (!is.na(att) & att)
  flag
}
