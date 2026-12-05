# Wave 4b charts on the three themes of the seat snapshots: the default, a
# tinted paper and a dark one. The ghost ring (Bundestag 2025 inside the
# seats of 2021), its print form with ticks only, and coalition brackets.

w4b_snap_themes <- function() {
  list(
    default = theme_polsci(),
    paper = theme_polsci(paper = "#FAF7F2"),
    dark = theme_polsci(ink = "grey90", paper = "grey10")
  )
}
w4b_snap_bare <- function() {
  ggplot2::theme(axis.text = ggplot2::element_blank(),
                 axis.ticks = ggplot2::element_blank(),
                 panel.grid = ggplot2::element_blank())
}
# Germany: parties with seats in 2025 or in 2021, in left-right order
w4b_snap_de <- function() {
  de <- subset(elections_example, country == "DEU" & !lumped)
  de <- de[de$seats > 0 | (!is.na(de$seats_prev) & de$seats_prev > 0), ]
  de$party <- droplevels(suppressMessages(party_factor(de$party, country = "DEU")))
  de
}
w4b_snap_ghost <- function(ghost) {
  de <- w4b_snap_de()
  ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party, seats_prev = seats_prev)) +
    geom_parliament(ghost = ghost, majority = TRUE) +
    scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
    ggplot2::labs(x = NULL, y = NULL,
                  caption = paste0("Ring: seats after the 2021 election (",
                                   sum(de$seats_prev, na.rm = TRUE), " seats)"))
}
# The two smallest coalitions without the AfD; the second is not seated
# together (the SPD sits between its parties)
w4b_snap_bracket <- function() {
  de <- w4b_snap_de()
  de <- de[de$seats > 0, ]
  de$party <- droplevels(de$party)
  co <- suppressMessages(coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                                           blocs = list("CDU/CSU" = c("CDU", "CSU"))))
  ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament() +
    geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party, seats = seats),
                            data = co, parliament = de) +
    scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
    ggplot2::labs(x = NULL, y = NULL)
}

for (th in names(w4b_snap_themes())) {
  test_that(paste("the ghost ring, its ticks and the brackets follow the", th, "theme"), {
    theme <- w4b_snap_themes()[[th]]
    expect_doppelganger_skip(paste0("ghost-ring-", th),
                             w4b_snap_ghost("ring") + theme + w4b_snap_bare())
    expect_doppelganger_skip(paste0("ghost-ticks-", th),
                             w4b_snap_ghost("ticks") + theme + w4b_snap_bare())
    expect_doppelganger_skip(paste0("brackets-", th),
                             w4b_snap_bracket() + theme + w4b_snap_bare())
  })
}
