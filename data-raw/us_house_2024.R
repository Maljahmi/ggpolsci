# Builds `us_house_2024`: the 2024 US House result in each of the 435
# districts. Run from the package root:
#   Rscript data-raw/us_house_2024.R
# Reads data-raw/sources/2026-12-04/1976-2024-house.csv: MIT Election Data
# and Science Lab (2017), "U.S. House 1976-2024", Harvard Dataverse,
# doi:10.7910/DVN/IG0UN2, CC0 1.0 (codebook beside the file).
# Writes data-raw/us_house_2024.csv and data/us_house_2024.rda.
# Stops, and writes nothing, if a check fails.
#
# Rules, from the codebook:
# * One row of the file is one candidate on one party line; a candidate who
#   runs on several lines (fusion tickets: NY and VT here) is added up before
#   anyone is called the winner.
# * Unopposed candidates: Florida and Oklahoma give the candidate 1 vote and
#   a state total of -1 (no count was made). Those districts are flagged
#   `uncontested` and their votes are not real counts.
# * At-large districts (one seat in the state) are coded 0 in the file; here
#   `district` is 0 and the id ends in "-AL". DC's delegate is not a seat
#   of the 435 and is left out.
# * Louisiana: several candidates of one party can stand in one district
#   (the open general election of 2024). `dem` and `rep` are the votes of
#   the best Democrat and the best Republican; every other candidate is in
#   `other`.
# * Blank, void, over- and under-vote rows and exhausted ranked choice
#   ballots (see `pseudo` below) are dropped:
#   they are not votes for a candidate. Write-ins and scattering stay in
#   `other`.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
src <- "data-raw/sources/2026-12-04/1976-2024-house.csv"
x <- utils::read.csv(src, stringsAsFactors = FALSE, encoding = "UTF-8")
x <- x[x$year == 2024 & x$stage == "GEN" & !x$special & x$state_po != "DC", ]
stopifnot(nrow(x) > 0, !any(x$runoff))

dem_lines <- c("DEMOCRAT", "DEMOCRATIC-FARMER-LABOR", "DEMOCRATIC-NONPARTISAN LEAGUE")
rep_lines <- c("REPUBLICAN", "REPUBLICAN, LIBERTARIAN")
# Rows that are not candidates: blank, void, over- and under-votes, and the
# exhausted ballots of a ranked choice count (Maine). They are
# ballots that went to no one, so they are not votes for anyone and are left
# out of `other` and `total`. Scattering and write-ins are real votes for
# someone and stay in `other`.
pseudo <- c("BLANK", "BLANKS", "BLANK VOTES", "VOID", "OVER VOTES", "UNDER VOTES",
            "OVERVOTES", "UNDERVOTES", "EXHAUSTED BALLOT", "EXHAUSTED BALLOTS")
x <- x[!toupper(trimws(x$candidate)) %in% pseudo, ]
stopifnot(!any(toupper(trimws(x$candidate)) %in% pseudo))
x$key <- paste(x$state_po, x$district, x$candidate, sep = "|")
x$dkey <- paste(x$state_po, x$district, sep = "|")
cand <- do.call(rbind, lapply(split(x, x$key), function(z) {
  isd <- z$party %in% dem_lines
  isr <- z$party %in% rep_lines
  stopifnot(!(any(isd) && any(isr)))
  data.frame(dkey = z$dkey[1], state = z$state_po[1], district = z$district[1],
             candidate = z$candidate[1],
             party = if (any(isd)) "Dem" else if (any(isr)) "Rep" else "Other",
             votes = sum(z$candidatevotes), reported = z$totalvotes[1] > 0,
             stringsAsFactors = FALSE)
}))
rownames(cand) <- NULL

one <- function(z) {
  z <- z[order(-z$votes, z$candidate), ]
  best <- function(p) if (any(z$party == p)) max(z$votes[z$party == p]) else 0
  dem <- best("Dem")
  rep <- best("Rep")
  win <- z[1, ]
  # one candidate of each major party counts as dem / rep; the rest is other
  tot <- sum(z$votes)
  ru <- if (nrow(z) > 1) z$party[2] else NA_character_
  data.frame(state = z$state[1], district = as.integer(z$district[1]),
             dem = dem, rep = rep, other = tot - dem - rep, total = tot,
             winner = win$party, runner_up = ru,
             margin = if (nrow(z) > 1) win$votes - z$votes[2] else win$votes,
             uncontested = !all(z$reported) || dem == 0 || rep == 0,
             stringsAsFactors = FALSE)
}
d <- do.call(rbind, lapply(split(cand, cand$dkey), one))
rownames(d) <- NULL
d <- d[order(d$state, d$district), ]
d$id <- ifelse(d$district == 0L, paste0(d$state, "-AL"),
               sprintf("%s-%02d", d$state, d$district))
for (v in c("dem", "rep", "other", "total", "margin")) d[[v]] <- as.integer(d[[v]])
# votes that were never counted (coded 1 by the source): no margin
unrep <- d$uncontested & d$total <= 2L
d$margin[unrep] <- NA_integer_
d$dem[unrep] <- NA_integer_
d$rep[unrep] <- NA_integer_
d$other[unrep] <- NA_integer_
d$total[unrep] <- NA_integer_
d <- d[, c("state", "district", "id", "dem", "rep", "other", "total",
           "winner", "runner_up", "margin", "uncontested")]

print(table(d$winner))
print(d[d$uncontested, ], row.names = FALSE)
print(d[!d$winner %in% c("Dem", "Rep") | !(d$runner_up %in% c("Dem", "Rep", NA)), ])
stopifnot(nrow(d) == 435L, !anyDuplicated(d$id),
          length(unique(d$state)) == 50L,
          sum(d$winner == "Rep") == 220L, sum(d$winner == "Dem") == 215L)
utils::write.csv(d, "data-raw/us_house_2024.csv", row.names = FALSE, na = "")
us_house_2024 <- d
save(us_house_2024, file = "data/us_house_2024.rda", version = 2, compress = "xz")
cat("wrote us_house_2024:", nrow(d), "rows\n")
