#' Check how party names or IDs match the party table
#'
#' Looks up each value as [party_lookup()] does, but never stops on a value
#' that does not match or matches several parties and never gives the
#' not-found message. Use it on a column before you plot it, to see which
#' values the package will find.
#'
#' The `status` of each value is one of:
#'
#' * `"matched"`: one party of the table;
#' * `"ambiguous"`: two or more parties (pass `country`, or use IDs). The
#'   `suggestion` lists them;
#' * `"unmatched"`: none. The `suggestion` is the closest name in the table, as
#'   in the "Did you mean" of the not-found message, or `NA`;
#' * `"alias-of-predecessor"`: one party, found through an alias that names an
#'   older party which ParlGov counts as the same party as the current one,
#'   such as UMP for The Republicans (France). The row and Party Facts ID are
#'   the current party's, and the `suggestion` is its short name. Only the
#'   aliases that the `notes` of the table name as older parties are
#'   recognized, so a longer form of the old name can show as `"matched"`.
#'
#' One row comes back for every element of `x`, in order, so a value that
#' repeats repeats in the result. A missing or blank value is `"unmatched"`.
#' Wrong country codes still stop the function, as in [party_lookup()].
#'
#' This function does not check colors (see [check_colorblind()]), and does
#' not change anything.
#'
#' @inheritParams party_lookup
#' @return A data frame with one row per element of `x` and the columns
#'   `value` (as text), `status`, `partyfacts_id` (`NA` unless matched) and
#'   `suggestion` (text or `NA`).
#' @family party tools
#' @seealso [party_lookup()], [party_lump()]
#' @examples
#' check_parties(c("Lab", "UMP", "Zzz"), country = c("GBR", "FRA", NA))
#' check_parties(c("Con", "Labour"), country = "GBR")
#' @export
check_parties <- function(x, country = NULL, by = "auto") {
  fn <- "check_parties"
  country <- row_country(country, length(x), fn)
  idx <- match_parties(x, country = country, by = by, fn = fn,
                       on_ambiguous = "mark")
  amb <- attr(idx, "ambiguous")
  tbl <- pc_table()
  value <- if (is.null(x)) character() else as.character(x)
  n <- length(value)
  is_amb <- vapply(amb, function(r) !is.null(r), NA)
  status <- ifelse(!is.na(idx), "matched", ifelse(is_amb, "ambiguous", "unmatched"))
  suggestion <- rep(NA_character_, n)

  # matched through an alias that names an older party
  names_used <- identical(by, "name") || (identical(by, "auto") && !is.numeric(x))
  if (names_used) {
    for (i in which(!is.na(idx))) {
      if (is_predecessor_alias(value[i], tbl[idx[i], ])) {
        status[i] <- "alias-of-predecessor"
        suggestion[i] <- tbl$name_short[idx[i]]
      }
    }
  }
  for (i in which(is_amb)) {
    r <- amb[[i]]
    suggestion[i] <- paste0(tbl$name_short[r], " (", tbl$country[r], ")",
                            collapse = "; ")
  }
  un <- which(status == "unmatched")
  if (length(un) > 0) {
    close <- party_suggestions(x, ifelse(status == "unmatched", NA_integer_, 0L),
                               country, by, n = 1)
    for (i in un) {
      s <- close[[value[i]]]
      if (!is.null(s)) suggestion[i] <- s[1]
    }
  }
  data.frame(value = value, status = status,
             partyfacts_id = ifelse(is.na(idx), NA_integer_, tbl$partyfacts_id[idx]),
             suggestion = suggestion, stringsAsFactors = FALSE)
}

# Whether `value` found a table row only through an alias that the row's notes
# call an older party ("The alias UMP names the older party ...")
is_predecessor_alias <- function(value, row) {
  notes <- row$notes
  if (is.na(notes) || !grepl("older part", notes, fixed = TRUE)) return(FALSE)
  f <- fold_text(value)
  if (is.na(f) || !nzchar(f)) return(FALSE)
  current <- fold_text(c(row$name_short, row$name_english, row$name_native,
                         if ("name_common" %in% names(row)) row$name_common))
  if (f %in% current[!is.na(current)]) return(FALSE)
  # the sentence about the older parties, up to "older part"
  head <- sub("older part.*$", "", notes)
  head <- sub("^.*(The aliases? )", "", head)
  grepl(paste0(" ", f, " "), paste0(" ", fold_text(head), " "), fixed = TRUE)
}
