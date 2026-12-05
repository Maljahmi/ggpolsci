# Swing tools: seats_at_swing(), swing_bands(), largest_party().

w4d_lab <- function(x) {
  s <- seats_at_swing(districts_votes, "Lab", x, type = "margin")
  s$seats[s$party == "Lab"]
}

test_that("margin swing: Labour's seats follow the gallery cushion", {
  expect_equal(w4d_lab(0), sum(districts_example$winner == "Lab"))
  need <- 326
  # the majority is kept at a fall of 8.62 points and lost just after
  expect_gte(w4d_lab(-8.62), need)
  expect_lt(w4d_lab(-8.64), need)
  cut <- seq(0, 15, by = 0.01)
  s <- seats_at_swing(districts_votes, "Lab", -cut, type = "margin")
  tip <- max(cut[s$seats >= need])
  expect_equal(round(tip, 1), 8.6)
  expect_equal(attr(s, "type"), "margin")
  expect_equal(unique(s$type), "margin")
  expect_equal(attr(s, "need"), 326L)
  expect_equal(attr(s, "total"), 650L)
})

test_that("margin swing: gains count for a positive swing", {
  expect_gt(w4d_lab(5), w4d_lab(0))
  expect_equal(w4d_lab(0), 411)
})

test_that("uniform and proportional swings: seats add up, 0 is the data", {
  for (ty in c("uniform", "proportional")) {
    s <- seats_at_swing(districts_votes, "Lab", c(-6, 0, 6), type = ty)
    by_sw <- tapply(s$seats, s$swing, sum)
    expect_true(all(by_sw == 650))
    s0 <- s[s$swing == 0, ]
    expect_equal(s0$seats[s0$party == "Lab"], 411)
    expect_equal(unique(s$type), ty)
    lab <- s$seats[s$party == "Lab"]
    expect_true(lab[1] < lab[2] && lab[2] < lab[3])
  }
})

test_that("a two-party swing moves seats between the two", {
  s <- seats_at_swing(districts_votes, c("Lab", "Con"), c(-4, 0, 4), type = "uniform")
  get <- function(sw, p) s$seats[s$swing == sw & s$party == p]
  expect_gt(get(-4, "Con"), get(0, "Con"))
  expect_lt(get(-4, "Lab"), get(0, "Lab"))
  expect_equal(get(0, "Lab"), 411)
  expect_equal(get(0, "Con"), 121)
})

test_that("by_region counts seats in each region and adds up", {
  s <- seats_at_swing(districts_votes, c("Lab", "Con"), c(0, -5), type = "proportional",
                      by_region = "nation")
  expect_true("nation" %in% names(s))
  tot <- tapply(s$seats, s$swing, sum)
  expect_true(all(tot == 650))
  eng <- s[s$swing == 0 & s$nation == "England" & s$party == "Lab", "seats"]
  expect_equal(eng, sum(districts_example$winner == "Lab" & districts_example$nation == "England"))
})

test_that("seats_at_swing checks its input", {
  expect_error(seats_at_swing(districts_votes, "Nobody", 1, "margin"),
               class = "ggpolsci_error_swing_party")
  expect_error(seats_at_swing(districts_votes, c("Lab", "Con"), 1, "margin"),
               class = "ggpolsci_error_swing_args")
  expect_error(seats_at_swing(districts_votes, "Lab", NA, "margin"),
               class = "ggpolsci_error_swing_args")
  expect_error(seats_at_swing(districts_votes, "Lab", 1, "banana"), "must be one of")
  expect_error(seats_at_swing(districts_votes[, c("ons_code", "party")], "Lab", 1),
               class = "ggpolsci_error_swing_args")
  expect_error(seats_at_swing(districts_votes, "Lab", 1, by_region = "nope"),
               class = "ggpolsci_error_swing_args")
})

test_that("shares work in place of votes", {
  d <- districts_votes
  d$votes <- NULL
  expect_lt(abs(seats_at_swing(d, "Lab", 0, "margin")$seats - 411), 5)
})

test_that("swing_bands: bands, need and attributes", {
  b <- swing_bands(districts_votes, "Lab", "Con", swing = seq(-15, 15, 0.25))
  expect_equal(nrow(b), 121)
  expect_equal(levels(b$band), c("Lab majority", "Lab largest (hung)",
                                 "Con largest (hung)", "Con majority"))
  expect_equal(attr(b, "type"), "uniform")
  expect_equal(attr(b, "needle"), 0)
  expect_equal(b$seats_a[b$swing == 0], 411)
  expect_equal(as.character(b$band[b$swing == 0]), "Lab majority")
  expect_true(all(b$seats_a + b$seats_b + b$seats_other == 650))
  # a swing to Lab never costs it seats
  expect_false(is.unsorted(b$seats_a))
  expect_false(is.unsorted(rev(b$seats_b)))
  expect_equal(as.character(b$band[1]), "Con majority")
  expect_equal(as.character(tail(b$band, 1)), "Lab majority")
  expect_true("Lab largest (hung)" %in% as.character(b$band) ||
              "Con largest (hung)" %in% as.character(b$band))
  expect_equal(b$need[1], 326L)
})

test_that("swing_bands: non_voting and exclude lower the majority line", {
  b0 <- swing_bands(districts_votes, "Lab", "Con", swing = 0)
  b1 <- swing_bands(districts_votes, "Lab", "Con", swing = 0, non_voting = 1,
                    exclude = "SF")
  expect_equal(b0$need, 326L)
  expect_equal(b1$need, (650 - 1 - 7) %/% 2 + 1L)
  b2 <- swing_bands(districts_votes, "Lab", "Con", swing = 0, type = "proportional")
  expect_equal(unique(b2$type), "proportional")
  expect_error(swing_bands(districts_votes, "Lab", "Lab"), class = "ggpolsci_error_swing_args")
  expect_error(swing_bands(districts_votes, "Lab", "Con", non_voting = -1),
               class = "ggpolsci_error_swing_args")
})

test_that("largest_party: Germany 2025 and the UK 2024", {
  de <- subset(elections_example, country == "DEU")
  l <- largest_party(de, party, size = "seats")
  expect_equal(nrow(l), 1)
  expect_equal(l$party, "CDU")
  expect_equal(l$runner_up, "AfD")
  expect_equal(l$margin_to_second, 164 - 152)
  expect_false(l$tie)
  expect_false(l$incomplete)
  uk <- subset(elections_example, country == "GBR")
  l2 <- largest_party(uk, "party", size = "votes")
  expect_equal(l2$party, "Lab")
  expect_equal(l2$runner_up, "Con")
})

test_that("largest_party leaves out lumped rows and flags ties", {
  d <- data.frame(country = "X", election_date = as.Date("2020-01-01"),
                  party = c("A", "B", "Rest"), seats = c(10, 10, 30),
                  lumped = c(FALSE, FALSE, TRUE))
  l <- largest_party(d, party, ties = "flag")
  expect_equal(l$party, "A")
  expect_true(l$tie)
  expect_equal(l$margin_to_second, 0)
  expect_error(largest_party(d, party, ties = "error"), class = "ggpolsci_error_tie")
  expect_false("tie" %in% names(largest_party(d, party, ties = "first")))
  d$seats[3] <- NA
  d$lumped[3] <- FALSE
  expect_true(largest_party(d, party)$incomplete)
})

test_that("largest_party works on every election of ParlGov", {
  p <- subset(parlgov_elections, country %in% c("DEU", "GBR"))
  l <- largest_party(p, party_name_short, size = "seats")
  expect_equal(nrow(l), nrow(unique(p[, c("country", "election_date")])))
  expect_true(all(l$party != "etc" | is.na(l$party)))
})
