# Wave 4c charts on the three themes of the seat snapshots: the default, a
# tinted paper and a dark one. Votes to seats (arrows, scatter and ribbon:
# the UK in 2024, Germany in 2025 for the zero-seat parties) and region
# blocks (the UK in 2024, columns and rows).

w4c_snap_themes <- function() {
  list(
    default = theme_polsci(),
    paper = theme_polsci(paper = "#FAF7F2"),
    dark = theme_polsci(ink = "grey90", paper = "grey10")
  )
}
w4c_snap_data <- function(country) {
  d <- elections_example[elections_example$country == country, ]
  d$party <- suppressMessages(party_factor(d$party, country = country))
  d
}
w4c_snap_vote <- function(style) {
  uk <- w4c_snap_data("GBR")
  p <- ggplot2::ggplot(uk, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                        lumped = lumped)) +
    geom_seat_vote(style = style, indices = c("gallagher", "enp")) +
    scale_fill_party(country = "GBR", check = FALSE, guide = "none")
  switch(style,
    arrows = p + ggplot2::labs(x = "Share (%)", y = NULL),
    scatter = p + ggplot2::coord_fixed() + ggplot2::labs(x = "Votes (%)", y = "Seats (%)"),
    ribbon = p + ggplot2::scale_x_continuous(breaks = c(1.55, 5.05),
                                             labels = c("Votes", "Seats")) +
      ggplot2::labs(x = NULL, y = "Share (%)", caption = "Shares, not transfers."))
}
w4c_snap_vote_de <- function() {
  de <- w4c_snap_data("DEU")
  ggplot2::ggplot(de, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                   lumped = lumped)) +
    geom_seat_vote(style = "ribbon") +
    scale_fill_party(country = "DEU", check = FALSE, guide = "none") +
    ggplot2::scale_x_continuous(breaks = c(1.55, 5.05), labels = c("Votes", "Seats")) +
    ggplot2::labs(x = NULL, y = "Share (%)", caption = "Shares, not transfers.")
}
w4c_snap_blocks <- function(orientation) {
  uk <- as.data.frame(table(region = districts_example$region,
                            party = districts_example$winner),
                      responseName = "seats")
  uk <- uk[uk$seats > 0, ]
  uk$party <- suppressMessages(party_factor(as.character(uk$party), country = "GBR"))
  if (orientation == "x") {
    p <- ggplot2::ggplot(uk, ggplot2::aes(x = region, weight = seats, fill = party)) +
      geom_seat_blocks() +
      ggplot2::scale_y_continuous(expand = c(0, 0), breaks = seq(0, 1, by = 0.25))
  } else {
    p <- ggplot2::ggplot(uk, ggplot2::aes(y = region, weight = seats, fill = party)) +
      geom_seat_blocks(orientation = "y") +
      ggplot2::scale_x_continuous(expand = c(0, 0), breaks = seq(0, 1, by = 0.25))
  }
  p + scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
    ggplot2::labs(x = NULL, y = NULL)
}
# drops the axis that holds the layout (ranks, region positions)
w4c_snap_bare <- function(axis) {
  if (axis == "y") {
    ggplot2::theme(axis.text.y = ggplot2::element_blank(),
                   axis.ticks.y = ggplot2::element_blank(),
                   panel.grid.major.y = ggplot2::element_blank())
  } else {
    ggplot2::theme(axis.text.x = ggplot2::element_blank(),
                   axis.ticks.x = ggplot2::element_blank(),
                   panel.grid.major.x = ggplot2::element_blank())
  }
}

for (th in names(w4c_snap_themes())) {
  test_that(paste("votes to seats and region blocks follow the", th, "theme"), {
    theme <- w4c_snap_themes()[[th]]
    expect_doppelganger_skip(paste0("seat-vote-arrows-", th),
                             w4c_snap_vote("arrows") + theme + w4c_snap_bare("y"))
    expect_doppelganger_skip(paste0("seat-vote-scatter-", th),
                             w4c_snap_vote("scatter") + theme)
    expect_doppelganger_skip(paste0("seat-vote-ribbon-", th),
                             w4c_snap_vote("ribbon") + theme)
    expect_doppelganger_skip(paste0("seat-vote-ribbon-de-", th),
                             w4c_snap_vote_de() + theme)
    expect_doppelganger_skip(paste0("seat-blocks-x-", th),
                             w4c_snap_blocks("x") + theme + w4c_snap_bare("x"))
    expect_doppelganger_skip(paste0("seat-blocks-y-", th),
                             w4c_snap_blocks("y") + theme + w4c_snap_bare("y"))
  })
}
