# Builds `us_president_2024`: the 2024 US presidential result by state (and
# DC), with the electoral votes. Run from the package root:
#   Rscript data-raw/us_president_2024.R
# Reads data-raw/sources/2026-12-04/1976-2024-president.csv: MIT Election Data
# and Science Lab (2017), "U.S. President 1976-2020", version 10 (file dated
# 2025-11-20), Harvard Dataverse, doi:10.7910/DVN/42MVDX, CC0 1.0.
# Electoral votes: the 2020-census apportionment, National Archives,
# https://www.archives.gov/electoral-college/allocation (entered by hand below).
# Writes data-raw/us_president_2024.csv and data/us_president_2024.rda.
# Stops, and writes nothing, if a check fails.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
src <- "data-raw/sources/2026-12-04/1976-2024-president.csv"
x <- utils::read.csv(src, stringsAsFactors = FALSE, encoding = "UTF-8")
x <- x[x$year == 2024 & x$office == "US PRESIDENT", ]

ev_text <- "AL 9, AK 3, AZ 11, AR 6, CA 54, CO 10, CT 7, DE 3, DC 3, FL 30, GA 16,
HI 4, ID 4, IL 19, IN 11, IA 6, KS 6, KY 8, LA 8, ME 4, MD 10, MA 11, MI 15,
MN 10, MS 6, MO 10, MT 4, NE 5, NV 6, NH 4, NJ 14, NM 5, NY 28, NC 16, ND 3,
OH 17, OK 7, OR 8, PA 19, RI 4, SC 9, SD 3, TN 11, TX 40, UT 6, VT 3, VA 13,
WA 12, WV 4, WI 10, WY 3"
pairs <- strsplit(trimws(strsplit(gsub("\n", " ", ev_text), ",")[[1]]), " +")
ev <- stats::setNames(as.integer(vapply(pairs, `[`, "", 2)), vapply(pairs, `[`, "", 1))
stopifnot(length(ev) == 51, sum(ev) == 538)

# Maine and Nebraska give two electors to the statewide winner and one to the
# winner of each congressional district. The district electors are fixed as
# cast in 2024: Maine 1 D (district 1) and 1 R (district 2); Nebraska 1 D
# (district 2) and 2 R (districts 1 and 3). They are not part of the state
# margin, so a flip of the statewide vote moves only `ev - ev_fixed_dem -
# ev_fixed_rep` electors.
fixed_dem <- stats::setNames(rep(0L, 51), names(ev))
fixed_rep <- fixed_dem
fixed_dem[c("ME", "NE")] <- c(1L, 1L)
fixed_rep[c("ME", "NE")] <- c(1L, 2L)

st <- sort(names(ev))
one <- function(po, party) {
  r <- x[x$state_po == po & x$party_simplified == party, ]
  stopifnot(nrow(r) == 1)
  r$candidatevotes
}
d <- data.frame(
  state = st,
  name = tools::toTitleCase(tolower(x$state[match(st, x$state_po)])),
  ev = unname(ev[st]),
  ev_fixed_dem = unname(fixed_dem[st]),
  ev_fixed_rep = unname(fixed_rep[st]),
  dem = vapply(st, one, 0, party = "DEMOCRAT"),
  rep = vapply(st, one, 0, party = "REPUBLICAN"),
  total = vapply(st, function(po) unique(x$totalvotes[x$state_po == po]), 0),
  stringsAsFactors = FALSE, row.names = NULL)
d$name[d$state == "DC"] <- "District of Columbia"
d$ev_flip <- d$ev - d$ev_fixed_dem - d$ev_fixed_rep
d$margin <- abs(d$rep - d$dem)
d$winner <- ifelse(d$rep > d$dem, "Republican", "Democratic")
d <- d[, c("state", "name", "ev", "ev_flip", "ev_fixed_dem", "ev_fixed_rep",
           "dem", "rep", "total", "margin", "winner")]
for (v in c("dem", "rep", "total", "margin")) d[[v]] <- as.integer(d[[v]])

# Checks
check <- function(ok, what) {
  if (!isTRUE(ok)) stop("us_president_2024: check failed: ", what, call. = FALSE)
}
check(nrow(d) == 51 && !anyDuplicated(d$state) && "DC" %in% d$state, "51 rows with DC")
check(sum(d$ev) == 538, "electoral votes add up to 538")
check(sum(d$dem) == sum(x$candidatevotes[x$party_simplified == "DEMOCRAT"]), "Democratic national total")
check(sum(d$rep) == sum(x$candidatevotes[x$party_simplified == "REPUBLICAN"]), "Republican national total")
check(sum(d$total) == sum(tapply(x$totalvotes, x$state_po, function(v) v[1])), "national total of votes")
check(d$dem[d$state == "PA"] > 0 && !anyNA(d), "no missing value")
check(all(d$margin > 0), "no tied state")
# national totals as published (Harris and Trump, 2024)
check(sum(d$dem) == 75017613 && sum(d$rep) == 77302580, "national totals match the published results")
# the 2024 result: Trump 312, Harris 226 (district electors as cast)
ev_rep <- sum(d$ev_flip[d$winner == "Republican"]) + sum(d$ev_fixed_rep)
ev_dem <- sum(d$ev_flip[d$winner == "Democratic"]) + sum(d$ev_fixed_dem)
check(ev_rep == 312 && ev_dem == 226, "2024 electoral votes: 312 R, 226 D")
check(identical(d$ev_flip + d$ev_fixed_dem + d$ev_fixed_rep, d$ev), "flippable and fixed electors add up")

us_president_2024 <- d
utils::write.csv(us_president_2024, "data-raw/us_president_2024.csv", row.names = FALSE, na = "")
save(us_president_2024, file = "data/us_president_2024.rda", version = 2, compress = "xz")
cat(sprintf("Wrote %d rows; R %d EV, D %d EV\n", nrow(d), ev_rep, ev_dem))
