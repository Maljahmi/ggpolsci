#' Change in seats, vote share and rank between two elections
#'
#' Lines up the parties of two elections and gives, for each party, its seats,
#' vote share and rank in both, the change in each, and a `match` column that
#' says whether the party is in both elections, only in the new one (`"new"`),
#' or only in the old one (`"gone"`). The volatility of the party system
#' (Pedersen 1979) comes with the result.
#'
#' @section Matching:
#' With `by = "partyfacts"`, a party in `now` and a party in `before` are the
#' same party when they have the same `partyfacts_id` (a column of both data
#' frames). A row with no `partyfacts_id` is matched only by its exact
#' `party` text (same characters, same case), and the column `matched_on`
#' says which key was used (`"partyfacts"` or `"party"`). With `by = "party"`,
#' only the exact text is used. Names are never compared in any other way:
#' no fuzzy matching, no case folding, no lookup in the party table. A party
#' with no partner is flagged `"new"` or `"gone"`, so a party that changed its
#' name (or an ID that is missing on one side) shows up as one of each.
#' A party must appear once in each data frame; a repeated key is an error
#' (class `ggpolsci_error_duplicate_party`).
#'
#' @section Columns:
#' `party`, `party_before` (the name in `before`, which differs from `party`
#' when a party was matched by ID under another name), `partyfacts_id`,
#' `match`, `matched_on`, `seats_now`, `seats_before`, `seats_change`,
#' `share_now`, `share_before`, `share_change` (vote shares in percent of the
#' sum of `votes` in each data frame), `rank_now`, `rank_before`,
#' `rank_change` (by seats, rank 1 is the largest, ties share the lowest
#' rank; `rank_before - rank_now`, so a positive number is a rise) and
#' `basis`. `basis` is the column `basis_prev` of `now` when it has one (as
#' [elections_example] does: it says what the old seat numbers are, for
#' example seats on new boundaries), and otherwise `"as given"`. Changes are
#' `NA` for a new or gone party. Rows come in the order: parties in both
#' elections by seats now, new parties, gone parties, lumped rows.
#'
#' @section Volatility:
#' With vote shares in percent, the volatility of Pedersen (1979) is
#' \eqn{\tfrac{1}{2} \sum |p_{i,t} - p_{i,t-1}|}. Following Powell and Tucker
#' (2014) it splits into Type A, the part from parties that entered or left
#' (new and gone parties; half the sum of their shares), and Type B, the part
#' from parties in both elections. Total volatility is A + B. The result has
#' the one-row data frame `volatility` as an attribute, also given by
#' `volatility()`, with the columns `total`, `type_a`, `type_b`, `n_new`,
#' `n_gone` and `n_lumped`.
#'
#' Lumped rows (the `lumped` column, or a party named "Others") are not
#' parties, so they have `match = "lumped"` and are left out of volatility,
#' which then understates it. They are not ranked. A party that is in `before`
#' only counts as "gone" if it has a row there; if `before` leaves out the
#' parties that stood down, Type A volatility is understated too. A message
#' (class `ggpolsci_message_zero_votes`) says when all votes of one election are 0.
#'
#' This function does not follow parties through mergers and splits, and it
#' does not adjust seats for changed boundaries or a changed size of the
#' chamber. Every party in `before` and `now` must have votes and seats that
#' are not missing; remove rows of parties that did not run.
#'
#' @param now,before Data frames of the new and the old election, one row per
#'   party.
#' @param party,seats,votes Columns (bare names) that exist in both data
#'   frames: the party name, its seats and its votes.
#' @param by `"partyfacts"` (the default) or `"party"`. See the section on
#'   matching.
#' @return A data frame with one row per party, with the attributes
#'   `volatility`, `formulas` and `by`.
#' @references
#' Pedersen, M. N. (1979). The dynamics of European party systems: Changing
#' patterns of electoral volatility. *European Journal of Political Research*
#' 7(1), 1-26.
#' \doi{10.1111/j.1475-6765.1979.tb01267.x}
#'
#' Powell, E. N. and Tucker, J. A. (2014). Revisiting electoral volatility in
#' post-communist countries: New data, new results and new approaches.
#' *British Journal of Political Science* 44(1), 123-147.
#' \doi{10.1017/S0007123412000531}
#' @family election tools
#' @seealso [swing()] for the swing between two parties, [volatility()],
#'   [election_indices()].
#' @examples
#' # `before` here holds the 2021 figures of the parties that are in the 2025
#' # rows only, so no party is "gone" and Type A volatility is understated
#' de <- elections_example[elections_example$country == "DEU", ]
#' before <- data.frame(party = de$party, partyfacts_id = de$partyfacts_id,
#'                      seats = de$seats_prev, votes = de$votes_prev)
#' before <- before[!is.na(before$votes), ]
#' now <- de[, c("party", "partyfacts_id", "seats", "votes", "lumped")]
#' change <- party_change(now, before, party, seats, votes)
#' change[, c("party", "match", "seats_change", "share_change", "rank_change")]
#' volatility(change)
#' @export
party_change <- function(now, before, party, seats, votes,
                         by = c("partyfacts", "party")) {
  fn <- "party_change"
  for (nm in c("now", "before")) {
    if (!is.data.frame(get(nm))) {
      cli::cli_abort(paste0(fn, "(): `", nm, "` must be a data frame."), call = NULL)
    }
  }
  by <- pick_option(by, c("partyfacts", "party"), "by", fn)
  q <- list(party = rlang::enquo(party), seats = rlang::enquo(seats),
            votes = rlang::enquo(votes))
  a <- read_election_side(now, q, by, "now", fn)
  b <- read_election_side(before, q, by, "before", fn)

  keys <- c(a$key, setdiff(b$key, a$key))
  ia <- match(keys, a$key)
  ib <- match(keys, b$key)
  lump <- (!is.na(ia) & a$lumped[ia]) | (!is.na(ib) & b$lumped[ib])
  kind <- ifelse(lump, "lumped", ifelse(is.na(ib), "new", ifelse(is.na(ia), "gone", "both")))
  pick <- function(x, i) x[i]
  out <- data.frame(
    party = ifelse(is.na(ia), pick(b$party, ib), pick(a$party, ia)),
    party_before = pick(b$party, ib),
    partyfacts_id = ifelse(is.na(ia), pick(b$id, ib), pick(a$id, ia)),
    match = kind,
    matched_on = ifelse(is.na(ia), pick(b$on, ib), pick(a$on, ia)),
    seats_now = pick(a$seats, ia), seats_before = pick(b$seats, ib),
    share_now = pick(a$share, ia), share_before = pick(b$share, ib),
    stringsAsFactors = FALSE)
  out$seats_change <- out$seats_now - out$seats_before
  out$share_change <- out$share_now - out$share_before
  out$rank_now <- pick(a$rank, ia)
  out$rank_before <- pick(b$rank, ib)
  out$rank_change <- out$rank_before - out$rank_now
  out$basis <- "as given"
  if (!is.null(a$basis)) {
    out$basis <- pick(a$basis, ia)
    only <- unique(stats::na.omit(a$basis))
    if (length(only) == 1L) out$basis[is.na(out$basis)] <- only
  }
  ord <- order(match(kind, c("both", "new", "gone", "lumped")),
               -ifelse(is.na(out$seats_now), -Inf, out$seats_now),
               -ifelse(is.na(out$seats_before), -Inf, out$seats_before))
  out <- out[ord, , drop = FALSE]
  kind <- kind[ord]
  rownames(out) <- NULL

  both <- kind == "both"
  type_b <- 0.5 * sum(abs(out$share_change[both]))
  type_a <- 0.5 * (sum(out$share_now[kind == "new"]) + sum(out$share_before[kind == "gone"]))
  attr(out, "volatility") <- data.frame(
    total = type_a + type_b, type_a = type_a, type_b = type_b,
    n_new = sum(kind == "new"), n_gone = sum(kind == "gone"),
    n_lumped = sum(kind == "lumped"))
  attr(out, "formulas") <- c(
    volatility = "0.5 * sum(abs(change in vote share, percent)); total = type A + type B (Pedersen 1979)",
    type_a = "0.5 * (sum of shares of new parties + sum of shares of gone parties) (Powell and Tucker 2014)",
    type_b = "0.5 * sum(abs(change in share)) over parties in both elections (Powell and Tucker 2014)",
    rank_change = "rank_before - rank_now (positive = rose)")
  attr(out, "by") <- by
  out
}

# One election of party_change(): keys, seats, shares in percent, ranks
read_election_side <- function(df, q, by, side, fn) {
  get <- function(arg) {
    v <- tryCatch(index_column(q[[arg]], df, arg, fn),
                  error = function(e) {
                    msg <- paste0(fn, "(): `", arg, "` is not usable in `", side, "`: ",
                                  conditionMessage(e))
                    cli::cli_abort("{msg}", call = NULL)
                  })
    v
  }
  p <- get("party")
  s <- index_numbers(get("seats"), paste0("seats (", side, ")"), fn)
  v <- index_numbers(get("votes"), paste0("votes (", side, ")"), fn)
  if (anyNA(p) || any(!nzchar(as.character(p)))) {
    msg <- paste0(fn, "(): `party` has missing or empty names in `", side, "`.")
    cli::cli_abort("{msg}", call = NULL)
  }
  pc <- as.character(p)
  id <- rep(NA_integer_, length(pc))
  if (by == "partyfacts") {
    if (!"partyfacts_id" %in% names(df)) {
      msg <- paste0(fn, "(): `", side, "` has no `partyfacts_id` column, which ",
                    "`by = \"partyfacts\"` needs.")
      cli::cli_abort(c("{msg}", i = "Add the column, or use `by = \"party\"` to match exact names."),
                     call = NULL)
    }
    id <- suppressWarnings(as.integer(df[["partyfacts_id"]]))
  }
  use_id <- !is.na(id)
  key <- ifelse(use_id, paste0("pf:", id), paste0("party:", pc))
  dup <- unique(pc[key %in% key[duplicated(key)]])
  if (length(dup) > 0) {
    msg <- paste0(fn, "(): in `", side, "`, a party appears more than once: ",
                  paste(utils::head(dup, 5), collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "Each party needs one row in each election."),
                   class = "ggpolsci_error_duplicate_party", call = NULL)
  }
  lump <- lumped_flags(df, p)
  total <- sum(v)
  if (total <= 0) {
    msg <- paste0(fn, "(): all votes in `", side, "` are 0, so its vote shares and the volatility are NA.")
    inform_once(msg, class = "ggpolsci_message_zero_votes")
  }
  share <- if (total > 0) 100 * v / total else rep(NA_real_, length(v))
  rk <- rep(NA_real_, length(s))
  rk[!lump] <- rank(-s[!lump], ties.method = "min")
  basis <- if ("basis_prev" %in% names(df) && side == "now") as.character(df[["basis_prev"]]) else NULL
  list(key = key, party = pc, id = id, on = ifelse(use_id, "partyfacts", "party"),
       seats = s, share = share, rank = rk, lumped = lump, basis = basis)
}

#' Volatility of a party system
#'
#' Gives the volatility numbers that [party_change()] stored in its result:
#' total electoral volatility (Pedersen 1979) and its Type A and Type B parts
#' (Powell and Tucker 2014), with the number of new, gone and lumped rows.
#'
#' @param x The result of [party_change()].
#' @return A one-row data frame with the columns `total`, `type_a`, `type_b`,
#'   `n_new`, `n_gone` and `n_lumped`. Volatility is in percentage points of
#'   vote share. It leaves out lumped rows; see [party_change()].
#' @family election tools
#' @references
#' Pedersen, M. N. (1979). The dynamics of European party systems: Changing
#' patterns of electoral volatility. *European Journal of Political Research*
#' 7(1), 1-26.
#' \doi{10.1111/j.1475-6765.1979.tb01267.x}
#'
#' Powell, E. N. and Tucker, J. A. (2014). Revisiting electoral volatility in
#' post-communist countries: New data, new results and new approaches.
#' *British Journal of Political Science* 44(1), 123-147.
#' \doi{10.1017/S0007123412000531}
#' @examples
#' de <- elections_example[elections_example$country == "DEU", ]
#' before <- data.frame(party = de$party, partyfacts_id = de$partyfacts_id,
#'                      seats = de$seats_prev, votes = de$votes_prev)
#' before <- before[!is.na(before$votes), ]
#' now <- de[, c("party", "partyfacts_id", "seats", "votes", "lumped")]
#' volatility(party_change(now, before, party, seats, votes))
#' @export
volatility <- function(x) {
  v <- attr(x, "volatility", exact = TRUE)
  if (is.null(v)) {
    cli::cli_abort("volatility(): `x` must be the result of party_change().",
                   class = "ggpolsci_error_not_party_change", call = NULL)
  }
  v
}

#' Swing between two parties
#'
#' Gives the swing from one party to another between two elections, by the
#' formula of Butler or of Steed, from a [party_change()] result.
#'
#' @section Formulas:
#' With vote shares `a_now`, `a_before`, `b_now` and `b_before` (a is `party_a`, b is `party_b`), in percent:
#' * `"butler"`: `((a_now - a_before) - (b_now - b_before)) / 2`, the average
#'   of the gain of `party_a` and the loss of `party_b`. The units are percentage points
#'   of the whole vote.
#' * `"steed"`: `a_now / (a_now + b_now) * 100 - a_before / (a_before + b_before) * 100`,
#'   the change in the share of `party_a` in the vote of the two parties together.
#'   The units are percentage points of the two-party vote.
#'
#' A positive swing is a swing towards `party_a`. The formula is in the column
#' `formula` and in the attribute `formula` of the result. Swing is a
#' two-party measure: other parties are ignored, and it says nothing about who
#' the voters were.
#'
#' @param data The result of [party_change()], or a data frame with the
#'   columns `party`, `share_now` and `share_before`.
#' @param party_a,party_b Two parties, as they are written in the `party` column of `data`.
#'   Each must be in both elections.
#' @param type `"butler"` (the default) or `"steed"`.
#' @return A one-row data frame with the columns `party_a`, `party_b`, `type`, `swing` and
#'   `formula`.
#' @family election tools
#' @examples
#' de <- elections_example[elections_example$country == "DEU", ]
#' before <- data.frame(party = de$party, partyfacts_id = de$partyfacts_id,
#'                      seats = de$seats_prev, votes = de$votes_prev)
#' before <- before[!is.na(before$votes), ]
#' now <- de[, c("party", "partyfacts_id", "seats", "votes")]
#' change <- party_change(now, before, party, seats, votes)
#' swing(change, "CDU", "SPD")
#' swing(change, "CDU", "SPD", type = "steed")
#' @export
swing <- function(data, party_a, party_b, type = c("butler", "steed")) {
  fn <- "swing"
  type <- pick_option(type, c("butler", "steed"), "type", fn)
  need <- c("party", "share_now", "share_before")
  if (!is.data.frame(data) || !all(need %in% names(data))) {
    cli::cli_abort(paste0(fn, "(): `data` must be the result of party_change(), or have the columns ",
                          paste(need, collapse = ", "), "."), call = NULL)
  }
  for (arg in c("party_a", "party_b")) {
    v <- get(arg)
    if (!is.character(v) || length(v) != 1L || is.na(v)) {
      cli::cli_abort(paste0(fn, "(): `", arg, "` must be one party name."), call = NULL)
    }
  }
  if (identical(party_a, party_b)) {
    cli::cli_abort(paste0(fn, "(): `party_a` and `party_b` must be two different parties."), call = NULL)
  }
  grab <- function(nm) {
    i <- which(data$party == nm)
    ok <- length(i) == 1L && !is.na(data$share_now[i]) && !is.na(data$share_before[i])
    if (!ok) {
      why <- if (length(i) == 0L) "is not in `data`" else if (length(i) > 1L) "is in `data` more than once" else
        "is not in both elections"
      msg <- paste0(fn, "(): the party \"", nm, "\" ", why, ".")
      cli::cli_abort("{msg}", class = "ggpolsci_error_swing_party", call = NULL)
    }
    c(now = data$share_now[i], before = data$share_before[i])
  }
  pa <- grab(party_a)
  pb <- grab(party_b)
  if (type == "butler") {
    value <- ((pa[["now"]] - pa[["before"]]) - (pb[["now"]] - pb[["before"]])) / 2
    formula <- "((a_now - a_before) - (b_now - b_before)) / 2"
  } else {
    value <- 100 * pa[["now"]] / (pa[["now"]] + pb[["now"]]) -
      100 * pa[["before"]] / (pa[["before"]] + pb[["before"]])
    formula <- "100 * a_now / (a_now + b_now) - 100 * a_before / (a_before + b_before)"
  }
  out <- data.frame(party_a = party_a, party_b = party_b, type = type, swing = unname(value), formula = formula,
                    stringsAsFactors = FALSE)
  attr(out, "formula") <- formula
  out
}
