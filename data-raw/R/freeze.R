# Helpers for 03_freeze.R: read the review sheet and the small tables, set
# types, validate, and write the package data. Needs pkgload::load_all()
# first (party_columns, v1_countries, validate_party_table) and
# universe.R (read_chr), fetch_colors.R (write_csv_lf) and review.R
# (parse_date_lenient).


# Stop with a list of problems; the script prints them one per line.
freeze_stop <- function(problems) {
  stop(structure(class = c("freeze_problems", "error", "condition"),
                 list(message = paste(problems, collapse = "\n"),
                      call = NULL, problems = problems)))
}

# Text to numbers. Blank and the text "NA" are missing; other text that is
# not a number (or, for integers, not whole) is reported in `bad`.
to_number <- function(x, integer = FALSE, nonneg = FALSE) {
  x <- trimws(as.character(x))
  miss <- is.na(x) | x == "" | x == "NA"
  # plain digits only: no 1e3, 0x10 or thousands separators
  shape <- if (integer) "^-?[0-9]+(\\.0+)?$" else "^-?[0-9]*\\.?[0-9]+$"
  v <- suppressWarnings(as.numeric(x))
  v[miss] <- NA
  bad <- !miss & (is.na(v) | !grepl(shape, x) |
                    (integer & !is.na(v) & abs(v) > .Machine$integer.max) |
                    (nonneg & !is.na(v) & v < 0))
  v[bad] <- NA
  if (integer) v <- as.integer(v)
  list(value = v, bad = bad)
}

to_date <- function(x) {
  d <- parse_date_lenient(x)
  list(value = d, bad = !is_blank(x) & is.na(d))
}

# Mark every string as UTF-8 so the saved data does not depend on this
# computer's encoding.
to_utf8 <- function(x) {
  x <- enc2utf8(x)
  hi <- !is.na(x) & grepl("[^\\x01-\\x7F]", x, perl = TRUE, useBytes = TRUE)
  Encoding(x[hi]) <- "UTF-8"
  x
}
utf8_table <- function(tbl) {
  for (v in names(tbl)) if (is.character(tbl[[v]])) tbl[[v]] <- to_utf8(tbl[[v]])
  names(tbl) <- to_utf8(names(tbl))
  tbl
}

# Read a CSV and check that it has the named columns (in any order).
read_table_csv <- function(path, cols) {
  if (!file.exists(path)) stop("Cannot find ", path, call. = FALSE)
  x <- read_chr(path)
  miss <- setdiff(cols, names(x))
  if (length(miss)) {
    freeze_stop(sprintf("%s lacks column(s): %s", basename(path),
                        paste(miss, collapse = ", ")))
  }
  x[cols]
}

# --- The party table ------------------------------------------------------

# `sheet`: the review sheet as read by read_chr(), with a `.row` column (the
# row number in the file as Excel shows it). Returns list(table, deferred,
# problems). In draft mode only rows with `checked_on` are kept.
prepare_party_table <- function(sheet, draft = FALSE) {
  cols <- party_columns()
  miss <- setdiff(cols, names(sheet))
  if (length(miss)) {
    freeze_stop(paste("The review sheet lacks column(s):", paste(miss, collapse = ", ")))
  }
  if (is.null(sheet$.row)) sheet$.row <- seq_len(nrow(sheet)) + 1L
  sheet <- sheet[c(cols, ".row")]

  is_defer <- !is.na(sheet$notes) & grepl("^\\s*defer:", sheet$notes, ignore.case = TRUE)
  deferred <- sheet[is_defer, cols, drop = FALSE]
  sheet <- sheet[!is_defer, , drop = FALSE]
  if (draft) {
    sheet <- sheet[!is_blank(sheet$checked_on), , drop = FALSE]
    if (nrow(sheet) == 0) freeze_stop("No checked rows yet.")
  }

  problems <- character()
  label <- sprintf("row %s (%s, %s)", sheet$.row, sheet$country, sheet$name_short)
  note <- function(res, v) {
    if (any(res$bad)) {
      problems <<- c(problems, sprintf("%s: %s '%s' is not %s", label[res$bad], v,
                                       sheet[[v]][res$bad], res$what))
    }
    res$value
  }
  out <- sheet[cols]
  for (v in c("partyfacts_id", "parlgov_id", "manifesto_id", "year_first", "year_last")) {
    r <- to_number(sheet[[v]], integer = TRUE); r$what <- "a whole number"
    out[[v]] <- note(r, v)
  }
  r <- to_number(sheet$left_right); r$what <- "a number"
  out$left_right <- note(r, "left_right")
  for (v in c("checked_on", "valid_from", "valid_to")) {
    r <- to_date(sheet[[v]]); r$what <- "a date (2026-11-05 or 11/5/2026)"
    out[[v]] <- note(r, v)
  }
  chr <- setdiff(cols, c("partyfacts_id", "parlgov_id", "manifesto_id", "year_first",
                         "year_last", "left_right", "checked_on", "valid_from", "valid_to"))
  for (v in chr) {
    out[[v]] <- trimws(out[[v]])
    out[[v]][is_blank(out[[v]])] <- NA_character_
  }
  out$family[is.na(out$family)] <- "no family"
  ok <- grepl("^#[0-9A-Fa-f]{6}$", out$color)
  out$color[ok] <- toupper(out$color[ok])

  # rows without a Party Facts ID are reported by the validator
  attr(out, "sheet_row") <- sheet$.row
  list(table = out, deferred = deferred, problems = problems)
}

# --- Fields added after the review sheet ------------------------------------
# left_right_source, left_right_n_surveys, ches_id, vparty_id and name_common
# are not in the review sheet. They are made here, from the ParlGov release
# (read_parlgov("party")), the Party Facts external links and
# data-raw/name_common.csv, so a rebuild of the sheet cannot change them.

# ParlGov view_party columns that hold one expert survey each. (cmp, euprofiler
# and ees are IDs or other data sets, not expert placements.)
expert_columns <- function() {
  c("castles_mair", "huber_inglehart", "ray", "benoit_laver", "chess")
}

# The number of parties whose left_right is the value of their family, which
# the documentation of party_table states.
expected_family_scores <- 186L

# Where each left_right comes from. `tbl` has parlgov_id and left_right; `pg`
# is ParlGov view_party (character columns, empty = missing). Returns a list:
# `source` ("parlgov_expert", "parlgov_family", or NA when the party has no
# score), `n` (the number of expert columns that are not missing; NA when the
# party has no ParlGov row) and `parlgov_row`. A party with a score but no
# ParlGov row gets source NA and the validator reports it.
left_right_fields <- function(tbl, pg) {
  cols <- expert_columns()
  m <- match(as.character(tbl$parlgov_id), pg$party_id)
  n <- as.integer(rowSums(!is.na(as.data.frame(pg[m, cols, drop = FALSE]))))
  n[is.na(m)] <- NA_integer_
  src <- rep(NA_character_, nrow(tbl))
  scored <- !is.na(tbl$left_right) & !is.na(m)
  src[scored & n > 0] <- "parlgov_expert"
  src[scored & n == 0] <- "parlgov_family"
  list(source = src, n = n, parlgov_row = m)
}

# The IDs that Party Facts links to each party in dataset `key` ("ches" or
# "vparty"): the lowest one, and the others as text ("a, b") or NA.
external_links <- function(partyfacts_id, external, key) {
  e <- external[external$dataset_key == key, , drop = FALSE]
  e$id <- suppressWarnings(as.integer(e$dataset_party_id))
  e <- e[!is.na(e$id) & !is.na(e$partyfacts_id), , drop = FALSE]
  by_pf <- lapply(split(e$id, e$partyfacts_id), function(v) sort(unique(v)))
  ids <- by_pf[as.character(partyfacts_id)]
  first <- vapply(ids, function(v) if (is.null(v)) NA_integer_ else v[1], integer(1))
  extra <- vapply(ids, function(v) {
    if (is.null(v) || length(v) < 2) NA_character_ else paste(v[-1], collapse = ", ")
  }, character(1))
  list(id = unname(first), extra = unname(extra))
}

# Read data-raw/name_common.csv: country, partyfacts_id, name_common.
read_name_common <- function(path) {
  read_table_csv(path, c("country", "partyfacts_id", "name_common"))
}

# Add the new fields to the party table. `pg` is ParlGov view_party,
# `external` the Party Facts external-links table (character columns),
# `name_common` the hand-made table. Returns list(table, problems); the
# columns are in party_table_columns() order.
add_party_fields <- function(tbl, pg, external, name_common) {
  problems <- character()
  lr <- left_right_fields(tbl, pg)
  tbl$left_right_source <- lr$source
  tbl$left_right_n_surveys <- lr$n

  # a table score that ParlGov does not give, or gives differently (the sheet
  # holds one decimal, so 7.85 may be 7.9)
  pg_lr <- suppressWarnings(as.numeric(pg$left_right[lr$parlgov_row]))
  label <- sprintf("%s %s", tbl$country, tbl$name_short)
  off <- which(!is.na(tbl$left_right) &
                 (is.na(pg_lr) | abs(pg_lr - tbl$left_right) > 0.051))
  problems <- c(problems, sprintf("%s: left_right %s is not ParlGov's value (%s)",
                                  label[off], tbl$left_right[off], pg_lr[off]))

  tbl$ches_id <- NA_integer_
  tbl$vparty_id <- NA_integer_
  for (key in c("ches", "vparty")) {
    ln <- external_links(tbl$partyfacts_id, external, key)
    tbl[[paste0(key, "_id")]] <- ln$id
    has <- which(!is.na(ln$extra))
    add <- paste0("also ", key, "_id: ", ln$extra[has])
    tbl$notes[has] <- ifelse(is.na(tbl$notes[has]), add, paste0(tbl$notes[has], "; ", add))
  }

  tbl$name_common <- NA_character_
  nc <- name_common
  nc$partyfacts_id <- suppressWarnings(as.integer(nc$partyfacts_id))
  nc$name_common <- trimws(nc$name_common)
  row <- sprintf("name_common.csv row %s (%s)", seq_len(nrow(nc)) + 1L, nc$name_common)
  bad <- which(is.na(nc$partyfacts_id) | is_blank(nc$name_common))
  problems <- c(problems, sprintf("%s: needs a partyfacts_id and a name_common", row[bad]))
  i <- match(nc$partyfacts_id, tbl$partyfacts_id)
  gone <- which(!is.na(nc$partyfacts_id) & is.na(i))
  problems <- c(problems, sprintf("%s: partyfacts_id %s is not in the party table", row[gone],
                                  nc$partyfacts_id[gone]))
  wrong <- which(!is.na(i) & tbl$country[i] != nc$country)
  problems <- c(problems, sprintf("%s: partyfacts_id %s is in %s, not %s", row[wrong],
                                  nc$partyfacts_id[wrong], tbl$country[i[wrong]],
                                  nc$country[wrong]))
  twice <- which(duplicated(nc$partyfacts_id) & !is.na(nc$partyfacts_id))
  problems <- c(problems, sprintf("%s: partyfacts_id %s appears twice", row[twice],
                                  nc$partyfacts_id[twice]))
  ok <- !is.na(i) & !is_blank(nc$name_common)
  tbl$name_common[i[ok]] <- nc$name_common[ok]

  tbl <- tbl[c(party_table_columns(), setdiff(names(tbl), party_table_columns()))]
  list(table = tbl, problems = problems)
}

# --- The small tables -----------------------------------------------------

# Required text columns, optional color column and the label column of each.
small_specs <- list(
  family_colors = list(file = "family_colors.csv", object = "party_family_colors",
    cols = c("family", "family_short", "color", "rationale", "checked_on", "checked_by"),
    required = c("family", "family_short", "color", "rationale", "checked_on", "checked_by"),
    label = "family"),
  ep_group_colors = list(file = "ep_group_colors.csv", object = "ep_group_colors",
    cols = c("group", "name", "aliases", "color", "source_url", "checked_on", "checked_by"),
    required = c("group", "name", "color", "source_url", "checked_on", "checked_by"),
    label = "group"),
  journal_specs = list(file = "journal_specs.csv", object = "journal_specs",
    cols = c("journal", "abbreviation", "rule", "value", "source_url", "checked_on",
             "checked_by"),
    required = c("journal", "abbreviation", "rule", "value", "source_url", "checked_on",
                 "checked_by"),
    label = "abbreviation"),
  elections_example = list(file = "elections_example.csv", object = "elections_example",
    cols = c("country", "election_date", "party", "partyfacts_id", "votes", "vote_share",
             "seats", "valid_votes", "seats_prev", "votes_prev", "vote_share_prev", "basis_prev",
             "lumped", "source_url", "license", "checked_on", "checked_by"),
    required = c("country", "election_date", "party", "valid_votes", "basis_prev", "lumped",
                 "source_url", "checked_on", "checked_by"),
    label = "party"))

# A small table's source_url: one or more links separated by "; ", each an
# http(s) link with at most one label in parentheses, e.g. "https://x.org (votes)".
valid_links <- function(x) {
  vapply(strsplit(trimws(as.character(x)), "; ", fixed = TRUE), function(p) {
    length(p) > 0 && all(grepl("^https?://[^[:space:];]+( \\([^)]+\\))?$", p))
  }, logical(1))
}

# Set types and check one small table. Returns list(table, problems). Every
# row is checked, in normal and in draft mode alike.
prepare_small_table <- function(x, spec) {
  row <- seq_len(nrow(x)) + 1L
  label <- sprintf("%s row %s (%s)", spec$file, row, x[[spec$label]])
  problems <- character()
  for (v in spec$required) {
    problems <- c(problems, sprintf("%s: missing %s", label[is_blank(x[[v]])], v))
  }
  if ("color" %in% spec$cols) {
    bad <- !is_blank(x$color) & !grepl("^#[0-9A-Fa-f]{6}$", trimws(x$color))
    problems <- c(problems, sprintf("%s: color '%s' is not a 6-digit hex color like #1A2B3C",
                                    label[bad], x$color[bad]))
  }
  if ("source_url" %in% spec$cols) {
    bad <- !is_blank(x$source_url) & !valid_links(x$source_url)
    problems <- c(problems, sprintf("%s: source_url '%s' is not an http(s) link",
                                    label[bad], substr(x$source_url[bad], 1, 40)))
  }
  conv <- function(res, v, what) {
    if (any(res$bad)) {
      problems <<- c(problems, sprintf("%s: %s '%s' is not %s", label[res$bad], v,
                                       x[[v]][res$bad], what))
    }
    res$value
  }
  out <- x
  for (v in spec$cols) {
    out[[v]] <- trimws(out[[v]])
    out[[v]][is_blank(out[[v]])] <- NA_character_
  }
  if ("color" %in% spec$cols) {
    ok <- grepl("^#[0-9A-Fa-f]{6}$", out$color)
    out$color[ok] <- toupper(out$color[ok])
  }
  for (v in intersect(c("partyfacts_id", "votes", "seats", "valid_votes", "seats_prev", "votes_prev"),
                     spec$cols)) {
    out[[v]] <- conv(to_number(x[[v]], integer = TRUE, nonneg = TRUE), v,
                     "a whole number of 0 or more")
  }
  if ("lumped" %in% spec$cols) {
    lu <- toupper(out$lumped)
    bad <- !is.na(lu) & !lu %in% c("TRUE", "FALSE")
    problems <- c(problems, sprintf("%s: lumped '%s' is not TRUE or FALSE",
                                    label[bad], x$lumped[bad]))
    out$lumped <- lu == "TRUE"
  }
  for (v in intersect(c("vote_share", "vote_share_prev"), spec$cols)) {
    out[[v]] <- conv(to_number(x[[v]], nonneg = TRUE), v, "a number of 0 or more")
  }
  for (v in intersect(c("election_date", "checked_on"), spec$cols)) {
    out[[v]] <- conv(to_date(x[[v]]), v, "a date (2026-11-05 or 11/5/2026)")
  }
  future <- which(!is.na(out$checked_on) & out$checked_on > Sys.Date())
  problems <- c(problems, sprintf("%s: checked_on %s is in the future", label[future],
                                  out$checked_on[future]))
  list(table = out, problems = problems)
}

# --- Output files ---------------------------------------------------------

# Compare the new table with the previous CSV by partyfacts_id and return the
# Markdown text, or NULL when there is no previous CSV.
color_changes_md <- function(new, old_path, previous_was_draft = FALSE) {
  if (!file.exists(old_path)) return(NULL)
  old <- read_chr(old_path)
  esc <- function(x) {
    x <- ifelse(is.na(x), "", as.character(x))
    gsub("|", "\\|", gsub("[\r\n]+", " ", x), fixed = TRUE)
  }
  new_id <- as.character(new$partyfacts_id)
  old_id <- old$partyfacts_id
  both <- intersect(new_id, old_id)
  i_new <- match(both, new_id); i_old <- match(both, old_id)
  changed <- !(is.na(new$color[i_new]) & is.na(old$color[i_old])) &
    (is.na(new$color[i_new]) != is.na(old$color[i_old]) |
       toupper(new$color[i_new]) != toupper(old$color[i_old]))
  changed[is.na(changed)] <- TRUE
  rows <- function(country, party, id, oldc, newc, notes, kind) {
    if (!length(id)) return(character())
    sprintf("| %s | %s | %s | %s | %s | %s |", esc(country), esc(party), esc(id),
            esc(oldc), esc(newc), esc(paste0(kind, ifelse(is.na(notes) | notes == "", "", paste0(": ", notes)))))
  }
  ch <- which(changed)
  added <- setdiff(new_id, old_id)
  removed <- setdiff(old_id, new_id)
  a <- match(added, new_id); r <- match(removed, old_id)
  body <- c(
    rows(new$country[i_new[ch]], new$name_short[i_new[ch]], both[ch], old$color[i_old[ch]],
         new$color[i_new[ch]], new$notes[i_new[ch]], "changed"),
    rows(new$country[a], new$name_short[a], added, NA, new$color[a], new$notes[a], "new"),
    rows(old$country[r], old$name_short[r], removed, old$color[r], NA, old$notes[r],
         "removed"))
  c("# Color changes since the previous freeze", "",
    if (previous_was_draft) c("Compared with a draft freeze, so most parties show as new.", ""),
    sprintf("%d changed, %d new, %d removed.", length(ch), length(added), length(removed)),
    "",
    if (length(body)) c("| country | party | partyfacts_id | old color | new color | notes |",
                        "|---|---|---|---|---|---|", body)
    else "No party was added, removed or recolored.")
}

# Order by country, name_short, partyfacts_id in the C locale.
order_party_table <- function(x) {
  x[order(x$country, x$name_short, x$partyfacts_id, method = "radix"), , drop = FALSE]
}

# --- Year check and the shipped side files ---------------------------------

# The latest year each party won seats, from ParlGov parliament elections
# (by parlgov_id) and recent_elections.csv (by partyfacts_id). Returns a data
# frame with partyfacts_id, parlgov_id and won (the year), one row per source.
seat_win_years <- function(election, recent) {
  e <- election[election$election_type == "parliament" &
                  suppressWarnings(as.numeric(election$seats)) > 0, , drop = FALSE]
  e <- e[!is.na(e$party_id), , drop = FALSE]
  r <- recent[suppressWarnings(as.numeric(recent$seats)) > 0 &
                !is_blank(recent$partyfacts_id), , drop = FALSE]
  yr <- function(d) as.integer(substr(d, 1, 4))
  a <- if (nrow(e)) tapply(yr(e$election_date), e$party_id, max) else integer()
  b <- if (nrow(r)) tapply(yr(r$election_date), trimws(r$partyfacts_id), max) else integer()
  list(parlgov = a, partyfacts = b)
}

# A party whose year_last is before a year it won seats has a wrong year_last,
# unless its notes say why the year is kept ("year_last <year> kept: ...").
year_last_problems <- function(tbl, wins) {
  w1 <- wins$parlgov[as.character(tbl$parlgov_id)]
  w2 <- wins$partyfacts[as.character(tbl$partyfacts_id)]
  won <- suppressWarnings(pmax(as.integer(w1), as.integer(w2), na.rm = TRUE))
  kept <- !is.na(tbl$notes) & grepl("year_last [0-9]{4} kept", tbl$notes)
  bad <- which(!is.na(tbl$year_last) & !is.na(won) & won > tbl$year_last & !kept)
  sprintf("%s, %s: year_last %s, but the party won seats in %s (leave year_last empty if the party still exists, or say in notes 'year_last %s kept: <why>')",
          tbl$country[bad], tbl$name_short[bad], tbl$year_last[bad], won[bad], tbl$year_last[bad])
}

# The parties not in the table, for users: the deferred rows of the sheet and
# the seat-winning parties that have no Party Facts entry and so no row at all.
not_covered_table <- function(deferred, missing) {
  d <- data.frame(country = deferred$country, name_short = deferred$name_short,
                  name_english = deferred$name_english,
                  partyfacts_id = deferred$partyfacts_id,
                  reason = trimws(sub("^\\s*defer:\\s*", "", deferred$notes,
                                      ignore.case = TRUE)),
                  stringsAsFactors = FALSE)
  m <- missing[c("country", "name_short", "name_english", "partyfacts_id", "reason")]
  out <- rbind(d, m)
  out[order(out$country, out$name_short, method = "radix"), , drop = FALSE]
}

# Run the whole freeze. All paths are arguments so a test can write elsewhere.
# `data_dir`: where the .rda files go; `extdata_dir`: party_colors.csv;
# `review_dir`: color_changes.md and deferred.csv.
run_freeze <- function(draft = FALSE,
                       sheet_path = "data-raw/review/party_colors_review.csv",
                       small_dir = "data-raw",
                       data_dir = "data", extdata_dir = "inst/extdata",
                       review_dir = "data-raw/review",
                       src_root = "data-raw/sources") {
  sheet <- read_chr(sheet_path)
  sheet$.row <- seq_len(nrow(sheet)) + 1L
  cat("Review sheet:", nrow(sheet), "rows\n")
  pt <- prepare_party_table(sheet, draft = draft)
  problems <- pt$problems
  tbl <- pt$table
  # the fields made here, not in the review sheet
  rows <- attr(tbl, "sheet_row")
  pg <- read_parlgov("party", src_root)
  ext_dir <- trimws(readLines(file.path(src_root, "review_sources.txt"), warn = FALSE)[1])
  external <- read_chr(file.path(src_root, ext_dir, "partyfacts_external.csv"))
  extra <- add_party_fields(tbl, pg, external,
                            read_name_common(file.path(small_dir, "name_common.csv")))
  tbl <- extra$table
  attr(tbl, "sheet_row") <- rows
  problems <- c(problems, extra$problems)
  n_family <- sum(tbl$left_right_source %in% "parlgov_family")
  if (!draft && n_family != expected_family_scores) {
    problems <- c(problems, sprintf("%d rows have left_right_source parlgov_family, not the expected %d",
                                    n_family, expected_family_scores))
  }
  fam <- read_table_csv(file.path(small_dir, "family_colors.csv"), small_specs$family_colors$cols)$family
  v <- validate_party_table(tbl, countries = v1_countries(), draft = draft,
                            families = trimws(fam))
  problems <- c(problems, v)
  wins <- seat_win_years(read_parlgov("election", src_root),
                         read_recent(file.path(small_dir, "recent_elections.csv")))
  problems <- c(problems, year_last_problems(tbl, wins))
  missing_pf <- read_chr(file.path(small_dir, "not_covered_extra.csv"))
  hand <- read_chr(file.path(small_dir, "family_by_hand.csv"))

  small <- list()
  for (nm in names(small_specs)) {
    spec <- small_specs[[nm]]
    raw <- read_table_csv(file.path(small_dir, spec$file), spec$cols)
    res <- prepare_small_table(raw, spec)
    problems <- c(problems, res$problems)
    small[[spec$object]] <- res$table
  }
  if (length(problems)) freeze_stop(problems)

  attr(tbl, "sheet_row") <- NULL
  tbl <- utf8_table(order_party_table(tbl))
  rownames(tbl) <- NULL
  if (draft) attr(tbl, "draft") <- TRUE
  tables <- c(list(party_table = tbl),
              lapply(small, function(s) { rownames(s) <- NULL; utf8_table(s) }))

  dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)
  dir.create(extdata_dir, showWarnings = FALSE, recursive = TRUE)
  dir.create(review_dir, showWarnings = FALSE, recursive = TRUE)
  csv_path <- file.path(extdata_dir, "party_colors.csv")
  ch_path <- file.path(review_dir, "color_changes.md")
  # was the data already in place a draft?
  old_rda <- file.path(data_dir, "party_table.rda")
  was_draft <- FALSE
  if (file.exists(old_rda)) {
    e <- new.env()
    load(old_rda, envir = e)
    was_draft <- isTRUE(attr(e$party_table, "draft"))
  }
  changes <- if (draft) NULL else color_changes_md(tbl, csv_path, was_draft)

  written <- character()
  for (obj in names(tables)) {
    p <- file.path(data_dir, paste0(obj, ".rda"))
    assign(obj, tables[[obj]])
    save(list = obj, file = p, version = 2, compress = "xz")
    written <- c(written, sprintf("%s (%d rows)", p, nrow(tables[[obj]])))
  }
  write_csv_lf(tbl, csv_path)
  written <- c(written, sprintf("%s (%d rows)", csv_path, nrow(tbl)))

  unlink(ch_path)
  if (draft) {
    written <- c(written, "color_changes.md not written: skipped for a draft freeze")
  } else if (is.null(changes)) {
    written <- c(written, "color_changes.md not written: no previous party_colors.csv")
  } else {
    writeLines(changes, ch_path, useBytes = TRUE)
    written <- c(written, ch_path)
  }
  def_path <- file.path(review_dir, "deferred.csv")
  readr::write_excel_csv(pt$deferred, def_path, na = "", eol = "\n")
  written <- c(written, sprintf("%s (%d rows)", def_path, nrow(pt$deferred)))
  nc <- not_covered_table(pt$deferred, missing_pf)
  nc_path <- file.path(extdata_dir, "not_covered.csv")
  write_csv_lf(nc, nc_path)
  written <- c(written, sprintf("%s (%d rows)", nc_path, nrow(nc)))
  ev_path <- file.path(extdata_dir, "family_evidence.csv")
  write_csv_lf(hand, ev_path)
  written <- c(written, sprintf("%s (%d rows)", ev_path, nrow(hand)))

  cat(if (draft) "DRAFT freeze: only rows with checked_on, so the data is not complete.\n"
      else "Freeze complete.\n")
  cat("Wrote:\n", paste0("  ", written, "\n"), sep = "")
  invisible(tables)
}
