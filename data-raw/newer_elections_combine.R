# Combines the six hand-entered batches of elections after ParlGov's last one
# into data-raw/newer_elections.csv (the rows), data-raw/newer_elections_map.csv
# (which recent_elections.csv party each row is checked against) and
# inst/extdata/election_sources.csv (the official sources and their licences).
# data-raw/ended_or_merged.csv (written at the end, reasons by hand). Run once
# from the package root:
#   Rscript data-raw/newer_elections_combine.R
# The build decisions and the results of the source check are applied here, in
# the open, and nowhere else.
# The per-batch input files (batch-N.csv, map-batch-N.csv, manifest-batch-N.csv)
# are not part of the repository. The package build does not need them:
# data-raw/parlgov_elections.R reads data-raw/newer_elections.csv.
# Set batch_dir to the folder that holds them before running this script.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
batch_dir <- NA_character_
if (is.na(batch_dir) || !dir.exists(batch_dir)) {
  stop("Set `batch_dir` to the folder with the batch files (they are not in the repository).")
}
src_dir <- batch_dir
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, colClasses = "character",
                                  na.strings = "", encoding = "UTF-8")

# the rows -------------------------------------------------------------------
b <- do.call(rbind, lapply(1:6, function(i) rd(file.path(src_dir, sprintf("batch-%d.csv", i)))))
b$entered_on <- "2026-12-05"
b$lumped <- b$lumped == "TRUE"
num <- function(x) as.numeric(x)

setv <- function(b, i, ...) {
  v <- list(...)
  for (k in names(v)) b[[k]][i] <- v[[k]]
  b
}
find <- function(b, cc, dd, nm) {
  i <- which(b$country == cc & b$election_date == dd & b$party_name_short == nm)
  stopifnot(length(i) == 1L)
  i
}

# AUS 2025: Family First (founded 2024) is a new party, no IDs
b <- setv(b, find(b, "AUS", "2025-05-03", "FFP"), party_id_parlgov = NA, partyfacts_id = NA,
          note = "Family First Party Australia, founded 2024; new party, no IDs")

# POL 2023: Third Way is coded as ParlGov coded the PSL-Kukiz list in 2019: the
# list vote on the PSL row with PSL's seats, and Poland 2050 on its own row
# with its seats and no vote. The official source gives only the list total
# (65); the split is 32 PSL and 33 Poland 2050.
i <- find(b, "POL", "2023-10-15", "TD")
b <- setv(b, i, party_id_parlgov = "664", party_name_short = "PSL",
          party_name_english = "Polish People's Party", partyfacts_id = "602", seats = "32",
          note = "joint list Third Way (PSL and Polska 2050); list vote on PSL as ParlGov coded PSL-KP in 2019; seat split PSL 32, Polska 2050 33 (list total 65)")
pl <- b[i, ]
pl$party_name_short <- "PL2050"; pl$party_name_english <- "Poland 2050"
pl$party_id_parlgov <- NA; pl$partyfacts_id <- NA; pl$vote_share <- NA; pl$seats <- "33"
pl$note <- "joint list Third Way; list vote counted on the PSL row; new party, no IDs"
b <- rbind(b[seq_len(i), ], pl, b[-seq_len(i), ])

# ISR 2026: Together is the joint list of Bennett 2026 and Yesh Atid (the source check)
b <- setv(b, find(b, "ISR", "2026-10-27", "Together"),
          note = "joint list of Bennett 2026 and Yesh Atid (Bennett first); new line, no IDs")

# LUX 2023: official shares of total votes (ParlGov rows to 2018 sum to about 93 percent)

b$vote_share <- num(b$vote_share); b$seats <- as.integer(b$seats)
b$seats_total <- as.integer(b$seats_total)
b$party_id_parlgov <- as.integer(b$party_id_parlgov)
b$partyfacts_id <- as.integer(b$partyfacts_id)
b$election_date <- as.Date(b$election_date)
b <- b[, c("country", "election_date", "election_type", "party_id_parlgov", "party_name_short",
           "party_name_english", "partyfacts_id", "vote_share", "seats", "seats_total", "lumped",
           "source_name", "source_url", "entered_on", "note")]

# the seat map ---------------------------------------------------------------
m <- do.call(rbind, lapply(1:6, function(i) rd(file.path(src_dir, sprintf("map-batch-%d.csv", i)))))
m <- m[!(m$country == "POL" & m$party_name_short == "TD"), ]
m <- rbind(m, data.frame(country = "POL", election_date = "2023-10-15",
                         party_name_short = c("PSL", "PL2050"), recent_party = "TD"))
utils::write.csv(m, "data-raw/newer_elections_map.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")
cat(sprintf("newer_elections.csv: %d rows, %d elections; map: %d rows\n", nrow(b),
            nrow(unique(b[c("country", "election_date")])), nrow(m)))

# the sources ------------------------------------------------------------------
mf <- do.call(rbind, lapply(1:6, function(i) rd(file.path(src_dir, sprintf("manifest-batch-%d.csv", i)))))
body <- c(
  "Australian Electoral Commission" = "Australian Electoral Commission",
  "Bundesamt fuer Statistik" = "Swiss Federal Statistical Office (BFS)",
  "Bundesministerium fuer Inneres" = "Austrian Federal Ministry of the Interior",
  "Central Election Commission (cvk.lv)" = "Central Election Commission of Latvia",
  "Central Elections Committee" = "Central Elections Committee of Israel",
  "Central Electoral Bureau (BEC)" = "Central Electoral Bureau of Romania",
  "CIK (Bulgarian" = "Central Election Commission of Bulgaria",
  "CNE official map" = "National Elections Commission of Portugal",
  "Czech Statistical Office" = "Czech Statistical Office",
  "Danmarks Statistik via" = "Statistics Denmark",
  "Rigsombudsmanden i Groenland" = "Rigsombudsmanden (Greenland and the Faroe Islands)",
  "Department of Housing" = "Irish Department of Housing, Local Government and Heritage",
  "Die Bundeswahlleiterin" = "Die Bundeswahlleiterin (Germany)",
  "Elections Canada" = "Elections Canada",
  "Elections.lu" = "Government of Luxembourg (elections.public.lu)",
  "Electoral Commission (NZ)" = "Electoral Commission of New Zealand",
  "Electoral Commission of Malta" = "Electoral Commission of Malta",
  "Federal Public Service Interior" = "Federal Public Service Interior (Belgium)",
  "Junta Electoral Central" = "Junta Electoral Central (Spain)",
  "Kiesraad" = "Kiesraad (Netherlands)",
  "Landskjorstjorn" = "Landskjorstjorn (Iceland)",
  "Ministry of Internal Affairs and Communications" = "Ministry of Internal Affairs and Communications (Japan)",
  "Ministry of the Interior via data.gouv.fr" = "Ministry of the Interior (France)",
  "Ministry of the Interior, Cyprus" = "Ministry of the Interior (Cyprus)",
  "National Election Office" = "National Election Office (Hungary)",
  "National Electoral Commission (DVK)" = "National Electoral Commission of Slovenia",
  "Seimas Chancellery" = "Seimas Chancellery (Lithuania)",
  "State Election Commission (DIP)" = "State Election Commission of Croatia",
  "State Electoral Commission (PKW)" = "State Electoral Commission of Poland",
  "Statistical Office of the Slovak" = "Statistical Office of the Slovak Republic",
  "UK Parliament" = "UK Parliament (House of Commons Library)",
  "Valgdirektoratet" = "Valgdirektoratet (Norway)",
  "Valmyndigheten" = "Valmyndigheten (Sweden)")
short_body <- function(x) {
  out <- rep(NA_character_, length(x))
  for (k in names(body)) out[is.na(out) & startsWith(x, k)] <- body[[k]]
  out
}
b$source <- short_body(b$source_name)
stopifnot(!anyNA(b$source))
utils::write.csv(b, "data-raw/newer_elections.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")

# a manifest file belongs to an election when its prefix (country and year, and
# for Bulgaria the month) names it; files of earlier elections were only used
# to calibrate the coding and are left out
els <- unique(b[c("country", "election_date")])
els$prefix <- paste0(tolower(els$country), format(els$election_date, "%Y"))
els$prefix[els$country == "BGR" & format(els$election_date, "%m") == "06"] <- "bgr2024_jun"
els$prefix[els$country == "BGR" & format(els$election_date, "%m") == "10"] <- "bgr2024_oct"
mf$prefix <- sub("^([a-z]{3}[0-9]{4}(_jun|_oct)?)_.*$", "\\1", mf$file)
mf$prefix[startsWith(mf$file, "dnk2022_2026")] <- "dnk2026"
mf$prefix[mf$prefix == "bgr2024"] <- NA
use <- merge(els, mf, by = "prefix")
# the original (not amended) Bulgarian October file is not the source
use <- use[!grepl("_original", use$file), ]
use$licence_clean <- sub(" \\(as (linked on the site|stated on data.gov.ie)\\)$", "", use$licence)
use$licence_clean[grepl("^terms not stated", use$licence_clean)] <- "no licence stated; facts only"
use$licence_clean[grepl("^Seimas Chancellery footer", use$licence_clean)] <-
  "no licence stated; the Seimas Chancellery asks that its source be named and permission asked for reproduction; facts only"
use$licence_clean[grepl("^opendata.swiss", use$licence_clean)] <- "opendata.swiss terms of use: free use, source attribution required"
use$licence_clean[grepl("^Creative Commons Attribution Share-Alike", use$licence_clean)] <- "Creative Commons Attribution Share-Alike 4.0"
use$licence_clean[grepl("^Licence Ouverte", use$licence_clean)] <- "Licence Ouverte / Open Licence version 2.0 (Etalab)"
use <- use[order(use$country, use$election_date, use$file), ]
use$source_name <- b$source[match(paste(use$country, use$election_date), paste(b$country, b$election_date))]
use$attribution <- paste0("Source: ", use$source_name, ".")
use$attribution[use$country == "GBR"] <- "Contains Parliamentary information licensed under the Open Parliament Licence v3.0."
use$attribution[use$country == "DEU" & grepl("Datenlizenz", use$licence)] <- "Datenlizenz Deutschland - Namensnennung - Version 2.0: Die Bundeswahlleiterin, Wiesbaden 2025."
use$attribution[use$country == "NLD"] <- "Source: Kiesraad (CC0 1.0)."
use$attribution[use$country == "IRL" & grepl("Creative", use$licence)] <- "Source: Irish Department of Housing, Local Government and Heritage (CC BY-SA 4.0)."
use$attribution[use$country == "FRA" & grepl("Licence Ouverte", use$licence)] <- "Source: Ministry of the Interior via data.gouv.fr (Licence Ouverte 2.0)."
use$attribution[use$country == "CHE"] <- "Source: Swiss Federal Statistical Office (BFS), opendata.swiss."
sources <- data.frame(country = use$country, election_date = use$election_date,
                      source_name = use$source_name, url = use$url, licence = use$licence_clean,
                      attribution = use$attribution, stringsAsFactors = FALSE)
sources <- sources[!duplicated(sources[c("country", "election_date", "url")]), ]
stopifnot(all(paste(els$country, els$election_date) %in% paste(sources$country, sources$election_date)))
# the Faroese and Greenlandic tables are from the Rigsombudsmanden, as the
# `source` of those rows says; the Maltese and Cypriot seat counts are from
# press and secondary reports
fg <- sources$country == "DNK" & grepl("Resultater%20fra%20(F%C3%A6r|Gr%C3%B8)", sources$url)
sources$source_name[fg] <- "Rigsombudsmanden (Greenland and the Faroe Islands)"
sources$attribution[fg] <- "Source: Rigsombudsmanden (Greenland and the Faroe Islands)."
press <- data.frame(country = c("CYP", "MLT"), election_date = as.Date(c("2026-05-24", "2026-05-30")),
                    source_name = "Press and secondary reports (seat counts)", url = NA_character_,
                    licence = "not an official source; facts only",
                    attribution = "Seat counts: press and secondary reports.", stringsAsFactors = FALSE)
sources <- rbind(sources, press)
sources <- sources[order(sources$country, sources$election_date), ]
dir.create("inst/extdata", showWarnings = FALSE)
utils::write.csv(sources, "inst/extdata/election_sources.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")
cat(sprintf("election_sources.csv: %d rows\n", nrow(sources)))

# parties that ended or merged ----------------------------------------------------
# every party with 5 percent or more in the last ParlGov election of its country
# that has no row (by Party Facts ID, else ParlGov ID, else name) in the latest
# newer election; the build script stops if one is missing from this file.
# last_election is the party's last election with a row in the data.
ended <- data.frame(
  country = c("CHE", "CHE", "NLD", "NLD", "SVK", "SVK", "ESP", "ISR", "ISR", "JPN", "JPN"),
  party = c("KK/CVP", "BDP", "PvdA", "GL", "LsNS", "ZAL", "Cs", "YA", "KL", "CDP", "K"),
  last_election = c("2019-10-20", "2019-10-20", "2021-03-17", "2021-03-17", "2020-02-29",
                    "2020-02-29", "2019-11-10", "2022-11-01", "2022-11-01", "2024-10-27", "2024-10-27"),
  reason = c(
    "merged with the BDP in 2021 into The Centre (Die Mitte), which has its own Party Facts ID (9024) and continues the ParlGov line 531",
    "merged into The Centre (Die Mitte) in 2021",
    "ran with GroenLinks as the joint list GL-PvdA from 2023; the two parties merged in 2026",
    "ran with the PvdA as the joint list GL-PvdA from 2023; the two parties merged in 2026",
    "won 0.84 percent and no seat in 2023; counted in the etc row",
    "did not run under its own name in 2023; its candidates ran on the OLaNO list",
    "did not stand in 2023",
    "ran inside the joint list Together (Bennett 2026 and Yesh Atid) in 2026",
    "did not pass the threshold in 2026; its votes (under 1 percent) are in the etc row",
    "formed the Centrist Reform Alliance (CRA) with Komeito in 2026; the new line has no Party Facts ID",
    "formed the Centrist Reform Alliance (CRA) with the CDP in 2026; the new line has no Party Facts ID"),
  stringsAsFactors = FALSE)
utils::write.csv(ended, "data-raw/ended_or_merged.csv", row.names = FALSE, na = "", fileEncoding = "UTF-8")
cat(sprintf("ended_or_merged.csv: %d rows\n", nrow(ended)))
