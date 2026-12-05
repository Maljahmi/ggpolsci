#' Where every vote went: needed, surplus and lost votes by party
#'
#' Sorts the votes of a first-past-the-post election into three kinds for each
#' party, using one rule in every district:
#' * `needed`: the winner's votes up to one more than the runner-up's. It is
#'   the least the winner needed to win;
#' * `surplus`: the winner's votes above that;
#' * `lost`: every vote for a candidate who did not win.
#'
#' The three kinds add up to the party's votes. A district with one
#' candidate needs 1 vote, and the rest is surplus. The names are counts by
#' this rule, not a judgement that votes were wasted: the rule is not the
#' efficiency gap (which counts the winner's votes above 50% plus one), the
#' two should not be shown on one chart, and lost votes are not votes that
#' would have changed under another electoral system. The rule is stored in
#' the attribute `rule`, to print as the caption of the chart.
#'
#' @param data A data frame with one row per candidate, such as
#'   [districts_votes].
#' @param seat The column with the district (a bare name or a string). A
#'   district is one seat.
#' @param party The column with the party names. Candidates of one party are
#'   added up in the result, so "Independent" is the total of all the
#'   independents, who are separate contests: leave them out or say so in a
#'   footnote.
#' @param votes The column with the votes of each candidate (numbers that are
#'   not missing or negative).
#' @param shape `"party"` (the default) gives one row per party; `"long"`
#'   gives one row per party and kind, ready for
#'   `geom_col(position = "fill")`.
#' @return With `shape = "party"`, a data frame with one row per party, biggest
#'   first: `party`, `seats` (districts won), `votes`, `needed`, `surplus` and
#'   `lost`. With `shape = "long"`: `party`, `kind` (a factor: `needed`,
#'   `surplus`, `lost`), `votes`, `share` (of the party's votes) and `seats`.
#'   The attribute `rule` holds the rule as a sentence.
#' A district where nobody has a vote is given to its first row and needs 0
#' votes; check such a district before you trust the result.
#' @section Errors:
#' Two candidates level at the top of a district are an error of class
#' `ggpolsci_error_tie`, since no winner can be named by votes alone.
#' @examples
#' u <- vote_use(districts_votes, ons_code, party, votes)
#' head(u, 4)
#'
#' # the share of each party's votes: Reform kept 2 in 100
#' l <- vote_use(districts_votes, ons_code, party, votes, shape = "long")
#' l[l$party == "Reform", ]
#' @export
vote_use <- function(data, seat, party, votes, shape = c("party", "long")) {
  fn <- "vote_use"
  shape <- pick_option(shape, c("party", "long"), "shape", fn)
  if (!is.data.frame(data)) {
    cli::cli_abort(paste0(fn, "(): `data` must be a data frame."),
                   class = "ggpolsci_error_args", call = NULL)
  }
  s <- as.character(index_column(rlang::enquo(seat), data, "seat", fn))
  p <- as.character(index_column(rlang::enquo(party), data, "party", fn))
  v <- index_numbers(index_column(rlang::enquo(votes), data, "votes", fn), "votes", fn)
  if (anyNA(s) || anyNA(p)) {
    cli::cli_abort(paste0(fn, "(): `seat` and `party` must not have missing values."),
                   class = "ggpolsci_error_args", call = NULL)
  }
  o <- order(match(s, unique(s)), -v, seq_along(v), method = "radix")
  first <- o[!duplicated(s[o])]
  second_pos <- ave(seq_along(o), s[o], FUN = seq_along) == 2L
  top2 <- o[second_pos]
  runner <- numeric(length(first))
  # matched by position, not by name: a district may be called ""
  has_two <- s[first] %in% s[top2]
  runner[match(s[top2], s[first])] <- v[top2]
  top <- v[first]
  tie <- which(top == runner & top > 0 & has_two)
  if (length(tie) > 0) {
    msg <- paste0(fn, "(): two candidates are level at the top in district ",
                  s[first][tie[1]], " (", v[first][tie[1]], " votes).")
    cli::cli_abort("{msg}", class = "ggpolsci_error_tie", call = NULL)
  }
  needed_w <- pmin(top, runner + 1)
  kind_needed <- numeric(length(v))
  kind_surplus <- numeric(length(v))
  kind_lost <- v
  kind_needed[first] <- needed_w
  kind_surplus[first] <- top - needed_w
  kind_lost[first] <- 0
  by_party <- function(x) tapply(x, factor(p, levels = unique(p)), sum)
  won <- rep(0L, length(v))
  won[first] <- 1L
  out <- data.frame(party = unique(p), seats = as.integer(by_party(won)),
                    votes = as.numeric(by_party(v)),
                    needed = as.numeric(by_party(kind_needed)),
                    surplus = as.numeric(by_party(kind_surplus)),
                    lost = as.numeric(by_party(kind_lost)),
                    stringsAsFactors = FALSE)
  off <- abs(out$needed + out$surplus + out$lost - out$votes)
  if (any(off > 1e-6 * pmax(1, out$votes))) {
    cli::cli_abort(paste0(fn, "(): the three kinds of vote do not add up to the votes."),
                   class = "ggpolsci_error_votes", call = NULL)
  }
  out <- out[order(-out$votes, seq_len(nrow(out)), method = "radix"), , drop = FALSE]
  rownames(out) <- NULL
  rule <- paste0("Needed: the winner's votes up to one more than the runner-up's. ",
                 "Surplus: the winner's votes above that. ",
                 "Lost: all votes for candidates who did not win.")
  if (shape == "long") {
    kinds <- c("needed", "surplus", "lost")
    long <- data.frame(
      party = rep(out$party, times = 3L),
      kind = factor(rep(kinds, each = nrow(out)), levels = kinds),
      votes = c(out$needed, out$surplus, out$lost),
      stringsAsFactors = FALSE)
    long$share <- ifelse(rep(out$votes, 3L) > 0, long$votes / rep(out$votes, 3L), 0)
    long$seats <- rep(out$seats, times = 3L)
    long <- long[order(match(long$party, out$party), long$kind), , drop = FALSE]
    rownames(long) <- NULL
    out <- long
  }
  attr(out, "rule") <- rule
  out
}
