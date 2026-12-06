# Internal helpers: name folding, data accessors, fixed lists.
# Nothing here is exported.

# Single-letter map for fold_text(): lowercase accented Latin letters to ASCII.
# Every non-ASCII character is a \u escape so this file stays ASCII.
fold_map <- list(
  a = c("\u00e0", "\u00e1", "\u00e2", "\u00e3", "\u00e4", "\u00e5", "\u0101", "\u0103", "\u0105"),
  c = c("\u00e7", "\u0107", "\u0109", "\u010b", "\u010d"),
  d = c("\u010f", "\u0111", "\u00f0"),
  e = c("\u00e8", "\u00e9", "\u00ea", "\u00eb", "\u0113", "\u0115", "\u0117", "\u0119", "\u011b"),
  g = c("\u011d", "\u011f", "\u0121", "\u0123"),
  h = c("\u0125", "\u0127"),
  i = c("\u00ec", "\u00ed", "\u00ee", "\u00ef", "\u0129", "\u012b", "\u012d", "\u012f", "\u0131"),
  j = "\u0135",
  k = "\u0137",
  l = c("\u013a", "\u013c", "\u013e", "\u0142"),
  n = c("\u00f1", "\u0144", "\u0146", "\u0148"),
  o = c("\u00f2", "\u00f3", "\u00f4", "\u00f5", "\u00f6", "\u00f8", "\u014d", "\u014f", "\u0151"),
  r = c("\u0155", "\u0157", "\u0159"),
  s = c("\u015b", "\u015d", "\u015f", "\u0161", "\u0219"),
  t = c("\u0163", "\u0165", "\u021b"),
  u = c("\u00f9", "\u00fa", "\u00fb", "\u00fc", "\u0169", "\u016b", "\u016d", "\u016f", "\u0171", "\u0173"),
  w = "\u0175",
  y = c("\u00fd", "\u00ff", "\u0177"),
  z = c("\u017a", "\u017c", "\u017e")
)

#' Fold names for matching: lowercase, plain ASCII letters, no punctuation
#'
#' Lowercases, maps accented Latin letters to plain ones (sharp s, ae, oe and
#' thorn become two letters), removes punctuation and symbols and squishes
#' spaces. Non-Latin scripts are only lowercased.
#' @param x A character vector.
#' @return A character vector the same length as `x`.
#' @noRd
fold_text <- function(x) {
  x <- tolower(as.character(x))
  # odd spaces (no-break, narrow no-break, ideographic) become plain spaces
  x <- gsub("[\u00a0\u202f\u3000]", " ", x, perl = TRUE)
  # combining marks (decomposed accents) are dropped
  x <- gsub("[\u0300-\u036f]", "", x, perl = TRUE)
  x <- gsub("\u00df", "ss", x, fixed = TRUE)
  x <- gsub("\u00e6", "ae", x, fixed = TRUE)
  x <- gsub("\u0153", "oe", x, fixed = TRUE)
  x <- gsub("\u00fe", "th", x, fixed = TRUE)
  from <- paste(unlist(fold_map, use.names = FALSE), collapse = "")
  to <- paste(rep(names(fold_map), lengths(fold_map)), collapse = "")
  x <- chartr(from, to, x)
  x <- gsub("[\\p{P}\\p{S}]+", "", x, perl = TRUE)
  x <- gsub("\\s+", " ", x, perl = TRUE)
  trimws(x)
}

#' Accessors for the shipped datasets (tests replace them with the fixture).
#' @noRd
pc_table <- function() ggpolsci::party_table

#' @noRd
pf_table <- function() ggpolsci::party_family_colors

#' @noRd
ep_table <- function() ggpolsci::ep_group_colors

#' @noRd
js_table <- function() ggpolsci::journal_specs

#' The 79 country codes covered
#' @noRd
v1_countries <- function() {
  c("AUS", "AUT", "BEL", "BGR", "CAN", "CHE", "CYP", "CZE", "DEU", "DNK",
    "ESP", "EST", "FIN", "FRA", "GBR", "GRC", "HRV", "HUN", "IRL", "ISL",
    "ISR", "ITA", "JPN", "LTU", "LUX", "LVA", "MLT", "NLD", "NOR", "NZL",
    "POL", "PRT", "ROU", "SVK", "SVN", "SWE", "TUR", "USA", "MEX", "CHL",
    "COL", "CRI", "KOR", "BRA", "IDN", "ZAF", "TWN", "URY", "GHA", "IND", "PHL",
    "TUN", "LBN", "IRQ", "MAR", "JOR", "EGY",
    "UKR", "SRB", "MKD", "MNE", "ALB", "MDA", "GEO",
    "ARG", "PER", "BOL", "ECU", "KEN", "SEN", "ZMB", "NGA",
    "MYS", "THA", "LKA", "PAK", "ARM", "BIH", "XKX")
}

#' The 21 columns of the review sheet, in order
#' @noRd
party_columns <- function() {
  c("partyfacts_id", "parlgov_id", "manifesto_id", "wikidata_id", "country",
    "name_short", "name_english", "name_native", "aliases", "color",
    "color_source", "source_url", "checked_on", "checked_by", "family",
    "left_right", "year_first", "year_last", "valid_from", "valid_to", "notes")
}

#' The 26 columns of the shipped party table, in order
#'
#' The 21 columns of `party_columns()` plus `ches_id`, `vparty_id`,
#' `name_common`, `left_right_source` and `left_right_n_surveys`, which the
#' freeze adds (they are not in the review sheet).
#' @noRd
party_table_columns <- function() {
  c("partyfacts_id", "parlgov_id", "manifesto_id", "ches_id", "vparty_id",
    "wikidata_id", "country", "name_short", "name_common", "name_english",
    "name_native", "aliases", "color", "color_source", "source_url",
    "checked_on", "checked_by", "family", "left_right", "left_right_source",
    "left_right_n_surveys", "year_first", "year_last", "valid_from", "valid_to",
    "notes")
}

#' The ten allowed values of `family`: ParlGov's nine families and "no family"
#' @noRd
party_families <- function() {
  c("Communist/Socialist", "Green/Ecologist", "Social democracy", "Liberal",
    "Christian democracy", "Agrarian", "Conservative", "Right-wing",
    "Special issue", "no family")
}
