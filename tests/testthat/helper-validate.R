# Checks on the party table before it is frozen into the package.
# Used by the tests and by data-raw/03_freeze.R (pkgload::load_all() loads the
# test helpers), so it is not part of the installed package.

#' Find every problem in a party table
#'
#' Returns one problem per line and a zero-length vector when the table
#' passes. Rows are named by `attr(tbl, "sheet_row")` when it is set (the row
#' number in the review sheet), otherwise by their position.
#'
#' With `draft = TRUE`, rows without `checked_on` are dropped first and the
#' check that every country has rows is skipped.
#' @param tbl A data frame with the columns of `party_columns()`.
#' @param countries Country codes that must all have rows (and are the only
#'   ones allowed).
#' @param draft Check only the rows that carry a `checked_on` value.
#' @param families Allowed values of `family`.
#' @return A character vector of problems.
#' @noRd
validate_party_table <- function(tbl, countries = v1_countries(), draft = FALSE,
                                 families = party_families()) {
  blank <- function(x) is.na(x) | trimws(as.character(x)) == ""
  rows <- attr(tbl, "sheet_row")
  if (is.null(rows)) rows <- seq_len(nrow(tbl))
  if (draft) {
    keep <- !blank(tbl$checked_on)
    tbl <- tbl[keep, , drop = FALSE]
    rows <- rows[keep]
  }
  label <- sprintf("row %s (%s, %s)", rows, tbl$country, tbl$name_short)
  problems <- character()
  add <- function(x) problems <<- c(problems, x)

  for (v in c("partyfacts_id", "color", "source_url", "checked_on", "checked_by")) {
    miss <- which(blank(tbl[[v]]))
    add(sprintf("%s: missing %s", label[miss], v))
  }

  has_color <- !blank(tbl$color)
  bad_hex <- which(has_color & !grepl("^#[0-9A-Fa-f]{6}$", tbl$color))
  add(sprintf("%s: color '%s' is not a 6-digit hex color like #1A2B3C", label[bad_hex],
              tbl$color[bad_hex]))

  bad_url <- which(!blank(tbl$source_url) & !grepl("^https?://\\S+$", tbl$source_url))
  add(sprintf("%s: source_url '%s' is not an http(s) link", label[bad_url],
              substr(tbl$source_url[bad_url], 1, 40)))

  bad_fam <- which(!blank(tbl$family) & !tbl$family %in% families)
  add(sprintf("%s: family '%s' is not one of the allowed families", label[bad_fam],
              tbl$family[bad_fam]))

  for (v in c("partyfacts_id", "parlgov_id")) {
    id <- suppressWarnings(as.numeric(tbl[[v]]))
    bad <- which(!is.na(id) & id <= 0)
    add(sprintf("%s: %s %s is not above 0", label[bad], v, id[bad]))
  }

  yf <- suppressWarnings(as.numeric(tbl$year_first))
  yl <- suppressWarnings(as.numeric(tbl$year_last))
  bad_yr <- which(!is.na(yf) & !is.na(yl) & yf > yl)
  add(sprintf("%s: year_first %s is after year_last %s", label[bad_yr], yf[bad_yr],
              yl[bad_yr]))

  d <- suppressWarnings(as.Date(tbl$checked_on))
  future <- which(!is.na(d) & d > Sys.Date())
  add(sprintf("%s: checked_on %s is in the future", label[future], d[future]))

  # repeated IDs: one line per repeated value, naming its rows
  repeated <- function(v) {
    x <- as.character(tbl[[v]])
    x[blank(x)] <- NA
    for (id in unique(x[duplicated(x) & !is.na(x)])) {
      add(sprintf("%s %s appears in rows %s", v, id,
                  paste(rows[which(x == id)], collapse = ", ")))
    }
  }
  for (v in c("partyfacts_id", "parlgov_id", "manifesto_id")) repeated(v)

  # same name within a country: a lookup by that name would stop as ambiguous,
  # so every row of the group must say "same name" in its notes
  if (nrow(tbl) > 1) {
    k <- name_keys(tbl)
    k <- k[!is.na(k$folded) & nzchar(k$folded), , drop = FALSE]
    ctry <- ifelse(blank(tbl$country), "", as.character(tbl$country))
    k$key <- paste(ctry[k$row], k$folded, sep = "|")
    noted <- !blank(tbl$notes) & grepl("same name", tbl$notes, ignore.case = TRUE)
    shown <- character()
    for (key in unique(k$key[duplicated(k$key)])) {
      hit <- k[k$key == key, , drop = FALSE]
      r <- sort(unique(hit$row))
      if (length(r) < 2 || all(noted[r])) next
      id <- paste(ctry[r[1]], paste(r, collapse = ","))
      if (id %in% shown) next
      shown <- c(shown, id)
      add(sprintf(paste0("rows %s (%s) share the name \"%s\"; if they are different ",
                         "parties, write \"same name\" in the notes of each row"),
                  paste(rows[r], collapse = ", "), ctry[r[1]], hit$text[1]))
    }
  }

  bad_src <- which(!blank(tbl$color_source) &
                     !tbl$color_source %in% c("wikidata", "wikipedia", "party", "manual"))
  add(sprintf("%s: color_source '%s' is not wikidata, wikipedia, party or manual",
              label[bad_src], tbl$color_source[bad_src]))
  no_src <- which(blank(tbl$color_source))
  add(sprintf("%s: missing color_source", label[no_src]))

  lr <- suppressWarnings(as.numeric(tbl$left_right))
  bad_lr <- which(!is.na(lr) & (lr < 0 | lr > 10))
  add(sprintf("%s: left_right %s is outside 0 to 10", label[bad_lr], lr[bad_lr]))

  # the fields added by the freeze (checked only when the table has them)
  if ("left_right_source" %in% names(tbl)) {
    src <- tbl$left_right_source
    ns <- tbl$left_right_n_surveys
    bad_s <- which(!is.na(src) & !src %in% c("parlgov_expert", "parlgov_family", "family_by_hand"))
    add(sprintf("%s: left_right_source '%s' is not parlgov_expert, parlgov_family or family_by_hand",
                label[bad_s], src[bad_s]))
    no_src <- which(!is.na(lr) & is.na(src))
    add(sprintf("%s: has a left_right score but no left_right_source", label[no_src]))
    no_lr <- which(is.na(lr) & !is.na(src))
    add(sprintf("%s: has a left_right_source but no left_right score", label[no_lr]))
    bad_n <- which(!is.na(ns) & (ns < 0 | ns > 5 | ns != round(ns)))
    add(sprintf("%s: left_right_n_surveys %s is not a whole number from 0 to 5", label[bad_n],
                ns[bad_n]))
    ex0 <- which(src %in% "parlgov_expert" & (is.na(ns) | ns < 1))
    add(sprintf("%s: parlgov_expert needs left_right_n_surveys of 1 or more", label[ex0]))
    fam0 <- which(src %in% "parlgov_family" & !(ns %in% 0))
    add(sprintf("%s: parlgov_family needs left_right_n_surveys of 0", label[fam0]))
  }
  for (v in intersect(c("ches_id", "vparty_id"), names(tbl))) {
    id <- suppressWarnings(as.numeric(tbl[[v]]))
    bad <- which(!is.na(id) & (id <= 0 | id != round(id)))
    add(sprintf("%s: %s %s is not a whole number above 0", label[bad], v, id[bad]))
  }
  if ("name_common" %in% names(tbl)) {
    nc <- which(!is.na(tbl$name_common) & !tbl$country %in% c("GBR", "DEU"))
    add(sprintf("%s: name_common is only set for GBR and DEU", label[nc]))
    nb <- which(!is.na(tbl$name_common) & blank(tbl$name_common))
    add(sprintf("%s: name_common is empty text; use NA", label[nb]))
  }

  outside <- which(!blank(tbl$country) & !tbl$country %in% countries)
  add(sprintf("%s: country %s is not in the list of countries", label[outside],
              tbl$country[outside]))
  no_country <- which(blank(tbl$country))
  add(sprintf("%s: missing country", label[no_country]))

  if (!draft) {
    none <- setdiff(countries, tbl$country)
    add(sprintf("country %s has no rows", none))
  }
  problems
}

#' The 21 columns of the review sheet, in order
#' @noRd
party_columns <- function() {
  c("partyfacts_id", "parlgov_id", "manifesto_id", "wikidata_id", "country",
    "name_short", "name_english", "name_native", "aliases", "color",
    "color_source", "source_url", "checked_on", "checked_by", "family",
    "left_right", "year_first", "year_last", "valid_from", "valid_to", "notes")
}
