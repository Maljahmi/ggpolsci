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
#' @param extra Colors for parties that are not in the party table: a named
#'   character vector such as `c("My party" = "#336699")`. The names are matched
#'   like the values of `x` (exactly, then after folding case, accents and
#'   punctuation; IDs with `by`). They are used only for values with no match
#'   in the table, and they count as found, so they are not in the not-found
#'   message. A name that matches a party of the table is an error of class
#'   `ggpolsci_error_extra_conflict`; a color that R cannot read is an error of
#'   class `ggpolsci_error_extra_color`. `tint` and `role` apply to them too.
#' @param role What the colors are for: `"fill"` (the default) leaves them as
#'   they are. `"line"` and `"text"` darken a color that is too pale against
#'   `bg`, until its contrast reaches 3 to 1 (lines, WCAG 2 for graphics) or 4.5
#'   to 1 (text). The darkening is done in OKLCH: the hue stays the same,
#'   lightness goes down in steps of 0.01, and chroma is cut back to what
#'   sRGB can show. A color that already passes is not changed. Yellows turn
#'   olive, because a yellow cannot be dark without changing how it looks.
#'   The gray of unmatched values is darkened too. A `tint` is applied first,
#'   so a tint that makes a color too pale for its role is undone by `role`.
#' @param bg The background color for `role`, such as `"white"` (the
#'   default). On a dark background the colors are lightened instead.
#' @return A named character vector, the same length as `x`.
#' @family party tools
#' @seealso [party_lookup()], [add_party_colors()]
#' @examples
#' party_colors(c("Lab", "Con"), country = "GBR")
#' party_colors(c("CDU", "SPD"), country = "DEU", tint = 0.3)
#'
#' # A party the table does not have
#' party_colors(c("Lab", "My party"), country = "GBR",
#'              extra = c("My party" = "#336699"))
#'
#' # The SNP's yellow is faint as text on white; "text" darkens it
#' party_colors("SNP", country = "GBR")
#' party_colors("SNP", country = "GBR", role = "text")
#' @export
party_colors <- function(x, country = NULL, by = "auto", tint = 0, extra = NULL,
                         role = c("fill", "line", "text"), bg = "white") {
  fn <- "party_colors"
  check_tint(tint, fn)
  extra <- check_extra(extra, fn)
  role <- check_role(role, fn)
  bg <- check_bg(bg, fn)
  country <- row_country(country, length(x), fn)
  idx <- match_parties(x, country = country, by = by)
  ei <- extra_index(x, extra, by)
  abort_extra_conflict(as.character(x)[!is.na(ei) & !is.na(idx)], fn)
  # as in the scales: a name of `extra` that is a party of the table is an
  # error, whether or not the values use it
  cx <- unique(unlist(country, use.names = FALSE))
  if (length(cx) > 1L) cx <- rep(list(cx), length(extra))
  check_extra_conflict(extra, if (length(cx) == 0L) NULL else cx, by, fn)
  from_extra <- is.na(idx) & !is.na(ei)
  # values that have an `extra` color count as found
  found <- idx
  found[from_extra] <- 0L
  inform_unmatched(unmatched_values(x, found), fn,
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, found, country, by))
  out <- colors_from_rows(idx, tint)
  if (any(from_extra)) {
    out[from_extra] <- tint_color(unname(extra[ei[from_extra]]),
                                  rep_len(tint, length(out))[from_extra])
  }
  out <- role_colors(out, role, bg)
  names(out) <- as.character(x)
  out
}

#' @rdname party_colors
#' @export
party_colours <- party_colors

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
#' @param country Optional ISO 3166 alpha-3 country codes: a column of `data`
#'   (a bare name, `.data$name` or `data$name`), or a value such as `"GBR"`. A
#'   single code applies to every row. A vector with one code per row limits
#'   each row to its own country (an `NA` there searches all countries), so a
#'   bare column and `data$col` give the same result. To search a set of
#'   countries, give a `list()`: one entry for every row, or one per row. Any
#'   other length is an error of class `ggpolsci_error_country_length`.
#' @return `data` with a `party_color` column. An existing `party_color` column
#'   is replaced.
#' @seealso [party_colors()], [party_lookup()]
#' @examples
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
  # one code for every row, or one per row (a bare column and data$col alike)
  cty <- row_country(cty, n, "add_party_colors", what = "rows")
  idx <- match_parties(x, country = cty, by = by)
  inform_unmatched(unmatched_values(x, idx), "add_party_colors",
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, idx, cty, by))
  data$party_color <- unname(colors_from_rows(idx, 0))
  data
}

#' @rdname add_party_colors
#' @export
add_party_colours <- add_party_colors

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
