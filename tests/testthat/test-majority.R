# The majority line of geom_parliament(): where it goes, its label, other
# thresholds, facets and argument checks.

seat_plot <- function(n, majority = TRUE, ...) {
  d <- data.frame(party = factor(names(n), levels = names(n)), n = unname(n))
  ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(majority = majority, ...)
}

# The majority_spec() of each panel, from the built layer data
panel_specs <- function(p, majority = TRUE) {
  ld <- ggplot2::layer_data(p)
  lapply(split(ld, ld$PANEL, drop = TRUE), majority_spec, majority = majority)
}

# The parts of the drawn majority line in each panel: the band, the dashes
# and the label
majority_children <- function(p) {
  withr::local_pdf(NULL)
  lapply(ggplot2::layer_grob(p), function(g) {
    m <- g$children[[2]]$children
    c(m[[1]]$children, m[-1])
  })
}

test_that("the majority is more than half of the seats", {
  expect_equal(majority_seats(TRUE, 650), 326)
  expect_equal(majority_seats(TRUE, 651), 326)
  expect_equal(majority_seats(TRUE, 100), 51)
  expect_equal(majority_seats(TRUE, 1), 1)
  expect_equal(majority_seats(TRUE, 2), 2)
})

test_that("a share is rounded up to whole seats, and a number is used as it is", {
  expect_equal(majority_seats(2 / 3, 650), 434)
  expect_equal(majority_seats(2 / 3, 600), 400)
  expect_equal(majority_seats(2 / 3, 630), 420)
  expect_equal(majority_seats(0.5, 650), 325)
  expect_equal(majority_seats(1e-12, 10), 1)
  expect_equal(majority_seats(434, 650), 434)
})

test_that("the line goes through the seat that reaches the majority", {
  m <- panel_specs(seat_plot(c(Lab = 411, Con = 121, LD = 118)))[[1]]
  expect_equal(m$need, 326)
  expect_equal(m$total, 650)
  expect_equal(m$label, "Majority: 326 of 650")
  # seat 326 is one of the middle seats of the 650-seat layout
  l <- parliament_layout(650)
  expect_equal(m$angle, atan2(l$y[326], l$x[326]))
  expect_equal(m$angle, pi / 2)
  # with no middle seat, the line is just right of the middle
  four <- panel_specs(seat_plot(c(A = 2, B = 2), rows = 1))[[1]]
  expect_equal(four$need, 3)
  expect_equal(four$angle, pi / 3)
  # the line runs across all the rows
  expect_lt(m$inner, 0.4)
  expect_gt(m$outer, 1)
})

test_that("the seat number counts from the left end of the arc", {
  # 51 seats for A: A's last seat is the majority seat
  d <- ggplot2::layer_data(seat_plot(c(A = 51, B = 49)))
  m <- majority_spec(d, TRUE)
  expect_equal(m$need, 51)
  expect_equal(d$group[m$at], 1)
  expect_equal(sum(d$group == 1 & d$seat <= m$need), 51)
  expect_equal(d$seat, seq_len(100))
})

test_that("another threshold is labeled Threshold, even above half", {
  m <- panel_specs(seat_plot(c(Lab = 411, Con = 121, LD = 118), majority = 2 / 3),
                   majority = 2 / 3)[[1]]
  expect_equal(m$label, "Threshold: 434 of 650")
  expect_lt(m$angle, pi / 2)
  kids <- majority_children(seat_plot(c(Lab = 411, Con = 121, LD = 118), majority = 400))
  expect_equal(kids[[1]][[3]]$text, "Threshold: 400 of 650")
})

test_that("each panel gets its own line and label", {
  d <- data.frame(party = c("A", "B", "A", "B"), n = c(30, 20, 4, 5),
                  year = c(1, 1, 2, 2))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(majority = TRUE) + ggplot2::facet_wrap(~year)
  labels <- vapply(majority_children(p), function(k) k[[3]]$text, "")
  expect_equal(unname(labels), c("Majority: 26 of 50", "Majority: 5 of 9"))
  p2 <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(majority = 2 / 3) + ggplot2::facet_wrap(~year)
  labels2 <- vapply(majority_children(p2), function(k) k[[3]]$text, "")
  expect_equal(unname(labels2), c("Threshold: 34 of 50", "Threshold: 6 of 9"))
})

test_that("a threshold above a panel's seats is an error", {
  p <- seat_plot(c(A = 3, B = 2), majority = 6)
  withr::local_pdf(NULL)
  expect_error(ggplot2::ggplotGrob(p), "`majority` is 6 seats, more than the 5 seats in a panel",
               fixed = TRUE)
})

test_that("majority = FALSE draws only the dots", {
  withr::local_pdf(NULL)
  g <- ggplot2::layer_grob(seat_plot(c(A = 3, B = 2), majority = FALSE))[[1]]
  expect_s3_class(g, "circle")
  kids <- majority_children(seat_plot(c(A = 3, B = 2)))[[1]]
  expect_length(kids, 3)
  expect_s3_class(kids[[2]], "segments")                  # the default ticks
  expect_equal(kids[[2]]$gp$lty, 1)
  kids <- majority_children(seat_plot(c(A = 3, B = 2), majority_style = "line"))[[1]]
  expect_s3_class(kids[[2]], "polyline")                  # the dashed line
  expect_equal(kids[[2]]$gp$lty, 2)
})

test_that("the label size follows the theme, and size changes it", {
  p <- seat_plot(c(A = 3, B = 2))
  expect_equal(ggplot2::layer_data(p + ggplot2::theme_grey(base_size = 20))$size[1],
               0.8 * 20 / ggplot2::.pt)
  expect_equal(ggplot2::layer_data(p + theme_polsci())$size[1],
               0.8 * 9 / ggplot2::.pt)
  expect_equal(ggplot2::layer_data(seat_plot(c(A = 3, B = 2), size = 2))$size[1], 2)
  kids <- majority_children(p + ggplot2::theme_grey(base_size = 20))
  expect_equal(kids[[1]][[3]]$fontsize, 16)
})

test_that("the label breaks after the colon when one line does not fit", {
  withr::local_pdf(NULL, width = 7, height = 7)
  grid::grid.newpage()
  lab <- grid::gTree(text = "Majority: 326 of 650", x = 0.5, y = 0, room = 0.5,
                     fontsize = 8, cl = "ggpolsci_majority_label")
  wide <- grid::makeContent(lab)
  expect_equal(wide$children[[1]]$label, "Majority: 326 of 650")
  lab$room <- 0.05
  narrow <- grid::makeContent(lab)
  expect_equal(narrow$children[[1]]$label, "Majority:\n326 of 650")
})

test_that("majority must be TRUE, FALSE, a number of seats or a share", {
  for (bad in list(NA, "yes", c(TRUE, FALSE), 0, -1, 2.5, Inf, NA_real_, c(1, 2))) {
    expect_error(geom_parliament(majority = bad), "`majority` must be TRUE", fixed = TRUE)
  }
  expect_error(geom_parliament(majority = 2.5), "majority = 2/3", fixed = TRUE)
  expect_error(geom_parliament(majority = 0), "a share between 0 and 1 (not 1)",
               fixed = TRUE)
  expect_no_error(geom_parliament(majority = 0.6))
  expect_no_error(geom_parliament(majority = 326L))
})

test_that("majority = 1 is an error with a hint, not one seat", {
  expect_error(geom_parliament(majority = 1), "`majority = 1` would be one seat",
               fixed = TRUE)
  expect_error(geom_parliament(majority = 1L), "Use `majority = TRUE` for a majority",
               fixed = TRUE)
  expect_error(geom_parliament(majority = 1), "a share below 1", fixed = TRUE)
  expect_no_error(geom_parliament(majority = 0.999))
  expect_no_error(geom_parliament(majority = 2))
})

test_that("only majority = TRUE is labeled Majority", {
  m <- panel_specs(seat_plot(c(Lab = 411, Con = 121, LD = 118), majority = 0.5),
                   majority = 0.5)[[1]]
  expect_equal(m$need, 325)
  expect_equal(m$label, "Threshold: 325 of 650")
  kids <- majority_children(seat_plot(c(Lab = 411, Con = 121, LD = 118), majority = 200))
  expect_equal(kids[[1]][[3]]$text, "Threshold: 200 of 650")
  # a number is a threshold, even one seat more than half
  odd <- panel_specs(seat_plot(c(A = 3, B = 2), majority = 3), majority = 3)[[1]]
  expect_equal(odd$label, "Threshold: 3 of 5")
  even <- panel_specs(seat_plot(c(A = 3, B = 3), majority = 3), majority = 3)[[1]]
  expect_equal(even$label, "Threshold: 3 of 6")
  # TRUE is always a majority
  one <- panel_specs(seat_plot(c(A = 1), majority = TRUE))[[1]]
  expect_equal(one$label, "Majority: 1 of 1")
})

test_that("the seat column is the seat order, one panel at a time", {
  d <- data.frame(party = c("A", "B", "A", "B"), n = c(3, 2, 4, 1), year = c(1, 1, 2, 2))
  ld <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
                              geom_parliament() + ggplot2::facet_wrap(~year))
  expect_equal(ld$seat, c(1:5, 1:5))
})

test_that("coord_flip() is refused", {
  p <- ggplot2::ggplot(data.frame(party = c("A", "B"), n = c(6, 5)),
                       ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(majority = TRUE) + ggplot2::coord_flip()
  expect_error(ggplot2::ggplot_gtable(ggplot2::ggplot_build(p)),
               "does not work with coord_flip()", fixed = TRUE)
})
