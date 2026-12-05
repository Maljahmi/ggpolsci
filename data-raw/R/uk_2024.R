# Shared by data-raw/elections_example.R and data-raw/districts_votes.R:
# read the House of Commons Library's 2024 results and give each candidate a
# party code. Parties with a code are the ones that have a row in
# elections_example; the code is the `party` value used there.

uk_src <- "data-raw/sources/2026-11-05/gbr2024_candidacies.csv"
uk_src_url <- "https://electionresults.parliament.uk/general-elections/6/candidacies.csv"
uk_src_md5 <- "12b02bff9aa83251a39c7283d9a986c6"   # as in data-raw/sources/MANIFEST.csv
uk_valid_votes <- 28809340                          # total valid votes, 2024

# The source's main-party abbreviation -> the code used in elections_example.
# "Green" is three parties (England and Wales, Scotland, Northern Ireland),
# so Greens are coded by party name instead (see uk_party_code()).
uk_abbr_codes <- c(APNI = "All", Con = "Con", DUP = "DUP", Lab = "Lab", LD = "LD",
                   PC = "Plaid", RUK = "Reform", SDLP = "SDLP", SDP = "SDP",
                   SF = "SF", SNP = "SNP", TUV = "TUV", UUP = "UUP", WPB = "WPB")
uk_green_codes <- c("Green Party" = "GP", "Scottish Green Party" = "SGP")

# Read the candidacies and check them. Adds `party_code` (NA for a party that
# has no code), `party_name` (the party's name; "Independent" and "Speaker"
# for those candidates) and `is_winner`.
read_uk_candidacies <- function(path = uk_src) {
  stopifnot(file.exists(path))
  if (!identical(unname(tools::md5sum(path)), uk_src_md5)) {
    stop(path, " is not the pinned file (md5 differs from ", uk_src_md5, ").", call. = FALSE)
  }
  x <- utils::read.csv(path, check.names = FALSE, na.strings = "",
                       stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  stopifnot(all(x[["Election is by-election"]] == "false"),
            all(x[["General election is notional"]] == "false"),
            all(x[["Total valid votes in general election"]] == uk_valid_votes))
  speaker <- x[["Candidate is standing as Commons Speaker"]] == "true"
  indep <- x[["Candidate is standing as independent"]] == "true"
  abbr <- x[["Main party abbreviation"]]
  stopifnot(identical(is.na(abbr), speaker | indep))
  name <- x[["Main party name"]]
  code <- unname(uk_abbr_codes[abbr])
  green <- !is.na(abbr) & abbr == "Green"
  code[green] <- unname(uk_green_codes[name[green]])
  code[indep] <- "Independent"
  code[speaker] <- "Speaker"
  name[indep] <- "Independent"
  name[speaker] <- "Speaker"
  x$party_code <- code
  x$party_name <- name
  x$is_winner <- x[["Candidate result position"]] == 1
  x
}
