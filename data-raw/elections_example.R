# Builds data-raw/elections_example.csv, the source of `elections_example`.
# Run from the package root, then freeze:
#   Rscript data-raw/elections_example.R
#   Rscript data-raw/03_freeze.R
# Inputs (all local and pinned; nothing is downloaded):
#   UK 2024:  sources/2026-11-05/gbr2024_candidacies.csv (House of Commons
#             Library; md5 checked against MANIFEST.csv)
#   DE 2025:  sources/2026-11-05/btw25_kerg2.csv (second votes at Bund level,
#             2021 counts in VorpAnzahl) and btw25_ergebnisse_en.html (seats)
#   Previous seats: the ParlGov 2024 Release, read with read_parlgov()
#             (md5 checked): the UK 2019 and the German 2021 elections.
#   Party Facts IDs and ParlGov IDs: data/party_table.rda (NA when the party
#             is not in the table).
# Rows: every party with at least 0.1% of the valid votes (seats may be 0),
# every row the old file already had, and one "Others" row (lumped = TRUE).
# Rows that were in the old file keep their checked_on and checked_by; new
# rows get checked_by "build" and today's date. Stops, and writes nothing, if
# a check fails.
# Needs: readr.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
for (p in c("readr")) if (!requireNamespace(p, quietly = TRUE)) stop("Install the package '", p, "'.")
source("data-raw/R/universe.R")
source("data-raw/R/uk_2024.R")

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("elections_example: check failed: ", what, call. = FALSE)
  invisible(TRUE)
}
to_int <- function(x) as.integer(round(as.numeric(x)))
csv_path <- "data-raw/elections_example.csv"
cutoff <- 0.1   # percent of the valid votes

old <- read_chr(csv_path)
old$election_date <- as.character(old$election_date)
e <- new.env(); load("data/party_table.rda", envir = e)
pt <- e$party_table
pt_get <- function(country, code, col) {
  i <- match(paste(country, code), paste(pt$country, pt$name_short))
  pt[[col]][i]
}
parlgov <- read_parlgov("election")
parlgov <- parlgov[parlgov$election_type == "parliament", ]

# The ParlGov listing of one election: party_id, short name, seats, vote share.
parlgov_election <- function(country, date, seats_total) {
  d <- parlgov[parlgov$country_name_short == country & parlgov$election_date == date, ]
  check(nrow(d) > 0, paste("ParlGov has no", country, date))
  check(length(unique(d$seats_total)) == 1 && as.integer(d$seats_total[1]) == seats_total,
        paste("ParlGov seats_total for", country, date))
  check(sum(as.integer(d$seats)) == seats_total,
        paste("ParlGov seats add up to the total for", country, date))
  data.frame(party_id = as.integer(d$party_id), short = d$party_name_short,
             seats = as.integer(d$seats), vote_share = as.numeric(d$vote_share),
             stringsAsFactors = FALSE)
}

# Put the pieces together for one country. `p` has one row per listed party:
# party, votes, seats, seats_prev, votes_prev, vote_share_prev; `n_seats` is the size of the
# parliament, `valid`/`valid_prev` the valid votes (valid_prev may be NA).
finish <- function(p, country, date, valid, n_seats, basis, source_url, license,
                   others_seats_prev, others_votes_prev) {
  oth <- data.frame(party = "Others", votes = valid - sum(p$votes),
                    seats = n_seats - sum(p$seats),
                    seats_prev = others_seats_prev, votes_prev = others_votes_prev,
                    vote_share_prev = NA_real_, stringsAsFactors = FALSE)
  check(oth$votes >= 0 && oth$seats >= 0, paste(country, "Others row is not negative"))
  p <- p[order(-p$seats, -p$votes, p$party), ]
  p <- rbind(p, oth)
  data.frame(country = country, election_date = date, party = p$party,
             partyfacts_id = ifelse(p$party == "Others", NA_integer_,
                                    as.integer(pt_get(country, p$party, "partyfacts_id"))),
             votes = p$votes, vote_share = round(100 * p$votes / valid, 1),
             seats = p$seats, valid_votes = valid, seats_prev = p$seats_prev,
             votes_prev = p$votes_prev, vote_share_prev = p$vote_share_prev,
             basis_prev = basis,
             lumped = p$party == "Others", source_url = source_url, license = license,
             stringsAsFactors = FALSE)
}

# --- United Kingdom, 2024-07-04 ---------------------------------------------
x <- read_uk_candidacies()
uk_n <- length(unique(x[["Constituency geographic code"]]))
check(uk_n == 650, "650 UK constituencies")
check(sum(x[["Candidate vote count"]]) == uk_valid_votes,
      "UK candidate votes add up to the valid votes in the file")
keep_uk <- setdiff(old$party[old$country == "GBR"], "Others")
uk <- aggregate(cbind(votes = x[["Candidate vote count"]],
                      seats = as.integer(x$is_winner)) ~ party_code, data = x, FUN = sum)
names(uk)[1] <- "party"
uk <- uk[!is.na(uk$party) & (100 * uk$votes / uk_valid_votes >= cutoff | uk$party %in% keep_uk), ]
check(all(keep_uk %in% uk$party), "every old UK row is still a row")
check(all(uk$seats[uk$party %in% c("Independent", "Speaker")] >= 0), "UK seat counts")

# 2019 seats from ParlGov (UK general election 2019-12-12). ParlGov counts the
# Speaker with Labour (corrected below) and has no vote counts, only shares, so
# votes_prev is NA.
pg19 <- parlgov_election("GBR", "2019-12-12", 650)
pg_id <- as.integer(pt_get("GBR", uk$party, "parlgov_id"))
uk$seats_prev <- pg19$seats[match(pg_id, pg19$party_id)]
uk$seats_prev[uk$party == "Independent"] <- NA_integer_
# ParlGov counts the Speaker (Lindsay Hoyle) with Labour: 203 seats. Labour won
# 202 and the Speaker sits as his own row, as in the 2024 rows.
check(uk$seats_prev[uk$party == "Lab"] == 203L, "ParlGov counts the 2019 Speaker with Labour")
uk$seats_prev[uk$party == "Lab"] <- 202L
uk$seats_prev[uk$party == "Speaker"] <- 1L
uk$votes_prev <- NA_integer_
# vote_share_prev: ParlGov's share (percent) for a party it lists; NA for the
# Independent and Speaker rows and for parties it does not list
uk$vote_share_prev <- pg19$vote_share[match(pg_id, pg19$party_id)]
uk$vote_share_prev[uk$party %in% c("Independent", "Speaker")] <- NA_real_
uk_rows <- finish(uk, "GBR", "2024-07-04", uk_valid_votes, 650,
                  "actual (2019 boundaries)",
                  paste0(uk_src_url, " (votes, seats); https://doi.org/10.7910/DVN/2VZ5ZC (seats_prev)"),
                  "Open Parliament Licence v3.0; CC0 1.0 (seats_prev)",
                  others_seats_prev = NA_integer_, others_votes_prev = NA_integer_)

# --- Germany, 2025-02-23 ----------------------------------------------------
de_src <- "data-raw/sources/2026-11-05/btw25_kerg2.csv"
de_html <- "data-raw/sources/2026-11-05/btw25_ergebnisse_en.html"
de_md5 <- c("dbbadd8ed8bdce42211845d3ecc6f314", "f11c313839c0e283db16ed6827e84d45")
check(all(unname(tools::md5sum(c(de_src, de_html))) == de_md5), "md5 of the German files")
de_url <- "https://www.bundeswahlleiterin.de/dam/jcr/f49a47a1-735b-4e9b-b4e1-4c73cad2292e/btw25_kerg2.csv"
de_url_seats <- "https://www.bundeswahlleiterin.de/en/bundestagswahlen/2025/ergebnisse.html"

k <- utils::read.csv2(de_src, skip = 9, fileEncoding = "UTF-8-BOM", colClasses = "character",
                      check.names = FALSE)
b <- k[k$Gebietsart == "Bund" & k$Stimme == "2", ]
b$Gruppenname <- enc2utf8(b$Gruppenname)
valid_de <- to_int(b$Anzahl[b$Gruppenname == enc2utf8("Gültige")])
valid_de_prev <- to_int(b$VorpAnzahl[b$Gruppenname == enc2utf8("Gültige")])
check(valid_de == 49649512, "German valid second votes are 49,649,512")
pp <- b[b$Gruppenart == "Partei", ]
pp$votes <- to_int(pp$Anzahl)
pp$votes_prev <- to_int(pp$VorpAnzahl)
check(sum(pp$votes) == valid_de, "German party votes add up to the valid second votes")
uebrige <- to_int(b$VorpAnzahl[b$Gruppenart == "System-Gruppe" & b$Gruppenname == enc2utf8("Übrige")])
check(sum(pp$votes_prev, na.rm = TRUE) + uebrige == valid_de_prev,
      "German 2021 party votes and the 'others' line add up to the 2021 valid votes")

de_codes <- c(SPD = "SPD", CDU = "CDU", "GRÜNE" = "B90/Gr", FDP = "FDP", AfD = "AfD",
              CSU = "CSU", "Die Linke" = "Linke", "FREIE WÄHLER" = "FW",
              Tierschutzpartei = "Tier", dieBasis = "dieBasis", "Die PARTEI" = "PARTEI",
              Volt = "Volt", "ÖDP" = "ODP", SSW = "SSW", BSW = "BSW",
              "BÜNDNIS DEUTSCHLAND" = "BD")
names(de_codes) <- enc2utf8(names(de_codes))
pp$party <- unname(de_codes[pp$Gruppenname])
keep_de <- setdiff(old$party[old$country == "DEU"], "Others")
pp$listed <- !is.na(pp$party) & (100 * pp$votes / valid_de >= cutoff | pp$party %in% keep_de)
unnamed <- pp$Gruppenname[pp$listed == FALSE & 100 * pp$votes / valid_de >= cutoff]
check(length(unnamed) == 0, "every German party with 0.1% or more has a code")
check(all(keep_de %in% pp$party[pp$listed]), "every old German row is still a row")
de <- pp[pp$listed, c("party", "votes", "votes_prev")]
rownames(de) <- NULL

# seats and the change since 2021, from the results page
h <- paste(readLines(de_html, encoding = "UTF-8", warn = FALSE), collapse = "\n")
m <- regmatches(h, gregexpr("headlineNotBold&quot;:&quot;\\([^)]*\\)&quot;,&quot;text&quot;:&quot;[0-9]+ seats?[^&]*",
                            h))[[1]]
check(length(m) == 7, "seven parties with seats on the results page")
lab <- enc2utf8(sub("^headlineNotBold&quot;:&quot;\\(([^)]*)\\).*$", "\\1", m))
n_seats <- as.integer(sub("^.*&quot;text&quot;:&quot;([0-9]+) seats?.*$", "\\1", m))
dif <- as.integer(sub("^.*Difference on 2021: [^0-9]*([0-9]+) seats?[)].*$", "\\1", m))
dif <- ifelse(grepl("Difference on 2021: -", m), -dif, dif)
check(!anyNA(n_seats) && !anyNA(dif), "seat counts and changes parsed")
html_code <- unname(de_codes[lab])
html_code[lab == "Die Linke"] <- "Linke"
check(!anyNA(html_code), "party labels on the results page are known")
check(sum(n_seats) == 630, "German seats add up to 630")
de$seats <- 0L
de$seats[match(html_code, de$party)] <- n_seats
check(!anyNA(match(html_code, de$party)), "every party with seats is a row")
html_prev <- n_seats - dif

# 2021 seats from ParlGov (Bundestag election 2021-09-26)
pg21 <- parlgov_election("DEU", "2021-09-26", 736)
pg_extra <- c(FW = 41L, PARTEI = 2649L, dieBasis = 2821L, Tier = 301L)
check(all(pg21$short[match(pg_extra, pg21$party_id)] == names(pg_extra)),
      "ParlGov IDs of the extra German parties")
pg_id <- as.integer(pt_get("DEU", de$party, "parlgov_id"))
pg_id[de$party %in% names(pg_extra)] <- pg_extra[de$party[de$party %in% names(pg_extra)]]
listed <- !is.na(pg_id) & pg_id %in% pg21$party_id
de$seats_prev <- ifelse(listed, pg21$seats[match(pg_id, pg21$party_id)], NA_integer_)
# ParlGov's listing adds up to the 736 seats, so a party it does not list that
# stood in 2021 (it has 2021 votes) won 0 seats; a party new in 2025 is NA
de$seats_prev[!listed & !is.na(de$votes_prev)] <- 0L
# vote_share_prev: ParlGov's 2021 share (percent); NA where ParlGov does not
# list the party (it did not stand, or ParlGov has it only in 'others')
de$vote_share_prev <- ifelse(listed, pg21$vote_share[match(pg_id, pg21$party_id)], NA_real_)
check(identical(unname(de$seats_prev[match(html_code, de$party)]), as.integer(html_prev)),
      "ParlGov 2021 seats agree with the 2025 results page (seats minus change)")
check(sum(pg21$seats[pg21$party_id %in% pg_id]) <= 736, "2021 seats")
de_oth_votes_prev <- valid_de_prev - sum(de$votes_prev, na.rm = TRUE)
de_oth_seats_prev <- 736L - sum(de$seats_prev, na.rm = TRUE)
check(de_oth_seats_prev == 0, "no 2021 seats left for the Others row")
de_rows <- finish(de, "DEU", "2025-02-23", valid_de, 630, "actual",
                  paste0(de_url, " (votes); ", de_url_seats,
                         " (seats); https://doi.org/10.7910/DVN/2VZ5ZC (seats_prev)"),
                  "dl-de/by-2-0; CC0 1.0 (seats_prev)",
                  others_seats_prev = 0L, others_votes_prev = to_int(de_oth_votes_prev))

# --- All rows and checks ----------------------------------------------------
out <- rbind(uk_rows, de_rows)
out$election_date <- as.character(out$election_date)
key <- paste(out$country, out$party)
oldkey <- paste(old$country, old$party)
out$checked_on <- format(Sys.Date())
out$checked_by <- "build"
had <- match(key, oldkey)
out$checked_on[!is.na(had)] <- old$checked_on[had[!is.na(had)]]
out$checked_by[!is.na(had)] <- old$checked_by[had[!is.na(had)]]

# the old rows keep their numbers
oi <- match(oldkey, key)
check(!anyNA(oi), "every old row is still in the new table")
chk <- function(v) {
  a <- suppressWarnings(as.numeric(old[[v]])); b <- as.numeric(out[[v]][oi])
  check(identical(is.na(a), is.na(b)) && all(a[!is.na(a)] == b[!is.na(b)]),
        paste("old rows keep their", v))
}
for (v in c("partyfacts_id", "votes", "vote_share", "seats")) chk(v)

for (cc in c("GBR", "DEU")) {
  d <- out[out$country == cc, ]
  total <- c(GBR = uk_valid_votes, DEU = 49649512)[[cc]]
  check(sum(d$votes) == total, paste(cc, "votes add up to", total))
  check(all(d$valid_votes == total), paste(cc, "valid_votes"))
  check(sum(d$seats) == c(GBR = 650, DEU = 630)[[cc]], paste(cc, "seats add up"))
  check(all(abs(d$vote_share - 100 * d$votes / total) <= 0.05 + 1e-9),
        paste(cc, "vote shares are 100 x votes / valid votes, to one decimal"))
  check(sum(d$lumped) == 1 && d$party[d$lumped] == "Others", paste(cc, "one Others row"))
  check(all(d$votes[!d$lumped] / total * 100 >= cutoff | d$party[!d$lumped] %in% keep_uk |
              d$party[!d$lumped] %in% keep_de),
        paste(cc, "every listed party has 0.1% or more (or was already a row)"))
  check(all(d$votes[d$lumped] / total * 100 < max(d$vote_share[!d$lumped])), paste(cc, "Others is small"))
  check(!anyDuplicated(d$party), paste(cc, "party codes are unique"))
}
check(out$seats[out$country == "DEU" & out$lumped] == 0, "Germany: no seats in Others")
check(!anyNA(out$partyfacts_id[!out$party %in% c("Independent", "Speaker", "Others", "TUV", "WPB",
                                              "SGP", "SDP", "FW", "Tier", "dieBasis", "PARTEI",
                                              "Volt", "ODP", "BSW", "BD")]),
      "Party Facts IDs where party_table has the party")
check(all(stats::na.omit(out$partyfacts_id) %in% pt$partyfacts_id), "Party Facts IDs are in party_table")

for (cc in c("GBR", "DEU")) {
  d <- out[out$country == cc, ]
  check(all(is.na(d$vote_share_prev) | (d$vote_share_prev >= 0 & d$vote_share_prev <= 100)),
        paste(cc, "vote_share_prev is between 0 and 100"))
  check(sum(d$vote_share_prev, na.rm = TRUE) <= 100 + 1e-6,
        paste(cc, "vote_share_prev adds up to at most 100"))
  check(all(is.na(d$vote_share_prev[d$lumped])), paste(cc, "no vote_share_prev for Others"))
}
check(all(is.na(out$votes_prev[out$country == "GBR"])), "UK votes_prev stays missing")
check(all(!is.na(out$vote_share_prev[out$party %in% c("Lab", "Con", "LD", "SPD", "CDU", "AfD")])),
      "vote_share_prev for the large parties")

readr::write_excel_csv(out, csv_path, na = "", eol = "\n")
cat(sprintf("Wrote %s: %d rows (GBR %d, DEU %d)\n", csv_path, nrow(out),
            sum(out$country == "GBR"), sum(out$country == "DEU")))
