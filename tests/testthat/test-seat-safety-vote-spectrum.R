# seat_safety() and vote_spectrum()

test_that("seat_safety() draws one dot for each seat and counts the close ones", {
  d <- data.frame(w = c(rep("Lab", 6), "Con", "Con", "LD"), m = c(0, 0.4, 4.9, 5, 5.2, 30, 1, 9, 12))
  p <- seat_safety(d, w, m, country = "GBR")
  dots <- ggplot2::layer_data(p, 2)
  expect_equal(nrow(dots), nrow(d))
  # no two dots on one place
  expect_false(anyDuplicated(dots[c("x", "y")]) > 0)
  lab <- ggplot2::get_guide_data(p, "y")$.label
  expect_setequal(lab, c("Lab\n6 seats, 3 close", "Con\n2 seats, 1 close", "LD\n1 seat, 0 close"))
  # a close seat is never in a stack outside the shaded band, whatever the largest margin
  x <- ggplot2::layer_data(seat_safety(data.frame(w = "Lab", m = c(4.9, 5, 100)), w, m), 2)$x
  expect_equal(x, c(4.5, 5.5, 99.5))
  # the parties past `top` share a row
  lab <- ggplot2::get_guide_data(seat_safety(d, w, m, country = "GBR", top = 1), "y")$.label
  expect_setequal(lab, c("Lab\n6 seats, 3 close", "Other\n3 seats, 1 close"))
  # all 650 seats of the example
  expect_equal(nrow(ggplot2::layer_data(seat_safety(districts_example, winner, margin, "GBR"), 2)), 650L)
})

test_that("seat_safety() stops on bad input", {
  d <- data.frame(w = c("Lab", "Con"), m = c(1, NA))
  err <- "ggpolsci_error_seat_safety"
  expect_error(seat_safety(d, w, m), class = err)
  expect_error(seat_safety(data.frame(w = NA, m = 1), w, m), class = err)
  expect_error(seat_safety(data.frame(w = "Lab", m = 101), w, m), class = err)
  expect_error(seat_safety(d[0, ], w, m), class = err)
  expect_error(seat_safety(d[1, ], w, m, top = 0), class = err)
  expect_error(seat_safety(d[1, ], w, m, marginal = 200), class = err)
  expect_error(seat_safety(d[1, ], w, m, theme = "x"), "theme")
})

test_that("vote_spectrum() stacks the vote of the latest election by position", {
  p <- vote_spectrum(c("GBR", "DEU"))
  b <- ggplot2::layer_data(p, 1)
  share <- b$ymax - b$ymin
  for (i in 1:2) {
    e <- parlgov_elections[parlgov_elections$country == c("GBR", "DEU")[i], ]
    e <- e[e$election_date == max(e$election_date), ]
    e$lr <- party_table$left_right[match(e$partyfacts_id, party_table$partyfacts_id, incomparables = NA)]
    expect_equal(sum(share[b$PANEL == i & b$xmax < 11]), sum(e$vote_share[!is.na(e$lr)], na.rm = TRUE))
    # with the votes that have no position, a row is all of the vote
    expect_equal(sum(share[b$PANEL == i]), 100)
  }
  expect_match(levels(p$data$row)[1], "^GBR 2024")
  # a large party with no score is named, not dropped, and so is a country with no scores
  nl <- parlgov_elections[parlgov_elections$country == "NLD", ]
  p <- vote_spectrum("NLD", data = nl, before = 2025)
  b <- ggplot2::layer_data(p, 1)
  share <- nl$vote_share[nl$party_name_short == "GL-PvdA" & format(nl$election_date, "%Y") == "2025"]
  # its block is its own share, not all of the votes with no score, and its name says so
  expect_true(any(abs(b$ymax - b$ymin - share)[b$xmin > 12] < 1e-8))
  expect_match(ggplot2::layer_data(p, 3)$label, paste0("GL-PvdA ", round(share), "%"), fixed = TRUE, all = FALSE)
  # a score in the data places it, and is used before the average of a party
  nl$left_right <- ifelse(nl$party_name_short == "GL-PvdA", 3, ifelse(nl$party_name_short == "VVD", 9.5, NA))
  b2 <- ggplot2::layer_data(vote_spectrum("NLD", data = nl, before = 2025), 1)
  expect_equal(sum(b2$ymax - b2$ymin), 100)
  expect_true(any(b2$xmin == 3 - 0.22) && any(b2$xmin == 9.5 - 0.22))
  expect_equal(sum((b2$ymax - b2$ymin)[b2$xmin > 12]), sum((b$ymax - b$ymin)[b$xmin > 12]) - share)
  nl$left_right <- 11
  expect_error(vote_spectrum("NLD", data = nl), "left_right", class = "ggpolsci_error_vote_spectrum")
  expect_match(levels(vote_spectrum("BEL", before = 1920)$data$row), "BEL 1919")
  # an earlier election
  expect_match(levels(vote_spectrum("GBR", before = 2010)$data$row), "^GBR 2010")
})

test_that("vote_spectrum() stops on bad input", {
  err <- "ggpolsci_error_vote_spectrum"
  expect_error(vote_spectrum(), class = err)
  expect_error(vote_spectrum("XYZ"), class = err)
  expect_error(vote_spectrum("GBR", data = data.frame(a = 1)), class = err)
  expect_error(vote_spectrum("GBR", min_label = "a"), class = err)
  expect_error(vote_spectrum("GBR", before = "x"), "before", class = err)
})

test_that("the cabinet chart names its colored parties and leaves gaps blank", {
  p <- ggplot2::autoplot(cabinet_timeline("DEU"))
  expect_match(p$labels$caption, "Blank")
  expect_no_match(ggplot2::autoplot(cabinet_timeline("DEU", from = 1990))$labels$caption, "Blank")
  expect_true(all(c("SPD", "CDU+CSU", "FDP") %in% ggplot2::get_guide_data(p, "fill")$.label))
})
