# Wave 4b: the ghost parliament (the previous election as a ring outside
# the arc) and coalition brackets around a parliament.

# Germany: the 2025 seats and the 2021 seats (seats_prev), parties in
# left-right order. FDP has 0 seats now and 92 before; BSW is new (NA).
w4b_de <- function() {
  de <- subset(elections_example, country == "DEU" & !lumped)
  de$party <- suppressMessages(party_factor(de$party, country = "DEU"))
  de
}
w4b_ghost_plot <- function(de = w4b_de(), ghost = "ring", ...) {
  ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party, seats_prev = seats_prev)) +
    geom_parliament(ghost = ghost, ...)
}
w4b_ld <- function(p) suppressMessages(ggplot2::layer_data(p))
# The grobs of class `cl` in a grob tree
w4b_find <- function(g, cl) {
  out <- list()
  walk <- function(x) {
    if (inherits(x, cl)) out[[length(out) + 1]] <<- x
    if (inherits(x, "gtable")) for (k in x$grobs) walk(k)
    if (!is.null(x$children)) for (k in x$children) walk(k)
  }
  walk(g)
  out
}
w4b_gtable <- function(p) {
  withr::local_pdf(NULL)
  suppressMessages(ggplot2::ggplotGrob(p))
}
w4b_texts <- function(g) {
  out <- character(0)
  walk <- function(x) {
    if (inherits(x, "text")) out <<- c(out, as.character(x$label))
    if (inherits(x, "ggpolsci_majority_label")) out <<- c(out, x$text)
    if (inherits(x, "ggpolsci_bracket_labels")) out <<- c(out, x$labels)
    if (inherits(x, "gtable")) for (k in x$grobs) walk(k)
    if (!is.null(x$children)) for (k in x$children) walk(k)
  }
  walk(g)
  out
}

# ---- shared helpers ---------------------------------------------------------

test_that("stack_spans() lays values end to end, in any order, from either end", {
  s <- stack_spans(c(2, 3, 5))
  expect_equal(s$start, c(0, 2, 5))
  expect_equal(s$end, c(2, 5, 10))
  # the third value first: results stay in the order of the values
  s <- stack_spans(c(2, 3, 5), order = c(3, 1, 2))
  expect_equal(s$start, c(5, 7, 0))
  expect_equal(s$end, c(7, 10, 5))
  # a gap between neighbors
  s <- stack_spans(c(2, 3, 5), gap = 1)
  expect_equal(s$start, c(0, 3, 7))
  expect_equal(s$end, c(2, 6, 12))
  # from the far end down
  s <- stack_spans(c(2, 3, 5), from = "end")
  expect_equal(s$start, c(8, 5, 0))
  expect_equal(s$end, c(10, 8, 5))
  expect_equal(nrow(stack_spans(numeric(0))), 0)
  # zero values are kept as empty spans
  s <- stack_spans(c(2, 0, 5))
  expect_equal(s$start, c(0, 2, 2))
  expect_equal(s$end, c(2, 2, 7))
})

test_that("arc_polygon() has a fixed number of points, whatever the span", {
  a <- arc_polygon(1, 1.1, pi, pi / 2, n = 40)
  b <- arc_polygon(1, 1.1, pi / 3, pi / 3, n = 40)
  expect_equal(nrow(a), 80)
  expect_equal(nrow(b), 80)
  expect_equal(sqrt(a$x[1:40]^2 + a$y[1:40]^2), rep(1.1, 40))
  expect_equal(sqrt(a$x[41:80]^2 + a$y[41:80]^2), rep(1, 40))
  expect_equal(atan2(a$y[1], a$x[1]), pi)
  expect_equal(atan2(a$y[40], a$x[40]), pi / 2)
})

# ---- ghost parliament -------------------------------------------------------

test_that("the ghost ring has one wedge per party, sized by the previous share of its own total", {
  de <- w4b_de()
  ld <- w4b_ld(w4b_ghost_plot(de))
  ring <- ld[ld$ghost, ]
  seats <- ld[!ld$ghost, ]
  # one wedge per party (level), never one per seat
  expect_equal(nrow(ring), nlevels(de$party))
  expect_equal(nrow(seats), 630)
  expect_true(all(is.na(ring$seat)))
  # spans: previous seats over the previous total (736), not over 630
  prev <- tapply(ifelse(is.na(de$seats_prev), 0, de$seats_prev), de$party, sum)
  expect_equal(sum(prev), 736)
  span <- ring$ghost_a0 - ring$ghost_a1
  expect_equal(span, unname(as.numeric(prev)) / 736 * pi)
  expect_equal(sum(span), pi)
  # the same party order as the seats: the first party starts at the left end
  expect_equal(ring$group - nlevels(de$party), seq_len(nlevels(de$party)))
  expect_equal(ring$ghost_a0[1], pi)
  expect_equal(min(ring$ghost_a1), 0)
  expect_equal(ring$ghost_a1[-nrow(ring)], ring$ghost_a0[-1])
  # outside the arc: the inner edge of the ring is beyond the outer dots
  out_edge <- max(sqrt(seats$x^2 + seats$y^2) + seats$radius)
  expect_true(all(ring$ghost_r0 > out_edge))
  expect_true(all(ring$ghost_r1 > ring$ghost_r0))
  # the panel makes room for the ring
  expect_true(max(ld$ymax) >= max(ring$ghost_r1))
  expect_true(max(ld$xmax) >= max(ring$ghost_r1))
})

test_that("a party with seats before and none now keeps its wedge", {
  de <- w4b_de()
  ld <- w4b_ld(w4b_ghost_plot(de))
  key <- function(p) nlevels(de$party) + match(p, levels(de$party))
  fdp <- ld[ld$ghost & ld$group == key("FDP"), ]
  expect_equal(nrow(fdp), 1)
  expect_equal(fdp$ghost_a0 - fdp$ghost_a1, 92 / 736 * pi)
  expect_false(any(ld$group[!ld$ghost] == match("FDP", levels(de$party))))
  # a new party (NA before) has an empty wedge
  bsw <- ld[ld$ghost & ld$group == key("BSW"), ]
  expect_equal(bsw$ghost_a0 - bsw$ghost_a1, 0)
})

test_that("ghost = 'none' (the default) adds no rows, even with seats_prev mapped", {
  de <- w4b_de()
  ld <- w4b_ld(w4b_ghost_plot(de, ghost = "none"))
  expect_equal(nrow(ld), 630)
  expect_false("ghost_a0" %in% names(ld))
  expect_no_warning(w4b_ld(w4b_ghost_plot(de, ghost = "none")))
})

test_that("the ghost ring needs seats_prev, the arc, and whole previous seats", {
  de <- w4b_de()
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament(ghost = "ring")
  expect_error(w4b_ld(p), class = "ggpolsci_error_ghost")
  expect_error(geom_parliament(ghost = "ring", type = "grid"), class = "ggpolsci_error_ghost")
  expect_error(geom_parliament(ghost = "halo"), class = "ggpolsci_error_ghost")
  bad <- de
  bad$seats_prev[1] <- 2.5
  expect_error(w4b_ld(w4b_ghost_plot(bad)), class = "ggpolsci_error_ghost")
  bad$seats_prev[1] <- -1
  expect_error(w4b_ld(w4b_ghost_plot(bad)), class = "ggpolsci_error_ghost")
  none <- de
  none$seats_prev <- 0
  expect_error(w4b_ld(w4b_ghost_plot(none)), class = "ggpolsci_error_ghost")
})

test_that("the ring is drawn as wedges mixed 0.65 toward the paper", {
  de <- w4b_de()
  p <- w4b_ghost_plot(de) + scale_fill_party(country = "DEU", check = FALSE) +
    theme_polsci(paper = "#FAF7F2")
  g <- w4b_gtable(p)
  wedges <- w4b_find(g, "ggpolsci_ghost_ring")
  expect_length(wedges, 1)
  poly <- w4b_find(wedges[[1]], "polygon")[[1]]
  # one polygon per party with previous seats, 80 points each
  n_prev <- sum(tapply(ifelse(is.na(de$seats_prev), 0, de$seats_prev), de$party, sum) > 0)
  expect_equal(length(unique(poly$id)), n_prev)
  expect_true(all(table(poly$id) == 80))
  cols <- suppressMessages(party_colors(c("Linke", "SPD"), country = "DEU"))
  expect_true(all(mix_to_paper(cols, 0.65, "#FAF7F2") %in% toupper(poly$gp$fill) |
                    mix_to_paper(cols, 0.65, "#FAF7F2") %in% poly$gp$fill))
  # the seats keep their full colors
  dots <- w4b_find(g, "circle")[[1]]
  expect_true(toupper(cols[["SPD"]]) %in% toupper(dots$gp$fill))
})

test_that("ghost = 'ticks' draws ink ticks at the previous boundaries, no wedges", {
  de <- w4b_de()
  p <- w4b_ghost_plot(de, ghost = "ticks") + theme_polsci(ink = "grey90", paper = "grey10")
  g <- w4b_gtable(p)
  expect_length(w4b_find(g, "ggpolsci_ghost_ring"), 0)
  ticks <- w4b_find(g, "ggpolsci_ghost_ticks")
  expect_length(ticks, 1)
  seg <- w4b_find(ticks[[1]], "segments")[[1]]
  # 8 parties with previous seats: 7 boundaries between them
  expect_equal(length(seg$x0), 7)
  expect_equal(seg$gp$col, "grey90")
})

test_that("the ring leaves the majority line and label alone", {
  de <- w4b_de()
  g <- w4b_gtable(w4b_ghost_plot(de, majority = TRUE))
  expect_true("Majority: 316 of 630" %in% w4b_texts(g))
  ld <- w4b_ld(w4b_ghost_plot(de, majority = TRUE))
  expect_equal(unique(ld$need), 316)
})

test_that("previous seats of repeated party rows are added up", {
  d <- data.frame(p = c("A", "B", "A"), s = c(30, 40, 30), prev = c(10, 50, 40))
  ld <- w4b_ld(ggplot2::ggplot(d, ggplot2::aes(seats = s, fill = p, seats_prev = prev)) +
                 geom_parliament(ghost = "ring"))
  ring <- ld[ld$ghost, ]
  expect_equal(ring$ghost_a0 - ring$ghost_a1, c(50, 50) / 100 * pi)
})

test_that("the ghost ring animates between DE 2021 and 2025 as states", {
  skip_if_not_installed("gganimate")
  de <- w4b_de()
  de <- de[!is.na(de$seats_prev) | de$seats > 0, ]
  prev <- ifelse(is.na(de$seats_prev), 0, de$seats_prev)
  two <- rbind(transform(de, year = "2021", seats = prev, seats_prev = prev),
               transform(de, year = "2025", seats_prev = prev))
  two$year <- factor(two$year, levels = c("2021", "2025"))
  base <- function(d) {
    ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, seats_prev = seats_prev)) +
      geom_parliament(ghost = "ring", majority = TRUE)
  }
  # each state alone is a static plot: 736 seats, then 630, under the same ring
  for (s in levels(two$year)) {
    ld <- w4b_ld(base(two[two$year == s, ]))
    expect_equal(sum(!ld$ghost), if (s == "2021") 736 else 630)
    expect_equal(sum(ld$ghost_a0[ld$ghost] - ld$ghost_a1[ld$ghost]), pi)
  }
  p <- base(two) + gganimate::transition_states(year, 2, 1)
  b <- suppressMessages(ggplot2::ggplot_build(p))
  frames <- b$data[[1]]
  # every frame keeps one wedge per party
  expect_true(all(vapply(frames, function(f) sum(f$ghost %in% TRUE), 0L) == nlevels(two$party)))
  # a frame between the states has a tweened need, and a whole-seat label
  mid <- which(vapply(frames, function(f) {
    n <- f$need[!is.na(f$need)][1]
    abs(n - round(n)) > 0.01
  }, TRUE))
  expect_true(length(mid) > 0)
  fr <- b$scene$get_frame(b, mid[1])
  withr::local_pdf(NULL)
  gt <- ggplot2::ggplot_gtable(ggplot2::class_ggplot_built(data = fr$data, layout = fr$layout,
                                                           plot = fr$plot))
  lab <- grep("Majority", w4b_texts(gt), value = TRUE)
  expect_length(lab, 1)
  expect_match(lab, "^Majority: [0-9]+ of [0-9]+$")
})

# ---- coalition brackets -----------------------------------------------------

w4b_chamber <- function() {
  de <- w4b_de()
  de[de$seats > 0, ]
}
w4b_coalitions <- function(...) {
  suppressMessages(coalition_options(w4b_chamber(), party, seats, country = "DEU",
                                     blocs = list("CDU/CSU" = c("CDU", "CSU")), ...))
}
w4b_bracket_plot <- function(co, ..., parliament = w4b_chamber()) {
  ggplot2::ggplot(w4b_chamber(), ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament() +
    geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party, seats = seats),
                            data = co, parliament = parliament, ...)
}
w4b_bracket_ld <- function(p) suppressMessages(ggplot2::layer_data(p, 2))

test_that("a bracket spans the seats of its coalition on the arc's own layout", {
  co <- w4b_coalitions(exclude = "AfD")
  co <- co[co$coalition == "SPD + CDU/CSU", ]
  ld <- w4b_bracket_ld(w4b_bracket_plot(co))
  expect_equal(nrow(ld), 1)
  # seat order: Linke 64, B90/Gr 85, SPD 120, CDU 164, CSU 44, AfD 152, SSW 1
  lay <- parliament_layout(c(Linke = 64, `B90/Gr` = 85, SPD = 120, CDU = 164, CSU = 44,
                             AfD = 152, SSW = 1))
  theta <- atan2(lay$y, lay$x)
  first <- 64 + 85 + 1
  last <- 64 + 85 + 120 + 164 + 44
  expect_equal(ld$a0, (theta[first - 1] + theta[first]) / 2)
  expect_equal(ld$a1, (theta[last] + theta[last + 1]) / 2)
  expect_equal(ld$bloc_seats, 328)
  expect_equal(ld$total, 630)
  expect_equal(ld$need, 316)
  # outside the dots
  expect_true(ld$r > 1 + max(w4b_ld(w4b_bracket_plot(co))$radius))
  # the label states the arithmetic
  g <- w4b_gtable(w4b_bracket_plot(co))
  expect_true("328 of 630, +12 over" %in% w4b_texts(g))
})

test_that("brackets are stacked outward, one radius per coalition, at most max_brackets", {
  co <- w4b_coalitions(type = "winning", max_parties = 8)
  ld <- NULL
  withr::local_options(rlib_message_verbosity = "verbose")
  expect_message(ld <- ggplot2::layer_data(w4b_bracket_plot(co), 2),
                 class = "ggpolsci_bracket_max")
  expect_equal(length(unique(ld$tier)), 3)
  r <- tapply(ld$r, ld$tier, unique)
  expect_true(all(diff(r) > 0))
  # the first three coalitions, in the order of their levels
  expect_equal(unique(ld$bloc), levels(co$coalition)[1:3])
  ld1 <- w4b_bracket_ld(w4b_bracket_plot(co[co$coalition %in% levels(co$coalition)[1:2], ],
                                         max_brackets = 1))
  expect_equal(unique(ld1$bloc), levels(co$coalition)[1])
  expect_error(geom_parliament_bracket(parliament = w4b_chamber(), max_brackets = 0))
})

test_that("a coalition that is not seated together is split into runs, or is an error", {
  co <- w4b_coalitions(exclude = "AfD")
  co <- co[co$coalition == "Linke + B90/Gr + CDU/CSU", ]
  ld <- w4b_bracket_ld(w4b_bracket_plot(co))
  # Linke + B90/Gr, then (past the SPD) CDU + CSU
  expect_equal(nrow(ld), 2)
  expect_equal(ld$run_seats, c(64 + 85, 164 + 44))
  expect_equal(ld$longest, c(FALSE, TRUE))
  expect_true(ld$a1[1] > ld$a0[2])
  g <- w4b_gtable(w4b_bracket_plot(co))
  joins <- w4b_find(g, "ggpolsci_bracket_join")
  expect_length(joins, 1)
  expect_true("357 of 630, +41 over" %in% w4b_texts(g))
  expect_error(w4b_bracket_ld(w4b_bracket_plot(co, noncontiguous = "error")),
               class = "ggpolsci_error_bracket_split")
})

test_that("a layout that does not match the parliament is an error", {
  co <- w4b_coalitions(exclude = "AfD")
  wrong <- w4b_chamber()
  wrong$seats[wrong$party == "SPD"] <- 121
  expect_error(w4b_bracket_ld(w4b_bracket_plot(co, parliament = wrong)),
               class = "ggpolsci_error_layout_mismatch")
  missing <- w4b_chamber()
  missing <- missing[missing$party != "CSU", ]
  expect_error(w4b_bracket_ld(w4b_bracket_plot(co, parliament = missing)),
               class = "ggpolsci_error_layout_mismatch")
  # a chamber total that differs (mapped from chamber_seats)
  p <- ggplot2::ggplot(w4b_chamber(), ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament() +
    geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party, seats = seats,
                                         total = chamber_seats),
                            data = transform(co, chamber_seats = 631),
                            parliament = w4b_chamber())
  expect_error(w4b_bracket_ld(p), class = "ggpolsci_error_layout_mismatch")
  # a named vector of seats works as the parliament too
  seats <- stats::setNames(w4b_chamber()$seats, as.character(w4b_chamber()$party))
  seats <- seats[levels(droplevels(w4b_chamber()$party))]
  ld <- w4b_bracket_ld(w4b_bracket_plot(co[co$coalition == "SPD + CDU/CSU", ], parliament = seats))
  expect_equal(ld$bloc_seats, 328)
})

test_that("brackets use the same rows as the parliament", {
  co <- w4b_coalitions(exclude = "AfD")
  co <- co[co$coalition == "SPD + CDU/CSU", ]
  ld <- w4b_bracket_ld(w4b_bracket_plot(co, rows = 8))
  lay <- parliament_layout(c(Linke = 64, `B90/Gr` = 85, SPD = 120, CDU = 164, CSU = 44,
                             AfD = 152, SSW = 1), rows = 8)
  theta <- atan2(lay$y, lay$x)
  expect_equal(ld$a0, (theta[149] + theta[150]) / 2)
  expect_error(geom_parliament_bracket(parliament = w4b_chamber(), rows = 0))
})

test_that("bracket labels: templates, short coalitions, FALSE", {
  co <- w4b_coalitions(exclude = "AfD")
  co <- co[co$coalition == "SPD + CDU/CSU", ]
  g <- w4b_gtable(w4b_bracket_plot(co, label = "{bloc}: {seats}"))
  expect_true("SPD + CDU/CSU: 328, +12 over" %in% w4b_texts(g))
  g <- w4b_gtable(w4b_bracket_plot(co, label = "{seats} ({over} over {need})"))
  expect_true("328 (12 over 316)" %in% w4b_texts(g))
  g <- w4b_gtable(w4b_bracket_plot(co, label = FALSE))
  expect_false(any(grepl("328", w4b_texts(g))))
  # a coalition short of a majority
  short <- data.frame(coalition = "SPD + B90/Gr", party = c("SPD", "B90/Gr"),
                      seats = c(120, 85))
  g <- w4b_gtable(w4b_bracket_plot(short))
  expect_true("205 of 630, 111 short" %in% w4b_texts(g))
  # a threshold from `need`
  p <- ggplot2::ggplot(w4b_chamber(), ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament() +
    geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party, seats = seats,
                                         need = 420),
                            data = co, parliament = w4b_chamber())
  expect_true("328 of 630, 92 short" %in% w4b_texts(w4b_gtable(p)))
  expect_error(geom_parliament_bracket(parliament = w4b_chamber(), label = 3))
  expect_error(geom_parliament_bracket(label = "x"), "parliament")
})

test_that("bracket arcs are drawn in the ink with end ticks", {
  co <- w4b_coalitions(exclude = "AfD")
  co <- co[co$coalition == "SPD + CDU/CSU", ]
  g <- w4b_gtable(w4b_bracket_plot(co) + theme_polsci(ink = "grey90", paper = "grey10"))
  arcs <- w4b_find(g, "ggpolsci_bracket_arc")
  expect_length(arcs, 1)
  line <- w4b_find(arcs[[1]], "polyline")[[1]]
  expect_equal(toupper(substr(line$gp$col, 1, 7)), "#E5E5E5")
  ticks <- w4b_find(arcs[[1]], "segments")[[1]]
  expect_equal(length(ticks$x0), 2)
})
