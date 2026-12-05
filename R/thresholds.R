#' How far each party is from the thresholds of the US House and Senate
#'
#' For each party and each rule in [chamber_thresholds] (a majority, cloture,
#' a veto override and so on), the number of seats the rule needs and how many
#' the party is short of it. The numbers are those at full membership with every
#' member present and voting: a vacancy or an absence changes them, and the
#' rules are as of the `as_of` date of the table (2026-12-04).
#'
#' @param seats The seats of each party: a named numeric vector, or a data
#'   frame with the columns `party` and `seats`. Whole numbers of 0 or more;
#'   all together at most the size of the chamber (435 in the House, 100 in
#'   the Senate). Put a caucus together before the call, for example the two
#'   independents who sit with the Democrats.
#' @param chamber `"House"` or `"Senate"`.
#' @return A data frame with one row per party and rule: `chamber`, `rule`,
#'   `party`, `seats`, `need` (the seats the rule needs at full membership),
#'   `gap` (`need` minus `seats`: positive is the number of seats still
#'   needed, 0 or less means the party has the rule alone) and `has` (`gap` is
#'   0 or less). The attribute `as_of` holds the date of the rules.
#' @seealso [chamber_thresholds] for the rules and their sources,
#'   [geom_seatbar()] for the chart.
#' @examples
#' # An illustrative 53-47 Senate
#' g <- threshold_gaps(c(Republican = 53, Democratic = 47), "Senate")
#' g[g$party == "Republican", c("rule", "need", "gap", "has")]
#' @export
threshold_gaps <- function(seats, chamber = c("House", "Senate")) {
  fn <- "threshold_gaps"
  chamber <- pick_option(chamber, c("House", "Senate"), "chamber", fn)
  if (is.data.frame(seats)) {
    if (!all(c("party", "seats") %in% names(seats))) {
      cli::cli_abort(paste0(fn, "(): a data frame needs the columns `party` and `seats`."),
                     class = "ggpolsci_error_args", call = NULL)
    }
    party <- as.character(seats$party)
    seats <- seats$seats
  } else {
    party <- names(seats)
    if (is.null(party) && length(seats) > 0) {
      cli::cli_abort(paste0(fn, "(): `seats` needs names (the parties) or must be a data frame."),
                     class = "ggpolsci_error_args", call = NULL)
    }
  }
  ok <- is.numeric(seats) && length(seats) > 0 && !anyNA(seats) && all(is.finite(seats)) &&
    all(seats >= 0) && all(seats == round(seats)) && !anyNA(party) &&
    all(nzchar(party)) && !anyDuplicated(party)
  if (!ok) {
    cli::cli_abort(paste0(fn, "(): `seats` must be whole numbers of 0 or more, one for each party, with names that are not empty and not repeated."),
                   class = "ggpolsci_error_args", call = NULL)
  }
  size <- c(House = 435, Senate = 100)[[chamber]]
  if (sum(seats) > size) {
    msg <- paste0(fn, "(): the seats add up to ", sum(seats), ", more than the ", size, " of the ", chamber, ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_args", call = NULL)
  }
  rules <- ggpolsci::chamber_thresholds
  rules <- rules[rules$chamber == chamber, , drop = FALSE]
  ord <- order(-seats, seq_along(seats), method = "radix")
  party <- party[ord]
  seats <- as.numeric(seats[ord])
  out <- data.frame(
    chamber = chamber,
    rule = rep(rules$rule, each = length(party)),
    party = rep(party, times = nrow(rules)),
    seats = rep(seats, times = nrow(rules)),
    need = rep(as.numeric(rules$seats_at_full_membership), each = length(party)),
    stringsAsFactors = FALSE)
  out$gap <- out$need - out$seats
  out$has <- out$gap <= 0
  attr(out, "as_of") <- rules$as_of[1]
  out
}
