# Builds `parlgov_elections`: the parliamentary elections of ParlGov's 2024
# Release for the countries in party_table, one row per party and election,
# with Party Facts IDs, followed by the newer elections (2023 to 2026) entered
# by hand from official results (data-raw/newer_elections.csv). Run from the
# package root (after 03_freeze.R, because the party table is read from
# data/party_table.rda):
#   Rscript data-raw/parlgov_elections.R
# Inputs, all local and pinned:
#   sources/releases/parlgov2024_view_election.tab (read_parlgov(), md5 checked)
#   data/party_table.rda (parlgov_id and partyfacts_id of its parties)
#   sources/2026-11-26/partyfacts_external.csv and partyfacts_core.csv (the
#     ParlGov-to-Party Facts links the universe uses)
#   manual_links.csv (hand links)
#   newer_elections.csv, newer_elections_map.csv (which recent_elections.csv
#     party each new row is checked against) and ended_or_merged.csv (made by
#     newer_elections_combine.R), recent_elections.csv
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

pg_source <- "ParlGov 2024 Release"

e <- new.env()
load("data/party_table.rda", envir = e)
pt <- e$party_table
el <- read_parlgov("election")
el <- el[el$election_type == "parliament" & el$country_name_short %in% unique(pt$country), ]
check(nrow(el) > 0, "rows for the party_table countries")

# Party Facts IDs: the linking is in data-raw/R/pf_links.R (shared with
# parlgov_cabinets.R)
source("data-raw/R/pf_links.R")
pid <- el$party_id
pf <- pf_link_ids(pid, pt)

# ParlGov's pseudo-parties: "others", "one seat", "no seat" and "no party
# affiliation" (short names etc, one-seat, no-seat, none), and the seats for
# ethnic-minority representatives, which are a bloc of seats and not a party:
# Croatia's "ethnic" group (ParlGov party 2192) and Romania's "etnice" (party
# 425, "Romanian ethnic minorities parties"). In the newer rows the same bloc
# is called "ethnic" and is lumped.
lumped <- el$party_name_short %in% c("etc", "one-seat", "no-seat", "none", "ethnic") |
  el$party_id %in% c("2192", "425")
pf[lumped] <- NA

pg_rows <- data.frame(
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
  source = pg_source,
  stringsAsFactors = FALSE
)

# the newer elections: the rows come after ParlGov's own
nw <- utils::read.csv("data-raw/newer_elections.csv", stringsAsFactors = FALSE,
                      colClasses = c(country = "character", election_type = "character",
                                     party_name_short = "character", party_name_english = "character",
                                     source = "character"), na.strings = "", encoding = "UTF-8")
nw$election_date <- as.Date(nw$election_date)
newer <- data.frame(
  country = nw$country, election_date = nw$election_date, election_type = nw$election_type,
  party_id_parlgov = as.integer(nw$party_id_parlgov), party_name_short = nw$party_name_short,
  party_name_english = nw$party_name_english, partyfacts_id = as.integer(nw$partyfacts_id),
  vote_share = as.numeric(nw$vote_share), seats = as.integer(nw$seats),
  seats_total = as.integer(nw$seats_total), lumped = as.logical(nw$lumped),
  source = nw$source, stringsAsFactors = FALSE)
check(all(newer$country %in% pg_rows$country), "the newer rows are for countries ParlGov covers")
check(!anyNA(newer$source) && all(newer$source != pg_source), "every newer row names its source")

parlgov_elections <- rbind(pg_rows, newer)
# two parties of one election with the same Party Facts ID (for example the
# Conservatives and the National Liberals in 1950-66): TRUE on both rows, so a
# sum by partyfacts_id is needed before a join. Worked out after the newer
# rows are in.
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
is_pg <- d$source == pg_source
check(all(d$country %in% pt$country), "countries are in party_table")
check(identical(d$election_type, rep("parliament", nrow(d))), "parliament elections only")
# seats and vote_share can be missing in ParlGov (52 and 491 rows)
check(!anyNA(d$election_date) && !anyNA(d$seats_total), "no NA in date or seats_total")
key <- paste(d$country, d$election_date)
complete <- !tapply(is.na(d$seats), key, any)
check(max(d$election_date[is_pg]) < as.Date("2023-07-01"), "ParlGov coverage ends before July 2023")
seats_sum <- tapply(d$seats, key, sum)
seats_tot <- tapply(d$seats_total, key, function(v) v[1])
check(all(seats_sum[complete] == seats_tot[complete]),
      "the seats of each election add up to seats_total (where no seat count is missing; lumped rows included)")
bad_tot <- tapply(d$seats_total, key, function(v) length(unique(v)) > 1L)
check(!any(bad_tot), "seats_total is the same on every row of an election")
check(all(d$seats[d$lumped] >= 0, na.rm = TRUE) && all(is.na(d$partyfacts_id[d$lumped])), "lumped rows")
check(all(d$vote_share >= 0 & d$vote_share <= 100, na.rm = TRUE), "vote_share between 0 and 100")

# no party twice in one election: ParlGov rows by ParlGov ID; the newer rows by
# Party Facts ID, then ParlGov ID, then name (rows with no IDs must not
# collapse into one)
dup_key <- ifelse(!is.na(d$partyfacts_id), paste0("pf:", d$partyfacts_id),
                  ifelse(!is.na(d$party_id_parlgov), paste0("pg:", d$party_id_parlgov),
                         paste0("nm:", d$party_name_short)))
check(!anyDuplicated(paste(key, d$party_id_parlgov)[is_pg]), "one row per ParlGov party and election (ParlGov rows)")
check(!anyDuplicated(paste(key, dup_key)[!is_pg]),
      "no party twice in one newer election (Party Facts ID, then ParlGov ID, then name)")

# every newer election is later than the country's last ParlGov election
last_pg <- tapply(d$election_date[is_pg], d$country[is_pg], max)
check(all(d$election_date[!is_pg] > last_pg[d$country[!is_pg]]),
      "every newer election is later than the last ParlGov election of its country")

# shares: the shares of a newer election add up to 100 +/- 0.6 (rows with no
# vote left out of the sum); Latvia is exempt: its shares are percent of the
# valid envelopes and add up to about 98.7, as ParlGov's do
nw_d <- d[!is_pg, ]
share_sum <- tapply(nw_d$vote_share, paste(nw_d$country, nw_d$election_date), sum, na.rm = TRUE)
share_ok <- abs(share_sum - 100) <= 0.6 | grepl("^LVA", names(share_sum))
check(all(share_ok), paste0("vote shares of a newer election add up to 100 +/- 0.6 (", paste(names(share_sum)[!share_ok], round(share_sum[!share_ok], 2), collapse = "; "), ")"))

# seats of each mapped row equal the summed seats of its recent_elections.csv
# row (the map is data-raw/newer_elections_map.csv). Exempt, by the build
# decisions of newer_elections_combine.R: JPN (PR tier, recent_elections has the
# whole house), FRA (recent_elections is by parliamentary group, not nuance),
# HRV (recent_elections.csv is 3 seats short of the official count); rows with
# no recent_elections row (lumped rows, NZL 2026-11-07); and the Speaker, who
# counts with the former party as in ParlGov (GBR 2024: Labour 412, recent 411)
rc <- utils::read.csv("data-raw/recent_elections.csv", stringsAsFactors = FALSE,
                      fileEncoding = "UTF-8-BOM", colClasses = c(party = "character"),
                      na.strings = "")
rc$election_date <- as.Date(rc$election_date)
mp <- utils::read.csv("data-raw/newer_elections_map.csv", stringsAsFactors = FALSE,
                      colClasses = "character", na.strings = "")
mp$election_date <- as.Date(mp$election_date)
exempt_country <- c("JPN", "FRA", "HRV")
speaker <- data.frame(country = "GBR", election_date = as.Date("2024-07-04"), recent_party = "Lab",
                      extra = 1L, stringsAsFactors = FALSE)
mk <- paste(mp$country, mp$election_date, mp$party_name_short)
check(all(mk %in% paste(nw_d$country, nw_d$election_date, nw_d$party_name_short)),
      "every row of newer_elections_map.csv is a row of the newer elections")
# (recent_elections.csv lists only parties with seats: a mapped row with no seat may be absent)
in_rc <- paste(mp$country, mp$election_date, mp$recent_party) %in% paste(rc$country, rc$election_date, rc$party)
seats_of <- nw_d$seats[match(mk, paste(nw_d$country, nw_d$election_date, nw_d$party_name_short))]
check(!anyNA(mp$recent_party) && all(in_rc | is.na(seats_of) | seats_of == 0),
      "every party of newer_elections_map.csv that has seats is in recent_elections.csv")
# a joint list can map to several recent_elections.csv parties and several
# newer rows to one: the seats are compared by connected group of the map
map_bad <- character()
for (ek in unique(paste(mp$country, mp$election_date))) {
  cc <- substr(ek, 1, 3)
  if (cc %in% exempt_country) next
  m_e <- mp[paste(mp$country, mp$election_date) == ek, ]
  r_e <- rc[paste(rc$country, rc$election_date) == ek, ]
  n_e <- nw_d[paste(nw_d$country, nw_d$election_date) == ek & !nw_d$lumped, ]
  grp <- seq_len(nrow(m_e))
  repeat {
    old <- grp
    for (i in seq_len(nrow(m_e))) {
      same <- m_e$party_name_short == m_e$party_name_short[i] | m_e$recent_party == m_e$recent_party[i]
      grp[same] <- min(grp[same])
    }
    if (identical(old, grp)) break
  }
  for (g in unique(grp)) {
    mm <- m_e[grp == g, ]
    sn <- sum(n_e$seats[n_e$party_name_short %in% mm$party_name_short], na.rm = TRUE)
    sr <- sum(r_e$seats[r_e$party %in% mm$recent_party], na.rm = TRUE)
    adj <- sum(speaker$extra[speaker$country == cc & speaker$election_date == mm$election_date[1] &
                               speaker$recent_party %in% mm$recent_party])
    if (sn != sr + adj) {
      map_bad <- c(map_bad, paste0(ek, " ", paste(unique(mm$party_name_short), collapse = "+"),
                                   ": new ", sn, ", recent ", sr))
    }
  }
  # recent_elections.csv parties of the election that are not in the map
  lost <- setdiff(r_e$party[r_e$seats > 0], m_e$recent_party)
  if (length(lost) > 0) map_bad <- c(map_bad, paste0(ek, " recent parties not mapped: ", paste(lost, collapse = ", ")))
}
check(length(map_bad) == 0, paste0("seats of mapped rows equal the recent_elections.csv seats: ",
                                   paste(map_bad, collapse = "; ")))
# and every non-lumped newer row that carries seats is in the map or exempt
n_seat <- nw_d[!nw_d$lumped & !nw_d$country %in% exempt_country & !is.na(nw_d$seats) & nw_d$seats > 0, ]
no_recent <- !paste(n_seat$country, n_seat$election_date) %in% paste(rc$country, rc$election_date)
# (Slovenia's two minority seats, Ita and Mad, are not in recent_elections.csv)
minority_seats <- n_seat$country == "SVN" & n_seat$party_name_short %in% c("Ita", "Mad")
unmapped <- n_seat[!no_recent & !minority_seats &
                     !paste(n_seat$country, n_seat$election_date, n_seat$party_name_short) %in% mk, ]
check(nrow(unmapped) == 0, paste0("newer rows with seats are in the map: ",
                                  paste(unmapped$country, unmapped$election_date, unmapped$party_name_short, collapse = "; ")))

# every party with 5 percent or more in a country's last ParlGov election has a
# row in the country's latest newer election, or is in ended_or_merged.csv
eom <- utils::read.csv("data-raw/ended_or_merged.csv", stringsAsFactors = FALSE,
                       colClasses = "character", na.strings = "")
check(!anyNA(eom$reason) && all(nzchar(eom$reason)), "ended_or_merged.csv gives a reason for each party")
party_key <- function(x) ifelse(!is.na(x$partyfacts_id), paste0("pf:", x$partyfacts_id),
                                ifelse(!is.na(x$party_id_parlgov), paste0("pg:", x$party_id_parlgov),
                                       paste0("nm:", x$party_name_short)))
gone <- character()
for (cc in unique(nw_d$country)) {
  last <- last_pg[[cc]]
  old <- d[d$country == cc & d$election_date == last & !d$lumped & !is.na(d$vote_share) & d$vote_share >= 5, ]
  latest <- d[d$country == cc & d$election_date == max(d$election_date[d$country == cc]) & !d$lumped, ]
  miss <- old[!(party_key(old) %in% party_key(latest)), ]
  if (nrow(miss) > 0) gone <- c(gone, paste(cc, miss$party_name_short))
}
check(all(gone %in% paste(eom$country, eom$party)),
      paste0("parties with 5 percent or more in the last ParlGov election with no row in the latest election are in ended_or_merged.csv: ",
             paste(setdiff(gone, paste(eom$country, eom$party)), collapse = "; ")))
check(all(paste(eom$country, eom$party) %in% paste(d$country, d$party_name_short)),
      "every party in ended_or_merged.csv is in the data")

csv_path <- "data-raw/parlgov_elections.csv"
rda_path <- "data/parlgov_elections.rda"
readr::write_excel_csv(parlgov_elections, csv_path, na = "", eol = "\n")
save(parlgov_elections, file = rda_path, version = 2, compress = "xz")
cat(sprintf("Wrote %s (%d rows) and %s (%d bytes)\n", csv_path, nrow(parlgov_elections),
            rda_path, file.size(rda_path)))
cat(sprintf("%d countries, %d elections (%d of them newer than ParlGov), %d rows with a Party Facts ID (%d lumped rows), last election %s\n",
            length(unique(d$country)), length(unique(key)), length(unique(key[!is_pg])),
            sum(!is.na(d$partyfacts_id)), sum(d$lumped), max(d$election_date)))
cat("party_table countries ParlGov does not cover:", length(setdiff(unique(pt$country), d$country)), "\n")
