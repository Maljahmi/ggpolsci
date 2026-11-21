#' Party colors as a named vector of hex codes
#'
#' Looks up parties (see [party_lookup()] for the matching rules) and returns
#' their colors as uppercase `#RRGGBB` codes, named by the values of `x`.
#' Values that match no party get gray (`#999999`), and one message lists them
#' (once per session).
#'
#' @inheritParams party_lookup
#' @param tint A number from 0 to 1 that mixes the colors with white: 0 leaves
#'   them unchanged and 1 gives white. Gray for unmatched values is not tinted.
#' @return A named character vector, the same length as `x`.
#' @seealso [party_lookup()], [add_party_colors()]
#' @examplesIf exists("party_table")
#' party_colors(c("Lab", "Con"), country = "GBR")
#' party_colors(c("CDU", "SPD"), country = "DEU", tint = 0.3)
#' @export
party_colors <- function(x, country = NULL, by = "auto", tint = 0) {
  check_tint(tint, "party_colors")
  idx <- match_parties(x, country = country, by = by)
  inform_unmatched(unmatched_values(x, idx), "party_colors",
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, idx, country, by))
  out <- colors_from_rows(idx, tint)
  names(out) <- as.character(x)
  out
}

#' Add a party color column to a data frame
#'
#' Adds a `party_color` column with the hex color of each row's party. See
#' [party_lookup()] for the matching rules. Rows whose party is not found get
#' gray (`#999999`), and one message lists them (once per session).
#'
#' @inheritParams party_lookup
#' @param data A data frame.
#' @param party The column with party names or IDs, as a bare column name (no
#'   quotes).
#' @param country Optional ISO 3166 alpha-3 country codes, written without
#'   quotes if it is a column of `data`. A single code applies to every row. A
#'   column of `data`, given as a bare name (or as `.data$name` or
#'   `.data[["name"]]`), limits each row to its own country
#'   (an `NA` there searches all countries). Anything else, such as a vector
#'   written out or `data$iso`, is a set of countries used for every row,
#'   whatever its length.
#' @return `data` with a `party_color` column. An existing `party_color` column
#'   is replaced.
#' @seealso [party_colors()], [party_lookup()]
#' @examplesIf exists("party_table")
#' votes <- data.frame(party = c("Lab", "CDU", "SPD"),
#'                     iso = c("GBR", "DEU", "DEU"))
#' add_party_colors(votes, party, country = iso)
#' @export
add_party_colors <- function(data, party, country = NULL, by = "auto") {
  if (!is.data.frame(data)) {
    cli::cli_abort("add_party_colors(): `data` must be a data frame.", call = NULL)
  }
  party_quo <- rlang::enquo(party)
  if (rlang::quo_is_missing(party_quo)) {
    cli::cli_abort(c("add_party_colors(): `party` is missing.",
                     "i" = "Give the column that holds the party names or IDs."),
                   call = NULL)
  }
  x <- rlang::eval_tidy(party_quo, data)
  n <- nrow(data)
  if (length(x) != n) {
    msg <- paste0("add_party_colors(): `party` must have one value per row of `data` (",
                  n, "), not ", length(x), ".")
    cli::cli_abort("{msg}", call = NULL)
  }
  country_quo <- rlang::enquo(country)
  cty <- rlang::eval_tidy(country_quo, data)
  if (is.factor(cty)) cty <- as.character(cty)
  # per row only for a column of data; any other vector is a set
  is_column <- isTRUE(country_column(country_quo) %in% names(data))
  if (is_column && !is.null(cty) && length(cty) == n && n != 1) {
    cty <- as.list(clean_codes(cty))
  }
  idx <- match_parties(x, country = cty, by = by)
  inform_unmatched(unmatched_values(x, idx), "add_party_colors",
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, idx, cty, by))
  data$party_color <- unname(colors_from_rows(idx, 0))
  data
}

# The column name a `country` quosure refers to: a bare name, `.data$name`
# or `.data[["name"]]`. NA for anything else.
country_column <- function(quo) {
  expr <- rlang::quo_get_expr(quo)
  if (rlang::is_symbol(expr)) return(rlang::as_string(expr))
  if ((rlang::is_call(expr, "$") || rlang::is_call(expr, "[[")) &&
      length(expr) == 3 && identical(expr[[2]], quote(.data))) {
    v <- expr[[3]]
    if (rlang::is_symbol(v)) return(rlang::as_string(v))
    if (is.character(v) && length(v) == 1) return(v)
  }
  NA_character_
}

# Hex colors for table rows; gray for no match (or a row with no color)
colors_from_rows <- function(idx, tint) {
  col <- pc_table()$color[idx]
  known <- !is.na(col)
  if (any(known) && any(tint != 0)) {
    col[known] <- tint_color(col[known], rep_len(tint, length(col))[known])
  }
  col[!known] <- "#999999"
  col
}

check_tint <- function(tint, fn) {
  if (!is.numeric(tint) || anyNA(tint) || any(tint < 0 | tint > 1)) {
    cli::cli_abort(c(paste0(fn, "(): `tint` must be numbers between 0 and 1."),
                     "i" = "Use 0 for the color itself and 1 for white."),
                   call = NULL)
  }
}
