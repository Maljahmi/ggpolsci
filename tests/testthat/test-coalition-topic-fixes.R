# Wave 3 fix round (review findings I-1 to I-5 and the minors).

test_that("I-1: the coalition topics are in _pkgdown.yml", {
  path <- testthat::test_path("..", "..", "_pkgdown.yml")
  skip_if_not(file.exists(path))
  txt <- paste(readLines(path, warn = FALSE), collapse = "\n")
  for (t in c("power_index", "median_party", "autoplot.ggpolsci_coalitions")) {
    expect_match(txt, t, fixed = TRUE)
  }
})

test_that("I-2: Droop with votes fewer than seats, and classed quota errors", {
  r <- allocate_seats(c(A = 60, B = 40), 630, "droop")
  expect_equal(sum(r$seats), 630)
  expect_equal(r$seats, c(378, 252))   # 60/101*630 and 40/101*630 by remainder
  # whole votes with a sensible quota keep the +1 (textbook Droop)
  lrv <- c(Yellow = 47000, White = 16000, Red = 15800, Green = 12000, Blue = 6100, Pink = 3100)
  expect_equal(sum(allocate_seats(lrv, 10, "droop")$seats), 10)
  expect_error(allocate_seats(c(A = 1.5, B = 1.5), 1, "droop"), class = "ggpolsci_error_quota")
  expect_error(allocate_seats(c(A = 0, B = 0), 5), class = "ggpolsci_error_votes")
  expect_error(allocate_seats(c(A = 0, B = 0), 5), "all 0")
  expect_error(allocate_seats(c(A = 10, B = 5), 5, threshold = 99),
               class = "ggpolsci_error_no_party_passes")
})

test_that("I-3: unlisted votes count as a lumped row", {
  d <- data.frame(party = c("A", "B", "Others"), votes = c(40, 30, 10), seats = c(6, 4, 0),
                  vv = 100)
  expect_error(election_indices(d, party, votes, seats, vv), class = "ggpolsci_error_lumped_party")
  b <- election_indices(d, party, votes, seats, vv, others = "bounds")
  # lumped 10 + unlisted 20 = 30 percent as one party
  expect_equal(b$enp_votes_lower, 1 / (0.4^2 + 0.3^2 + 0.3^2))
  expect_equal(b$enp_votes_upper, 1 / (0.4^2 + 0.3^2))
  d0 <- data.frame(party = c("A", "B"), votes = c(40, 60), seats = c(4, 6), vv = 100)
  expect_no_error(election_indices(d0, party, votes, seats, vv))
  d1 <- data.frame(party = c("A", "B"), votes = c(40, 30), seats = c(6, 4), vv = 100)
  expect_error(election_indices(d1, party, votes, seats, vv), class = "ggpolsci_error_lumped_party")
  expect_equal(election_indices(d1, party, votes, seats, vv, others = "bounds")$enp_votes_lower,
               1 / (0.4^2 + 0.3^2 + 0.3^2))
})

test_that("minors: Golosov in bounds mode, zero listed votes", {
  d <- data.frame(party = c("A", "B", "Others"), votes = c(30, 10, 60), seats = c(5, 3, 2))
  g <- election_indices(d, party, votes, seats, others = "bounds")$golosov
  # largest share is the lumped row's 0.6
  expect_equal(g, 0.3 / (0.3 + 0.36 - 0.09) + 0.1 / (0.1 + 0.36 - 0.01) + 1)
  z <- data.frame(party = c("A", "B"), votes = c(0, 0), seats = c(5, 5), vv = 100)
  expect_error(election_indices(z, party, votes, seats, vv), class = "ggpolsci_error_votes")
})

test_that("I-4: median_party flags an imputed score that could change the median", {
  local_once_messages()
  tbl <- pc_table()
  local_party_table(tbl)
  # three made-up parties placed with `order =` have no imputed scores
  g <- data.frame(p = c("A", "B", "C"), s = c(3, 4, 6))
  expect_false(median_party(g, p, s, order = c("A", "B", "C"))$imputed)
  # Germany: the AfD's family-level score decides the median (see test-w3c.R)
  de <- subset(elections_example, country == "DEU")
  r <- suppressMessages(median_party(de, party, seats, country = "DEU"))
  expect_true(r$imputed)
})

test_that("I-5: autoplot takes `theme` and keeps the grid hidden", {
  de <- subset(elections_example, country == "DEU" & seats > 0)
  co <- suppressMessages(coalition_options(de, party, seats, country = "DEU", exclude = "AfD"))
  dark <- theme_polsci(ink = "grey90", paper = "grey10")
  p <- ggplot2::autoplot(co, theme = dark)
  expect_s3_class(p@theme$panel.grid, "ggplot2::element_blank")
  pb <- ggplot2::autoplot(co, type = "bars", theme = dark)
  expect_s3_class(pb@theme$panel.grid.major.y, "ggplot2::element_blank")
  expect_error(ggplot2::autoplot(co, theme = "dark"), "theme")
  expect_equal(unique(over_label(c(0, 3, 12))), c("exactly majority", "+3 over", "+12 over"))
})

test_that("minors: party_lump with ambiguous names, extra conflicts and alpha", {
  d <- data.frame(p = c("L", "R", "Zq"), s = c(50, 40, 10))
  expect_no_error(suppressMessages(party_lump(d$p, d$s, min = 5)))
  expect_error(party_colors("Lab", country = "GBR", extra = c(Labour = "#336699")),
               class = "ggpolsci_error_extra_conflict")
  expect_error(party_colors("Zq", extra = c(Zq = "#33669980")), class = "ggpolsci_error_extra_color")
  expect_equal(unname(party_colors("Zq", extra = c(Zq = "#336699"))), "#336699")
})

test_that("minors: party_change says when all votes are 0", {
  local_once_messages()
  a <- data.frame(party = c("A", "B"), seats = c(5, 5), votes = c(10, 10))
  b <- data.frame(party = c("A", "B"), seats = c(5, 5), votes = c(0, 0))
  expect_message(ch <- party_change(a, b, party, seats, votes, by = "party"),
                 class = "ggpolsci_message_zero_votes")
  expect_true(is.na(volatility(ch)$total))
})
