# Step 2 of the data build: the review sheet.
# Run from the package root:
#   Rscript data-raw/02_build_review.R              reads the newest complete source folder
#   Rscript data-raw/02_build_review.R 2026-11-05   pinned: reads data-raw/sources/2026-11-05
# Needs the files 01_fetch.R wrote. Writes, in data-raw/review/:
#   party_colors_review.csv        the sheet to check (rows with checked_on are kept)
#   swatches.html                  every country's colors side by side
#   recent_elections_prefill.csv   a starting list for recent_elections.csv
# and data-raw/sources/review_sources.txt (the folder it read).
# Needs: readr, pkgload (and the package's own dependencies).

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
for (p in c("readr", "pkgload", "farver")) {
  if (!requireNamespace(p, quietly = TRUE)) stop("Install the package '", p, "'.")
}
pin <- commandArgs(trailingOnly = TRUE)
if (length(pin) > 1 || (length(pin) && is.na(as.Date(pin, "%Y-%m-%d")))) {
  stop("Usage: Rscript data-raw/02_build_review.R [YYYY-MM-DD]", call. = FALSE)
}
pkgload::load_all(quiet = TRUE)
source("data-raw/R/universe.R")
source("data-raw/R/review.R")

res <- build_review(pin = if (length(pin)) pin else NULL)
s <- res$sheet

cat("\n==== Review sheet ====\n")
cat("Baseline:", res$base_from, "\n")
cat("Rows:", nrow(s), "\n")
cat("Checked rows kept as they were:", res$info$checked_kept,
    "; checked rows whose party left the universe (kept):", res$info$checked_orphans, "\n")
if (res$info$dates_normalized) {
  cat("checked_on written as ISO dates in", res$info$dates_normalized, "row(s)\n")
}
fl <- unlist(strsplit(s$flags[!is.na(s$flags)], ";", fixed = TRUE))
cat("Rows with at least one flag:", sum(!is.na(s$flags)), "\n")
for (f in flag_names) cat(sprintf("  %-9s %d\n", f, sum(fl == f)))
cat("Manifesto: Party Facts IDs linked to several Manifesto IDs (smallest used):",
    attr(res$draft, "manifesto_multi"), "; rows with no Manifesto ID:",
    attr(res$draft, "manifesto_missing"), "\n")

cat("\nPrefill for recent_elections.csv:", nrow(res$prefill), "rows\n")

cat("\nWrote data-raw/review/party_colors_review.csv, swatches.html and",
    "recent_elections_prefill.csv\n")
