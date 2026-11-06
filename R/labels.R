#' Party labels for ggplot2 scales
#'
#' Returns a function for the `labels` argument of a scale. The function
#' replaces party names or IDs with the short, English or native name from the
#' party table. Values that match no party come back unchanged, with no
#' message, because the party scale already reports them. `NA` stays `NA`.
#'
#' A name that fits parties in two countries stops with an error when the
#' labels are made (when the plot is drawn); pass `country` to settle it. IDs
#' stored as text, such as `"9001"`, are read as names unless you say
#' `by = "partyfacts"` (or another ID type).
#'
#' @inheritParams party_lookup
#' @param style The name to show: `"short"`, `"english"` or `"native"`. A
#'   party without that name keeps the value it was given.
#' @return A function that takes party names or IDs and returns text.
#' @seealso [scale_color_party()], [party_lookup()]
#' @examplesIf exists("party_table")
#' library(ggplot2)
#' uk <- data.frame(party = c("Lab", "Con", "LD"), share = c(33.7, 23.7, 12.2))
#' ggplot(uk, aes(party, share, fill = party)) +
#'   geom_col() +
#'   scale_fill_party(country = "GBR", check = FALSE,
#'                    labels = label_party("english", country = "GBR"))
#' @export
label_party <- function(style = c("short", "english", "native"),
                        country = NULL, by = "auto") {
  style <- match.arg(style)
  by <- check_by(by, "label_party")
  force(country)
  col <- switch(style, short = "name_short", english = "name_english",
                native = "name_native")
  function(x) {
    out <- as.character(x)
    idx <- match_parties(x, country = country, by = by, fn = "label_party")
    new <- pc_table()[[col]][idx]
    ok <- !is.na(new)
    out[ok] <- new[ok]
    out
  }
}
