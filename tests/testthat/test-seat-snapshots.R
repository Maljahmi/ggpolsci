# Seat charts and the margin map on three themes: the default, a tinted paper
# and a dark one. The outline, the majority line and the labels follow the
# theme's paper and ink.

snap_themes <- function() {
  list(
    default = theme_polsci(),
    paper = theme_polsci(paper = "#FAF7F2"),
    dark = theme_polsci(ink = "grey90", paper = "grey10")
  )
}
bare <- function() {
  ggplot2::theme(axis.text = ggplot2::element_blank(),
                 axis.ticks = ggplot2::element_blank(),
                 panel.grid = ggplot2::element_blank())
}
snap_arc <- function() {
  uk <- data.frame(party = c("Lab", "Con", "LD", "SNP", "GP"), n = c(411, 121, 72, 9, 4))
  uk$party <- party_factor(uk$party, country = "GBR")
  ggplot2::ggplot(uk, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(majority = TRUE) +
    scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
    ggplot2::labs(x = NULL, y = NULL)
}
snap_arc_label <- function(...) {
  uk <- data.frame(party = c("Lab", "Con", "LD", "SNP", "GP"), n = c(411, 121, 72, 9, 4))
  uk$party <- party_factor(uk$party, country = "GBR")
  ggplot2::ggplot(uk, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(...) +
    scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
    ggplot2::labs(x = NULL, y = NULL)
}
snap_grid <- function() {
  council <- data.frame(party = c("Lab", "Con", "LD"), n = c(30, 15, 6))
  council$party <- party_factor(council$party, country = "GBR")
  ggplot2::ggplot(council, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(type = "grid", majority = TRUE) +
    scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
    ggplot2::labs(x = NULL, y = NULL)
}
snap_bar <- function() {
  coal <- data.frame(
    party = factor(c("SPD", "CDU", "CSU", "B90/Gr", "SPD"),
                   levels = c("B90/Gr", "SPD", "CDU", "CSU")),
    seats = c(120, 164, 44, 85, 120),
    option = rep(c("SPD + CDU/CSU", "B90/Gr + SPD"), c(3, 2)),
    chamber = 630
  )
  ggplot2::ggplot(coal, ggplot2::aes(seats = seats, fill = party, y = option, total = chamber)) +
    geom_seatbar(majority = TRUE) +
    scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
    ggplot2::labs(x = "Seats", y = NULL)
}
snap_margin <- function() {
  d <- expand.grid(x = 1:5, y = 1:4)
  d$winner <- party_factor(rep(c("Lab", "Lab", "Con", "LD", "Lab"), 4), country = "GBR")
  d$margin <- c(2, 8, 14, 4, 11, 6, 1, 20, 9, 3, 16, 7, 12, 25, 0.5, 5, 18, 3, 13, 9)
  d$result <- party_margin(d$winner, d$margin)
  # Con wins no seat by 5 to 10 points, yet its key for that bin is drawn by
  # the scale's own legend, with no show.legend = TRUE
  stopifnot(!any(d$winner == "Con" & d$margin >= 5 & d$margin < 10))
  ggplot2::ggplot(d, ggplot2::aes(x, y, fill = result)) +
    ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR", check = FALSE) +
    ggplot2::coord_equal() +
    ggplot2::labs(x = NULL, y = NULL)
}

for (th in names(snap_themes())) {
  test_that(paste("seat charts and the margin map follow the", th, "theme"), {
    theme <- snap_themes()[[th]] + bare()
    expect_doppelganger_skip(paste0("arc-", th), snap_arc() + theme)
    expect_doppelganger_skip(paste0("grid-", th), snap_grid() + theme)
    expect_doppelganger_skip(paste0("bar-", th), snap_bar() + snap_themes()[[th]])
    expect_doppelganger_skip(paste0("margin-", th), snap_margin() + theme)
  })
}

test_that("the majority label with non_voting, a template and no label", {
  theme <- theme_polsci() + bare()
  expect_doppelganger_skip("arc-non-voting", snap_arc_label(majority = TRUE, non_voting = 8) + theme)
  expect_doppelganger_skip("arc-label-template",
    snap_arc_label(majority = 2 / 3, majority_label = "{need} seats of {total}") + theme)
  expect_doppelganger_skip("arc-label-false",
    snap_arc_label(majority = TRUE, majority_label = FALSE) + theme)
})
