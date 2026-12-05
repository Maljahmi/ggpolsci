# Fix round after the wave-1 review.

test_that("label_party's labeller reads a vector of codes as a set, like the scales", {
  local_party_table()
  both <- c("GBR", "DEU")
  lab <- label_party("english", country = both)
  expect_equal(lab(c("Lab", "SPD", "Con")), c("Labour Party", "Social Democratic Party", "Conservative Party"))
  # the order of the codes does not matter
  expect_equal(label_party("english", country = rev(both))(c("Lab", "SPD")),
               lab(c("Lab", "SPD")))
  d <- data.frame(party = factor(c("Lab", "SPD", "Con"), levels = c("Lab", "SPD", "Con")), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) + ggplot2::geom_col() +
    scale_fill_party(country = both, check = FALSE, labels = lab)
  expect_no_error(ggplot2::ggplot_build(p))
  # a list is still a set (length 1) or one set per value (length n)
  expect_equal(label_party("english", country = list(both))(c("Lab", "SPD")), lab(c("Lab", "SPD")))
  expect_error(label_party(country = list("GBR", "DEU"))(c("Lab", "SPD", "Con")),
               class = "ggpolsci_error_country_length")
})

test_that("coalition_options reads country as a bare column of data", {
  local_party_table()
  de <- data.frame(p = c("SPD", "CDU", "Gr"), s = c(100, 150, 60), iso = "DEU")
  iso <- c("GBR", "GBR", "GBR")  # a global of the same name must not be used
  a <- suppressMessages(coalition_options(de, p, s, country = iso))
  b <- suppressMessages(coalition_options(de, p, s, country = de$iso))
  expect_equal(a, b)
  expect_equal(unique(as.character(a$label)), unique(as.character(
    suppressMessages(coalition_options(de, p, s, country = "DEU"))$label)))
})

test_that("the grayscale check of save_figure sees the colors of a margin map", {
  local_party_table()
  d <- data.frame(x = 1:3, y = 1, winner = c("Lab", "Con", "LD"), margin = c(3, 7, 12))
  d$value <- party_margin(d$winner, d$margin)
  p <- ggplot2::ggplot(d, ggplot2::aes(x, y, fill = value)) + ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR")
  cols <- plot_scale_colors(p)
  expect_gt(length(cols), 0)
  expect_true(all(grepl("^#[0-9A-F]{6}", cols)))
  expect_true(all(grepl("[|]", names(cols))))
})

test_that("max_coalitions = Inf means no cap, and a bad value has its own class", {
  eq <- data.frame(p = paste0("P", 1:10), s = 1)
  expect_no_error(coalition_options(eq, p, s, type = "winning", order = eq$p, max_coalitions = Inf))
  expect_error(coalition_options(eq, p, s, order = eq$p, max_coalitions = 0),
               class = "ggpolsci_error_max_coalitions")
})

test_that("stat_parliament checks majority, majority_label and non_voting from ...", {
  expect_error(stat_parliament(majority = TRUE, majority_label = 3),
               class = "ggpolsci_error_majority_label")
  expect_error(stat_parliament(majority = 1), "`majority = 1`", fixed = TRUE)
  expect_error(stat_parliament(non_voting = -1), class = "ggpolsci_error_non_voting")
  expect_no_error(stat_parliament(majority = TRUE, non_voting = 2))
})

test_that("the Commons case: 650 seats, 11 non-voting, a majority of 320 of 639", {
  d <- data.frame(party = factor(c("Lab", "Con", "Other"), levels = c("Lab", "Con", "Other")),
                  n = c(411, 121, 118))
  expect_equal(sum(d$n), 650)
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(majority = TRUE, non_voting = 11)
  ld <- ggplot2::layer_data(p)
  expect_equal(majority_spec(ld, TRUE, non_voting = 11)$label,
               "Majority: 320 of 639 voting seats")
  b <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, total = 650)) +
    geom_seatbar(majority = TRUE, non_voting = 11)
  lb <- ggplot2::layer_data(b)
  expect_equal(unique(lb$need), 320)
  expect_equal(unique(lb$voting), 639)
})
