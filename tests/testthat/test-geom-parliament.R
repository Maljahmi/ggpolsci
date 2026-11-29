test_that("the layout has one row per seat, left to right and symmetric", {
  l <- parliament_layout(c(A = 10, B = 20, C = 5))
  expect_equal(nrow(l), 35)
  expect_equal(as.vector(table(l$party)[c("A", "B", "C")]), c(10, 20, 5))
  expect_equal(sort(round(l$x, 8)), sort(round(-l$x, 8)))
  expect_true(all(l$y >= 0))
  expect_lt(mean(l$x[l$party == "A"]), mean(l$x[l$party == "C"]))
  expect_equal(max(parliament_layout(650)$row), 13)
  expect_equal(max(parliament_layout(100, rows = 3)$row), 3)
  expect_equal(unlist(parliament_layout(1)[c("x", "y")]), c(x = 0, y = 1))
})
test_that("bad seat counts are errors", {
  expect_error(parliament_layout(c(2.5, 3)), "whole numbers")
  expect_error(parliament_layout(-1), "whole numbers")
  expect_error(parliament_layout(c(0, 0)), "at least one seat")
})
test_that("the geom draws one dot per seat in fill order, per panel", {
  s <- data.frame(party = factor(c("Lab", "Con", "LD"), levels = c("Lab", "Con", "LD")), n = c(411, 121, 72))
  p <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) + geom_parliament(majority = TRUE)
  ld <- ggplot2::layer_data(p)
  expect_equal(as.vector(table(ld$group)), c(411, 121, 72))
  expect_lt(mean(ld$x[ld$group == 1]), mean(ld$x[ld$group == 3]))
  expect_doppelganger_skip("parliament-gbr", p + ggplot2::theme_void())
  two <- data.frame(party = c("A", "B", "A", "B"), n = c(3, 2, 4, 0), year = c(1, 1, 2, 2))
  lf <- ggplot2::layer_data(ggplot2::ggplot(two, ggplot2::aes(seats = n, fill = party)) +
                              geom_parliament() + ggplot2::facet_wrap(~year))
  expect_equal(as.vector(table(lf$PANEL)), c(5, 4))
})
test_that("NA seats warn and fractions are errors", {
  na <- data.frame(party = c("A", "B"), n = c(2, NA))
  expect_warning(ggplot2::layer_data(ggplot2::ggplot(na, ggplot2::aes(seats = n, fill = party)) + geom_parliament()),
                 "Removed 1 row")
  fr <- data.frame(party = "A", n = 0.4)
  expect_error(ggplot2::layer_data(ggplot2::ggplot(fr, ggplot2::aes(seats = n, fill = party)) + geom_parliament()),
               "whole numbers")
})
test_that("leftover seats go to the largest remainders, outer rows first", {
  # 7 seats in 3 rows: the three remainders tie at one third, so the outer row gets the extra seat
  l <- parliament_layout(7, rows = 3)
  expect_equal(as.vector(table(l$row)), c(1, 2, 4))
  # the largest remainder wins when there is no tie
  l2 <- parliament_layout(1, rows = 2)
  expect_equal(l2$row, 2)
})
test_that("a user coord replaces the layer's coord without a message", {
  s <- data.frame(party = c("A", "B"), n = c(3, 2))
  p <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) + geom_parliament()
  expect_no_message(p + ggplot2::coord_cartesian())
  expect_s3_class((p + ggplot2::coord_cartesian())$coordinates, "CoordCartesian")
})
test_that("an all-zero panel is an error, and 0 seats drop silently", {
  z <- data.frame(party = c("A", "B"), n = c(0, 0))
  expect_error(ggplot2::layer_data(ggplot2::ggplot(z, ggplot2::aes(seats = n, fill = party)) + geom_parliament()),
               "at least one seat")
  expect_error(geom_parliament(rows = 0), "whole number")
  expect_no_warning(ggplot2::layer_data(
    ggplot2::ggplot(data.frame(party = c("A", "B"), n = c(3, 0)), ggplot2::aes(seats = n, fill = party)) +
      geom_parliament()))
})

# Fix round 1

one_party <- function(n) {
  ggplot2::ggplot(data.frame(party = "A", n = n), ggplot2::aes(seats = n, fill = party)) +
    geom_parliament()
}
build_plot <- function(p) {
  withr::local_pdf(NULL)
  ggplot2::ggplotGrob(p)
}

test_that("every whole dot lies inside the panel", {
  for (n in c(1, 5, 35, 60)) {
    b <- ggplot2::ggplot_build(one_party(n))
    d <- b$data[[1]]
    pp <- b$layout$panel_params[[1]]
    expect_true(all(d$x - d$radius >= pp$x.range[1] - 1e-9), info = n)
    expect_true(all(d$x + d$radius <= pp$x.range[2] + 1e-9), info = n)
    expect_true(all(d$y - d$radius >= pp$y.range[1] - 1e-9), info = n)
    expect_true(all(d$y + d$radius <= pp$y.range[2] + 1e-9), info = n)
  }
})
test_that("other Cartesian coords draw, and flipped and non-Cartesian coords are errors", {
  withr::local_pdf(NULL)
  p <- one_party(20)
  expect_no_error(build_plot(p + ggplot2::coord_cartesian()))
  expect_error(build_plot(p + ggplot2::coord_flip()), "does not work with coord_flip")
  expect_error(build_plot(p + ggplot2::coord_polar()), "needs a Cartesian coord")
})
test_that("panels with no seat rows are empty, not errors", {
  withr::local_pdf(NULL)
  two <- data.frame(party = c("A", "B"), n = c(3, 2), r = c(1, 2), cc = c(1, 2))
  g <- ggplot2::ggplot(two, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament() + ggplot2::facet_grid(r ~ cc)
  expect_equal(as.vector(table(ggplot2::layer_data(g)$PANEL)), c(3, 0, 0, 2))
  expect_no_error(build_plot(g))
  # a panel filled only by another layer
  s <- data.frame(party = "A", n = 4, year = 1)
  pts <- data.frame(x = 0, y = 0, year = 2)
  g2 <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) + geom_parliament() +
    ggplot2::geom_point(data = pts, ggplot2::aes(x, y), inherit.aes = FALSE) +
    ggplot2::facet_wrap(~year)
  expect_equal(as.vector(table(ggplot2::layer_data(g2)$PANEL)), c(4, 0))
  # a panel with only NA seats warns and is empty
  na2 <- data.frame(party = c("A", "B"), n = c(3, NA), year = c(1, 2))
  g3 <- ggplot2::ggplot(na2, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament() + ggplot2::facet_wrap(~year)
  expect_warning(ld <- ggplot2::layer_data(g3), "Removed 1 row")
  expect_equal(nrow(ld), 3)
  # a panel whose rows are all 0 stays an error
  z <- data.frame(party = c("A", "B"), n = c(3, 0), year = c(1, 2))
  g4 <- ggplot2::ggplot(z, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament() + ggplot2::facet_wrap(~year)
  expect_error(ggplot2::layer_data(g4), "a panel has no seats")
})
test_that("text parties are sorted in radix order, so the legend and seats agree", {
  d <- data.frame(seats = c(411, 72), fill = c("Lab", "LD"), PANEL = factor(1))
  out <- StatParliament$setup_data(d, list())
  expect_s3_class(out$fill, "factor")
  expect_equal(levels(out$fill), c("LD", "Lab"))
  df <- data.frame(party = c("Lab", "LD"), n = c(411, 72))
  b <- ggplot2::ggplot_build(ggplot2::ggplot(df, ggplot2::aes(seats = n, fill = party)) +
                               geom_parliament())
  sc <- b$plot$scales$get_scales("fill")
  expect_equal(sc$get_limits(), c("LD", "Lab"))
  expect_equal(as.vector(table(b$data[[1]]$group)), c(72, 411))
})
test_that("the layout has the same number of seats on each side of the middle", {
  count <- function(n) {
    l <- parliament_layout(n)
    c(sum(l$x < -1e-9), sum(abs(l$x) <= 1e-9), sum(l$x > 1e-9))
  }
  expect_equal(count(650), c(322, 6, 322))
  expect_equal(count(651), c(323, 5, 323))
})
test_that("other mapped aesthetics come from each party's first row", {
  d <- data.frame(party = c("A", "B"), n = c(3, 2), gov = c(1, 0))
  ld <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, alpha = gov)) +
                              geom_parliament())
  expect_equal(sort(unique(ld$alpha[ld$group == 1])), ld$alpha[ld$group == 1][1])
  expect_equal(length(unique(ld$alpha)), 2)
  ld2 <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, colour = party)) +
                               geom_parliament())
  expect_false(anyNA(ld2$colour))
  expect_equal(length(unique(ld2$colour)), 2)
})
test_that("layer arguments in ... reach the layer", {
  d <- data.frame(party = c("A", "B"), n = c(3, NA))
  base <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party))
  expect_no_warning(ggplot2::layer_data(base + geom_parliament(na.rm = TRUE)))
  p <- base + geom_parliament(show.legend = FALSE)
  expect_false(p$layers[[1]]$show.legend)
  p2 <- ggplot2::ggplot() +
    geom_parliament(ggplot2::aes(seats = n, fill = party), data = data.frame(party = "A", n = 3),
                    inherit.aes = FALSE)
  expect_equal(nrow(ggplot2::layer_data(p2)), 3)
})
test_that("repeated parties in a panel give one message", {
  d <- data.frame(party = c("A", "A", "B"), n = c(1, 2, 3))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_parliament()
  expect_message(ggplot2::layer_data(p), "added up the seats of parties with more than one row in a panel: A[.]")
  many <- data.frame(party = rep(LETTERS[1:7], 2), n = 1)
  pm <- ggplot2::ggplot(many, ggplot2::aes(seats = n, fill = party)) + geom_parliament()
  expect_message(ggplot2::layer_data(pm), "A, B, C, D, E, and 2 more")
  ok <- data.frame(party = c("A", "B", "A", "B"), n = c(3, 2, 4, 1), year = c(1, 1, 2, 2))
  pk <- ggplot2::ggplot(ok, ggplot2::aes(seats = n, fill = party)) + geom_parliament() +
    ggplot2::facet_wrap(~year)
  expect_no_message(ggplot2::layer_data(pk))
})
test_that("rows must be finite", {
  expect_error(parliament_layout(10, rows = Inf), "whole number")
  expect_error(geom_parliament(rows = Inf), "whole number")
})
test_that("dot radius follows the formula, and ties go inner row first", {
  rad <- function(n, rows = NULL) {
    p <- ggplot2::ggplot(data.frame(party = "A", n = n), ggplot2::aes(seats = n, fill = party)) +
      geom_parliament(rows = rows)
    ggplot2::layer_data(p)$radius[1]
  }
  r13 <- 0.4 + 0.6 * (0:12) / 12
  expect_equal(rad(650), 0.45 * min(0.6 / 12, pi * sum(r13) / 650))
  expect_equal(rad(10, rows = 1), 0.45 * pi / 10)
  l <- parliament_layout(100)
  expect_equal(l$row[1:5], 1:5)
  base <- l[abs(l$y) < 1e-9 & l$x > 0, ]
  expect_false(is.unsorted(base$row))
})
test_that("unused factor levels leave no dots and no legend key", {
  d <- data.frame(party = factor(c("A", "B"), levels = c("A", "B", "C")), n = c(3, 2))
  b <- ggplot2::ggplot_build(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
                               geom_parliament())
  expect_equal(as.vector(table(b$data[[1]]$group)), c(3, 2))
  expect_equal(b$plot$scales$get_scales("fill")$get_limits(), c("A", "B"))
})

test_that("1 or 2 seats get a dot that stays inside the half circle", {
  expect_lte(seat_layout(1)$dot, 0.5)
  expect_lte(seat_layout(2)$dot, 0.5)
  expect_equal(seat_layout(3)$dot, 0.45 * pi / 3)
  expect_equal(seat_layout(10, rows = 1)$dot, 0.45 * pi / 10)
  p <- ggplot2::ggplot(data.frame(party = "A", n = 1), ggplot2::aes(seats = n, fill = party)) +
    geom_parliament()
  expect_lte(ggplot2::layer_data(p)$radius[1], 0.5)
})

test_that("the grid fills column by column from the top", {
  g <- parliament_layout(c(A = 5, B = 3), rows = 3, type = "grid")
  expect_equal(g$x, c(1, 1, 1, 2, 2, 2, 3, 3))
  expect_equal(g$y, c(3, 2, 1, 3, 2, 1, 3, 2))
  expect_equal(g$row, c(1, 2, 3, 1, 2, 3, 1, 2))
  expect_equal(g$party, rep(c("A", "B"), c(5, 3)))
  expect_equal(max(parliament_layout(100, type = "grid")$row), 8)   # ceiling(sqrt(50))
  expect_equal(names(g), names(parliament_layout(c(A = 5, B = 3))))
  expect_error(parliament_layout(5, type = "waffle"), "arc")
})
test_that("the grid majority line steps after the seat that reaches it", {
  expect_equal(grid_majority_path(100, 8, 51),
               data.frame(x = c(7.5, 7.5, 6.5, 6.5), y = c(8.5, 5.5, 5.5, 0.5)))
  expect_equal(grid_majority_path(100, 8, 48),
               data.frame(x = c(6.5, 6.5), y = c(8.5, 0.5)))
})
test_that("geom_parliament(type = 'grid') draws squares with square keys", {
  s <- data.frame(party = c("A", "B", "C"), n = c(30, 15, 6))
  p <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(type = "grid", majority = TRUE)
  ld <- ggplot2::layer_data(p)
  expect_equal(nrow(ld), 51)
  expect_equal(ld$x[1:5], rep(1, 5))                 # 51 seats -> 6 rows
  expect_lt(min(ld$ymin), min(ld$y) - 0.5)           # room for the label under the grid
  expect_doppelganger_skip("parliament-grid", p + ggplot2::theme_void())
})
test_that("faceted grids are laid out per panel", {
  two <- data.frame(party = c("A", "B", "A", "B"), n = c(6, 2, 3, 3), yr = c(1, 1, 2, 2))
  lf <- ggplot2::layer_data(ggplot2::ggplot(two, ggplot2::aes(seats = n, fill = party)) +
                              geom_parliament(type = "grid", majority = TRUE) + ggplot2::facet_wrap(~yr))
  expect_equal(as.vector(table(lf$PANEL)), c(8, 6))
  expect_equal(max(lf$row[lf$PANEL == 1]), 2)        # ceiling(sqrt(8 / 2))
  expect_equal(max(lf$row[lf$PANEL == 2]), 2)        # ceiling(sqrt(6 / 2))
  # drawing with a line in each panel runs; the per-panel need is checked below
  pf <- ggplot2::ggplot(two, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(type = "grid", majority = TRUE) + ggplot2::facet_wrap(~yr)
  expect_no_error(build_plot(pf))
  # a threshold above one panel's seats (6) is an error at draw time
  pe <- ggplot2::ggplot(two, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(type = "grid", majority = 7) + ggplot2::facet_wrap(~yr)
  expect_error(build_plot(pe), "^geom_parliament[(][)]")
})
test_that("majority errors name the calling function", {
  expect_error(check_majority("yes", fn = "geom_seatbar"), "geom_seatbar[(][)]")
})

# Final fix wave
test_that("a grid with more rows than seats: the line stops at the lowest seat, the label has room", {
  path <- grid_majority_path(9, 12, 5)
  expect_equal(min(path$y), 12 - 9 + 0.5)                   # the lowest occupied row
  expect_equal(min(grid_majority_path(100, 8, 51)$y), 0.5)
  s <- data.frame(party = c("A", "B"), n = c(5, 4))
  p <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(type = "grid", rows = 12, majority = TRUE)
  ld <- ggplot2::layer_data(p)
  expect_gte(max(ld$xmax) - min(ld$xmin), 5)                # room for the label across the panel
  withr::local_pdf(NULL)
  lab <- ggplot2::layer_grob(p)[[1]]$children[[2]]$children[[3]]
  expect_s3_class(lab, "ggpolsci_majority_label")           # breaks onto two lines when narrow
  expect_equal(lab$text, "Majority: 5 of 9")
})
test_that("the grid labels a threshold as Threshold, and a bad type names geom_parliament", {
  s <- data.frame(party = c("A", "B"), n = c(30, 21))
  p <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(type = "grid", majority = 2 / 3)
  withr::local_pdf(NULL)
  lab <- ggplot2::layer_grob(p)[[1]]$children[[2]]$children[[3]]
  expect_equal(lab$text, "Threshold: 34 of 51")
  expect_error(geom_parliament(type = "waffle"), "geom_parliament[(][)]: `type` must be \"arc\" or \"grid\"")
})
