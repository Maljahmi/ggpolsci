#' Which seats changed hands between two elections
#'
#' Matches the seats of two elections by their id and counts, for every pair of
#' parties, the seats that went from the first to the second: the seats the
#' `before` winner held and the `now` winner took. The result is the data of
#' the seat flow chart (see [autoplot.ggpolsci_seat_flow()]), and is useful on
#' its own as a transition table.
#'
#' This is about seats, not voters. A seat that changed hands says who won the
#' district, not that voters switched parties: the electorate may have changed,
#' turnout may have moved, and a new map moves voters between districts.
#'
#' @section Redrawn districts:
#' `seat_flow()` follows a district by its id, so it assumes that the same id
#' is the same seat in both elections. After a redistricting this is only
#' true by name: a "flip" is then the same district number under a new map.
#' Give `redrawn`, a logical column of `now`, to count the seats of such
#' districts in the `redrawn` column of the result. The chart then outlines the
#' seats that changed hands in redrawn districts (the seats held in them are
#' not outlined). With [us_house_2022] and [us_house_2024] these are the five
#' states that used new maps in 2024: AL, GA, LA, NC and NY. In Georgia,
#' GA-06 and GA-07 were also renumbered, so those two ids follow numbers and
#' not places.
#'
#' @section New and abolished seats:
#' A seat in `now` only has `from = "New seat"`, and a seat in `before` only has
#' `to = "Abolished"`. They are never dropped. If there are any, one message
#' of class `ggpolsci_message_seat_flow` gives the counts.
#'
#' @section Errors:
#' These are errors of class `ggpolsci_error_seat_flow_args`: `now` or `before`
#' is not a data frame; a column is missing from one of them; an id appears
#' more than once in one data frame; there are no seats at all (both data
#' frames have no rows); or a winner is missing (`NA`). A missing
#' winner is an unreported result, such as an uncontested seat: fill it in
#' (with the party that won) before calling.
#'
#' @param now,before Data frames with one row per seat: the later and the
#'   earlier election.
#' @param id,winner Columns of both data frames (bare names or strings): the
#'   seat's id, and the party that won it.
#' @param country The country (or the countries, as for [party_colors()]) used
#'   to find the party colors when the chart is drawn. It is kept with the
#'   result. `NULL` (the default) keeps none.
#' @param redrawn Optional logical column of `now` (a bare name or a string):
#'   `TRUE` for a seat whose district was redrawn. `NULL` (the default) means
#'   none were. A missing value counts as `FALSE`.
#' @return A data frame of class `ggpolsci_seat_flow` with one row for each
#'   pair of parties that has seats, ordered by `from` and then `to` (parties
#'   in the order of their seats in `before`, largest first): `from` and `to`
#'   (character), `seats` (integer), `held` (`from == to`) and `redrawn`
#'   (integer: how many of the seats of the row are in redrawn districts; 0
#'   when `redrawn = NULL`). Attributes: `country`; `flipped` (the ids whose
#'   winner changed, new and abolished seats excluded); `n_new`;
#'   `n_abolished`; `n_seats` (the seats of `now`); and `redrawn_given`
#'   (whether `redrawn` was given).
#' @family seat flow
#' @seealso [autoplot.ggpolsci_seat_flow()], [us_house_2022], [us_house_2024]
#' @examples
#' flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
#'                   country = "USA", redrawn = redrawn)
#' flow
#' attr(flow, "flipped")
#' @export
seat_flow <- function(now, before, id, winner, country = NULL, redrawn = NULL) {
  fn <- "seat_flow"
  bad <- function(msg) {
    cli::cli_abort("{paste0(fn, '(): ', msg)}", class = "ggpolsci_error_seat_flow_args",
                   call = NULL)
  }
  if (!is.data.frame(now)) bad("`now` must be a data frame.")
  if (!is.data.frame(before)) bad("`before` must be a data frame.")
  id_col <- flow_column_name(rlang::enquo(id), "id", bad)
  win_col <- flow_column_name(rlang::enquo(winner), "winner", bad)
  red_quo <- rlang::enquo(redrawn)
  red_col <- if (rlang::quo_is_null(red_quo)) NULL else flow_column_name(red_quo, "redrawn", bad)
  for (col in c(id_col, win_col)) {
    if (!col %in% names(now)) bad(paste0("column `", col, "` is not in `now`."))
    if (!col %in% names(before)) bad(paste0("column `", col, "` is not in `before`."))
  }
  if (!is.null(red_col) && !red_col %in% names(now)) {
    bad(paste0("column `", red_col, "` is not in `now`."))
  }
  if (nrow(now) + nrow(before) == 0) bad("there are no seats: `now` and `before` have no rows.")
  id_now <- as.character(now[[id_col]])
  id_before <- as.character(before[[id_col]])
  w_now <- as.character(now[[win_col]])
  w_before <- as.character(before[[win_col]])
  flow_check_ids(id_now, "now", bad)
  flow_check_ids(id_before, "before", bad)
  flow_check_winners(id_now, w_now, "now", bad)
  flow_check_winners(id_before, w_before, "before", bad)
  red <- rep(FALSE, nrow(now))
  if (!is.null(red_col)) {
    r <- now[[red_col]]
    if (!is.logical(r)) bad(paste0("`redrawn` (column `", red_col, "`) must be logical."))
    red <- !is.na(r) & r
  }
  # one row per seat: the winner before and now
  in_both <- id_now %in% id_before
  from <- w_before[match(id_now, id_before)]
  from[!in_both] <- "New seat"
  gone <- !id_before %in% id_now
  pairs <- data.frame(
    from = c(from, w_before[gone]),
    to = c(w_now, rep("Abolished", sum(gone))),
    redrawn = c(as.integer(red), rep(0L, sum(gone))),
    stringsAsFactors = FALSE
  )
  n_new <- sum(!in_both)
  n_gone <- sum(gone)
  flipped <- id_now[in_both & from != w_now]
  if (n_new + n_gone > 0) {
    msg <- paste0(fn, "(): ", n_new, " new ", if (n_new == 1) "seat" else "seats", " (in `now` only) and ",
                  n_gone, " abolished ", if (n_gone == 1) "seat" else "seats",
                  " (in `before` only) are kept, as \"New seat\" and \"Abolished\".")
    cli::cli_inform("{msg}", class = "ggpolsci_message_seat_flow")
  }
  out <- flow_count_pairs(pairs, w_before)
  attr(out, "country") <- country
  attr(out, "flipped") <- flipped
  attr(out, "n_new") <- as.integer(n_new)
  attr(out, "n_abolished") <- as.integer(n_gone)
  attr(out, "n_seats") <- nrow(now)
  attr(out, "redrawn_given") <- !is.null(red_col)
  class(out) <- c("ggpolsci_seat_flow", "data.frame")
  out
}

# The name of a column given as a bare name or a string
flow_column_name <- function(quo, arg, bad) {
  if (rlang::quo_is_missing(quo)) bad(paste0("`", arg, "` is missing."))
  expr <- rlang::quo_get_expr(quo)
  if (is.character(expr) && length(expr) == 1L && !is.na(expr)) return(expr)
  if (is.symbol(expr)) return(as.character(expr))
  bad(paste0("`", arg, "` must be a column name, bare or as a string."))
}

# "AL-01, AL-02, ... and 3 more"
flow_list_ids <- function(ids, max = 5L) {
  ids <- unique(ids)
  txt <- paste(utils::head(ids, max), collapse = ", ")
  if (length(ids) > max) txt <- paste0(txt, " and ", length(ids) - max, " more")
  txt
}

flow_check_ids <- function(ids, df, bad) {
  if (anyNA(ids)) bad(paste0("`", df, "` has a missing id."))
  dup <- unique(ids[duplicated(ids)])
  if (length(dup) > 0) {
    bad(paste0("each id must appear once in `", df, "`, but ", flow_list_ids(dup),
               if (length(dup) == 1) " appears" else " appear", " more than once."))
  }
}

flow_check_winners <- function(ids, winners, df, bad) {
  miss <- ids[is.na(winners)]
  if (length(miss) > 0) {
    bad(paste0("the winner is missing in `", df, "` for ", flow_list_ids(miss),
               ". An unreported winner must be filled in before calling seat_flow()."))
  }
}

# Count the from-to pairs, with the rows in the order of the parties
flow_count_pairs <- function(pairs, w_before) {
  key <- paste(pairs$from, pairs$to, sep = "\r")
  seats <- tapply(rep(1L, nrow(pairs)), key, sum)
  redrawn <- tapply(pairs$redrawn, key, sum)
  first <- !duplicated(key)
  out <- data.frame(from = pairs$from[first], to = pairs$to[first],
                    stringsAsFactors = FALSE)
  k <- paste(out$from, out$to, sep = "\r")
  out$seats <- as.integer(seats[k])
  out$held <- out$from == out$to
  out$redrawn <- as.integer(redrawn[k])
  ord <- flow_party_order(c(out$from, out$to), w_before, pairs)
  out <- out[order(match(out$from, ord), match(out$to, ord)), , drop = FALSE]
  out <- out[out$seats > 0, , drop = FALSE]
  rownames(out) <- NULL
  out
}

# The parties by their seats in `before`, largest first (ties by first
# appearance); then the parties only in `now`; "New seat" and "Abolished" last
flow_party_order <- function(all, w_before, pairs) {
  tab <- table(factor(w_before, levels = unique(w_before)))
  before <- names(tab)[order(-as.integer(tab), seq_along(tab))]
  now_only <- setdiff(unique(pairs$to), c(before, "Abolished"))
  if (length(now_only) > 1) {
    cnt <- table(factor(pairs$to[pairs$to %in% now_only], levels = now_only))
    now_only <- names(cnt)[order(-as.integer(cnt), seq_along(cnt))]
  }
  unique(c(before, now_only, "New seat", "Abolished"))
}

# Whether `redrawn` was given; a table that lost the attribute (a row subset)
# counts as given when it has any redrawn seat
flow_redrawn_given <- function(x) {
  g <- attr(x, "redrawn_given")
  if (is.null(g)) any(x$redrawn > 0) else isTRUE(g)
}

# The rows of the result that are seats that changed hands
flow_changed <- function(x) {
  !x$held & x$from != "New seat" & x$to != "Abolished"
}

#' @export
print.ggpolsci_seat_flow <- function(x, ...) {
  # a column subset is not a seat flow table any more: print it as a data frame
  if (!all(c("from", "to", "seats", "held", "redrawn") %in% names(x))) return(NextMethod())
  ch <- flow_changed(x)
  n <- sum(x$seats[x$to != "Abolished"])
  given <- flow_redrawn_given(x)
  tail <- if (given) paste0(" (", sum(x$redrawn[ch]), " in redrawn districts)") else ""
  cli::cat_line(cli::format_inline("Seat flow: {n} seats, {sum(x$seats[ch])} changed hands{tail}"))
  print(as.data.frame(x), ...)
  invisible(x)
}
