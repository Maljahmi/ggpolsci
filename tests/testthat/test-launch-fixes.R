# Launch-review fixes: theme_seats(), a single country string as `data`,
# neutral names in the party scales, the short readability message.

test_that("theme_seats() blanks axes and grid, keeps the legend at the bottom", {
  th <- theme_seats()
  expect_s3_class(th, "theme")
  expect_s3_class(th$axis.text, "element_blank")
  expect_s3_class(th$axis.title, "element_blank")
  expect_s3_class(th$axis.ticks, "element_blank")
  expect_s3_class(th$panel.grid, "element_blank")
  expect_equal(th$legend.position, "bottom")
  # arguments go to theme_polsci()
  expect_equal(theme_seats(base_size = 14)$text$size, 14)
  uk <- data.frame(party = c("Lab", "Con"), seats = c(411, 121))
  p <- ggplot2::ggplot(uk, ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament() + theme_seats()
  expect_no_error(ggplot2::ggplot_build(p))
})

test_that("a single string as data is the country", {
  expect_equal(party_history("GBR", from = 2010), party_history(country = "GBR", from = 2010))
  expect_equal(party_system("DEU", from = 2005), party_system(country = "DEU", from = 2005))
  expect_equal(cabinet_timeline("DEU", from = 2015), cabinet_timeline(country = "DEU", from = 2015))
  # existing calls still work
  expect_s3_class(party_history(parlgov_elections, "GBR", from = 2010), "ggpolsci_history")
  # a string that is not a country still gives the usual error
  expect_error(party_history("XXX"), "no rows for country", class = "ggpolsci_error_history_args")
  # a bad `data` with no country still errors
  expect_error(party_history(1), "`data` must be a data frame")
})

test_that("neutral names get the neutral gray with no message", {
  d <- data.frame(party = c("Independent", "Ind", "Speaker", "Other", "Others"), v = 1:5)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party()
  expect_no_message(b <- ggplot2::ggplot_build(p))
  expect_equal(unique(b$data[[1]]$fill), neutral_party_color())
  expect_equal(neutral_party_color(), theme_mix("black", "white", 0.7))
  # a real party beside them keeps its color and the check stays quiet about the grays
  d2 <- data.frame(party = c("Lab", "Independent", "Other"), v = 1:3)
  p2 <- ggplot2::ggplot(d2, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party(country = "GBR")
  expect_no_message(ggplot2::ggplot_build(p2))
})

test_that("the readability message lists two pairs and points to check_colorblind()", {
  tbl <- fixture_table()[rep(1, 6), ]
  tbl$partyfacts_id <- 9501:9506
  tbl$name_short <- tbl$name_english <- tbl$name_native <- paste0("P", 1:6)
  tbl$aliases <- NA
  local_party_table(tbl)
  d <- data.frame(party = factor(paste0("P", 1:6), levels = paste0("P", 1:6)), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party()
  msg <- testthat::capture_messages(ggplot2::ggplot_build(p))
  expect_length(msg, 1)
  expect_match(msg, "and 13 more; run check_colorblind() for the list", fixed = TRUE)
  expect_equal(lengths(regmatches(msg, gregexpr("look alike", msg))), 2L)
})

test_that("the cabinet chart has a y-axis title", {
  p <- ggplot2::autoplot(cabinet_timeline(country = "DEU", from = 2015))
  expect_equal(ggplot2::get_labs(p)$y, "Share of the cabinet's seats")
})

test_that("Lithuania 2024 is not in the newer rows", {
  e <- parlgov_elections
  expect_false(any(e$country == "LTU" & e$election_date >= as.Date("2024-01-01")))
  nw <- e[e$source != "ParlGov 2024 Release", ]
  expect_equal(nrow(unique(nw[, c("country", "election_date")])), 37L)
  expect_equal(length(unique(nw$country)), 31L)
})
