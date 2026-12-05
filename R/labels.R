#' Party labels for ggplot2 scales
#'
#' Returns a function for the `labels` argument of a scale. The function
#' replaces party names or IDs with the short, English or native name from the
#' party table. Values that match no party come back unchanged, with no
#' message, because the party scale already reports them. `NA` stays `NA`.
#'
#' A name that fits parties in two countries stops with an error when the
#' labels are made (when the plot is drawn); pass `country` to settle it. The
#' function gets the breaks of a scale, not rows of data, so here a vector of
#' codes is a set of countries, as in [scale_fill_party()] (unlike in
#' [party_lookup()], where a vector with one code per value applies each code
#' to its own value). A `list()` follows the rules of [party_lookup()]: one set
#' for every label, or one set per label. IDs
#' stored as text, such as `"9001"`, are read as names unless you say
#' `by = "partyfacts"` (or another ID type).
#'
#' @inheritParams party_lookup
#' @param style The name to show: `"short"`, `"english"`, `"native"` or
#'   `"common"`. A party without that name keeps the value it was given,
#'   except for `"common"`. `"common"` is the everyday English-language press name, such as
#'   "Labour", "Lib Dems" or "The Left"; it is set only for the parties of
#'   the United Kingdom (GBR) and Germany (DEU) that are in the list of
#'   `name_common` in [party_table], and falls back to the short name, then to
#'   the English name, then to the value given.
#' @return A function that takes party names or IDs and returns text.
#' @seealso [scale_color_party()], [party_lookup()]
#' @examples
#' library(ggplot2)
#' uk <- data.frame(party = c("Lab", "Con", "LD"), share = c(33.7, 23.7, 12.2))
#' ggplot(uk, aes(party, share, fill = party)) +
#'   geom_col() +
#'   scale_fill_party(country = "GBR", check = FALSE,
#'                    labels = label_party("english", country = "GBR"))
#' label_party("common", country = "GBR")(c("LD", "All", "UKIP"))
#' @export
label_party <- function(style = c("short", "english", "native", "common"),
                        country = NULL, by = "auto") {
  style <- match.arg(style)
  by <- check_by(by, "label_party")
  force(country)
  col <- switch(style, short = "name_short", english = "name_english",
                native = "name_native", common = "name_common")
  function(x) {
    out <- as.character(x)
    # a labeller gets the breaks of a scale, not rows: a vector of codes is a
    # set, as in the scales; a list keeps the rules of party_lookup()
    cty <- if (is.list(country)) row_country(country, length(x), "label_party") else country
    idx <- match_parties(x, country = cty, by = by, fn = "label_party")
    tbl <- pc_table()
    new <- tbl[[col]][idx]
    if (style == "common") {
      # fall back to the short name, then to the English name
      new <- ifelse(is.na(new), tbl$name_short[idx], new)
      new <- ifelse(is.na(new), tbl$name_english[idx], new)
    }
    ok <- !is.na(new)
    out[ok] <- new[ok]
    out
  }
}
