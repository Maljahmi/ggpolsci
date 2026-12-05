# Shared builder for `us_house_2024` and `us_house_2022`. Sourced by
# data-raw/us_house_2024.R and data-raw/us_house_2022.R; run from the package
# root. Reads data-raw/sources/2026-12-04/1976-2024-house.csv: MIT Election
# Data and Science Lab (2017), "U.S. House 1976-2024", Harvard Dataverse,
# doi:10.7910/DVN/IG0UN2, CC0 1.0 (codebook beside the file).
#
# build_house(year, override = NULL) returns the data frame for one election
# year. It does not write anything and does not check the party totals: the
# year scripts do that.
#
# Rules, from the codebook:
# * One row of the file is one candidate on one party line; a candidate who
#   runs on several lines (fusion tickets: NY and VT) is added up before
#   anyone is called the winner.
# * Unopposed candidates: Florida and Oklahoma (2024) give the candidate 1
#   vote and a state total of -1 (no count was made); in 2022 the source codes
#   the unopposed winner 1 vote and a total of 1 (FL-05, LA-04). Either way
#   no count was made. Both are caught by `totalvotes <= 1`, and those
#   districts are flagged `uncontested` with NA votes and margin.
# * At-large districts (one seat in the state) are coded 0 in the file; here
#   `district` is 0 and the id ends in "-AL". DC's delegate is not a seat
#   of the 435 and is left out.
# * Louisiana: several candidates of one party can stand in one district
#   (the open general election of 2024). `dem` and `rep` are the votes of
#   the best Democrat and the best Republican; every other candidate is in
#   `other`.
# * Blank, void, over- and under-vote rows and exhausted ranked choice
#   ballots (see `pseudo` below) are dropped: they are not votes for a
#   candidate. Write-ins and scattering stay in `other`.
# * `override` is a list of documented hand corrections, each a list with
#   `id` and the values of the columns to set (see data-raw/us_house_2022.R).
# * `redrawn`: TRUE in the states that drew new congressional districts for
#   the 2024 election (AL, GA, LA, NC, NY); US Census Bureau, ACS technical
#   documentation, "2024 Geography Changes". FALSE for every state in 2022.

build_house <- function(year, override = NULL) {
  stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
  src <- "data-raw/sources/2026-12-04/1976-2024-house.csv"
  x <- utils::read.csv(src, stringsAsFactors = FALSE, encoding = "UTF-8")
  x <- x[x$year == year & x$stage == "GEN" & !x$special & x$state_po != "DC", ]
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
               votes = sum(z$candidatevotes), reported = z$totalvotes[1] > 1,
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
  # votes that were never counted (coded -1 or 1 by the source): no margin
  unrep <- d$uncontested & d$total <= 2L
  d$margin[unrep] <- NA_integer_
  d$dem[unrep] <- NA_integer_
  d$rep[unrep] <- NA_integer_
  d$other[unrep] <- NA_integer_
  d$total[unrep] <- NA_integer_

  for (o in override) {
    i <- which(d$id == o$id)
    stopifnot(length(i) == 1L)
    for (v in setdiff(names(o), "id")) d[[v]][i] <- o[[v]]
  }

  d$redrawn <- if (year == 2024) d$state %in% c("AL", "GA", "LA", "NC", "NY") else FALSE
  d[, c("state", "district", "id", "dem", "rep", "other", "total",
        "winner", "runner_up", "margin", "uncontested", "redrawn")]
}
