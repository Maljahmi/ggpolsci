# Fixes of the final review round (1.2.0)

ff_texts <- function(g) {
  out <- character(0)
  walk <- function(x) {
    if (inherits(x, "ggpolsci_fit_labels")) out <<- c(out, unlist(lapply(x$cand, `[`, 1)))
    if (inherits(x, "text")) out <<- c(out, as.character(x$label))
    if (inherits(x, "gtable")) for (k in x$grobs) walk(k)
    if (!is.null(x$children)) for (k in x$children) walk(k)
  }
  walk(g)
  out
}

# Draw a frame between two states of an animation (the tweened numbers are
# fractions) and return the texts of its grobs
ff_mid_frame_texts <- function(p, layer = 1, col) {
  b <- suppressMessages(ggplot2::ggplot_build(p))
  frames <- b$data[[layer]]
  mid <- which(vapply(frames, function(f) {
    v <- f[[col]]
    length(v) > 0 && any(abs(v - round(v)) > 0.05, na.rm = TRUE)
  }, TRUE))
  expect_true(length(mid) > 0)
  fr <- b$scene$get_frame(b, mid[ceiling(length(mid) / 2)])
  withr::local_pdf(NULL)
  gt <- ggplot2::ggplot_gtable(ggplot2::class_ggplot_built(
    data = fr$data, layout = fr$layout, plot = fr$plot))
  grid::grid.newpage()
  grid::grid.draw(gt)
  ff_texts(gt)
}

ff_de <- function() {
  de <- subset(elections_example, country == "DEU" & seats > 0)
  de$party <- suppressMessages(party_factor(de$party, country = "DEU"))
  de
}

test_that("a frame between two states prints whole seat counts (ribbon)", {
  skip_if_not_installed("gganimate")
  r <- subset(elections_example, country == "DEU")
  r$party <- suppressMessages(party_factor(r$party, country = "DEU"))
  zero <- function(x) ifelse(is.na(x), 0, x)
  two <- rbind(transform(r, state = "2021", votes = zero(votes_prev), seats = zero(seats_prev)),
               transform(r, state = "2025"))
  p <- ggplot2::ggplot(two, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                         lumped = lumped)) +
    geom_seat_vote(style = "ribbon") + gganimate::transition_states(state, 2, 1)
  txt <- ff_mid_frame_texts(p, 1, "vmin")
  seat_txt <- txt[!grepl("%|under", txt)]
  expect_true(length(seat_txt) > 0)
  expect_match(seat_txt, "^[^.]*$")
  # labels = FALSE leaves out the party labels
  p2 <- ggplot2::ggplot(two, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                          lumped = lumped)) +
    geom_seat_vote(style = "ribbon", labels = FALSE) + gganimate::transition_states(state, 2, 1)
  txt2 <- ff_mid_frame_texts(p2, 1, "vmin")
  expect_false(any(grepl("%", txt2)))
  expect_error(geom_seat_vote(labels = NA), class = "ggpolsci_error_args")
})

test_that("a frame between two states prints whole seat counts (blocks)", {
  skip_if_not_installed("gganimate")
  uk <- as.data.frame(table(region = districts_example$region, party = districts_example$winner),
                      responseName = "seats")
  uk <- uk[uk$seats > 0, ]
  uk$state <- "a"
  later <- uk
  later$seats <- pmax(1, later$seats - 1)
  later$state <- "b"
  p <- ggplot2::ggplot(rbind(uk, later), ggplot2::aes(x = region, weight = seats, fill = party)) +
    geom_seat_blocks() + gganimate::transition_states(state, 2, 1)
  txt <- ff_mid_frame_texts(p, 1, "n")
  txt <- txt[grepl("^[A-Za-z]", txt) | grepl("^[0-9]+$", txt)]
  expect_true(length(txt) > 0)
  expect_match(txt, "^[^.]*$")
})

test_that("a bracket keeps its tier and group when the set of coalitions changes", {
  de <- ff_de()
  co <- suppressMessages(coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                                           blocs = list("CDU/CSU" = c("CDU", "CSU"))))
  co <- as.data.frame(co)[, c("coalition", "party", "seats")]
  co$bloc <- factor(co$coalition, levels = unique(co$coalition))
  chamber <- bracket_chamber(de, ggplot2::aes(party = party, seats = seats), "x")
  all_blocs <- bracket_blocs(co$bloc)
  expect_length(all_blocs, 2)
  later <- co[co$coalition != all_blocs[1], ]
  one <- bracket_panel(co, chamber, NULL, "split", 3, all_blocs = all_blocs)
  two <- bracket_panel(later, chamber, NULL, "split", 3, all_blocs = all_blocs)
  g1 <- one$group[one$bloc == all_blocs[2]]
  g2 <- two$group[two$bloc == all_blocs[2]]
  expect_equal(g1, g2)
  expect_false(any(two$bloc == all_blocs[1]))
  expect_equal(unique(two$tier), 2)
  # the layer computes it from the whole layer: state two keeps the outer tier
  skip_if_not_installed("gganimate")
  both <- rbind(transform(co, state = "a"), transform(later, state = "b"))
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) + geom_parliament() +
    geom_parliament_bracket(ggplot2::aes(bloc = bloc, party = party, seats = seats),
                            data = both, parliament = de) +
    gganimate::transition_states(state, 2, 1)
  txt <- ff_mid_frame_texts(p, 1, "x")
  expect_true(length(txt) > 0)
  b <- suppressMessages(ggplot2::ggplot_build(p))
  frames <- b$data[[2]]
  outer_tier <- vapply(frames, function(f) {
    unique(f$tier[grepl("^Linke", f$bloc)])[1]
  }, 0)
  expect_true(all(outer_tier == 2, na.rm = TRUE))
})

test_that("brackets start outside the ghost ring", {
  de <- subset(elections_example, country == "DEU" & !lumped &
                 (seats > 0 | seats_prev %in% 1:1000))
  de$party <- suppressMessages(party_factor(de$party, country = "DEU"))
  co <- suppressMessages(coalition_options(subset(de, seats > 0), party, seats, country = "DEU",
                                           exclude = "AfD",
                                           blocs = list("CDU/CSU" = c("CDU", "CSU"))))
  mk <- function(ghost) {
    ggplot2::ggplot(de, ggplot2::aes(seats = seats, seats_prev = seats_prev, fill = party)) +
      geom_parliament(ghost = ghost) +
      geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party, seats = seats),
                              data = co, parliament = subset(de, seats > 0), ghost = ghost)
  }
  ring <- suppressMessages(ggplot2::layer_data(mk("ring"), 1))
  r1 <- max(ring$ghost_r1, na.rm = TRUE)
  br_ring <- suppressMessages(ggplot2::layer_data(mk("ring"), 2))
  br_none <- suppressMessages(ggplot2::layer_data(mk("none"), 2))
  # the inner bracket and its ticks are outside the ring
  expect_gt(min(br_ring$r - br_ring$tick), r1)
  expect_gt(min(br_ring$r), min(br_none$r))
  expect_error(geom_parliament_bracket(parliament = c(a = 1), ghost = "sphere"))
})

test_that("a panel or state with no seats is an error in geom_seat_vote()", {
  d <- data.frame(e = c(1, 1, 2, 2), p = c("A", "B", "A", "B"), v = c(10, 20, 10, 20),
                  s = c(0, 0, 3, 4))
  p <- ggplot2::ggplot(d, ggplot2::aes(votes = v, seats = s, fill = p)) + geom_seat_vote() +
    ggplot2::facet_wrap(~e)
  expect_error(ggplot2::ggplot_build(p), class = "ggpolsci_error_args")
  expect_error(ggplot2::ggplot_build(p), "no seats")
})

test_that("swing_bands() checks exclude names and whole non_voting", {
  expect_error(swing_bands(districts_votes, "Lab", "Con", swing = 0,
                           exclude = c("SF", "Speakr")),
               class = "ggpolsci_error_swing_party")
  expect_error(swing_bands(districts_votes, "Lab", "Con", swing = 0, non_voting = 2.5),
               class = "ggpolsci_error_swing_args")
  ok <- swing_bands(districts_votes, "Lab", "Con", swing = 0, exclude = c("SF", "Speaker"))
  expect_equal(ok$need, 322)
})

test_that("swing.R has no raw carriage return", {
  f <- system.file("R", "swing.R", package = "ggpolsci")
  src <- if (nzchar(f)) f else testthat::test_path("..", "..", "R", "swing.R")
  skip_if_not(file.exists(src))
  b <- readBin(src, "raw", file.size(src))
  cr <- which(b == as.raw(13))
  # a CR is only part of a CRLF line end
  expect_true(all(b[cr + 1] == as.raw(10)))
})

test_that("the new errors carry a class", {
  expect_error(geom_seat_vote(style = "pie"), class = "ggpolsci_error_args")
  expect_error(geom_seat_vote(min_label = 2), class = "ggpolsci_error_args")
  expect_error(geom_parliament_bracket(), class = "ggpolsci_error_args")
  expect_error(stat_parliament(type = "grid", ghost = "ring"), class = "ggpolsci_error_ghost")
})

test_that("the 2019 UK seats count the Speaker apart from Labour", {
  uk <- subset(elections_example, country == "GBR")
  expect_equal(uk$seats_prev[uk$party == "Lab"], 202)
  expect_equal(uk$seats_prev[uk$party == "Speaker"], 1)
  expect_equal(sum(uk$seats_prev, na.rm = TRUE), 650)
})

test_that("the election_indices() example merges the CDU and the CSU", {
  de <- elections_example[elections_example$country == "DEU", ]
  split <- election_indices(de, party, votes, seats, valid_votes, others = "bounds")
  union <- de$party %in% c("CDU", "CSU")
  one <- de[union, ][1, ]
  one$party <- "CDU/CSU"
  one$votes <- sum(de$votes[union])
  one$seats <- sum(de$seats[union])
  merged <- election_indices(rbind(de[!union, ], one), party, votes, seats, valid_votes,
                             others = "bounds")
  expect_lt(merged$enp_votes_lower, split$enp_votes_lower - 0.5)
})

test_that("snapshot: brackets outside the ghost ring", {
  de <- subset(elections_example, country == "DEU" & !lumped &
                 (seats > 0 | seats_prev %in% 1:1000))
  de$party <- droplevels(suppressMessages(party_factor(de$party, country = "DEU")))
  now <- subset(de, seats > 0)
  co <- suppressMessages(coalition_options(now, party, seats, country = "DEU", exclude = "AfD",
                                           blocs = list("CDU/CSU" = c("CDU", "CSU"))))
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, seats_prev = seats_prev, fill = party)) +
    geom_parliament(ghost = "ring") +
    geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party, seats = seats),
                            data = co, parliament = now, ghost = "ring") +
    scale_fill_party(country = "DEU", check = FALSE, guide = "none") +
    theme_polsci() +
    ggplot2::theme(axis.text = ggplot2::element_blank(), axis.ticks = ggplot2::element_blank(),
                   panel.grid = ggplot2::element_blank())
  expect_doppelganger_skip("brackets-outside-ghost-ring", p)
})
