# Step 1 of the data build: download the party sources, decide which parties
# are in the v1.0 table, and fetch Wikidata and Wikipedia colors.
# Run from the package root:
#   Rscript data-raw/01_fetch.R              downloads into data-raw/sources/<today>
#   Rscript data-raw/01_fetch.R 2026-11-05 --no-fetch
#                                            pinned: uses data-raw/sources/2026-11-05 as it is,
#                                            downloads no table and fetches no color (the
#                                            first-pass apply order, offline runs and scratch
#                                            checks); a pinned date without --no-fetch stops
# Takes 15 to 30 minutes the first time; reruns fetch only what is missing.

refresh <- FALSE   # TRUE: download and fetch everything again (not with a pinned date)

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
for (p in c("httr2", "jsonlite", "readr", "partycoloR", "pkgload")) {
  if (!requireNamespace(p, quietly = TRUE)) stop("Install the package '", p, "'.")
}
source("data-raw/R/universe.R")
source("data-raw/R/fetch_colors.R")

args <- commandArgs(trailingOnly = TRUE)
no_fetch <- "--no-fetch" %in% args
pin <- setdiff(args, "--no-fetch")
if (length(pin) > 1 || (length(pin) && (!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", pin) ||
                                         is.na(as.Date(pin, "%Y-%m-%d"))))) {
  stop("Usage: Rscript data-raw/01_fetch.R [YYYY-MM-DD] [--no-fetch]", call. = FALSE)
}
pinned <- length(pin) == 1
if (pinned && !no_fetch) {
  stop("A pinned run changes nothing in its folder: add --no-fetch ",
       "(Rscript data-raw/01_fetch.R ", pin, " --no-fetch). To fetch colors, run without a date; ",
       "that writes a new dated folder.", call. = FALSE)
}

sources <- c(
  partyfacts_core.csv = "https://partyfacts.herokuapp.com/download/core-parties-csv/",
  partyfacts_external.csv = "https://partyfacts.herokuapp.com/download/external-parties-csv/"
)
# ParlGov is not downloaded into the dated folder: every build reads the
# ParlGov 2024 Release in data-raw/sources/releases/ (see read_parlgov() in
# data-raw/R/universe.R). It is downloaded once, below, if it is missing.
today <- as.character(Sys.Date())
folder <- if (pinned) pin else today   # the dated folder this run reads and writes
src_root <- "data-raw/sources"
src_dir <- file.path(src_root, folder)
if (pinned) {
  if (refresh) stop("refresh <- TRUE downloads again; it cannot be used with a pinned date.", call. = FALSE)
  lack <- names(sources)[!file.exists(file.path(src_dir, names(sources)))]
  if (length(lack)) {
    stop("The pinned folder ", src_dir, " lacks ", paste(lack, collapse = ", "),
         "; nothing was downloaded.", call. = FALSE)
  }
  cat("Pinned to", src_dir, ": no table is downloaded\n")
  d <- list.dirs(src_root, recursive = FALSE, full.names = FALSE)
  newer <- d[grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", d) & d > pin]
  if (length(newer)) {
    cat("CHECK: newer source folder(s)", paste(newer, collapse = ", "), "exist. 02_build_review.R",
        pin, "ignores them; apply_rows.R stops until they are moved out of", src_root, "\n")
  }
} else {
  dir.create(src_dir, recursive = TRUE, showWarnings = FALSE)
}
manifest_path <- file.path(src_root, "MANIFEST.csv")
t0 <- Sys.time()

# --- manifest: one row per file, replaced when the file is fetched again ---
update_manifest <- function(file, url) {
  path <- file.path(src_root, file)
  row <- data.frame(file = file, url = url, downloaded_on = today,
                    bytes = as.numeric(file.size(path)),
                    md5 = unname(tools::md5sum(path)), stringsAsFactors = FALSE)
  old <- if (file.exists(manifest_path)) read_chr(manifest_path) else NULL
  if (!is.null(old) && nrow(old)) {
    old$bytes <- as.numeric(old$bytes)
    old <- old[old$file != file, names(row)]
    row <- rbind(old, row)
  }
  write_csv_lf(row[order(row$file), ], manifest_path)
}

# --- 1. download the four tables (never into a pinned folder) ---
for (f in names(sources)) {
  path <- file.path(src_dir, f)
  if (file.exists(path) && !refresh) {
    cat("Have", path, "\n")
    next
  }
  cat("Downloading", sources[[f]], "\n")
  download_file(sources[[f]], path)
  update_manifest(file.path(folder, f), sources[[f]])
}
for (i in seq_len(nrow(parlgov_release))) {
  rel <- file.path("releases", parlgov_release$file[i])
  if (file.exists(file.path(src_root, rel))) next
  if (pinned) stop("Missing ", file.path(src_root, rel), "; nothing was downloaded.", call. = FALSE)
  dir.create(file.path(src_root, "releases"), showWarnings = FALSE)
  cat("Downloading", parlgov_release$url[i], "\n")
  download_file(parlgov_release$url[i], file.path(src_root, rel))
  update_manifest(rel, parlgov_release$url[i])
}

# --- 2. recent elections file: header only, never overwritten ---
recent_path <- "data-raw/recent_elections.csv"
if (!file.exists(recent_path)) {
  writeBin(charToRaw(paste0(paste(recent_cols, collapse = ","), "\n")), recent_path)
}

# --- 3. the universe ---
core <- read_chr(file.path(src_dir, "partyfacts_core.csv"))
external <- read_chr(file.path(src_dir, "partyfacts_external.csv"))
election <- read_parlgov("election", src_root)
party <- read_parlgov("party", src_root)
recent <- read_recent(recent_path)

links <- read_manual_links("data-raw/manual_links.csv", party)
uni <- build_universe(core, external, election, party, recent, links = links)
cnt <- attr(uni, "counts")
cat("Manual links applied:", cnt$links_applied, "; manual drops applied:", cnt$manual_drops, "(manual_links.csv has", nrow(links), "rows)\n")

# The list of dropped parties, for review (git-ignored, in the dated folder).
drops_path <- file.path(src_dir, "universe_drops.csv")
write_csv_lf(attr(uni, "drops"), drops_path)
cat("Dropped parties listed in", drops_path, "(", nrow(attr(uni, "drops")), "rows )\n")

# All 37 v1.0 ParlGov countries should appear in ParlGov's parliament data;
# countries ParlGov has beyond them are reported separately.
pkgload::load_all(quiet = TRUE)
pg_ctry <- unique(election$country_name_short[election$election_type == "parliament"])
want <- setdiff(v1_countries(), six_countries)
cat("All", length(want), "v1.0 ParlGov countries appear in ParlGov's parliament data:",
    all(want %in% pg_ctry), "\n")
if (!all(want %in% pg_ctry)) {
  cat("CHECK: missing from ParlGov:", setdiff(want, pg_ctry), "\n")
}
extra <- setdiff(unique(uni$country[uni$origin == "parlgov"]), want)
if (length(extra)) cat("CHECK: universe has ParlGov countries outside v1.0:", extra, "\n")

# Counts are printed against the first build (2026-11-05). They grow as ParlGov
# adds elections, so a count is flagged only when it is over 10% away.
gate <- function(label, got, first) {
  flag <- if (abs(got - first) > 0.1 * first) {
    "  <-- far from the first build: check the rules before using these files"
  } else ""
  cat(sprintf("%s: %d (first build 2026-11-05: %d)%s\n", label, got, first, flag))
}
gate("ParlGov seat-winners since 2000", cnt$parlgov_seat_winners, 592)
gate("... linked to Party Facts", cnt$parlgov_linked, 532)
gate("Six other countries", cnt$six_total, 123)

if (no_fetch) {
  cat("\n--no-fetch: no colors fetched; the color files in", src_dir, "are left as they are.\n")
  cat("Run time:", format(round(difftime(Sys.time(), t0, units = "mins"), 1)), "\n")
  quit(save = "no", status = 0)
}

# --- 4. colors for universe parties with a Wikipedia link in core ---
ids <- sort(unique(uni$partyfacts_id[!is.na(uni$partyfacts_id)]))
wp <- core[match(ids, as.integer(core$partyfacts_id)), c("partyfacts_id", "wikipedia")]
wp$partyfacts_id <- as.integer(wp$partyfacts_id)
wp <- wp[!is.na(wp$wikipedia), ]
names(wp)[2] <- "wikipedia_url"
cat("Universe parties with a Wikipedia URL in core:", nrow(wp), "of", length(ids), "\n")

# newest earlier color file, to carry over rows (reruns fetch only the rest); a pinned run
# uses only the pinned folder's own file
newest <- function(fname) {
  if (pinned) {
    p <- file.path(src_dir, fname)
    return(if (file.exists(p)) p else NA_character_)
  }
  d <- sort(list.dirs(src_root, recursive = FALSE, full.names = FALSE), decreasing = TRUE)
  d <- d[grepl("^\\d{4}-\\d{2}-\\d{2}$", d) & file.exists(file.path(src_root, d, fname))]
  if (length(d)) file.path(src_root, d[1], fname) else NA_character_
}
load_prev <- function(fname, cols) {
  p <- newest(fname)
  if (refresh || is.na(p)) return(NULL)
  x <- read_chr(p)
  x$partyfacts_id <- as.integer(x$partyfacts_id)
  x[cols]
}
key <- function(x) paste(x$partyfacts_id, x$wikipedia_url)

# 4a. Wikidata (via the page's Wikibase item)
wd_cols <- c("partyfacts_id", "wikipedia_url", "wikidata_id", "color",
             "n_colors", "fetched_on")
wd <- load_prev("wikidata_colors.csv", wd_cols)
todo <- wp[!(key(wp) %in% (if (is.null(wd)) character(0) else key(wd))), ]
cat("Wikidata: ", nrow(wp) - nrow(todo), " already fetched, ", nrow(todo), " to fetch\n", sep = "")
if (nrow(todo)) {
  items <- wikipedia_items(todo$wikipedia_url)
  cols <- wikidata_colors(items)
  new <- data.frame(partyfacts_id = todo$partyfacts_id,
                    wikipedia_url = todo$wikipedia_url, wikidata_id = items,
                    color = cols$color[match(items, cols$wikidata_id)],
                    n_colors = cols$n_colors[match(items, cols$wikidata_id)],
                    fetched_on = today, stringsAsFactors = FALSE)
  new$n_colors[is.na(new$n_colors)] <- 0L
  wd <- rbind(wd, new)
}
wd <- wd[key(wd) %in% key(wp), ]
wd <- wd[order(wd$partyfacts_id), ]
write_csv_lf(wd, file.path(src_dir, "wikidata_colors.csv"))
update_manifest(file.path(folder, "wikidata_colors.csv"),
                "https://www.wikidata.org/w/api.php (wbgetentities, property P465)")

# 4b. Wikipedia infobox colors (partycoloR); non-English pages give NA
wk_cols <- c("partyfacts_id", "wikipedia_url", "color", "fetched_on")
wk <- load_prev("wikipedia_colors.csv", wk_cols)
todo <- wp[!(key(wp) %in% (if (is.null(wk)) character(0) else key(wk))), ]
cat("Wikipedia: ", nrow(wp) - nrow(todo), " already fetched, ", nrow(todo), " to fetch\n", sep = "")
if (nrow(todo)) {
  wk <- wikipedia_stage(todo, wk, key(wp), file.path(src_dir, "wikipedia_colors.csv"), today)
} else {
  wk$fetched_on <- as.character(wk$fetched_on)
  write_csv_lf(wk, file.path(src_dir, "wikipedia_colors.csv"))
}
update_manifest(file.path(folder, "wikipedia_colors.csv"),
                "https://en.wikipedia.org (infobox colors via partycoloR::get_party_color)")

# --- 5. summary ---
linked <- nrow(wp)
wd_has <- sum(!is.na(wd$color))
wk_has <- sum(!is.na(wk$color))
cat("\n==== Summary ====\n")
cat("Universe:", nrow(uni), "parties\n")
cat("Linked (have a Party Facts ID):", length(ids), "\n")
cat("With a Wikipedia URL:", linked, "\n")
cat(sprintf("Wikidata color: %d of %d linked parties (%.0f%%); of those with a URL: %.0f%%\n",
            wd_has, length(ids), 100 * wd_has / length(ids), 100 * wd_has / linked))
cat(sprintf("Wikipedia infobox color: %d of %d linked parties (%.0f%%)\n",
            wk_has, length(ids), 100 * wk_has / length(ids)))
cat("Wikidata items found:", sum(!is.na(wd$wikidata_id)), "\n")
cat("Neither source has a color:", length(ids) - length(union(
  wd$partyfacts_id[!is.na(wd$color)], as.integer(wk$partyfacts_id[!is.na(wk$color)]))), "\n")
cat("Run time:", format(round(difftime(Sys.time(), t0, units = "mins"), 1)), "\n")
