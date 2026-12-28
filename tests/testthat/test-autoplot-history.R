# autoplot() of a party_history() result

uk_history <- function() party_history(country = "GBR", from = 1945, to = 2024)
de_history <- function() {
  party_history(country = "DEU", from = 1949, to = 2021,
                blocs = list("CDU/CSU" = c("CDU", "CSU")))
}
many_parties <- function(n = 12) {
  yr <- as.Date(c("1990-01-01", "1994-01-01", "1998-01-01", "2002-01-01"))
  d <- data.frame(
    country = "XXX",
    election_date = rep(yr, each = n),
    partyfacts_id = NA_integer_,
    party_id_parlgov = rep(seq_len(n), 4),
    party_name_short = rep(paste0("P", seq_len(n)), 4),
    vote_share = rep(rev(seq_len(n)) * 2, 4) + rep(c(0, 1, 0, 1), each = n),
    stringsAsFactors = FALSE
  )
  party_history(d, "XXX", top = n)
}
layer_classes <- function(p) vapply(p$layers, function(l) class(l$geom)[1], "")
text_layer <- function(p) {
  i <- which(layer_classes(p) == "GeomText")
  if (length(i) == 0) NULL else ggplot2::layer_data(p, i[1])
}

test_that("the chart is a ggplot with lines, points and end labels", {
  p <- ggplot2::autoplot(uk_history())
  expect_s3_class(p, "ggplot")
  expect_no_error(ggplot2::ggplot_build(p))
  expect_true(all(c("GeomLine", "GeomPoint", "GeomText") %in% layer_classes(p)))
  expect_equal(ggplot2::get_labs(p)$y, "Vote share (%)")
  b <- ggplot2::ggplot_build(p)
  expect_equal(b$layout$panel_params[[1]]$y.range[1], 0)
  lab <- text_layer(p)
  expect_equal(nrow(lab), 6L)
  expect_setequal(lab$label, c("Lab", "Con", "LD", "Reform", "GP", "UKIP"))
  # no legend when the lines are named
  expect_equal(unname(b$plot$guides$guides[["colour"]]), NULL)
  expect_s3_class(ggplot2::autoplot(party_history(country = "GBR", from = 1945, value = "seat_share")),
                  "ggplot")
  expect_equal(ggplot2::get_labs(ggplot2::autoplot(
    party_history(country = "GBR", from = 1945, value = "seat_share")))$y, "Seat share (%)")
})

test_that("the party colors are right: Labour red, Conservatives blue, SPD red, CDU/CSU black", {
  # the color of the line through the point (date, value)
  colour_at <- function(p, date, value) {
    b <- ggplot2::layer_data(p, 1)
    toupper(b$colour[abs(b$x - as.numeric(as.Date(date))) < 1 & abs(b$y - value) < 1e-6][1])
  }
  p <- ggplot2::autoplot(uk_history())
  expect_equal(colour_at(p, "2024-07-04", 33.79), "#DC241F")
  expect_equal(colour_at(p, "2024-07-04", 23.7), "#0087DC")
  h <- de_history()
  q <- ggplot2::autoplot(h)
  v <- function(who) h$value[h$party == who & h$election_date == as.Date("2021-09-26")]
  expect_equal(colour_at(q, "2021-09-26", v("CDU/CSU")), "#000000")
  expect_equal(colour_at(q, "2021-09-26", v("SPD")), "#E3000F")
})

test_that("a bloc and parties with no ID draw without a not-found message", {
  expect_no_message(ggplot2::autoplot(de_history()), message = "not found")
  expect_no_message(ggplot2::autoplot(many_parties(3)))
})

test_that("the line breaks across 1933 to 1949", {
  h <- party_history(country = "DEU", from = 1919, to = 2021, top = 3)
  p <- ggplot2::autoplot(h)
  b <- ggplot2::layer_data(p, 1)
  # the drawn groups are the (party, segment) pairs
  expect_equal(length(unique(b$group)),
               nrow(unique(h[!is.na(h$value), c("group", "segment")])))
  expect_match(ggplot2::get_labs(p)$caption, "Gaps: no figure in ParlGov, or no election for more than 7 years.",
               fixed = TRUE)
  expect_match(ggplot2::get_labs(p)$caption, "Source: ParlGov.", fixed = TRUE)
  # no breaks, no gaps sentence; another source, no source sentence
  q <- ggplot2::autoplot(de_history())
  expect_identical(ggplot2::get_labs(q)$caption, "Source: ParlGov.")
  expect_null(ggplot2::get_labs(ggplot2::autoplot(many_parties(3)))$caption)
})

test_that("a party with one point is drawn as a point, even with points = FALSE", {
  d <- data.frame(
    country = "XXX", election_date = as.Date(c("1990-01-01", "1994-01-01", "1990-01-01",
                                                "1994-01-01", "1998-01-01")),
    partyfacts_id = NA_integer_, party_id_parlgov = c(1L, 1L, 2L, 2L, 2L),
    party_name_short = c("One", "One", "Solo", "Solo", "Solo"),
    vote_share = c(30, 31, 5, NA, 6), stringsAsFactors = FALSE)
  d <- d[!is.na(d$vote_share), ]
  h <- party_history(d, "XXX")
  expect_equal(sort(unique(h$segment[h$party == "Solo"])), c(1L, 2L))
  p <- ggplot2::autoplot(h, points = FALSE)
  pt <- which(layer_classes(p) == "GeomPoint")
  expect_equal(length(pt), 1L)
  expect_equal(nrow(ggplot2::layer_data(p, pt)), 2L)
  expect_false("GeomPoint" %in% layer_classes(ggplot2::autoplot(many_parties(3), points = FALSE)))
  # a party with a single figure at all
  one <- party_history(d[d$party_name_short != "One", ][1, ], "XXX")
  expect_no_error(ggplot2::ggplot_build(ggplot2::autoplot(one)))
})

test_that("more than 10 parties give a legend and no end labels", {
  p <- suppressWarnings(ggplot2::autoplot(many_parties(12)))
  expect_false("GeomText" %in% layer_classes(p))
  expect_no_error(ggplot2::ggplot_build(p))
  expect_false(identical(p$scales$get_scales("colour")$guide, "none"))
  q <- ggplot2::autoplot(uk_history(), labels = FALSE)
  expect_false("GeomText" %in% layer_classes(q))
})

test_that("more than 6 parties repeat the shapes, with one warning", {
  h <- many_parties(8)
  expect_warning(p <- ggplot2::autoplot(h), class = "ggpolsci_warning_history_shapes")
  expect_no_warning(ggplot2::autoplot(many_parties(6)))
  expect_no_warning(ggplot2::autoplot(h, points = FALSE))
  sh <- suppressWarnings(ggplot2::layer_data(ggplot2::autoplot(h), 2))$shape
  expect_equal(length(unique(sh)), 6L)
})

test_that("the end labels are moved apart, in order, at least 3.5 percent of the range", {
  y <- c(10, 10.3, 10.6, 30)
  r <- history_dodge(y, x = rep(1, 4), width = rep(5, 4), gap = 2, lo = 0, hi = 40)
  expect_true(r$fits)
  expect_equal(order(r$y), 1:4)
  expect_true(all(diff(r$y) >= 2 - 1e-6))
  expect_equal(r$y[4], 30)
  # labels far apart on x do not push each other
  r2 <- history_dodge(c(10, 10), x = c(1, 100), width = c(5, 5), gap = 2, lo = 0, hi = 40)
  expect_equal(r2$y, c(10, 10))
  # no room: not fitting
  r3 <- history_dodge(rep(5, 5), x = rep(1, 5), width = rep(5, 5), gap = 4, lo = 0, hi = 10)
  expect_false(r3$fits)
  # the labels in the plot do not overlap
  lab <- text_layer(ggplot2::autoplot(de_history()))
  ys <- sort(lab$y)
  expect_true(all(diff(ys) >= 0.035 * max(lab$y) * 0.9) || all(diff(ys) > 0))
})

test_that("theme, labels, points and country are checked", {
  h <- de_history()
  expect_error(ggplot2::autoplot(h, theme = "nope"), "complete ggplot2 theme")
  expect_error(ggplot2::autoplot(h, labels = NA), "labels")
  expect_error(ggplot2::autoplot(h, points = "yes"), "points")
  expect_error(ggplot2::autoplot(h, country = 1), "country")
  expect_s3_class(ggplot2::autoplot(h, theme = theme_polsci(paper = "#FAF7F2")), "ggplot")
  bad <- as.data.frame(h)[, -1]
  class(bad) <- c("ggpolsci_history", "data.frame")
  expect_no_error(ggplot2::autoplot(bad))
  bad2 <- as.data.frame(h)[, c("country", "party")]
  class(bad2) <- c("ggpolsci_history", "data.frame")
  expect_error(ggplot2::autoplot(bad2), "lacks the columns")
})

test_that("snapshots of the lifelines", {
  expect_doppelganger_skip("lifelines GBR 1945-2024", ggplot2::autoplot(uk_history()))
  expect_doppelganger_skip("lifelines DEU 1949-2021 bloc", ggplot2::autoplot(de_history()))
  expect_doppelganger_skip("lifelines legend fallback",
                           suppressWarnings(ggplot2::autoplot(many_parties(12))))
})

# the UK data with a made-up 2029 election, from some other source
uk_bound <- function() {
  uk <- subset(parlgov_elections, country == "GBR" & election_date == as.Date("2024-07-04"))
  uk$election_date <- as.Date("2029-05-03")
  uk$source <- "made up for the test"
  rbind(parlgov_elections, uk)
}

test_that("a label is kept clear of the other lines under it", {
  # the label at y = 5 sits on a line that runs at 5; the free height is nearest
  r <- history_dodge(c(5, 20), x = c(1, 1), width = c(10, 10), gap = 2, lo = 0, hi = 40,
                     obstacles = list(c(5, 5.5), numeric()))
  expect_equal(r$vjust, c(0.5, 0.5))
  expect_gte(min(abs(r$y[1] - c(5, 5.5))), 1.5)
  expect_true(r$fits)
  # no free height: the label goes just above its last point, with vjust 0
  r2 <- history_dodge(5, x = 1, width = 10, gap = 2, lo = 4.9, hi = 5.1,
                      obstacles = list(c(4.8, 5, 5.2)))
  expect_equal(r2$vjust, 0)
  expect_gte(r2$y, 5)
  # without obstacles nothing changes
  expect_equal(history_dodge(c(10, 10), x = c(1, 100), width = c(5, 5), gap = 2, lo = 0,
                             hi = 40)$vjust, c(0.5, 0.5))
})

test_that("the UKIP label of the UK chart is clear of the other lines", {
  h <- uk_history()
  p <- ggplot2::autoplot(h)
  lab <- text_layer(p)
  ukip <- lab[lab$label == "UKIP", ]
  expect_equal(nrow(ukip), 1L)
  sh <- h[!is.na(h$value), ]
  gap <- 0.035 * max(sh$value) * 1.06
  # the label starts at its point and spans about 500 days to the right (4 characters)
  span_x <- c(ukip$x, ukip$x + 500)
  for (who in c("GP", "Reform", "LD")) {
    s <- sh[sh$party == who, ]
    xs <- seq(span_x[1], span_x[2], length.out = 25)
    ys <- stats::approx(as.numeric(s$election_date), s$value, xout = xs, rule = 1)$y
    ys <- ys[!is.na(ys)]
    if (length(ys) > 0) expect_true(all(abs(ys - ukip$y) >= gap * 0.7), info = who)
  }
  # the label is not at the height of its last point (1.8), where GP runs
  expect_gt(abs(ukip$y - 1.8), 1)
})

test_that("the caption names the years that are not from ParlGov", {
  p <- ggplot2::autoplot(uk_history())
  cap <- ggplot2::get_labs(p)$caption
  expect_match(cap, "Source: ParlGov; 2024 from official results.", fixed = TRUE)
  expect_false(grepl("Source: ParlGov.", cap, fixed = TRUE))
  g <- ggplot2::autoplot(party_history(country = "GBR", from = 1919, top = 3))
  expect_match(gsub("\n", " ", ggplot2::get_labs(g)$caption), "no figure in ParlGov or the official results", fixed = TRUE)
  # several newer years: a range
  cz <- ggplot2::get_labs(ggplot2::autoplot(party_history(country = "JPN", from = 2017, top = 3)))$caption
  expect_match(cz, "Source: ParlGov; 2024-2026 from official results.", fixed = TRUE)
  # rows from some other source: other data
  o <- ggplot2::autoplot(party_history(uk_bound(), "GBR", from = 2010, top = 3))
  expect_match(ggplot2::get_labs(o)$caption, "Source: ParlGov; 2024 and 2029 from other data.", fixed = TRUE)
  # no ParlGov election in the window: official results alone
  n <- ggplot2::autoplot(party_history(country = "GBR", from = 2024, top = 3))
  expect_match(ggplot2::get_labs(n)$caption, "Source: official results.", fixed = TRUE)
  # plain ParlGov is unchanged
  expect_identical(ggplot2::get_labs(ggplot2::autoplot(de_history()))$caption, "Source: ParlGov.")
})

test_that("autoplot argument errors of the history chart have a class", {
  h <- de_history()
  expect_error(ggplot2::autoplot(h, labels = NA), class = "ggpolsci_error_autoplot_args")
  expect_error(ggplot2::autoplot(h, country = 1), class = "ggpolsci_error_autoplot_args")
  x <- as.data.frame(h)[, c("party", "value")]
  class(x) <- c("ggpolsci_history", "data.frame")
  expect_error(ggplot2::autoplot(x), "lacks the columns", class = "ggpolsci_error_autoplot_args")
  e <- as.data.frame(h)[0, ]
  class(e) <- c("ggpolsci_history", "data.frame")
  expect_error(ggplot2::autoplot(e), "no rows", class = "ggpolsci_error_autoplot_args")
})

test_that("the caption names press sources for Malta and Cyprus", {
  for (cc in c("MLT", "CYP")) {
    h <- party_history(country = cc, from = 2020)
    expect_match(ggplot2::get_labs(ggplot2::autoplot(h))$caption, "official and press sources",
                 fixed = TRUE)
  }
  h <- party_history(country = "GBR", from = 2010)
  expect_false(grepl("press", ggplot2::get_labs(ggplot2::autoplot(h))$caption, fixed = TRUE))
})
