# Builds `districts_example`: the winner, the runner-up and the winning margin
# of each of the 650 UK constituencies at the general election of 2024-07-04.
# Run from the package root:
#   Rscript data-raw/districts_example.R
# Reads data-raw/sources/2026-11-05/gbr2024_candidacies.csv (the House of
# Commons Library's results, read 2026-11-05) and data/elections_example.rda.
# Writes data-raw/districts_example.csv and data/districts_example.rda.
# Stops, and writes nothing, if a check fails.
# Needs: readr.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
if (!requireNamespace("readr", quietly = TRUE)) stop("Install the package 'readr'.")

src <- "data-raw/sources/2026-11-05/gbr2024_candidacies.csv"
src_url <- "https://electionresults.parliament.uk/general-elections/6/candidacies.csv"
src_md5 <- "12b02bff9aa83251a39c7283d9a986c6"   # as in data-raw/sources/MANIFEST.csv

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("districts_example: check failed: ", what, call. = FALSE)
  invisible(TRUE)
}

check(file.exists(src), paste("cannot find", src))
check(unname(tools::md5sum(src)) == src_md5, paste("md5 of", src, "is not", src_md5))

x <- utils::read.csv(src, check.names = FALSE, na.strings = "",
                     stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
check(all(x[["Election is by-election"]] == "false"), "a by-election row")
check(all(x[["General election is notional"]] == "false"), "a notional election")

# The first two candidates of each seat
pos <- x[["Candidate result position"]]
top <- x[pos %in% c(1, 2), ]
top <- top[order(top[["Constituency geographic code"]],
                 top[["Candidate result position"]], method = "radix"), ]
first <- top[top[["Candidate result position"]] == 1, ]
second <- top[top[["Candidate result position"]] == 2, ]
check(identical(first[["Constituency geographic code"]],
                second[["Constituency geographic code"]]),
      "every seat has exactly one first and one second candidate")

# Party codes. Parties in elections_example get the code used there; other
# parties keep the source's main-party abbreviation. Independents are
# "Independent" and the Speaker is "Speaker", as in elections_example.
to_example_code <- c(APNI = "All", Con = "Con", DUP = "DUP", Green = "GP",
                     Lab = "Lab", LD = "LD", PC = "Plaid", RUK = "Reform",
                     SDLP = "SDLP", SF = "SF", SNP = "SNP", TUV = "TUV",
                     UUP = "UUP")
party_code <- function(d) {
  abbr <- d[["Main party abbreviation"]]
  speaker <- d[["Candidate is standing as Commons Speaker"]] == "true"
  indep <- d[["Candidate is standing as independent"]] == "true"
  check(all(is.na(abbr) == (speaker | indep)),
        "a candidate with no party who is neither independent nor the Speaker")
  out <- ifelse(abbr %in% names(to_example_code), to_example_code[abbr], abbr)
  # "Green" is three parties; districts_votes codes them by name, so do the
  # same here: GP (England and Wales), SGP (Scotland), and the Northern Ireland
  # party under its name
  green <- !is.na(abbr) & abbr == "Green"
  gname <- d[["Main party name"]]
  check(all(gname[green] %in% c("Green Party", "Scottish Green Party",
                                "Green Party Northern Ireland")),
        "the names of the Green parties")
  out[green & gname == "Scottish Green Party"] <- "SGP"
  out[green & gname == "Green Party Northern Ireland"] <- "Green Party Northern Ireland"
  out[indep] <- "Independent"
  out[speaker] <- "Speaker"
  unname(out)
}

valid <- first[["Election valid vote count"]]
check(identical(valid, second[["Election valid vote count"]]), "valid votes differ within a seat")
v1 <- first[["Candidate vote count"]]
v2 <- second[["Candidate vote count"]]
nation <- first[["Country name"]]
region <- first[["English region name"]]
region[nation != "England"] <- nation[nation != "England"]

districts_example <- data.frame(
  country = "GBR",
  election_date = as.Date("2024-07-04"),
  nation = nation,
  region = region,
  constituency = first[["Constituency name"]],
  ons_code = first[["Constituency geographic code"]],
  winner = party_code(first),
  runner_up = party_code(second),
  winner_share = round(100 * v1 / valid, 2),
  runner_up_share = round(100 * v2 / valid, 2),
  # from the votes, not from the rounded shares; two decimals, so that no
  # seat changes bin (see the check below)
  margin = round(100 * (v1 - v2) / valid, 2),
  source_url = src_url,
  license = "Open Parliament Licence v3.0",
  stringsAsFactors = FALSE
)
sort_order <- order(districts_example$constituency, method = "radix")
districts_example <- districts_example[sort_order, ]
rownames(districts_example) <- NULL
# the unrounded margin, in the same order
raw_margin <- (100 * (v1 - v2) / valid)[sort_order]

# Mark every string as UTF-8 (as data-raw/R/freeze.R does), so the saved data
# does not depend on this computer's encoding
to_utf8 <- function(x) {
  x <- enc2utf8(x)
  hi <- !is.na(x) & grepl("[^\\x01-\\x7F]", x, perl = TRUE, useBytes = TRUE)
  Encoding(x[hi]) <- "UTF-8"
  x
}
for (v in names(districts_example)) {
  if (is.character(districts_example[[v]])) districts_example[[v]] <- to_utf8(districts_example[[v]])
}

# Checks
d <- districts_example
check(nrow(d) == 650, "650 rows")
check(anyDuplicated(d$ons_code) == 0 && length(unique(d$ons_code)) == 650, "650 unique ons_code")
check(all(d$margin >= 0), "margin >= 0")
check(!anyNA(d$winner) && !anyNA(d$runner_up) && !anyNA(d$margin),
      "no NA in winner, runner_up or margin")
check(all(d$nation %in% c("England", "Scotland", "Wales", "Northern Ireland")), "nation names")
check(!anyNA(d$region), "no NA in region")
e <- new.env()
load("data/elections_example.rda", envir = e)
uk <- e$elections_example[e$elections_example$country == "GBR" & e$elections_example$seats > 0, ]
won <- table(d$winner)
check(setequal(names(won), uk$party) &&
        all(as.vector(won[uk$party]) == uk$seats),
      "table(winner) equals elections_example's GBR seats")
# the shares agree with the source's own vote shares
check(max(abs(d$winner_share - 100 * first[["Candidate vote share"]][
  match(d$ons_code, first[["Constituency geographic code"]])])) <= 0.01,
  "winner shares agree with the source")
# rounding moves no seat across a bin edge: at the default breaks of
# party_margin() (5 and 10) and at every whole number of points from 1 to 20
for (b in sort(unique(c(5, 10, 1:20)))) {
  check(identical(raw_margin < b, d$margin < b),
        paste("rounding moves no seat across a break at", b, "points"))
}

csv_path <- "data-raw/districts_example.csv"
rda_path <- "data/districts_example.rda"
readr::write_excel_csv(districts_example, csv_path, na = "", eol = "\n")
save(districts_example, file = rda_path, version = 2, compress = "xz")
cat(sprintf("Wrote %s (%d rows) and %s (%d bytes)\n", csv_path, nrow(districts_example),
            rda_path, file.size(rda_path)))
