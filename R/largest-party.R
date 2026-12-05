#' The largest party of each election
#'
#' Finds the party with the most seats (or votes) in each election, the party
#' in second place, and the gap between them. It is the data of a party-stripes
#' chart (see the articles on the package website).
#'
#' Lumped rows (the `lumped` column, or the names "Other" and "Others") are
#' left out: a group of small parties is never the largest, and never the
#' runner-up. Each group of rows in `by` is one election. Rows with a missing
#' size are left out, and `incomplete` says so for the election.
#'
#' If two parties share the top size, `tie` is `TRUE` and `party` is the first
#' of them in the data; `margin_to_second` is then 0.
#'
#' @section What this does not show:
#' The largest party is not the government. A party can be largest and stay in
#' opposition, and a coalition of smaller parties can govern. Size measured in
#' seats and in votes can name different parties. Alliances that stand as one
#' list in some elections and as two parties in others (CDU and CSU) change
#' their size when they are split, so merge them first if you want one actor.
#'
#' @param data A data frame with one row per party and election.
#' @param party The column with the party names (bare name or string); in
#'   [seats_at_swing()], `party` is one party name instead.
#' @param size `"seats"` or `"votes"`: the column of that name gives the size.
#' @param by The columns that identify an election. By default `country` and
#'   `election_date`, those of them that `data` has.
#' @param ties What to do when two parties share the top size: `"flag"` keeps
#'   the first and sets `tie`, `"first"` keeps the first and drops the `tie`
#'   column, `"error"` stops with the class `ggpolsci_error_tie`.
#' @return A data frame with the `by` columns, `party`, `size`, `runner_up`,
#'   `margin_to_second`, `tie` (unless `ties = "first"`) and `incomplete`, one
#'   row per election.
#' @seealso [election_indices()]
#' @examples
#' de <- elections_example[elections_example$country == "DEU", ]
#' largest_party(de, party, size = "seats")
#' @export
largest_party <- function(data, party, size = c("seats", "votes"),
                          by = c("country", "election_date"),
                          ties = c("flag", "first", "error")) {
  fn <- "largest_party"
  size <- pick_option(size, c("seats", "votes"), "size", fn)
  ties <- pick_option(ties, c("flag", "first", "error"), "ties", fn)
  if (!is.data.frame(data)) {
    cli::cli_abort(paste0(fn, "(): `data` must be a data frame."), class = "ggpolsci_error_args", call = NULL)
  }
  if (!size %in% names(data)) {
    cli::cli_abort(paste0(fn, "(): `data` has no `", size, "` column."), class = "ggpolsci_error_args", call = NULL)
  }
  default_by <- identical(by, c("country", "election_date"))
  if (default_by) by <- intersect(by, names(data))
  if (!is.character(by) || length(by) == 0L || !all(by %in% names(data))) {
    cli::cli_abort(c(paste0(fn, "(): `by` must name columns of `data` that identify an election."),
                     i = "For example, `by = c(\"country\", \"election_date\")`."), class = "ggpolsci_error_args", call = NULL)
  }
  p <- as.character(index_column(rlang::enquo(party), data, "party", fn))
  if (anyNA(p)) {
    cli::cli_abort(paste0(fn, "(): `party` has missing names."), class = "ggpolsci_error_args", call = NULL)
  }
  v <- data[[size]]
  if (!is.numeric(v)) {
    cli::cli_abort(paste0(fn, "(): `", size, "` must be numbers."), class = "ggpolsci_error_args", call = NULL)
  }
  lump <- lumped_flags(data, p)
  key <- do.call(paste, c(lapply(by, function(b) as.character(data[[b]])), sep = "\r"))
  keys <- unique(key)
  rows <- lapply(keys, function(k) {
    i <- which(key == k)
    first <- i[1]
    use <- i[!lump[i]]
    incomplete <- anyNA(v[use])
    use <- use[!is.na(v[use])]
    o <- use[order(-v[use], seq_along(use), method = "radix")]
    top <- if (length(o) > 0) v[o[1]] else NA_real_
    tie <- length(o) > 1 && v[o[2]] == top
    if (tie && ties == "error") {
      msg <- paste0(fn, "(): two parties share the top ", size, " (", p[o[1]], " and ",
                    p[o[2]], ").")
      cli::cli_abort("{msg}", class = "ggpolsci_error_tie", call = NULL)
    }
    b <- data[first, by, drop = FALSE]
    out <- data.frame(b, party = if (length(o)) p[o[1]] else NA_character_,
                      size = top,
                      runner_up = if (length(o) > 1) p[o[2]] else NA_character_,
                      margin_to_second = if (length(o) > 1) top - v[o[2]] else NA_real_,
                      tie = tie, incomplete = incomplete, stringsAsFactors = FALSE)
    out
  })
  out <- do.call(rbind, rows)
  out <- out[do.call(order, c(unname(as.list(out[by])), list(method = "radix"))), , drop = FALSE]
  rownames(out) <- NULL
  if (ties == "first") out$tie <- NULL
  out
}
