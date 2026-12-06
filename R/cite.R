#' Cite the party colors in a plot
#'
#' Writes one sentence for a figure note or a methods section: the package
#' version, its DOI, how many parties the plot shows, where their colors come
#' from and when they were checked.
#'
#' The sentence counts the parties that the plot's party legends show, each
#' once, even when two scales (for example `fill` and `colour`) show the same
#' party. A party listed in `limits =` is counted even when it has no data,
#' because the legend shows it. Values that match no party, and `NA`, are left
#' out. The sources are listed in the order Wikidata, Wikipedia, party
#' websites and manual, and a source with no parties is left out. A party whose
#' source is not recorded is counted as "source not recorded", so the source
#' counts always add up to the number of parties. When all the colors were
#' checked on one day, the sentence gives that one date. The DOI is left out
#' until the package has one.
#'
#' A second sentence names the sources of the party IDs, names, families and
#' left-right scores in the table: Party Facts (Döring and Regel 2019,
#' <doi:10.1177/1354068818820671>) and ParlGov (Döring and Manow
#' 2024, <doi:10.7910/DVN/2VZ5ZC>).
#'
#' Colors that you gave with `extra =` are counted apart, as "N user-supplied
#' colors", and the parties of the table are counted without them. A plot that
#' has only such colors gets "0 parties" and the count of user-supplied
#' colors.
#'
#' The sentence does not mention `tint`. If you lightened the colors, add that
#' yourself.
#'
#' A patchwork figure is not supported yet: cite each plot on its own.
#'
#' @param plot A ggplot with at least one party scale
#'   ([scale_fill_party()] or [scale_color_party()]). The default is the last
#'   plot drawn.
#' @return One character string. The function builds the plot, so a message
#'   that lists values that matched no party can appear, if it has not been
#'   shown in this session; it explains a lower count. The readability
#'   message of the party scales and the seat chart's message about repeated
#'   parties are held back. The readability message still comes when the plot
#'   is drawn, also if you cite the plot first.
#' @seealso [check_colorblind()]
#' @examples
#' library(ggplot2)
#' uk <- data.frame(party = c("Lab", "Con", "LD"), share = c(33.7, 23.7, 12.2))
#' p <- ggplot(uk, aes(party, share, fill = party)) +
#'   geom_col() +
#'   scale_fill_party(country = "GBR", check = FALSE)
#' cite_party_colors(p)
#' @export
cite_party_colors <- function(plot = ggplot2::last_plot()) {
  if (!ggplot2::is_ggplot(plot)) {
    msg <- paste0("cite_party_colors(): `plot` must be a ggplot. ",
                  "Draw a plot first, or pass one.")
    inform_wide(msg, abort = TRUE)
  }
  if (inherits(plot, "patchwork")) {
    msg <- paste0("cite_party_colors(): patchwork figures are not supported ",
                  "yet. Cite each plot on its own, for example ",
                  "cite_party_colors(p1).")
    inform_wide(msg, abort = TRUE)
  }
  # the readability message is held back here but not marked as shown, so
  # the plot still gives it when it is drawn
  built <- with_unmarked_messages("ggpolsci_readability", withCallingHandlers(
    ggplot2::ggplot_build(plot),
    ggpolsci_readability = function(cnd) rlang::cnd_muffle(cnd),
    ggpolsci_repeated_party = function(cnd) rlang::cnd_muffle(cnd)
  ))
  scales <- built@plot@scales$scales
  is_party <- vapply(scales, function(s) {
    inherits(s, "ScaleGgpolsciLookup") && identical(s$kind, "party")
  }, logical(1))
  if (!any(is_party)) {
    msg <- "cite_party_colors(): this plot has no ggpolsci party scale."
    cli::cli_abort(c("{msg}", i = "Add scale_fill_party() or scale_color_party()."),
                   call = NULL)
  }
  used_extra <- character()
  rows <- unique(unlist(lapply(scales[is_party], function(s) {
    limits <- as.character(s$get_limits())
    limits <- limits[!is.na(limits) & nzchar(trimws(limits))]
    # a margin scale holds "party|bin" values: cite the parties
    if (inherits(s, "ScaleGgpolsciMargin")) {
      limits <- unique(split_margin_values(limits, "cite_party_colors")$party)
    }
    r <- match_parties(limits, country = s$country, by = s$by,
                       fn = "cite_party_colors")
    used_extra <<- union(used_extra, extra_used(limits, r, s$extra, s$by))
    r
  })))
  rows <- rows[!is.na(rows)]
  n_extra <- length(used_extra)
  if (length(rows) == 0 && n_extra == 0) {
    msg <- paste0("cite_party_colors(): the plot's party scales show no ",
                  "party from the party table.")
    inform_wide(msg, abort = TRUE)
  }
  tbl <- pc_table()[rows, , drop = FALSE]

  n <- nrow(tbl)
  parties <- paste(n, if (n == 1) "party" else "parties")
  text <- paste0("Party colors from ggpolsci ", package_version_text(),
                 package_doi_text(), ": ", parties)
  if (n > 0) text <- paste0(text, "; sources: ", source_counts_text(tbl$color_source))
  if (n_extra > 0) text <- paste0(text, "; ", n_extra, " user-supplied color",
                                  if (n_extra == 1) "" else "s")
  dates <- as.Date(tbl$checked_on)
  dates <- dates[!is.na(dates)]
  if (length(dates) > 0) {
    first <- format(min(dates), "%Y-%m-%d")
    last <- format(max(dates), "%Y-%m-%d")
    text <- paste0(text, "; checked ",
                   if (first == last) first else paste(first, "to", last))
  }
  if (n == 0) return(paste0(text, "."))
  paste0(text, ". ", data_sources_text())
}

#' @rdname cite_party_colors
#' @export
cite_party_colours <- cite_party_colors

# The party table's IDs, names, families and left-right scores come from these
data_sources_text <- function() {
  paste0("Party IDs, names, families and left-right scores: Party Facts ",
         "(D\u00f6ring and Regel 2019) and ParlGov ",
         "(D\u00f6ring and Manow 2024).")
}

package_version_text <- function() {
  as.character(utils::packageVersion("ggpolsci"))
}

# " (doi:...)" from the DESCRIPTION field, or "" while the field is empty
package_doi_text <- function() {
  format_doi(suppressWarnings(
    utils::packageDescription("ggpolsci", fields = "Config/ggpolsci/doi")
  ))
}

format_doi <- function(doi) {
  if (!is.character(doi) || length(doi) != 1 || is.na(doi) || !nzchar(trimws(doi))) {
    return("")
  }
  doi <- sub("^(doi:|https?://(dx\\.)?doi\\.org/)", "", trimws(doi),
             ignore.case = TRUE)
  paste0(" (doi:", doi, ")")
}

# "Wikidata (4), Wikipedia (1)": fixed order, zero counts left out; any other
# source value comes next in alphabetical order, and parties with no recorded
# source come last
source_counts_text <- function(src) {
  known <- c(wikidata = "Wikidata", wikipedia = "Wikipedia",
             party = "party websites", manual = "manual")
  other <- sort(setdiff(unique(src[!is.na(src)]), names(known)), method = "radix")
  keys <- c(names(known), other)
  labels <- c(unname(known), other)
  counts <- vapply(keys, function(k) sum(src == k, na.rm = TRUE), integer(1))
  if (anyNA(src)) {
    labels <- c(labels, "source not recorded")
    counts <- c(counts, sum(is.na(src)))
  }
  show <- counts > 0
  paste0(labels[show], " (", counts[show], ")", collapse = ", ")
}
