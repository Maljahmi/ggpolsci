# Builds `districts_votes`: the votes of every candidate in each of the 650 UK
# constituencies at the general election of 2024-07-04 (one row per candidate).
# Run from the package root (after data-raw/elections_example.R and
# 03_freeze.R, because the party codes come from elections_example):
#   Rscript data-raw/districts_votes.R
# Reads data-raw/sources/2026-11-05/gbr2024_candidacies.csv (md5 checked) and
# data/elections_example.rda and data/districts_example.rda.
# Writes data-raw/districts_votes.csv and data/districts_votes.rda.
# Stops, and writes nothing, if a check fails.
# Needs: readr.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
if (!requireNamespace("readr", quietly = TRUE)) stop("Install the package 'readr'.")
source("data-raw/R/uk_2024.R")

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("districts_votes: check failed: ", what, call. = FALSE)
  invisible(TRUE)
}

x <- read_uk_candidacies()
e <- new.env()
load("data/elections_example.rda", envir = e)
load("data/districts_example.rda", envir = e)
uk <- e$elections_example[e$elections_example$country == "GBR" & !e$elections_example$lumped, ]

# Party codes of elections_example; any other party keeps its name in the file.
party <- ifelse(!is.na(x$party_code) & x$party_code %in% uk$party, x$party_code, x$party_name)
region <- x[["English region name"]]
nation <- x[["Country name"]]
region[nation != "England"] <- nation[nation != "England"]
valid <- x[["Election valid vote count"]]
votes <- x[["Candidate vote count"]]

districts_votes <- data.frame(
  ons_code = x[["Constituency geographic code"]],
  constituency = x[["Constituency name"]],
  region = region,
  nation = nation,
  party = party,
  votes = as.integer(votes),
  share = round(100 * votes / valid, 1),
  stringsAsFactors = FALSE
)
pos <- x[["Candidate result position"]]
districts_votes <- districts_votes[order(districts_votes$constituency, pos, method = "radix"), ]
winner <- party[order(x[["Constituency name"]], pos, method = "radix")]
is_first <- pos[order(x[["Constituency name"]], pos, method = "radix")] == 1
rownames(districts_votes) <- NULL

to_utf8 <- function(x) {
  x <- enc2utf8(x)
  hi <- !is.na(x) & grepl("[^\x01-\x7F]", x, perl = TRUE, useBytes = TRUE)
  Encoding(x[hi]) <- "UTF-8"
  x
}
for (v in names(districts_votes)) {
  if (is.character(districts_votes[[v]])) districts_votes[[v]] <- to_utf8(districts_votes[[v]])
}

# Checks
d <- districts_votes
check(length(unique(d$ons_code)) == 650, "650 seats")
check(sum(d$votes) == uk_valid_votes, "votes add up to 28,809,340")
check(!anyNA(d), "no missing value")
check(all(d$votes >= 0), "votes are 0 or more")
w <- d[is_first, ]
check(nrow(w) == 650 && !anyDuplicated(w$ons_code), "one winner per seat")
dw <- e$districts_example
check(identical(w$party[order(w$ons_code)], dw$winner[order(dw$ons_code)]),
      "seat winners equal districts_example$winner")
# the votes of each seat add up to its valid votes
seat_sum <- tapply(d$votes, d$ons_code, sum)
seat_valid <- tapply(valid, x[["Constituency geographic code"]], function(v) v[1])
check(identical(as.numeric(seat_sum[names(seat_valid)]), as.numeric(seat_valid)),
      "votes of each seat add up to the seat's valid votes")
check(all(abs(tapply(d$share, d$ons_code, sum) - 100) < 0.5), "shares of each seat add up to about 100")
check(identical(as.vector(table(w$party)[uk$party[uk$seats > 0]]), uk$seats[uk$seats > 0]),
      "seats per party equal elections_example")

csv_path <- "data-raw/districts_votes.csv"
rda_path <- "data/districts_votes.rda"
readr::write_excel_csv(districts_votes, csv_path, na = "", eol = "\n")
save(districts_votes, file = rda_path, version = 2, compress = "xz")
cat(sprintf("Wrote %s (%d rows) and %s (%d bytes)\n", csv_path, nrow(districts_votes),
            rda_path, file.size(rda_path)))
