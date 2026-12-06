# Builds `constituency_winners`: the winner and the runner-up of every seat in
# three elections, one row per seat and election:
#   GBR 2019-12-12, the notional result on the 2024 boundaries (650 seats)
#   CAN 2019-10-21 and CAN 2021-09-20 (338 ridings each, the same boundaries)
# Run from the package root:
#   Rscript data-raw/constituency_winners.R
# Reads the files in data-raw/sources/2026-12-05/ (listed in
# data-raw/sources/MANIFEST.csv):
#   gbr2019n_candidacies.csv  House of Commons Library, notional 2019 result
#                             (Rallings & Thrasher, Denver, Whyte for BBC,
#                             ITV, Sky and PA); Open Parliament Licence v3.0
#   can2019_table_tableau11.csv, can2019_table_tableau12.csv
#   can2021_table_tableau11.csv, can2021_table_tableau12.csv
#                             Elections Canada, official voting results (also
#                             on open.canada.ca); Open Government Licence -
#                             Canada. Table 11 has the valid ballots of each
#                             riding, table 12 each candidate's votes, the
#                             winner first.
# and data/districts_example.rda (to check the UK ids).
# Writes data-raw/constituency_winners.csv and data/constituency_winners.rda.
# Stops, and writes nothing, if a check fails.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
dir_src <- "data-raw/sources/2026-12-05/"

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("constituency_winners: check failed: ", what, call. = FALSE)
  invisible(TRUE)
}
read_src <- function(file, ...) {
  path <- paste0(dir_src, file)
  check(file.exists(path), paste("cannot find", path))
  utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE,
                  fileEncoding = "UTF-8-BOM", ...)
}

# ---- United Kingdom: 2019 notional result on the 2024 boundaries ----------
x <- read_src("gbr2019n_candidacies.csv", na.strings = "")
check(all(x[["General election is notional"]] == "true"), "not a notional election")
check(all(x[["Election is by-election"]] == "false"), "a by-election row")
check(all(x[["General election polling date"]] == "2019-12-12"), "election date")
pos <- x[["Candidate result position"]]
ord <- order(x[["Constituency geographic code"]], pos, method = "radix")
first <- x[ord, ][x[ord, ][["Candidate result position"]] == 1, ]
second <- x[ord, ][x[ord, ][["Candidate result position"]] == 2, ]
check(identical(first[["Constituency geographic code"]],
                second[["Constituency geographic code"]]),
      "every seat has exactly one first and one second candidate")
check(!any(x[["Candidate is notional political party aggregate"]] == "true"),
      "a party aggregate row")

# Codes as in districts_example (data-raw/districts_example.R): the code of
# elections_example for the parties it has, the source's abbreviation for the
# others; "Independent" and "Speaker"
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
check(all(v1 >= v2), "the winner has the most votes")
nation <- first[["Country name"]]
region <- first[["English region name"]]
region[nation != "England"] <- nation[nation != "England"]
s1 <- round(100 * v1 / valid, 2)
s2 <- round(100 * v2 / valid, 2)
gbr <- data.frame(
  country = "GBR",
  election_date = as.Date("2019-12-12"),
  id = first[["Constituency geographic code"]],
  name = first[["Constituency name"]],
  region = region,
  winner = party_code(first),
  winner_share = s1,
  runner_up = party_code(second),
  runner_up_share = s2,
  margin = round(s1 - s2, 2),
  source_url = "https://electionresults.parliament.uk/general-elections/5/candidacies.csv",
  license = "Open Parliament Licence v3.0",
  stringsAsFactors = FALSE
)

# ---- Canada: 2019 and 2021 -------------------------------------------------
can_year <- function(tag, date, dataset_url) {
  t11 <- read_src(paste0(tag, "_table_tableau11.csv"))
  t12 <- read_src(paste0(tag, "_table_tableau12.csv"))
  id11 <- as.character(t11[[3]])
  id12 <- as.character(t12[[3]])
  check(length(id11) == 338 && anyDuplicated(id11) == 0, paste(tag, "table 11: 338 unique ridings"))
  check(setequal(id11, id12), paste(tag, "tables 11 and 12 have the same ridings"))
  # the first row of a riding is the winner, the second the runner-up, as the
  # file lists candidates by votes
  t12$id <- id12
  t12$votes <- t12[[7]]
  t12$rank <- stats::ave(seq_len(nrow(t12)), t12$id, FUN = seq_along)
  ok_order <- tapply(t12$votes, t12$id, function(v) !is.unsorted(rev(v)))
  check(all(ok_order), paste(tag, "candidates are listed from most to fewest votes"))
  w <- t12[t12$rank == 1, ]
  r <- t12[t12$rank == 2, ]
  w <- w[match(sort(id11), w$id), ]
  r <- r[match(sort(id11), r$id), ]
  check(identical(w$id, r$id) && !anyNA(r$id), paste(tag, "a runner-up in every riding"))
  # the candidate's party is the English part of the label that ends the
  # candidate string
  party <- function(s) {
    out <- rep(NA_character_, length(s))
    out[grepl("Liberal/", s, fixed = TRUE)] <- "LP"
    out[grepl("Conservative/", s, fixed = TRUE)] <- "CPC"
    out[grepl("Bloc Qu", s, fixed = TRUE)] <- "BQ"
    out[grepl("NDP-New Democratic Party/", s, fixed = TRUE)] <- "NDP"
    out[grepl("Green Party/", s, fixed = TRUE)] <- "GPC"
    out[grepl("People's Party", s, fixed = TRUE)] <- "PPC"
    out[grepl("Independent/", s, fixed = TRUE)] <- "Ind"
    check(!anyNA(out), paste(tag, "every party label is known"))
    out
  }
  # winner of table 11 ("Surname, Given Party/Parti"): the same party
  check(identical(party(sub("^[^,]*, ", "", t11[[13]][match(w$id, id11)])), party(w[[4]])),
        paste(tag, "table 12's first candidate is table 11's elected candidate"))
  valid <- t11[[7]][match(w$id, id11)]
  check(identical(as.numeric(tapply(t12$votes, t12$id, sum)[w$id]), as.numeric(valid)),
        paste(tag, "candidates' votes add up to the valid ballots"))
  s1 <- round(100 * w$votes / valid, 2)
  s2 <- round(100 * r$votes / valid, 2)
  # the source's own majority (in votes) agrees
  maj <- suppressWarnings(as.numeric(trimws(w[[9]])))
  check(identical(maj, as.numeric(w$votes - r$votes)), paste(tag, "majority agrees with the votes"))
  prov <- sub("/.*$", "", t11[[1]][match(w$id, id11)])
  data.frame(
    country = "CAN",
    election_date = as.Date(date),
    id = w$id,
    name = t11[[2]][match(w$id, id11)],
    region = prov,
    winner = party(w[[4]]),
    winner_share = s1,
    runner_up = party(r[[4]]),
    runner_up_share = s2,
    margin = round(s1 - s2, 2),
    source_url = dataset_url,
    license = "Open Government Licence - Canada",
    stringsAsFactors = FALSE
  )
}
can19 <- can_year("can2019", "2019-10-21",
                  "https://elections.ca/res/rep/off/ovr2019app/51/data_donnees/table_tableau12.csv")
can21 <- can_year("can2021", "2021-09-20",
                  "https://www.elections.ca/res/rep/off/ovr2021app/53/data_donnees/table_tableau12.csv")

constituency_winners <- rbind(gbr, can19, can21)
constituency_winners <- constituency_winners[
  order(constituency_winners$country, constituency_winners$election_date,
        constituency_winners$id, method = "radix"), ]
rownames(constituency_winners) <- NULL

# Mark every string as UTF-8, so the saved data does not depend on this
# computer's encoding
to_utf8 <- function(x) {
  x <- enc2utf8(x)
  hi <- !is.na(x) & grepl("[^\\x01-\\x7F]", x, perl = TRUE, useBytes = TRUE)
  Encoding(x[hi]) <- "UTF-8"
  x
}
for (v in names(constituency_winners)) {
  if (is.character(constituency_winners[[v]])) {
    constituency_winners[[v]] <- to_utf8(constituency_winners[[v]])
  }
}

# ---- Checks ----------------------------------------------------------------
d <- constituency_winners
check(identical(names(d), c("country", "election_date", "id", "name", "region", "winner",
                            "winner_share", "runner_up", "runner_up_share", "margin",
                            "source_url", "license")), "column names and order")
check(inherits(d$election_date, "Date"), "election_date is a Date")
key <- paste(d$country, d$election_date)
check(identical(as.vector(table(key)[c("CAN 2019-10-21", "CAN 2021-09-20", "GBR 2019-12-12")]),
                c(338L, 338L, 650L)), "row counts: CAN 338 per year, GBR 650")
check(nrow(d) == 1326, "1326 rows")
check(anyDuplicated(paste(key, d$id)) == 0, "ids are unique within country and year")
check(!anyNA(d), "no NA anywhere")
check(all(d$margin >= 0) && all(d$winner_share >= d$runner_up_share), "margin >= 0")
check(all(abs(d$margin - (d$winner_share - d$runner_up_share)) < 1e-8),
      "margin is winner_share - runner_up_share")
e <- new.env()
load("data/districts_example.rda", envir = e)
check(setequal(d$id[d$country == "GBR"], e$districts_example$ons_code),
      "GBR ids equal districts_example$ons_code")
seats <- function(cty, date) {
  w <- d$winner[d$country == cty & d$election_date == as.Date(date)]
  tab <- table(w)
  setNames(as.integer(tab), names(tab))
}
same <- function(got, want) identical(got[sort(names(got))], want[sort(names(want))])
check(same(seats("CAN", "2019-10-21"),
           c(LP = 157L, CPC = 121L, BQ = 32L, NDP = 24L, GPC = 3L, Ind = 1L)),
      "CAN 2019 seats: Lib 157, Con 121, BQ 32, NDP 24, GP 3, Ind 1")
check(same(seats("CAN", "2021-09-20"),
           c(LP = 160L, CPC = 119L, BQ = 32L, NDP = 25L, GPC = 2L)),
      "CAN 2021 seats: Lib 160, Con 119, BQ 32, NDP 25, GP 2")
# the seat totals the source page states for the notional 2019 result
check(same(seats("GBR", "2019-12-12"),
           c(Con = 372L, Lab = 200L, SNP = 48L, LD = 8L, DUP = 8L, SF = 7L, Plaid = 2L,
             SDLP = 2L, GP = 1L, All = 1L, Speaker = 1L)),
      "GBR 2019 notional seats: Con 372, Lab 200, SNP 48, LD 8, DUP 8, SF 7, PC 2, SDLP 2, GP 1, Alliance 1, Speaker 1")
# the GBR shares agree with the source's own vote shares
chk <- first[["Candidate vote share"]][match(d$id[d$country == "GBR"],
                                             first[["Constituency geographic code"]])]
check(max(abs(d$winner_share[d$country == "GBR"] - 100 * chk)) <= 0.01,
      "GBR winner shares agree with the source")

csv_path <- "data-raw/constituency_winners.csv"
rda_path <- "data/constituency_winners.rda"
utils::write.csv(d, csv_path, row.names = FALSE, na = "", fileEncoding = "UTF-8")
save(constituency_winners, file = rda_path, version = 2, compress = "xz")
cat(sprintf("Wrote %s (%d rows) and %s (%d bytes)\n", csv_path, nrow(d), rda_path,
            file.size(rda_path)))
