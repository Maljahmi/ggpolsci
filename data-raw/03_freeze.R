# Step 3 of the data build: check the review sheet and the small tables, then
# freeze them into the package.
# Run from the package root:
#   Rscript data-raw/03_freeze.R            full freeze (every row must be checked)
#   Rscript data-raw/03_freeze.R --draft    only rows with checked_on; marks the data a draft
# Writes data/*.rda, inst/extdata/party_colors.csv and, in data-raw/review/,
# color_changes.md (when a previous CSV exists) and deferred.csv.
# Needs: readr, pkgload (and the package's own dependencies).

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
for (p in c("readr", "pkgload")) {
  if (!requireNamespace(p, quietly = TRUE)) stop("Install the package '", p, "'.")
}
pkgload::load_all(quiet = TRUE)
source("data-raw/R/universe.R")
source("data-raw/R/fetch_colors.R")
source("data-raw/R/review.R")
source("data-raw/R/freeze.R")

draft <- "--draft" %in% commandArgs(trailingOnly = TRUE)

tryCatch(
  run_freeze(draft = draft),
  freeze_problems = function(e) {
    if (identical(e$problems, "No checked rows yet.")) {
      cat("No checked rows yet.\n", file = stderr())
    } else {
      cat(length(e$problems), " problem(s); nothing was written:\n", sep = "", file = stderr())
      cat(paste0("  ", e$problems, "\n"), sep = "", file = stderr())
    }
    quit(save = "no", status = 1)
  }
)
