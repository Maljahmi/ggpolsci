# party_history(): the data of the party lifelines

con_id <- function() {
  party_table$partyfacts_id[party_table$country == "GBR" & party_table$name_short == "Con"]
}
made_up <- function() {
  yr <- as.Date(c("1990-01-01", "1994-01-01", "1998-01-01"))
  data.frame(
    country = "XXX",
    election_date = rep(yr, each = 2),
    partyfacts_id = NA_integer_,
    party_id_parlgov = rep(c(11L, 22L), 3),
    party_name_short = rep(c("Aa", "Bb"), 3),
    vote_share = c(40, 30, 35, 32, 38, 29),
    stringsAsFactors = FALSE
  )
}

test_that("the result has the documented class, columns and attributes", {
  h <- party_history(country = "GBR", from = 1945)
  expect_s3_class(h, "ggpolsci_history")
  expect_s3_class(h, "data.frame")
  expect_named(h, c("country", "election_date", "party", "partyfacts_id", "group", "value",
                    "segment"))
  expect_identical(attr(h, "country"), "GBR")
  expect_identical(attr(h, "value"), "vote_share")
  expect_identical(attr(h, "source"), "ParlGov")
  expect_equal(length(unique(h$group)), 6L)
  expect_true(all(h$election_date >= as.Date("1945-01-01")))
  # sorted by the party's peak, then by date
  peak <- tapply(h$value, h$group, max, na.rm = TRUE)
  first <- h$group[!duplicated(h$group)]
  expect_equal(as.numeric(peak[first]), sort(as.numeric(peak[first]), decreasing = TRUE))
  expect_false(is.unsorted(h$election_date[h$group == first[1]]))
  expect_null(attr(party_history(made_up(), "XXX"), "source"))
})

test_that("the print method gives the header and the data", {
  h <- party_history(country = "GBR", from = 1945, to = 2019)
  out <- cli::ansi_strip(capture.output(print(h)))
  expect_match(out[1], "Party history: GBR, 1945-2019, 6 parties, vote share", fixed = TRUE)
  expect_match(out[2], "election_date")
  expect_identical(print(h), h)
})

test_that("GBR 1950-1966: the Conservatives are one unbroken series", {
  h <- party_history(country = "GBR", from = 1950, to = 1966)
  con <- h[h$partyfacts_id %in% con_id(), ]
  expect_equal(nrow(con), 6L)
  expect_false(anyNA(con$value))
  expect_equal(unique(con$segment), 1L)
  expect_equal(con$value[con$election_date == as.Date("1950-02-23")], 43.4)
  expect_equal(unique(con$party), "Con")
  # vote and seats on two rows are put together for seat shares as well
  s <- party_history(country = "GBR", from = 1950, to = 1950, value = "seat_share")
  expect_equal(s$value[s$partyfacts_id %in% con_id()], 100 * 282 / 625)
  expect_identical(attr(s, "value"), "seat_share")
})

test_that("DEU: the SPD line breaks between 1933 and 1949", {
  h <- party_history(country = "DEU", from = 1919, top = 10)
  spd <- h[h$party == "SPD", ]
  expect_gt(length(unique(spd$segment)), 1L)
  early <- spd$election_date[spd$segment == 1L]
  late <- spd$election_date[spd$segment == 2L]
  expect_true(max(early) <= as.Date("1933-12-31"))
  expect_true(min(late) >= as.Date("1949-01-01"))
  # a longer gap allowed means no break
  h2 <- party_history(country = "DEU", from = 1919, top = 10, max_gap = 20)
  expect_equal(unique(h2$segment[h2$party == "SPD"]), 1L)
})

test_that("blocs join the members into one line before ranking", {
  h <- party_history(country = "DEU", from = 1949, to = 2021,
                     blocs = list("CDU/CSU" = c("CDU", "CSU")))
  expect_true("CDU/CSU" %in% h$party)
  expect_false(any(c("CDU", "CSU") %in% h$party))
  b <- h[h$party == "CDU/CSU", ]
  expect_true(all(is.na(b$partyfacts_id)))
  expect_equal(length(unique(b$group)), 1L)
  expect_equal(nrow(b), length(unique(h$election_date)))
  raw <- parlgov_elections[parlgov_elections$country == "DEU" &
                             parlgov_elections$election_date == as.Date("2017-09-24") &
                             parlgov_elections$party_name_short %in% c("CDU", "CSU"), ]
  expect_equal(b$value[b$election_date == as.Date("2017-09-24")], sum(raw$vote_share))
  expect_identical(attr(h, "blocs"), list("CDU/CSU" = c("CDU", "CSU")))
  expect_error(party_history(country = "DEU", blocs = list("X" = c("CDU", "Nope"))),
               "Nope", class = "ggpolsci_error_history_args")
  expect_error(party_history(country = "DEU", blocs = c("CDU", "CSU")),
               class = "ggpolsci_error_history_args")
})

test_that("parties with no Party Facts ID keep their own lines", {
  x <- party_history(made_up(), "XXX")
  expect_equal(length(unique(x$group)), 2L)
  expect_setequal(x$party, c("Aa", "Bb"))
  expect_true(all(is.na(x$partyfacts_id)))
  expect_equal(x$value[x$party == "Bb"], c(30, 32, 29))
  # without party_id_parlgov they are told apart by their names
  y <- party_history(made_up()[, -4], "XXX")
  expect_equal(length(unique(y$group)), 2L)
  # a pg id and a name never collide with each other
  z <- made_up()
  z$party_id_parlgov[z$party_name_short == "Bb"] <- NA
  expect_equal(length(unique(party_history(z, "XXX")$group)), 2L)
})

test_that("top larger than the number of parties returns all of them", {
  all <- party_history(country = "GBR", from = 1945, top = 99)
  n <- length(unique(all$group))
  expect_gt(n, 6L)
  expect_no_error(party_history(country = "GBR", from = 1945, top = 99))
  expect_equal(length(unique(party_history(made_up(), "XXX", top = 99)$group)), 2L)
  expect_equal(length(unique(party_history(country = "GBR", from = 1945, top = 3)$group)), 3L)
  expect_error(party_history(country = "GBR", top = 0), class = "ggpolsci_error_history_args")
})

test_that("a party that has no figure at an election gets a row with NA", {
  d <- made_up()
  d <- d[!(d$party_name_short == "Bb" & d$election_date == as.Date("1994-01-01")), ]
  x <- party_history(d, "XXX")
  b <- x[x$party == "Bb", ]
  expect_equal(nrow(b), 3L)
  expect_true(is.na(b$value[2]))
  expect_equal(b$segment, c(1L, 1L, 2L))
  # a party that is missing at the ends is not padded
  d2 <- d[!(d$party_name_short == "Bb" & d$election_date == as.Date("1998-01-01")), ]
  expect_equal(nrow(party_history(d2, "XXX")[party_history(d2, "XXX")$party == "Bb", ]), 1L)
})

test_that("a long time with no election breaks the line, max_gap sets how long", {
  d <- made_up()
  d$election_date <- rep(as.Date(c("1990-01-01", "2000-01-01", "2004-01-01")), each = 2)
  expect_equal(party_history(d, "XXX")$segment[1:3], c(1L, 2L, 2L))
  expect_equal(unique(party_history(d, "XXX", max_gap = 10.5)$segment), 1L)
})

test_that("an empty window is an error that names the date range", {
  expect_error(party_history(country = "GBR", from = 2030),
               "1900-12-12|1[0-9]{3}-[0-9]{2}-[0-9]{2} to 20[0-9]{2}-[0-9]{2}-[0-9]{2}")
  expect_error(party_history(country = "GBR", from = 2030), class = "ggpolsci_error_history_args")
  e <- tryCatch(party_history(country = "GBR", from = 2030), error = function(e) conditionMessage(e))
  rng <- range(parlgov_elections$election_date[parlgov_elections$country == "GBR"])
  expect_match(e, paste0(format(rng[1]), " to ", format(rng[2])), fixed = TRUE)
  expect_error(party_history(country = "ZZZ"), "no rows for country", class = "ggpolsci_error_history_args")
})

test_that("a missing column is an error that names every missing one", {
  d <- parlgov_elections[, c("country", "election_date", "party_name_short")]
  e <- tryCatch(party_history(d, "GBR"), error = function(e) e)
  expect_s3_class(e, "ggpolsci_error_history_args")
  expect_match(conditionMessage(e), "partyfacts_id", fixed = TRUE)
  expect_match(conditionMessage(e), "vote_share", fixed = TRUE)
  cols <- c("country", "election_date", "partyfacts_id", "party_name_short", "vote_share")
  e2 <- tryCatch(party_history(parlgov_elections[, cols], "GBR", value = "seat_share"),
                 error = function(e) conditionMessage(e))
  expect_match(e2, "seats", fixed = TRUE)
  expect_match(e2, "seats_total", fixed = TRUE)
})

test_that("the other arguments are checked", {
  expect_error(party_history(country = c("GBR", "DEU")), class = "ggpolsci_error_history_args")
  expect_error(party_history(), class = "ggpolsci_error_history_args")
  expect_error(party_history(country = "GBR", value = "votes"), class = "ggpolsci_error_history_args")
  expect_error(party_history(country = "GBR", from = "1950"), class = "ggpolsci_error_history_args")
  expect_error(party_history(country = "GBR", max_gap = -1), class = "ggpolsci_error_history_args")
  d <- parlgov_elections
  d$election_date <- as.character(d$election_date)
  expect_error(party_history(d, "GBR"), "Date", class = "ggpolsci_error_history_args")
  # from and to also take Dates, and are inclusive
  h <- party_history(country = "GBR", from = as.Date("1950-02-23"), to = as.Date("1951-10-25"))
  expect_equal(range(h$election_date), as.Date(c("1950-02-23", "1951-10-25")))
})

test_that("the UK 2024 election is in the data, with its source", {
  h <- party_history(country = "GBR", from = 1945, to = 2024)
  lab <- h[h$party == "Lab" & h$election_date == as.Date("2024-07-04"), ]
  expect_equal(lab$value, 33.79)
  expect_equal(max(h$election_date), as.Date("2024-07-04"))
  # ParlGov, with the 2024 election from official results
  expect_identical(attr(h, "source"), "ParlGov")
  expect_identical(attr(h, "added_years"), 2024L)
  expect_identical(attr(h, "added_source"), "official")
  expect_identical(attr(h, "country"), "GBR")
  expect_identical(unique(parlgov_elections$source[parlgov_elections$country == "GBR" &
                                                     parlgov_elections$election_date == as.Date("2024-07-04")]),
                   "UK Parliament (House of Commons Library)")
})

# the UK data with a made-up 2029 election from some other source
uk_with_2029 <- function(source = "made up for the test") {
  uk <- subset(parlgov_elections, country == "GBR" & election_date == as.Date("2024-07-04"))
  uk$election_date <- as.Date("2029-05-03")
  uk$source <- source
  rbind(parlgov_elections, uk)
}

test_that("the source is ParlGov, ParlGov plus other data, or nothing", {
  # all dates are ParlGov's, even in a subset of its rows
  sub <- parlgov_elections[parlgov_elections$country == "GBR", ]
  h <- party_history(sub, "GBR", from = 1945, to = 2019)
  expect_identical(attr(h, "source"), "ParlGov")
  expect_identical(attr(h, "added_years"), integer(0))
  # none of the dates: no source
  x <- made_up()
  expect_null(attr(party_history(x, "XXX"), "source"))
  # a window of official results only has no ParlGov source
  o <- party_history(country = "GBR", from = 2024)
  expect_null(attr(o, "source"))
  expect_identical(attr(o, "added_years"), 2024L)
  # rows from some other source are "other data", not official
  h2 <- party_history(uk_with_2029(), "GBR", from = 2010)
  expect_identical(attr(h2, "added_years"), c(2024L, 2029L))
  expect_identical(attr(h2, "added_source"), "other")
  # a data frame with no source column is read by date, as before
  cols <- c("country", "election_date", "partyfacts_id", "party_name_short", "vote_share")
  nosrc <- party_history(parlgov_elections[parlgov_elections$country == "GBR", cols], "GBR", from = 2010)
  expect_identical(attr(nosrc, "source"), "ParlGov")
  expect_identical(attr(nosrc, "added_years"), integer(0))
  expect_identical(attr(nosrc, "added_source"), "other")
})

test_that("two sources for one party and date warn", {
  # the 2024 election bound a second time, from another source
  dat <- rbind(parlgov_elections, transform(subset(parlgov_elections, country == "GBR" &
                                                     election_date == as.Date("2024-07-04")),
                                            source = "a copy"))
  expect_warning(party_history(dat, "GBR", from = 2010), class = "ggpolsci_warning_history_sources")
  # the package data and an election of another date do not
  expect_no_warning(party_history(country = "GBR", from = 1945))
  expect_no_warning(party_history(uk_with_2029(), "GBR", from = 2010))
  # a source that is NA on some rows counts as a different source
  d2 <- parlgov_elections
  d2$source[d2$country == "GBR" & d2$election_date == as.Date("2024-07-04") &
              d2$party_name_short == "Lab"] <- NA
  d2 <- rbind(d2, subset(parlgov_elections, country == "GBR" & election_date == as.Date("2024-07-04") &
                           party_name_short == "Lab"))
  expect_warning(party_history(d2, "GBR", from = 2020), class = "ggpolsci_warning_history_sources")
})

test_that("no country of the package data warns about its sources", {
  for (cc in unique(parlgov_elections$country)) {
    expect_no_warning(party_history(country = cc, top = 50))
  }
})

test_that("lumped rows are not parties and are dropped before ranking", {
  d <- data.frame(
    country = "XXX", election_date = rep(as.Date(c("1990-01-01", "1994-01-01")), each = 3),
    partyfacts_id = NA_integer_, party_id_parlgov = rep(c(1L, 2L, 3L), 2),
    party_name_short = rep(c("Aa", "Bb", "etc"), 2), vote_share = rep(c(40, 30, 60), 2),
    lumped = rep(c(FALSE, FALSE, TRUE), 2), stringsAsFactors = FALSE)
  h <- party_history(d, "XXX", top = 2)
  expect_setequal(h$party, c("Aa", "Bb"))
  # with no lumped column, nothing is dropped
  d$lumped <- NULL
  # (the toy shares add up to 130, which warns)
  expect_true("etc" %in% suppressWarnings(party_history(d, "XXX", top = 2))$party)
  # in ParlGov: no lumped row reaches the top parties
  for (cty in c("GBR", "AUS", "IRL", "LTU")) {
    for (v in c("vote_share", "seat_share")) {
      h <- party_history(country = cty, value = v)
      expect_false(any(h$party %in% c("none", "etc", "no-seat", "one-seat")), info = cty)
    }
  }
})

test_that("CNL and NLP joined to Con give the Conservative votes and seats in 1950", {
  bl <- list(Con = c("Con", "CNL", "NLP"))
  v <- party_history(country = "GBR", from = 1950, to = 1950, blocs = bl)
  s <- party_history(country = "GBR", from = 1950, to = 1950, value = "seat_share", blocs = bl)
  expect_equal(v$value[v$party == "Con"], 43.4)
  expect_equal(s$value[s$party == "Con"], 100 * (282 + 16) / 625)
  expect_false("NLP" %in% v$party)
})

test_that("print works on a column subset of a history", {
  h <- party_history(country = "GBR", from = 1945, to = 2019)
  sub <- h[, c("party", "value")]
  expect_no_error(out <- capture.output(print(sub)))
  expect_match(out[1], "party")
  expect_no_error(capture.output(print(h[1:3, ])))
})

test_that("an election bound on twice warns even without a source column", {
  cols <- c("country", "election_date", "partyfacts_id", "party_name_short", "vote_share")
  uk24 <- subset(parlgov_elections, country == "GBR" & election_date == as.Date("2024-07-04"))[, cols]
  # the 1.3.0 pattern: the 2024 rows of elections_example bound onto the data
  ex <- subset(elections_example, country == "GBR")
  ex <- data.frame(country = "GBR", election_date = as.Date("2024-07-04"),
                   partyfacts_id = NA_integer_, party_name_short = ex$party,
                   vote_share = ex$vote_share, stringsAsFactors = FALSE)
  dat <- rbind(parlgov_elections[parlgov_elections$country == "GBR", cols], ex)
  w <- expect_warning(party_history(dat, "GBR", from = 2010),
                      class = "ggpolsci_warning_history_sources")
  expect_match(conditionMessage(w), "101.5", fixed = TRUE)
  expect_match(conditionMessage(w), "2024-07-04", fixed = TRUE)
  # with a source column the same check applies, when the sources are the same
  dat2 <- rbind(uk24, uk24)
  dat2 <- rbind(parlgov_elections[parlgov_elections$country == "GBR" &
                                    parlgov_elections$election_date < as.Date("2024-07-04"), cols], dat2)
  dat2$source <- "same"
  expect_warning(party_history(dat2, "GBR", from = 2010), class = "ggpolsci_warning_history_sources")
  # the shares of the package data (LVA, 98.7, is below) do not warn
  expect_no_warning(party_history(parlgov_elections[parlgov_elections$country == "GBR", cols],
                                  "GBR", from = 1945))
})
