#' The closest path to flipping the Electoral College
#'
#' Finds the states of the winner that would have to change hands, at the least
#' cost in votes, to give the loser the `target` of electoral votes (270).
#' It is a covering knapsack solved exactly by dynamic programming over the
#' electoral votes, not a greedy sort: the states with the fewest voters per electoral vote
#' are not always the best set.
#'
#' The cost of a state is the number of voters who would have to switch from
#' the winner to the loser for the loser to lead: `floor(margin / 2) + 1`.
#' The result is a lower bound and a way to describe how close a result was.
#' It is not a campaign plan: states do not swing one by one with perfect
#' knowledge, swings are correlated, the popular vote is ignored, and a
#' faithless elector is not modelled. It is not the tipping-point state, which
#' is a different idea.
#'
#' Maine and Nebraska give two electors to the statewide winner and one to
#' the winner of each congressional district. Give a state row only the
#' electors that follow the statewide vote and pass the district electors
#' that stay as cast in `fixed_ev`. [us_president_2024] does this with its columns
#' `ev_flip`, `ev_fixed_dem` and `ev_fixed_rep`.
#'
#' @param data A data frame with one row per state (or other unit).
#' @param state,ev,margin_votes,winner Columns of `data` (bare names or
#'   strings): the unit's name, its electoral votes that follow the vote (whole
#'   numbers above 0), the winner's lead in votes (0 or more, not missing) and
#'   the winner's name (one of two values).
#' @param target Electoral votes the loser needs: one whole number, 270 by
#'   default.
#' @param fixed_ev Electoral votes that each side holds outside the rows of
#'   `data` (the district electors of Maine and Nebraska): a numeric vector
#'   named by party, or `NULL` (none).
#' @return A data frame with one row for each state that the overall winner
#'   won, fewest voters first: `state`, `ev`, `margin_votes`, `cost` (voters who
#'   would have to switch), `chosen` (in the closest path), `cum_ev` (the
#'   loser's electors plus those of the states down to this row, in this order)
#'   and `cum_ev_chosen` (the same, counting only the chosen states, `NA` for
#'   the others). Attributes: `winner`, `loser`, `target`, `needed_ev` (the
#'   electors the path must add), `total_cost` (voters), `total_ev` (the
#'   loser's electors after the flips) and `start_ev` (the electors of each
#'   side before).
#' @section Ties:
#' If the two sides hold the same number of electors (269 each), the input is
#' rejected. A path that ends at exactly 269 does not reach the `target` of
#' 270, because the House decides a tie, so it is not counted as a flip.
#' @section Errors:
#' A missing margin, a tie in electors and a target that cannot be reached are
#' errors of class `ggpolsci_error_args`.
#' @seealso [us_president_2024], [threshold_gaps()]
#' @examples
#' d <- us_president_2024
#' fixed_ev <- c(Democratic = sum(d$ev_fixed_dem), Republican = sum(d$ev_fixed_rep))
#' p <- closest_flip(d, state, ev_flip, margin, winner, fixed_ev = fixed_ev)
#' attr(p, "total_cost")
#' p[p$chosen, c("state", "ev", "cost")]
#' @export
closest_flip <- function(data, state, ev, margin_votes, winner, target = 270, fixed_ev = NULL) {
  fn <- "closest_flip"
  bad <- function(msg) cli::cli_abort("{paste0(fn, '(): ', msg)}", class = "ggpolsci_error_args", call = NULL)
  if (!is.data.frame(data)) bad("`data` must be a data frame.")
  st <- as.character(index_column(rlang::enquo(state), data, "state", fn))
  e <- index_column(rlang::enquo(ev), data, "ev", fn)
  m <- index_column(rlang::enquo(margin_votes), data, "margin_votes", fn)
  w <- as.character(index_column(rlang::enquo(winner), data, "winner", fn))
  if (!is.numeric(e) || anyNA(e) || any(e < 1) || any(e != round(e))) bad("`ev` must be whole numbers above 0.")
  if (!is.numeric(m) || anyNA(m)) bad("`margin_votes` must be numbers; a missing margin is an error.")
  if (any(!is.finite(m))) bad("`margin_votes` must be finite numbers.")
  if (any(m < 0)) bad("`margin_votes` must not be negative.")
  if (anyNA(w) || anyNA(st) || anyDuplicated(st)) bad("`state` and `winner` must not be missing, and each state appears once.")
  if (!(is.numeric(target) && length(target) == 1L && is.finite(target) && target >= 1 &&
        target == round(target))) bad("`target` must be one whole number of 1 or more.")
  if (!is.null(fixed_ev) && !(is.numeric(fixed_ev) && !is.null(names(fixed_ev)) && !anyNA(fixed_ev) && all(is.finite(fixed_ev)) &&
                          all(fixed_ev >= 0) && all(fixed_ev == round(fixed_ev)) &&
                          !anyNA(names(fixed_ev)) && all(nzchar(names(fixed_ev))) && !anyDuplicated(names(fixed_ev)))) {
    bad("`fixed_ev` must be a named vector of whole numbers (electors held outside the rows by each party, one name each), or NULL.")
  }
  sides <- unique(c(w, names(fixed_ev)))
  if (length(sides) != 2L) bad("the winners (with the names of `fixed_ev`) must be exactly two parties.")
  start <- stats::setNames(vapply(sides, function(s) sum(e[w == s]) + (if (s %in% names(fixed_ev)) fixed_ev[[s]] else 0), 0), sides)
  if (start[[1]] == start[[2]]) bad("the two sides have the same number of electors.")
  win <- names(start)[which.max(start)]
  lose <- setdiff(sides, win)
  need <- max(0, target - start[[lose]])
  cand <- which(w == win)
  cost <- floor(m[cand] / 2) + 1
  if (sum(e[cand]) < need) bad("the target cannot be reached: the winner's units hold too few electors.")
  chosen <- cover_min_cost(e[cand], cost, need)
  o <- order(cost, st[cand], method = "radix")
  idx <- cand[o]
  out <- data.frame(state = st[idx], ev = as.numeric(e[idx]), margin_votes = as.numeric(m[idx]),
                    cost = cost[o], chosen = chosen[o], stringsAsFactors = FALSE)
  out$cum_ev <- start[[lose]] + cumsum(out$ev)
  out$cum_ev_chosen <- ifelse(out$chosen, start[[lose]] + cumsum(out$ev * out$chosen), NA_real_)
  attr(out, "winner") <- win
  attr(out, "loser") <- lose
  attr(out, "target") <- target
  attr(out, "needed_ev") <- need
  attr(out, "total_cost") <- sum(out$cost[out$chosen])
  attr(out, "total_ev") <- start[[lose]] + sum(out$ev[out$chosen])
  attr(out, "start_ev") <- start
  out
}

# Set of items with the least total cost (electors `ev`, cost `cost`) that holds at least
# `need` electors: dynamic programming over electors. Returns a logical vector.
cover_min_cost <- function(ev, cost, need) {
  n <- length(ev)
  if (need <= 0 || n == 0L) return(rep(FALSE, n))
  dp <- matrix(Inf, n + 1L, need + 1L)
  dp[1L, 1L] <- 0
  e <- 0:need
  for (i in seq_len(n)) {
    take <- dp[i, pmax(0, e - ev[i]) + 1L] + cost[i]
    dp[i + 1L, ] <- pmin(dp[i, ], take)
  }
  chosen <- rep(FALSE, n)
  at <- need
  for (i in n:1) {
    if (dp[i + 1L, at + 1L] < dp[i, at + 1L]) {
      chosen[i] <- TRUE
      at <- max(0, at - ev[i])
    }
  }
  chosen
}
