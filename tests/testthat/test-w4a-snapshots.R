# Wave 4a charts on the three themes of the seat snapshots: the default, a
# tinted paper and a dark one. The fade, the ink outline of the black CDU on
# the dark paper, the benches and the tug of war.

w4_snap_themes <- function() {
  list(
    default = theme_polsci(),
    paper = theme_polsci(paper = "#FAF7F2"),
    dark = theme_polsci(ink = "grey90", paper = "grey10")
  )
}
w4_bare <- function() {
  ggplot2::theme(axis.text = ggplot2::element_blank(),
                 axis.ticks = ggplot2::element_blank(),
                 panel.grid = ggplot2::element_blank())
}
w4_de <- function() {
  de <- subset(elections_example, country == "DEU" & seats > 0)
  de$party <- suppressMessages(party_factor(de$party, country = "DEU"))
  de
}
# Germany 2025: the cabinet (CDU, CSU, SPD) in full color, the rest faded
w4_snap_status <- function() {
  de <- w4_de()
  de$cabinet <- de$party %in% c("CDU", "CSU", "SPD")
  ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party, status = cabinet)) +
    geom_parliament(majority = TRUE) +
    scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
    ggplot2::labs(x = NULL, y = NULL)
}
# United Kingdom 2024 on Westminster benches: Labour governs, the Speaker at
# the head, 11 seats that do not vote
w4_snap_benches <- function() {
  uk <- subset(elections_example, country == "GBR" & seats > 0)
  uk$side <- ifelse(uk$party == "Lab", "government",
                    ifelse(uk$party == "Speaker", "speaker", "opposition"))
  uk$party <- factor(uk$party, levels = uk$party)
  known <- setdiff(levels(uk$party), c("Independent", "Speaker"))
  # TUV is not in the party table: it gets the gray of parties not found
  cols <- c(suppressMessages(party_colors(known, country = "GBR")),
            Independent = "grey75", Speaker = "grey45")
  names(cols) <- c(known, "Independent", "Speaker")
  ggplot2::ggplot(uk, ggplot2::aes(seats = seats, fill = party, side = side)) +
    geom_parliament(type = "benches", majority = TRUE, non_voting = 11) +
    ggplot2::scale_fill_manual(values = cols, name = "Party") +
    ggplot2::labs(x = NULL, y = NULL)
}
# Two possible governments in the Bundestag of 2025 as a tug of war
w4_snap_tug <- function() {
  de <- w4_de()
  two <- rbind(
    transform(de, option = "CDU/CSU + SPD",
              side = ifelse(party %in% c("CDU", "CSU", "SPD"), "government", "opposition")),
    transform(de, option = "CDU/CSU + B90/Gr",
              side = ifelse(party %in% c("CDU", "CSU", "B90/Gr"), "government", "opposition"))
  )
  ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, side = side, y = option)) +
    geom_seatbar(layout = "tug", majority = TRUE) +
    scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
    ggplot2::scale_x_continuous(breaks = seq(0, 600, by = 200)) +
    ggplot2::labs(x = "Seats", y = NULL)
}

for (th in names(w4_snap_themes())) {
  test_that(paste("the fade, the benches and the tug of war follow the", th, "theme"), {
    theme <- w4_snap_themes()[[th]]
    expect_doppelganger_skip(paste0("status-arc-", th), w4_snap_status() + theme + w4_bare())
    expect_doppelganger_skip(paste0("benches-", th), w4_snap_benches() + theme + w4_bare())
    expect_doppelganger_skip(paste0("tug-", th), w4_snap_tug() + theme)
  })
}
