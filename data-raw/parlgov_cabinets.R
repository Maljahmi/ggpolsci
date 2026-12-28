# Builds `parlgov_cabinets`: the cabinets of ParlGov's 2024 Release for the
# countries of parlgov_elections, one row per cabinet party, with Party Facts
# IDs. Run from the package root (after 03_freeze.R and parlgov_elections.R,
# because the party table is read from data/party_table.rda):
#   Rscript data-raw/parlgov_cabinets.R
# Inputs, all local and pinned:
#   sources/releases/parlgov2024_view_cabinet.tab (md5 checked; Dataverse's
#     original format, comma separated, see MANIFEST.csv)
#   data/party_table.rda, data/parlgov_elections.rda (the countries)
#   the Party Facts links of data-raw/R/pf_links.R
# Writes data-raw/parlgov_cabinets.csv and data/parlgov_cabinets.rda (xz).
# Stops, and writes nothing, if a check fails.
# Needs: readr.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
if (!requireNamespace("readr", quietly = TRUE)) stop("Install the package 'readr'.")
source("data-raw/R/universe.R")
source("data-raw/R/pf_links.R")

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("parlgov_cabinets: check failed: ", what, call. = FALSE)
  invisible(TRUE)
}
release_end <- as.Date("2024-08-12")  # the last day of the ParlGov 2024 Release

path <- "data-raw/sources/releases/parlgov2024_view_cabinet.tab"
check(file.exists(path), paste0("missing ", path, " (Dataverse file 10437088, ?format=original)"))
check(identical(unname(tools::md5sum(path)), "bdd8227f2220bdcdf80b8c1e3d9a0bfc"),
      "view_cabinet md5 is the ParlGov 2024 Release file")
cab <- read_chr(path)

e <- new.env()
load("data/party_table.rda", envir = e)
load("data/parlgov_elections.rda", envir = e)
pt <- e$party_table
countries <- unique(e$parlgov_elections$country)

# the end of each cabinet: the start of the next one in the country
all_cab <- unique(cab[, c("country_name_short", "cabinet_id", "start_date")])
all_cab$start_date <- as.Date(all_cab$start_date)
all_cab <- all_cab[order(all_cab$country_name_short, all_cab$start_date, as.integer(all_cab$cabinet_id)), ]
check(!anyDuplicated(all_cab[, c("country_name_short", "start_date")]),
      "no two cabinets of a country start on one day")
nxt <- stats::ave(as.numeric(all_cab$start_date), all_cab$country_name_short,
                  FUN = function(v) c(v[-1], NA_real_))
all_cab$end_date <- as.Date(nxt, origin = "1970-01-01")
all_cab$last_in_release <- is.na(all_cab$end_date)
all_cab$end_date[all_cab$last_in_release] <- release_end

# ParlGov has no cabinets for some years of war, dictatorship or colonial rule.
# A cabinet before such a gap did not last until the next one in the release,
# so its real end is given here
ended <- utils::read.csv(text = "cabinet_id,name,end_date,source
1554,Dollfuss,1934-07-25,https://en.wikipedia.org/wiki/Engelbert_Dollfuss
1578,Hitler,1945-04-30,https://en.wikipedia.org/wiki/Hitler_cabinet
1241,Stauning V,1940-04-10,https://da.wikipedia.org/wiki/Regeringen_Thorvald_Stauning_IV
1199,Cajander III,1939-12-01,https://en.wikipedia.org/wiki/Cajander_III_cabinet
1474,Mintoff I,1958-04-26,https://en.wikipedia.org/wiki/Dom_Mintoff
1254,De Geer II,1940-09-03,https://en.wikipedia.org/wiki/Second_De_Geer_cabinet")
g <- match(ended$cabinet_id, as.integer(all_cab$cabinet_id))
check(!anyNA(g) && all(as.Date(ended$end_date) < all_cab$end_date[g]), "the gaps are in the release")
all_cab$end_date[g] <- as.Date(ended$end_date)

x <- cab[cab$cabinet_party == "1" & cab$country_name_short %in% countries, ]
m <- match(paste(x$country_name_short, x$cabinet_id), paste(all_cab$country_name_short, all_cab$cabinet_id))
check(!anyNA(m), "every cabinet has a start")
pid <- x$party_id
pf <- pf_link_ids(pid, pt)
# ParlGov's pseudo-parties and Croatia's "ethnic" group have no Party Facts ID,
# as in parlgov_elections
lumped <- x$party_name_short %in% c("etc", "one-seat", "no-seat", "none", "ethnic") | pid %in% "2192"
pf[lumped] <- NA

parlgov_cabinets <- data.frame(
  country = x$country_name_short,
  cabinet_id = as.integer(x$cabinet_id),
  cabinet_name = trimws(x$cabinet_name),
  start_date = all_cab$start_date[m],
  end_date = all_cab$end_date[m],
  last_in_release = all_cab$last_in_release[m],
  caretaker = x$caretaker == "1",
  prime_minister = x$prime_minister == "1",
  party_id_parlgov = as.integer(pid),
  partyfacts_id = as.integer(pf),
  party_name_short = x$party_name_short,
  seats = as.integer(x$seats),
  stringsAsFactors = FALSE
)
o <- order(parlgov_cabinets$country, parlgov_cabinets$start_date, parlgov_cabinets$cabinet_id,
           !parlgov_cabinets$prime_minister, -parlgov_cabinets$seats, method = "radix")
parlgov_cabinets <- parlgov_cabinets[o, ]
rownames(parlgov_cabinets) <- NULL

to_utf8 <- function(x) {
  x <- enc2utf8(x)
  hi <- !is.na(x) & grepl("[^\x01-\x7F]", x, perl = TRUE, useBytes = TRUE)
  Encoding(x[hi]) <- "UTF-8"
  x
}
for (v in names(parlgov_cabinets)) {
  if (is.character(parlgov_cabinets[[v]])) parlgov_cabinets[[v]] <- to_utf8(parlgov_cabinets[[v]])
}

# Checks
d <- parlgov_cabinets
check(setequal(d$country, countries), "the 37 countries of parlgov_elections")
check(!anyNA(d$start_date) && !anyNA(d$end_date) && all(d$end_date > d$start_date), "dates")
check(!anyNA(d$cabinet_id) && !anyNA(d$party_id_parlgov), "no NA in cabinet_id or party_id_parlgov")
check(!anyDuplicated(paste(d$country, d$cabinet_id, d$party_id_parlgov)), "one row per party and cabinet")
check(all(tapply(d$end_date, d$country, max) == release_end), "the last cabinet of each country ends 2024-08-12")
last_ok <- tapply(d$last_in_release, paste(d$country, d$cabinet_id), unique)
check(all(lengths(last_ok) == 1L) && sum(unlist(last_ok)) == length(countries), "one last cabinet per country")
check(all(d$seats >= 0, na.rm = TRUE), "seats are not negative")
check(all(tapply(d$prime_minister, paste(d$country, d$cabinet_id), sum) <= 1), "at most one PM party per cabinet")
check(all(na.omit(d$partyfacts_id) %in% as.integer(read_chr("data-raw/sources/2026-11-26/partyfacts_core.csv")$partyfacts_id)),
      "every Party Facts ID is in the core table")

csv_path <- "data-raw/parlgov_cabinets.csv"
rda_path <- "data/parlgov_cabinets.rda"
readr::write_excel_csv(parlgov_cabinets, csv_path, na = "", eol = "\n")
save(parlgov_cabinets, file = rda_path, version = 2, compress = "xz")
cat(sprintf("Wrote %s (%d rows) and %s (%d bytes)\n", csv_path, nrow(d), rda_path, file.size(rda_path)))
cat(sprintf("%d countries, %d cabinets, %d rows with a Party Facts ID, %d caretaker cabinets, first start %s, last start %s\n",
            length(unique(d$country)), nrow(unique(d[c("country", "cabinet_id")])),
            sum(!is.na(d$partyfacts_id)), sum(unique(d[c("country", "cabinet_id", "caretaker")])$caretaker),
            min(d$start_date), max(d$start_date)))
