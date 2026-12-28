# party_system() and its autoplot()

de_blocs <- list("CDU/CSU" = c("CDU", "CSU"))
layer_classes_ps <- function(p) vapply(p$layers, function(l) class(l$geom)[1], "")

test_that("party_system() returns one row per election with the five columns", {
  x <- party_system(country = "DEU", from = 1949, to = 2021, blocs = de_blocs)
  expect_s3_class(x, c("ggpolsci_party_system", "data.frame"))
  expect_named(x, c("country", "election_date", "enp_votes", "enp_seats", "n_parties"))
  dts <- sort(unique(parlgov_elections$election_date[parlgov_elections$country == "DEU" &
                                                       parlgov_elections$election_date >= as.Date("1949-01-01") &
                                                       parlgov_elections$election_date <= as.Date("2021-12-31")]))
  expect_equal(x$election_date, dts)
  expect_equal(attr(x, "country"), "DEU")
  expect_equal(attr(x, "blocs"), de_blocs)
  expect_output(print(x), "Party system: DEU, 1949-2021, 20 elections")
})

test_that("the numbers are election_indices() on the rows without lumped parties", {
  d <- parlgov_elections[parlgov_elections$country == "DEU" &
                           parlgov_elections$election_date == as.Date("2021-09-26") &
                           !parlgov_elections$lumped, ]
  u <- d$party_name_short %in% c("CDU", "CSU")
  one <- d[u, ][1, ]
  one$party_name_short <- "CDU/CSU"
  one$vote_share <- sum(d$vote_share[u])
  one$seats <- sum(d$seats[u])
  d <- rbind(d[!u, ], one)
  ix <- election_indices(d, party_name_short, vote_share, seats, others = "drop")
  x <- party_system(country = "DEU", from = 2021, to = 2021, blocs = de_blocs)
  expect_equal(x$enp_votes, ix$enp_votes)
  expect_equal(x$enp_seats, ix$enp_seats)
  expect_equal(x$n_parties, sum(d$vote_share > 0))
  # without the bloc the CDU and the CSU are two parties: more of them
  y <- party_system(country = "DEU", from = 2021, to = 2021)
  expect_gt(y$enp_seats, x$enp_seats)
  expect_equal(y$n_parties, x$n_parties + 1L)
})

test_that("lumped rows are left out", {
  d <- parlgov_elections[parlgov_elections$country == "AUT" &
                           parlgov_elections$election_date == as.Date("1949-10-09"), ]
  expect_true(any(d$lumped))
  with_lumped <- party_system(d, "AUT")
  d2 <- d
  d2$lumped <- FALSE
  expect_gt(party_system(d2, "AUT")$n_parties, with_lumped$n_parties)
})

test_that("NA only when a whole side of the election is missing, never an error", {
  # elections with seats and no vote shares at all
  y <- expect_no_error(party_system(country = "DNK"))
  d <- y[y$election_date == as.Date("1915-05-07"), ]
  expect_true(is.na(d$enp_votes) && is.na(d$n_parties) && !is.na(d$enp_seats))
  expect_equal(sum(is.na(y$enp_votes)), 1L)
  # Hungary has rows with seats and no votes, but it has votes: no NA
  x <- expect_no_error(party_system(country = "HUN"))
  expect_false(anyNA(x[, c("enp_votes", "enp_seats", "n_parties")]))
  # a missing seat count on one row counts as 0 seats, not NA
  e <- parlgov_elections[parlgov_elections$country == "DEU" &
                           parlgov_elections$election_date == as.Date("2021-09-26"), ]
  e$seats[1] <- NA
  z <- party_system(e, "DEU")
  expect_false(is.na(z$enp_seats) || is.na(z$enp_votes))
  # no seat count at all: NA seats only
  e$seats <- NA
  z <- party_system(e, "DEU")
  expect_true(is.na(z$enp_seats) && !is.na(z$enp_votes))
})

test_that("a bloc adds the rows of a party that ParlGov splits", {
  # the British Conservatives, 1950-1966: votes on one row, seats on others
  x <- party_system(country = "GBR", from = 1945, to = 1970,
                    blocs = list(Con = c("Con", "CNL", "NLP")))
  expect_false(anyNA(x$enp_votes))
  expect_false(anyNA(x$enp_seats))
})

test_that("the window and the arguments are checked", {
  bad <- function(...) expect_error(party_system(...), class = "ggpolsci_error_party_system_args")
  bad(country = "XXX")
  bad(country = c("DEU", "GBR"))
  bad()
  bad("not a data frame", country = "DEU")
  bad(parlgov_elections[, c("country", "election_date")], country = "DEU")
  bad(country = "DEU", from = "1990")
  bad(country = "DEU", blocs = list(a = c("CDU", "NOPE")))
  bad(country = "DEU", blocs = c("CDU", "CSU"))
  e <- tryCatch(party_system(country = "DEU", from = 2050), error = identity)
  expect_s3_class(e, "ggpolsci_error_party_system_args")
  expect_match(conditionMessage(e), "1919-01-19 to 2025-02-23", fixed = TRUE)
  d <- parlgov_elections
  d$election_date <- format(d$election_date)
  bad(d, country = "DEU")
})

test_that("autoplot() draws lines and points from 1, with the caption", {
  x <- party_system(country = "DEU", from = 1949, to = 2021, blocs = de_blocs)
  p <- ggplot2::autoplot(x)
  expect_s3_class(p, "ggplot")
  expect_no_error(ggplot2::ggplot_build(p))
  expect_true(all(c("GeomLine", "GeomPoint") %in% layer_classes_ps(p)))
  b <- ggplot2::ggplot_build(p)
  expect_equal(b$layout$panel_params[[1]]$y.range[1], 1)
  expect_equal(gsub("\n", " ", ggplot2::get_labs(p)$caption),
               paste0("Effective number of parties (Laakso and Taagepera 1979); ",
                      "small parties ParlGov lumps together are left out."))
  expect_equal(nrow(ggplot2::layer_data(p, 1)), 2L * nrow(x))
  expect_equal(nrow(ggplot2::layer_data(ggplot2::autoplot(x, value = "votes"), 1)), nrow(x))
  expect_equal(sort(unique(ggplot2::layer_data(ggplot2::autoplot(x, value = "seats"), 1)$y)),
               sort(unique(x$enp_seats)))
  expect_s3_class(ggplot2::autoplot(x, theme = ggplot2::theme_minimal()), "ggplot")
  # lines break where there is no figure
  h <- ggplot2::autoplot(party_system(country = "DNK"), value = "votes")
  expect_no_error(ggplot2::ggplot_build(h))
})

test_that("autoplot() checks its arguments", {
  x <- party_system(country = "DEU", from = 1990)
  expect_error(ggplot2::autoplot(x, value = "all"), class = "ggpolsci_error_autoplot_args")
  expect_error(ggplot2::autoplot(x, theme = "dark"))
  expect_error(ggplot2::autoplot(x[, c("country", "election_date")]),
               class = "ggpolsci_error_autoplot_args")
})

test_that("snapshot of Germany from 1949 with the CDU/CSU bloc", {
  expect_doppelganger_skip("party system DEU 1949 bloc",
                           ggplot2::autoplot(party_system(country = "DEU", from = 1949, to = 2021,
                                                          blocs = de_blocs)))
})

test_that("rows are matched like party_history(): a split party is one party", {
  # GBR 1950-1974: the Conservative votes sit on a row with no seats
  x <- party_system(country = "GBR", from = 1950, to = 1974)
  expect_false(anyNA(x$enp_votes))
  expect_false(anyNA(x$enp_seats))
  expect_false(anyNA(x$n_parties))
  # Hungary 2026 (seats with no votes for some rows) is not NA
  h <- party_system(country = "HUN", from = 2026)
  expect_false(is.na(h$enp_votes))
  expect_false(is.na(h$enp_seats))
  # the package data are never NA for the 37 newer elections
  nw <- parlgov_elections$election_date[parlgov_elections$source != "ParlGov 2024 Release"]
  for (cc in unique(parlgov_elections$country)) {
    s <- tryCatch(party_system(country = cc, from = 2023), error = function(e) NULL)
    if (is.null(s)) next
    s <- s[s$election_date %in% nw, ]
    if (nrow(s) > 0) expect_false(anyNA(s[, c("enp_votes", "enp_seats")]), info = cc)
  }
})

test_that("a party with seats and no votes counts as 0 votes, and the reverse", {
  d <- data.frame(country = "XXX", election_date = as.Date("2020-01-01"),
                  party_name_short = c("A", "B", "C", "D"),
                  vote_share = c(50, 30, 20, NA), seats = c(50, 30, NA, 20))
  x <- party_system(d, "XXX")
  a <- election_indices(data.frame(p = c("A", "B", "C", "D"), v = c(50, 30, 20, 0),
                                   s = c(50, 30, 0, 20)), p, v, s, others = "drop")
  expect_equal(x$enp_votes, a$enp_votes)
  expect_equal(x$enp_seats, a$enp_seats)
  expect_equal(x$n_parties, 3L)
  # a whole side missing is NA
  d$vote_share <- NA_real_
  y <- party_system(d, "XXX")
  expect_true(is.na(y$enp_votes) && is.na(y$n_parties) && !is.na(y$enp_seats))
  d$vote_share <- c(50, 30, 20, 0); d$seats <- NA_real_
  z <- party_system(d, "XXX")
  expect_true(is.na(z$enp_seats) && !is.na(z$enp_votes))
})
