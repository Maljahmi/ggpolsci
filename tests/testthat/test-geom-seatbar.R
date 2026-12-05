de <- data.frame(party = factor(c("SPD", "CDU", "CSU"), levels = c("SPD", "CDU", "CSU")),
                 seats = c(120, 164, 44), bar = "SPD + CDU/CSU", chamber = 630)
test_that("parties stack from x = 0 in factor order", {
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party, y = bar, total = chamber)) +
    geom_seatbar(majority = TRUE)
  ld <- ggplot2::layer_data(p)
  expect_equal(ld$xmin, c(0, 120, 284))
  expect_equal(ld$xmax, c(120, 284, 328))
  expect_equal(unique(ld$need), 316)                       # from total = 630
  expect_doppelganger_skip("seatbar-coalition", p + theme_polsci())
})
test_that("without total the majority counts from the bar's own seats", {
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) + geom_seatbar(majority = TRUE)
  expect_equal(unique(ggplot2::layer_data(p)$need), 165)   # floor(328 / 2) + 1
  expect_equal(unique(ggplot2::layer_data(p)$y), 1)
})
test_that("the tick sits in the middle of the seat that reaches the majority", {
  expect_equal(seatbar_tick_x(316, 630, FALSE), 315.5)
  expect_equal(seatbar_tick_x(316, 630, TRUE), 100 * 315.5 / 630)
})
test_that("share = TRUE gives 0-100 per bar, each bar its own need", {
  two <- data.frame(ch = rep(c("GBR", "DEU"), c(2, 2)), party = c("Lab", "Con", "SPD", "CDU"),
                    seats = c(411, 239, 300, 436), total = rep(c(650, 736), c(2, 2)))
  ld <- ggplot2::layer_data(ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party,
                                                              y = ch, total = total)) +
                              geom_seatbar(majority = TRUE, share = TRUE))
  expect_equal(max(ld$xmax), 100)
  expect_setequal(unique(ld$need), c(326, 369))
})
test_that("repeated parties are counted per bar, and bad totals are errors", {
  co <- data.frame(party = c("A", "B", "A", "C"), seats = c(5, 3, 5, 2), y = c("x", "x", "y", "y"))
  expect_no_message(ggplot2::layer_data(ggplot2::ggplot(co, ggplot2::aes(seats = seats, fill = party, y = y)) +
                                          geom_seatbar()), class = "ggpolsci_repeated_party")
  bad <- transform(de, chamber = 300)                      # total below the bar's 328 seats
  expect_error(ggplot2::layer_data(ggplot2::ggplot(bad, ggplot2::aes(seats = seats, fill = party, total = chamber)) +
                                     geom_seatbar()), "is below the 328 seats")
})
test_that("facets get their own need, and labels have room in the panel", {
  fd <- data.frame(ch = rep(c("a", "b"), c(2, 2)), party = c("A", "B", "A", "B"), seats = c(6, 4, 30, 20))
  lf <- ggplot2::layer_data(ggplot2::ggplot(fd, ggplot2::aes(seats = seats, fill = party)) +
                              geom_seatbar(majority = TRUE) + ggplot2::facet_wrap(~ch))
  expect_equal(unique(lf$need[lf$PANEL == 1]), 6)
  expect_equal(unique(lf$need[lf$PANEL == 2]), 26)
  one <- ggplot2::layer_data(ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
                               geom_seatbar(majority = TRUE))
  expect_gte(max(one$yend), max(one$ymax) + 0.7)            # shared label above the bar
  expect_error(ggplot2::layer_data(ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
                                     geom_seatbar(majority = "yes")), "geom_seatbar[(][)]")
})

sb <- function(d, ...) {
  ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, total = chamber)) + geom_seatbar(...)
}
test_that("total errors are told apart", {
  vary <- transform(de, chamber = c(630, 630, 600))
  expect_error(ggplot2::layer_data(sb(vary)), "varies inside one bar")
  na_tot <- transform(de, chamber = c(630, NA, 630))
  expect_error(ggplot2::layer_data(sb(na_tot)), "no missing values")
  chr_tot <- transform(de, chamber = "630")
  expect_error(ggplot2::layer_data(sb(chr_tot)), "must be whole numbers")
})
test_that("a need above the total is an error", {
  small <- transform(de, chamber = 330)
  expect_error(ggplot2::layer_data(sb(small, majority = 400)), "400 seats, more than the 330 seats in a bar")
})
test_that("Threshold is the label word for any majority but TRUE", {
  expect_equal(majority_text(316, 630, TRUE), "Majority: 316 of 630")
  expect_equal(majority_text(315, 630, 0.5), "Threshold: 315 of 630")
  expect_equal(majority_text(1, 5, 1), "Threshold: 1 of 5")
  ld <- ggplot2::layer_data(sb(de, majority = 0.3))
  expect_equal(unique(ld$need), 189)
  expect_equal(majority_text(unique(ld$need), unique(ld$total), 0.3), "Threshold: 189 of 630")
})
test_that("a party repeated within one bar gives the message with map y advice", {
  co <- data.frame(party = c("A", "A", "B"), seats = c(5, 3, 2))
  expect_message(ggplot2::layer_data(ggplot2::ggplot(co, ggplot2::aes(seats = seats, fill = party)) +
                                       geom_seatbar()),
                 "more than one row in a bar: A[.] To show separate bars, map `y`",
                 class = "ggpolsci_repeated_party")
})
test_that("per-bar labels get room after the tick, and the plot draws", {
  d <- data.frame(party = c("A", "B"), seats = c(8, 8), bar = c("x", "y"), chamber = c(100, 80))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, y = bar, total = chamber)) +
    geom_seatbar(majority = TRUE)
  ld <- ggplot2::layer_data(p)
  expect_false(length(unique(ld$need)) == 1)
  tick <- seatbar_tick_x(ld$need, ld$total, FALSE)
  max_end <- pmax(ld$xmax, tick)
  expect_true(all(ld$xend >= max_end + 0.45 * max(max_end) - 1e-9))
  expect_no_error(ggplot2::ggplotGrob(p))
})
test_that("coord_flip() is an error when the plot is drawn", {
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
    geom_seatbar(majority = TRUE) + ggplot2::coord_flip()
  expect_error(ggplot2::ggplotGrob(p), "geom_seatbar[(][)]: does not work with coord_flip[(][)]")
})

# Final fix wave
test_that("a Date y gets bars sized to the gap between them", {
  d <- data.frame(party = rep(c("Lab", "Con"), 2), seats = c(202, 365, 411, 121),
                  date = as.Date(rep(c("2019-12-12", "2024-07-04"), each = 2)), chamber = 650)
  ld <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, y = date,
                                                            total = chamber)) +
                              geom_seatbar(majority = TRUE))
  gap <- diff(sort(unique(ld$y)))
  expect_gt(min(ld$ymax - ld$ymin), 0.8 * gap)
  expect_gte(max(ld$yend), max(ld$ymax) + 0.7 * gap)       # room for the label, in the same units
})
test_that("the tick is the two-tone line of the arc: ink dashes on a paper band", {
  withr::local_pdf(NULL)
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party, total = chamber)) +
    geom_seatbar(majority = TRUE)
  kids <- ggplot2::layer_grob(p)[[1]]$children
  line <- Filter(function(k) inherits(k, "ggpolsci_majority_line"), kids)
  expect_length(line, 1)
  segs <- line[[1]]$children
  expect_true(all(vapply(segs, function(k) inherits(k, "segments"), TRUE)))
  expect_equal(unname(vapply(segs, function(k) k$gp$lwd, numeric(1))), c(3.5, 1.2))
  expect_equal(unname(vapply(segs, function(k) k$gp$col, "")), c("white", "black"))
  expect_equal(segs[[2]]$gp$lty, 2)
})
test_that("total must be whole numbers of 1 or more, and a low total names its bar", {
  for (bad in list(Inf, 630.5, 0)) {
    expect_error(ggplot2::layer_data(sb(transform(de, chamber = bad))),
                 "`total` must be whole numbers of 1 or more, with no missing values", fixed = TRUE)
  }
  two <- rbind(transform(de, bar = "a"), transform(de, bar = "b", chamber = 300))
  expect_error(ggplot2::layer_data(ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, y = bar,
                                                                     total = chamber)) +
                                     geom_seatbar()),
               "below the 328 seats of bar 2 (counted from the bottom)", fixed = TRUE)
})
test_that("only majority = TRUE is labeled Majority", {
  expect_equal(majority_text(316, 630, TRUE), "Majority: 316 of 630")
  expect_equal(majority_text(420, 630, 2 / 3), "Threshold: 420 of 630")
  expect_equal(majority_text(316, 630, 316), "Threshold: 316 of 630")
  withr::local_pdf(NULL)
  g <- ggplot2::layer_grob(sb(de, majority = 2 / 3))[[1]]
  texts <- Filter(function(k) inherits(k, "text"), g$children)
  expect_equal(texts[[1]]$label, "Threshold: 420 of 630")
})
