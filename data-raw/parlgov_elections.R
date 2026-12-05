# Builds `parlgov_elections`: the parliamentary elections of ParlGov's 2024
# Release for the countries in party_table, one row per party and election,
# with Party Facts IDs. Run from the package root (after 03_freeze.R, because
# the party table is read from data/party_table.rda):
#   Rscript data-raw/parlgov_elections.R
# Inputs, all local and pinned:
#   sources/releases/parlgov2024_view_election.tab (read_parlgov(), md5 checked)
#   data/party_table.rda (parlgov_id and partyfacts_id of its parties)
#   sources/2026-11-26/partyfacts_external.csv and partyfacts_core.csv (the
#     ParlGov-to-Party Facts links the universe uses)
#   manual_links.csv (hand links)
# Writes data-raw/parlgov_elections.csv and data/parlgov_elections.rda (xz).
# Stops, and writes nothing, if a check fails.
# Needs: readr.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
if (!requireNamespace("readr", quietly = TRUE)) stop("Install the package 'readr'.")
source("data-raw/R/universe.R")

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("parlgov_elections: check failed: ", what, call. = FALSE)
  invisible(TRUE)
}
pf_dir <- "data-raw/sources/2026-11-26"

e <- new.env()
load("data/party_table.rda", envir = e)
pt <- e$party_table
el <- read_parlgov("election")
el <- el[el$election_type == "parliament" & el$country_name_short %in% unique(pt$country), ]
check(nrow(el) > 0, "rows for the party_table countries")

# Party Facts IDs. First the party table (the same ID the colors use), then
# the hand links, then the Party Facts external table (dataset "parlgov";
# one party with several IDs: a non-technical one first, then the lowest).
core <- read_chr(file.path(pf_dir, "partyfacts_core.csv"))
tech <- core$technical %in% c("1", "TRUE", "true")
tech_of <- stats::setNames(tech, core$partyfacts_id)
ex <- read_chr(file.path(pf_dir, "partyfacts_external.csv"))
ex <- ex[ex$dataset_key == "parlgov", ]
ex$partyfacts_id <- suppressWarnings(as.integer(ex$partyfacts_id))
ex <- ex[!is.na(ex$partyfacts_id), ]
ex$tech <- unname(tech_of[as.character(ex$partyfacts_id)])
ex$tech[is.na(ex$tech)] <- FALSE
ex <- ex[order(ex$tech, ex$partyfacts_id), ]
ex <- ex[!duplicated(ex$dataset_party_id), ]
lk <- read_chr("data-raw/manual_links.csv")
lk_link <- lk[lk$action == "link", ]
lk_drop <- lk[lk$action == "drop", ]

pid <- el$party_id
pf <- ex$partyfacts_id[match(pid, ex$dataset_party_id)]
i <- match(pid, lk_link$parlgov_id)
pf[!is.na(i)] <- as.integer(lk_link$partyfacts_id[i[!is.na(i)]])
i <- match(pid, pt$parlgov_id)
pf[!is.na(i)] <- pt$partyfacts_id[i[!is.na(i)]]
check(all(na.omit(pf) %in% as.integer(core$partyfacts_id)), "every Party Facts ID is in the core table")

# ParlGov's pseudo-parties: "others", "one seat", "no seat" and "no party
# affiliation" (short names etc, one-seat, no-seat, none), and Croatia's
# "ethnic" group (ParlGov party 2192), the seats for ethnic-minority
# representatives, which is a bloc of seats and not a party
lumped <- el$party_name_short %in% c("etc", "one-seat", "no-seat", "none", "ethnic") |
  el$party_id %in% "2192"
pf[lumped] <- NA

parlgov_elections <- data.frame(
  country = el$country_name_short,
  election_date = as.Date(el$election_date),
  election_type = el$election_type,
  party_id_parlgov = as.integer(el$party_id),
  party_name_short = el$party_name_short,
  party_name_english = el$party_name_english,
  partyfacts_id = as.integer(pf),
  vote_share = as.numeric(el$vote_share),
  seats = as.integer(el$seats),
  seats_total = as.integer(el$seats_total),
  lumped = lumped,
  stringsAsFactors = FALSE
)
# two ParlGov parties of one election with the same Party Facts ID (for
# example the Conservatives and the National Liberals in 1950-66): TRUE on
# both rows, so a sum by partyfacts_id is needed before a join
pk <- paste(parlgov_elections$country, parlgov_elections$election_date,
            parlgov_elections$partyfacts_id)
parlgov_elections$partyfacts_shared <- !is.na(parlgov_elections$partyfacts_id) &
  (duplicated(pk) | duplicated(pk, fromLast = TRUE))
o <- order(parlgov_elections$country, parlgov_elections$election_date,
           parlgov_elections$lumped, -parlgov_elections$seats,
           -parlgov_elections$vote_share, method = "radix")
parlgov_elections <- parlgov_elections[o, ]
rownames(parlgov_elections) <- NULL

to_utf8 <- function(x) {
  x <- enc2utf8(x)
  hi <- !is.na(x) & grepl("[^\x01-\x7F]", x, perl = TRUE, useBytes = TRUE)
  Encoding(x[hi]) <- "UTF-8"
  x
}
for (v in names(parlgov_elections)) {
  if (is.character(parlgov_elections[[v]])) parlgov_elections[[v]] <- to_utf8(parlgov_elections[[v]])
}

# Checks
d <- parlgov_elections
check(all(d$country %in% pt$country), "countries are in party_table")
check(identical(d$election_type, rep("parliament", nrow(d))), "parliament elections only")
# seats and vote_share can be missing in ParlGov (52 and 491 rows)
check(!anyNA(d$election_date) && !anyNA(d$seats_total), "no NA in date or seats_total")
key <- paste(d$country, d$election_date)
complete <- !tapply(is.na(d$seats), key, any)
check(max(d$election_date) < as.Date("2023-07-01"), "coverage ends before July 2023")
check(all(tapply(d$seats, key, sum)[complete] ==
            tapply(d$seats_total, key, function(v) v[1])[complete]),
      "the seats of each election add up to seats_total (where no seat count is missing)")
check(all(d$seats[d$lumped] >= 0, na.rm = TRUE) && all(is.na(d$partyfacts_id[d$lumped])), "lumped rows")
check(!anyDuplicated(paste(key, d$party_id_parlgov)), "one row per party and election")
check(all(d$vote_share >= 0 & d$vote_share <= 100, na.rm = TRUE), "vote_share between 0 and 100")

csv_path <- "data-raw/parlgov_elections.csv"
rda_path <- "data/parlgov_elections.rda"
readr::write_excel_csv(parlgov_elections, csv_path, na = "", eol = "\n")
save(parlgov_elections, file = rda_path, version = 2, compress = "xz")
cat(sprintf("Wrote %s (%d rows) and %s (%d bytes)\n", csv_path, nrow(parlgov_elections),
            rda_path, file.size(rda_path)))
cat(sprintf("%d countries, %d elections, %d rows with a Party Facts ID (%d lumped rows), last election %s\n",
            length(unique(d$country)), length(unique(key)), sum(!is.na(d$partyfacts_id)),
            sum(d$lumped), max(d$election_date)))
cat("party_table countries ParlGov does not cover:", length(setdiff(unique(pt$country), d$country)), "\n")
