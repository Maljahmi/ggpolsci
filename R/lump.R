#' Group small parties into "Other"
#'
#' Turns a party column into a factor in which parties with few seats are
#' replaced by one label, so a chart or a table shows the large parties and one
#' "Other" group. The seats of a party are added up over all rows that name it.
#'
#' A party is lumped when:
#'
#' * its total seats are fewer than `min`; or
#' * `same_color = TRUE`, its total seats are `min` or more, and its color in
#'   the party table is the same hex code as that of a party with more seats
#'   in the same data. Two such parties would be indistinguishable in a
#'   chart, so the smaller one goes to `other`. Parties with the same seats
#'   and the same color are both kept. A party with no match in the table has
#'   no color to compare and is never lumped for its color. A message, once
#'   per session (class `ggpolsci_message_same_color`), names the parties
#'   lumped for their color.
#'
#' Parties are matched as in [party_lookup()], and only for the color rule. A
#' value that matches parties of several countries has no color to compare, so
#' it is never lumped for its color; pass `country` to give it one.
#' The party column is compared as text, so the same text in two countries is
#' one party here; lump each country on its own when that matters.
#'
#' The levels are the kept parties in the order of their first appearance in
#' `party`, then `other`. `other` is a level only when some row is lumped. `NA`
#' stays `NA`. The factor carries the attribute `lumped` (which rows were
#' lumped); it is lost when you subset the rows (`x[i]`, or a data frame
#' subset), and the label in `other` then counts as an ordinary party for
#' [election_indices()].
#'
#' This function does not decide what counts as "small" for you, does not
#' merge parties that are the same party under two names (see
#' [check_parties()]), and does not change the party table's colors.
#'
#' @param party Party names or IDs, one per row.
#' @param seats Seats of each row: numbers that are not missing or negative,
#'   one per row.
#' @param min A party with fewer seats than this (in total) is lumped. The
#'   default of 1 lumps only parties with no seats.
#' @param other The label of the lumped group.
#' @param same_color `TRUE` to lump a party whose color is the same as that of
#'   a party with more seats. See the details.
#' @param same_colour An alias of `same_color` (British spelling). If both are
#'   given and differ, the function stops with an error.
#' @inheritParams party_lookup
#' @return A factor with one value per row of `party`, with the attribute
#'   `lumped`: a logical vector that is `TRUE` for the rows put in `other`.
#' @family party tools
#' @seealso [party_factor()] to order the parties, [check_parties()]
#' @examples
#' uk <- elections_example[elections_example$country == "GBR", ]
#' grouped <- party_lump(uk$party, uk$seats, min = 10, country = "GBR")
#' table(grouped)
#' sum(attr(grouped, "lumped"))
#' @export
party_lump <- function(party, seats, min = 1, other = "Other",
                       same_color = TRUE, country = NULL, same_colour = NULL) {
  fn <- "party_lump"
  if (!is.null(same_colour)) {
    if (!missing(same_color) && !identical(same_color, same_colour)) {
      cli::cli_abort(paste0(fn, "(): `same_color` and `same_colour` are the ",
                            "same argument, but they differ. Give only one."),
                     call = NULL)
    }
    same_color <- same_colour
  }
  p <- as.character(party)
  n <- length(p)
  ok_seats <- is.numeric(seats) && length(seats) == n && !anyNA(seats) &&
    all(seats >= 0)
  if (!ok_seats) {
    msg <- paste0(fn, "(): `seats` must be numbers that are not missing or ",
                  "negative, one per value of `party` (", n, ").")
    cli::cli_abort("{msg}", class = "ggpolsci_error_seats", call = NULL)
  }
  if (!is.numeric(min) || length(min) != 1 || is.na(min) || min < 0) {
    cli::cli_abort(paste0(fn, "(): `min` must be one number, 0 or more."),
                   call = NULL)
  }
  if (!is.character(other) || length(other) != 1 || is.na(other) || !nzchar(other)) {
    cli::cli_abort(paste0(fn, "(): `other` must be one label."), call = NULL)
  }
  if (!is.logical(same_color) || length(same_color) != 1 || is.na(same_color)) {
    cli::cli_abort(paste0(fn, "(): `same_color` must be TRUE or FALSE."),
                   call = NULL)
  }
  country <- row_country(country, n, fn)

  keys <- unique(p[!is.na(p)])
  total <- vapply(keys, function(k) sum(seats[!is.na(p) & p == k]), 1)
  lump <- total < min
  if (same_color && length(keys) > 0 && any(!lump)) {
    # a name that matches parties of several countries has no color to compare
    idx <- match_parties(p, country = country, fn = fn, on_ambiguous = "mark")
    hex <- toupper(pc_table()$color[idx[match(keys, p)]])
    rival <- rep(NA_character_, length(keys))
    for (i in which(!lump & !is.na(hex))) {
      better <- which(!is.na(hex) & hex == hex[i] & total > total[i])
      if (length(better) > 0) {
        lump[i] <- TRUE
        rival[i] <- keys[better[which.max(total[better])]]
      }
    }
    by_color <- which(!is.na(rival))
    if (length(by_color) > 0) {
      shown <- paste0(keys[by_color], " (same color as ", rival[by_color], ")",
                      collapse = ", ")
      msg <- paste0(fn, "(): ", length(by_color),
                    if (length(by_color) == 1) " party was" else " parties were",
                    " put in \"", other, "\" because ",
                    if (length(by_color) == 1) "its color is" else "their colors are",
                    " the same as that of a party with more seats: ", shown, ".")
      inform_once(msg, class = "ggpolsci_message_same_color")
    }
  }
  if (any(lump) && other %in% keys[!lump]) {
    msg <- paste0(fn, "(): `other` (\"", other, "\") is also the name of a ",
                  "party that is kept. Choose another label.")
    cli::cli_abort("{msg}", call = NULL)
  }
  is_lumped <- !is.na(p) & p %in% keys[lump]
  out <- ifelse(is_lumped, other, p)
  levels <- c(keys[!lump], if (any(is_lumped)) other)
  out <- factor(out, levels = levels)
  attr(out, "lumped") <- is_lumped
  out
}
