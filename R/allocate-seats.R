#' Allocate seats from votes in one national district
#'
#' Shares out `seats` seats among parties by a divisor method (D'Hondt,
#' Sainte-Lague, modified Sainte-Lague) or a largest-remainder method (Hare,
#' Droop), after an optional threshold. It answers "how many seats would these
#' votes give under this rule?".
#'
#' This is a single national district and a mechanical counterfactual. It is
#' the upper apportionment only: it does not model districts, tiers,
#' overhang or leveling seats, direct mandates, party lists within a district,
#' or the real procedure of any country (the real Bundestag, for example, is
#' not allocated this way). Use it to ask what a rule would do to a national
#' vote, not to reproduce an official result.
#'
#' @section Methods:
#' * `"dhondt"`: highest averages with divisors 1, 2, 3, ...
#' * `"sainte_lague"`: highest averages with divisors 1, 3, 5, ...
#' * `"modified_sainte_lague"`: as Sainte-Lague, with the first divisor 1.4
#'   (1.4, 3, 5, ...).
#' * `"hare"`: largest remainder with the Hare quota, votes / seats.
#' * `"droop"`: largest remainder with the Droop quota, `floor(votes / (seats
#'   + 1)) + 1` when all votes are whole numbers and `votes / (seats + 1)` is
#'   at least 1, and `votes / (seats + 1)` otherwise (for example for shares in
#'   percent with many seats). The total of votes here is the votes of the parties that pass
#'   the threshold.
#'
#' @section Threshold and exemptions:
#' A party passes when its share of valid votes is at least `threshold`
#' percent (5 percent passes with exactly 5). Valid votes are `valid_votes`
#' when you give it, otherwise the sum of `votes`. Parties in `exempt` take
#' part whatever their share, as the SSW does in German federal elections.
#' Parties that do not pass get 0 seats and their votes are not counted in the
#' allocation.
#'
#' @section Ties:
#' When the last seat (or a seat by remainder) is tied between parties,
#' `ties = "error"` stops with class `ggpolsci_error_seat_tie`. With
#' `ties = "votes"` the party with more votes gets it; parties tied on votes
#' as well are still an error.
#'
#' @param votes Votes of each party: a numeric vector with unique party names
#'   as its names, no missing values, not negative.
#' @param seats The number of seats to share out: one whole number, 1 or more.
#' @param method One of `"dhondt"`, `"sainte_lague"`, `"modified_sainte_lague"`,
#'   `"hare"` and `"droop"`.
#' @param threshold Threshold in percent of valid votes, 0 to 100. The default
#'   0 means no threshold.
#' @param exempt Names of parties (as in `names(votes)`) that are exempt from
#'   the threshold.
#' @param ties `"error"` (the default) or `"votes"`.
#' @param valid_votes Valid votes, for the threshold and the vote shares. The
#'   default is the sum of `votes`; give it when `votes` leaves out parties.
#' @return A data frame with one row per party, in the order of `votes`:
#'   `party`, `votes`, `vote_share` (percent of valid votes), `passed`
#'   (`TRUE` when it took part), `exempt` and `seats`. The attributes `method`,
#'   `threshold`, `ties` and `note` describe the rule.
#' @family election tools
#' @seealso [election_indices()] to measure the proportionality of the result.
#' @examples
#' de <- elections_example[elections_example$country == "DEU", ]
#' v <- stats::setNames(de$votes, de$party)
#' # 5 percent threshold, with the SSW exempt, 630 seats
#' res <- allocate_seats(v, 630, "sainte_lague", threshold = 5, exempt = "SSW",
#'                       valid_votes = de$valid_votes[1])
#' res[res$seats > 0, c("party", "seats")]
#' # the same votes under D'Hondt
#' res2 <- allocate_seats(v, 630, "dhondt", threshold = 5, exempt = "SSW",
#'                        valid_votes = de$valid_votes[1])
#' res2[res2$seats > 0, c("party", "seats")]
#' @export
allocate_seats <- function(votes, seats,
                           method = c("dhondt", "sainte_lague", "modified_sainte_lague",
                                      "hare", "droop"),
                           threshold = 0, exempt = NULL, ties = c("error", "votes"),
                           valid_votes = NULL) {
  fn <- "allocate_seats"
  method <- pick_option(method, c("dhondt", "sainte_lague", "modified_sainte_lague",
                                  "hare", "droop"), "method", fn)
  ties <- pick_option(ties, c("error", "votes"), "ties", fn)
  nms <- names(votes)
  if (!is.numeric(votes) || length(votes) == 0L || is.null(nms) || anyNA(nms) ||
      any(!nzchar(nms)) || anyDuplicated(nms) > 0L) {
    cli::cli_abort(c(paste0(fn, "(): `votes` must be a numeric vector with a unique name for each party."),
                     i = "For example `c(A = 100, B = 50)`."), call = NULL)
  }
  if (anyNA(votes) || any(!is.finite(votes)) || any(votes < 0)) {
    cli::cli_abort(paste0(fn, "(): `votes` must not be missing or negative."),
                   class = "ggpolsci_error_votes", call = NULL)
  }
  if (!is.numeric(seats) || length(seats) != 1L || is.na(seats) || seats < 1 ||
      abs(seats - round(seats)) > 1e-8) {
    cli::cli_abort(paste0(fn, "(): `seats` must be one whole number, 1 or more."), call = NULL)
  }
  seats <- round(seats)
  if (!is.numeric(threshold) || length(threshold) != 1L || is.na(threshold) ||
      threshold < 0 || threshold > 100) {
    cli::cli_abort(paste0(fn, "(): `threshold` must be one number from 0 to 100 (percent)."),
                   call = NULL)
  }
  if (!is.null(exempt)) {
    exempt <- as.character(exempt)
    unknown <- setdiff(exempt, nms)
    if (length(unknown) > 0) {
      msg <- paste0(fn, "(): `exempt` has names that are not in `votes`: ",
                    paste(unknown, collapse = ", "), ".")
      cli::cli_abort("{msg}", call = NULL)
    }
  }
  total <- if (is.null(valid_votes)) sum(votes) else valid_votes
  if (is.null(valid_votes) && sum(votes) <= 0) {
    cli::cli_abort(paste0(fn, "(): `votes` are all 0, so there is nothing to allocate."),
                   class = "ggpolsci_error_votes", call = NULL)
  }
  if (!is.numeric(total) || length(total) != 1L || is.na(total) || total <= 0 ||
      sum(votes) > total * (1 + 1e-8)) {
    cli::cli_abort(paste0(fn, "(): `valid_votes` must be one positive number, at least the sum of `votes`."),
                   call = NULL)
  }
  share <- 100 * votes / total
  is_exempt <- nms %in% exempt
  passed <- (share >= threshold - 1e-9 | is_exempt) & votes > 0
  if (!any(passed)) {
    cli::cli_abort(paste0(fn, "(): no party passes the threshold."),
                   class = "ggpolsci_error_no_party_passes", call = NULL)
  }
  alloc <- integer(length(votes))
  alloc[passed] <- allocate_core(votes[passed], seats, method, ties, nms[passed], fn)
  out <- data.frame(party = nms, votes = unname(votes), vote_share = unname(share),
                    passed = passed, exempt = is_exempt, seats = alloc,
                    stringsAsFactors = FALSE)
  rownames(out) <- NULL
  attr(out, "method") <- method
  attr(out, "threshold") <- threshold
  attr(out, "ties") <- ties
  attr(out, "note") <- "single national district, mechanical counterfactual; upper apportionment only"
  out
}

# Seats for the parties that take part
allocate_core <- function(v, seats, method, ties, nms, fn) {
  if (method %in% c("dhondt", "sainte_lague", "modified_sainte_lague")) {
    k <- seq_len(seats)
    div <- switch(method, dhondt = k, sainte_lague = 2 * k - 1,
                  modified_sainte_lague = c(1.4, 2 * k[-1] - 1))
    q <- outer(v, div, "/")
    score <- as.vector(q)
    owner <- rep(seq_along(v), times = length(div))
    return(take_top(score, owner, v, seats, ties, nms, fn, base = integer(length(v))))
  }
  tot <- sum(v)
  quota <- if (method == "hare") tot / seats else {
    # the +1 of the whole-number Droop quota only when it keeps the quota
    # sensible: with votes fewer than the seats (shares in percent) it would
    # give a quota of 1 and more seats than parties can hold
    if (all(abs(v - round(v)) < 1e-8) && tot / (seats + 1) >= 1) {
      floor(tot / (seats + 1)) + 1
    } else {
      tot / (seats + 1)
    }
  }
  whole <- floor(v / quota + 1e-9)
  left <- seats - sum(whole)
  if (left < 0 || left > length(v)) {
    msg <- paste0(fn, "(): the ", method, " quota gives ", sum(whole), " seats by whole quotas, ",
                  "so ", abs(left), if (left < 0) " too many" else " left for ", 
                  if (left < 0) "" else paste0(length(v), " parties"), " by remainder.")
    cli::cli_abort(c("{msg}", i = "Largest-remainder methods give at most one seat by remainder to each party; check `votes` and `seats`."),
                   class = "ggpolsci_error_quota", call = NULL)
  }
  if (left == 0) return(as.integer(whole))
  rem <- v / quota - whole
  take_top(rem, seq_along(v), v, left, ties, nms, fn, base = whole)
}

# Give `n` seats to the entries with the highest scores; `owner` is the party
# of each entry and `base` the seats the parties already have
take_top <- function(score, owner, v, n, ties, nms, fn, base) {
  tol <- 1e-9
  ord <- order(-score)
  cut <- score[ord[n]]
  above <- which(score > cut * (1 + tol) + 0)
  tied <- which(abs(score - cut) <= tol * max(abs(cut), 1e-300))
  if (cut == 0) tied <- which(score == 0)
  above <- setdiff(above, tied)
  need <- n - length(above)
  if (need < length(tied)) {
    who <- unique(owner[tied])
    ok <- FALSE
    if (ties == "votes") {
      vv <- v[owner[tied]]
      o <- order(-vv)
      keep <- tied[o][seq_len(need)]
      if (vv[o][need] != vv[o][need + 1L]) {
        tied <- keep
        ok <- TRUE
      }
    }
    if (!ok) {
      msg <- paste0(fn, "(): a tie for the last seat",
                    if (need > 1) "s" else "", " between ",
                    paste(nms[who], collapse = ", "), ".")
      cli::cli_abort(c("{msg}",
                       i = if (ties == "error") "Use `ties = \"votes\"` to give it to the party with more votes."
                       else "The tied parties have the same number of votes."),
                     class = "ggpolsci_error_seat_tie", call = NULL)
    }
  }
  won <- c(above, tied)
  as.integer(base + tabulate(owner[won], nbins = length(v)))
}
