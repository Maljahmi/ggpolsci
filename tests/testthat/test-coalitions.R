lcrx <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
labels_of <- function(co) levels(droplevels(co$coalition))
test_that("minimal winning coalitions (L C R X)", {
  co <- coalition_options(lcrx, p, s, order = c("L", "C", "R", "X"))
  expect_setequal(unique(co$label), c("L + R", "R + X", "L + X"))
  expect_equal(unique(co$label[co$is_minimum]), "R + X")      # 53 seats
  expect_true(all(is.na(co$range)))                           # order = gives positions
  expect_equal(labels_of(co), c("R + X", "L + R", "L + X"))   # largest last, so on top
})
test_that("minimal connected winning is not a subset of minimal", {
  co <- coalition_options(lcrx, p, s, type = "connected", order = c("L", "C", "R", "X"))
  expect_setequal(unique(co$label), c("L + C + R", "R + X"))
  expect_false(any(co$is_minimal_winning[co$label == "L + C + R"]))
})
test_that("a single-party majority is included", {
  d <- data.frame(p = c("A", "B", "C"), s = c(60, 30, 10))
  expect_equal(unique(coalition_options(d, p, s, order = c("A", "B", "C"))$label), "A")
  w <- coalition_options(d, p, s, type = "winning", order = c("A", "B", "C"))
  expect_equal(length(unique(w$label)), 4)
  expect_equal(sum(!w$oversized[!duplicated(w$coalition)]), 1)
})
test_that("Germany 2025 with the CDU/CSU bloc and the AfD excluded", {
  de <- subset(elections_example, country == "DEU")
  bl <- list("CDU/CSU" = c("CDU", "CSU"))
  co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD", blocs = bl)
  expect_setequal(unique(co$label), c("SPD + CDU/CSU", "Linke + B90/Gr + CDU/CSU"))
  big <- co[co$label == "SPD + CDU/CSU", ]
  expect_equal(as.character(big$party), c("SPD", "CDU", "CSU"))
  expect_equal(unique(big[, c("total_seats", "chamber_seats", "need", "seats_over_majority")]),
               data.frame(total_seats = 328, chamber_seats = 630, need = 316, seats_over_majority = 12),
               ignore_attr = TRUE)
  expect_equal(unique(big$range), 7.3 - 3.6)                  # member scores, not the bloc mean
  expect_true(all(big$is_minimum))
  expect_message(cn <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                                         blocs = bl, type = "connected"),
                 "SSW", class = "ggpolsci_unscored")
  expect_equal(unique(cn$label), "SPD + CDU/CSU")
})
test_that("ties, empty results and bad input", {
  gb <- data.frame(p = c("Con", "DUP", "Lab"), s = c(300, 10, 340))
  expect_message(coalition_options(gb, p, s, country = "GBR"), class = "ggpolsci_tied_scores")
  expect_message(none <- coalition_options(lcrx, p, s, exclude = c("L", "X"), order = lcrx$p),
                 class = "ggpolsci_no_coalition")
  expect_equal(nrow(none), 0)
  expect_equal(names(none)[1:3], c("coalition", "label", "party"))
  expect_error(coalition_options(rbind(lcrx, lcrx[1, ]), p, s, order = lcrx$p), "once")
  expect_error(coalition_options(data.frame(p = c("A", NA), s = 1:2), p, s), "`party` has NA")
  expect_error(coalition_options(data.frame(p = c("A", "B"), s = c(3, NA)), p, s), "`seats` has NA")
  many <- data.frame(p = paste0("P", 1:21), s = 1)
  expect_error(coalition_options(many, p, s), "max_parties")
  expect_no_error(coalition_options(many, p, s, type = "connected", order = many$p))
})
test_that("a factor party column gives the same result as text", {
  f <- transform(lcrx, p = factor(p, levels = c("X", "R", "C", "L")))
  expect_equal(coalition_options(f, p, s, order = c("L", "C", "R", "X")),
               coalition_options(lcrx, p, s, order = c("L", "C", "R", "X")))
})
test_that("a bloc with an unscored member is unscored, and partial order counts as unscored", {
  de <- subset(elections_example, country == "DEU")
  expect_message(cn <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                                         blocs = list(North = c("SPD", "SSW")), type = "connected"),
                 "North", class = "ggpolsci_unscored")
  expect_false(any(grepl("North", cn$label)))
  expect_message(coalition_options(lcrx, p, s, type = "connected", order = c("L", "C", "R")),
                 "X", class = "ggpolsci_unscored")
})

# Fix round 1
test_that("connected: the empty-result message says connected and points to minimal", {
  expect_message(none <- coalition_options(lcrx, p, s, type = "connected", exclude = "R",
                                           order = lcrx$p),
                 "no connected coalition reaches the majority.*type = \"minimal\"",
                 class = "ggpolsci_no_coalition")
  expect_equal(nrow(none), 0)                                 # L + X wins, but R splits the line
})
test_that("max_parties is capped at 25", {
  expect_error(coalition_options(lcrx, p, s, order = lcrx$p, max_parties = 26), "25")
  many <- data.frame(p = paste0("P", 1:21), s = 1)
  expect_error(coalition_options(many, p, s), "up to 25")
})
test_that("the majority error never offers FALSE", {
  e <- tryCatch(coalition_options(lcrx, p, s, order = lcrx$p, majority = "x"),
                error = function(e) conditionMessage(e))
  expect_no_match(e, "FALSE")
  expect_error(coalition_options(lcrx, p, s, order = lcrx$p, majority = FALSE), "cannot be FALSE")
})
test_that("a name not in the party table gets the not-found message, and only that", {
  de <- subset(elections_example, country == "DEU")
  de$party[de$party == "SPD"] <- "SPDD"
  expect_message(coalition_options(de, party, seats, country = "DEU", exclude = "AfD"),
                 "SPDD", class = "ggpolsci_unmatched")
  unscored <- character()
  withCallingHandlers(
    coalition_options(de, party, seats, country = "DEU", exclude = "AfD", type = "connected"),
    ggpolsci_unscored = function(m) {
      unscored <<- c(unscored, conditionMessage(m))
      invokeRestart("muffleMessage")
    },
    message = function(m) invokeRestart("muffleMessage"))
  expect_length(unscored, 1)
  expect_match(unscored, "SSW")
  expect_no_match(unscored, "SPDD")
})
test_that("excluding a bloc looks only at members with seats", {
  d <- data.frame(p = c("A", "B", "C", "D"), s = c(40, 0, 35, 25))
  expect_no_error(co <- coalition_options(d, p, s, blocs = list(AB = c("A", "B")),
                                          exclude = "A", order = d$p))
  expect_equal(unique(co$label), "C + D")
})
test_that("names with \" + \" are errors", {
  expect_error(coalition_options(data.frame(p = c("A + B", "C"), s = c(60, 40)), p, s,
                                 order = c("A + B", "C")), " [+] ")
  expect_error(coalition_options(lcrx, p, s, blocs = list("L + C" = c("L", "C"))), " [+] ")
})
test_that("vote-sized seats give the same coalitions, fast", {
  skip_on_cran()                                              # a wall-clock bound
  big <- transform(lcrx, s = s * 5e5)                         # 50 million in all
  for (ty in c("minimal", "connected", "winning")) {
    small <- coalition_options(lcrx, p, s, type = ty, order = lcrx$p)
    t <- system.time(large <- coalition_options(big, p, s, type = ty, order = lcrx$p))
    expect_lt(t[["elapsed"]], 2)
    expect_equal(large$coalition, small$coalition)
    expect_equal(large$is_minimum, small$is_minimum)
    expect_equal(large$total_seats, small$total_seats * 5e5)
  }
})

# Final fix wave
test_that("without country, an ambiguous name points to country = and order =", {
  e <- tryCatch(coalition_options(lcrx, p, s), error = function(e) conditionMessage(e))
  expect_match(e, "country =", fixed = TRUE)
  expect_match(e, "order =", fixed = TRUE)
})
test_that("without country, scores from the table give a message naming the countries", {
  two <- data.frame(p = c("AfD", "Con", "B90/Gr"), s = c(40, 35, 25))
  expect_message(coalition_options(two, p, s), "DEU, GBR", class = "ggpolsci_score_countries")
  one <- data.frame(p = c("AfD", "B90/Gr", "Linke"), s = c(40, 35, 25))
  expect_message(coalition_options(one, p, s), "DEU", class = "ggpolsci_score_countries")
  expect_no_message(coalition_options(one, p, s, country = "DEU"), class = "ggpolsci_score_countries")
  expect_no_message(coalition_options(one, p, s, order = one$p), class = "ggpolsci_score_countries")
})
test_that("a quoted column name is an error with the bare-name hint", {
  expect_error(coalition_options(lcrx, "p", "s"), "bare name")
  expect_error(coalition_options(lcrx[1, ], "p", s), "bare name")
})
test_that("a factor party column gives the same result as text with the party table", {
  de <- subset(elections_example, country == "DEU")
  fd <- transform(de, party = factor(party, levels = rev(party)))
  bl <- list("CDU/CSU" = c("CDU", "CSU"))
  expect_equal(coalition_options(fd, party, seats, country = "DEU", exclude = "AfD", blocs = bl),
               coalition_options(de, party, seats, country = "DEU", exclude = "AfD", blocs = bl))
})
