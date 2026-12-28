# autoplot() of a seat_flow() result

us_flow <- function() {
  seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA", redrawn = redrawn)
}
no_change <- function() {
  d <- data.frame(id = paste0("s", 1:12),
                  w = rep(c("Lab", "Con", "LD"), c(6, 4, 2)))
  seat_flow(d, d, id, w, country = "GBR")
}
caption_of <- function(p) ggplot2::get_labs(p)$caption

test_that("the flow and the matrix are ggplots with the seats-not-voters caption", {
  x <- us_flow()
  for (type in c("flow", "matrix")) {
    p <- ggplot2::autoplot(x, type = type)
    expect_s3_class(p, "ggplot")
    expect_match(caption_of(p), "Seats, not voters", fixed = TRUE)
    expect_no_error(ggplot2::ggplot_build(p))
  }
  expect_match(caption_of(ggplot2::autoplot(x)),
               "20 seats changed hands (11 in redrawn districts, outlined).", fixed = TRUE)
})

test_that("the zero-change caption says so", {
  p <- ggplot2::autoplot(no_change())
  expect_match(caption_of(p), "No seat changed hands.", fixed = TRUE)
  expect_no_error(ggplot2::ggplot_build(p))
})

test_that("type, labels and theme are checked", {
  x <- us_flow()
  expect_error(ggplot2::autoplot(x, type = "bars"), "\"flow\" or \"matrix\"")
  expect_error(ggplot2::autoplot(x, theme = "nope"), "complete ggplot2 theme")
  expect_error(ggplot2::autoplot(x, labels = NA), "labels")
  expect_s3_class(ggplot2::autoplot(x, labels = FALSE), "ggplot")
})

test_that("New seat, Abolished and Other get neutral colors with no not-found message", {
  before <- data.frame(id = c("a", "b", "c", "d"), w = c("Lab", "Lab", "Con", "Other"))
  now <- data.frame(id = c("a", "b", "e", "d"), w = c("Lab", "Con", "Con", "Other"))
  x <- suppressMessages(seat_flow(now, before, id, w, country = "GBR"))
  expect_no_message(p <- ggplot2::autoplot(x), message = "not found")
  expect_no_error(ggplot2::ggplot_build(p))
  expect_no_message(p <- ggplot2::autoplot(x, type = "matrix"), message = "not found")
  expect_no_error(ggplot2::ggplot_build(p))
})

test_that("Independent, Ind and Speaker get the neutral gray with no not-found message", {
  before <- data.frame(id = letters[1:6], w = c("Lab", "Lab", "Con", "Independent", "Ind", "Speaker"))
  now <- data.frame(id = letters[1:6], w = c("Lab", "Con", "Con", "Independent", "Lab", "Speaker"))
  x <- seat_flow(now, before, id, w, country = "GBR")
  for (type in c("flow", "matrix")) {
    expect_no_message(p <- ggplot2::autoplot(x, type = type), message = "not found")
    expect_no_error(ggplot2::ggplot_build(p))
  }
  pd <- seat_flow_plot_data(x, "GBR", ggplot2::theme_gray())
  gray <- unname(pd$colors[c("Independent", "Ind", "Speaker", "Other")[1:3]])
  expect_length(unique(gray), 1L)
  expect_false(any(is.na(pd$colors[c("Independent", "Ind", "Speaker")])))
  # the neutral names are last in the party order, after the real parties
  expect_identical(utils::tail(pd$cats, 3), c("Independent", "Ind", "Speaker"))
})

test_that("the coalition type check still gives its error", {
  expect_identical(check_autoplot_type(c("matrix", "bars"), c("matrix", "bars")), "matrix")
  expect_identical(check_autoplot_type("bars", c("matrix", "bars")), "bars")
  expect_error(check_autoplot_type("x", c("matrix", "bars")),
               "`type` must be \"matrix\" or \"bars\".", fixed = TRUE)
})

test_that("snapshots of the flow charts", {
  expect_doppelganger_skip("seat flow US", ggplot2::autoplot(us_flow()))
  expect_doppelganger_skip("seat flow US matrix", ggplot2::autoplot(us_flow(), type = "matrix"))
  expect_doppelganger_skip("seat flow no change", ggplot2::autoplot(no_change()))
})

own_flow <- function() {
  before <- data.frame(seat = paste0("S", 1:6), party = c("Lab", "Lab", "Lab", "Con", "Con", "LD"))
  now <- data.frame(seat = paste0("S", c(1:4, 6, 7)), party = c("Lab", "Lab", "Con", "Con", "LD", "LD"))
  suppressMessages(seat_flow(now, before, seat, party, country = "GBR"))
}
layer_geoms <- function(p) vapply(p$layers, function(l) class(l$geom)[1], "")
poly_layers <- function(p) {
  i <- which(layer_geoms(p) == "GeomPolygon")
  lapply(i, function(k) ggplot2::layer_data(p, k))
}

test_that("new and abolished ribbons are neutral, faint and not outlined", {
  p <- ggplot2::autoplot(own_flow())
  layers <- poly_layers(p)
  # held, neutral and changed layers: 3 in all (no redrawn layer without redrawn)
  expect_equal(length(layers), 3L)
  neutral <- layers[[2]]
  expect_equal(unique(neutral$alpha), 0.5)
  expect_true(all(is.na(neutral$colour)))
  expect_equal(length(unique(neutral$group)), 2L)
  # the neutral shades are not party colors
  expect_false(any(toupper(neutral$fill) %in% c("#DC241F", "#0087DC", "#FAA61A")))
  # only one ribbon is in full color: the seat that changed hands
  expect_equal(length(unique(layers[[3]]$group)), 1L)
  expect_equal(unique(layers[[3]]$alpha), 0.9)
})

test_that("a new seat in a redrawn district is neutral and not outlined", {
  before <- data.frame(id = c("a", "b"), w = c("Lab", "Con"))
  now <- data.frame(id = c("a", "b", "c"), w = c("Lab", "Lab", "Con"), r = c(FALSE, TRUE, TRUE))
  x <- suppressMessages(seat_flow(now, before, id, w, redrawn = r, country = "GBR"))
  p <- ggplot2::autoplot(x)
  layers <- poly_layers(p)
  outlined <- Filter(function(d) any(!is.na(d$colour)), layers)
  # only the seat that changed hands (b, redrawn) is outlined; the new seat c is not
  expect_equal(length(outlined), 1L)
  expect_equal(length(unique(outlined[[1]]$group)), 1L)
  expect_match(caption_of(p), "1 seat changed hands (1 in redrawn districts, outlined).",
               fixed = TRUE)
})

test_that("the flow labels its ribbons: changes in bold, seats kept in plain", {
  p <- ggplot2::autoplot(us_flow())
  i <- which(layer_geoms(p) == "GeomLabel")
  expect_length(i, 1L)
  d <- ggplot2::layer_data(p, i)
  expect_setequal(d$label, c("Rep to Dem 11 (7 redrawn)", "Dem to Rep 9 (4 redrawn)",
                             "Dem kept 204", "Rep kept 211"))
  expect_equal(d$fontface[grepl("kept", d$label)], c("plain", "plain"))
  expect_equal(d$fontface[!grepl("kept", d$label)], c("bold", "bold"))
  expect_equal(unique(d$x), 1.5)
  # spread apart: the labels do not sit on each other
  yy <- sort(d$y)
  expect_true(all(diff(yy) > 0))
  # labels = FALSE: no counts
  q <- ggplot2::autoplot(us_flow(), labels = FALSE)
  expect_false("GeomLabel" %in% layer_geoms(q))
  # no redrawn: the label has no redrawn clause
  nr <- seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA")
  r <- ggplot2::autoplot(nr)
  j <- which(layer_geoms(r) == "GeomLabel")
  expect_setequal(ggplot2::layer_data(r, j)$label,
                  c("Rep to Dem 11", "Dem to Rep 9", "Dem kept 204", "Rep kept 211"))
  expect_no_error(ggplot2::ggplot_build(r))
  expect_no_error(ggplot2::ggplot_build(p))
})

test_that("the matrix has its own caption, and the redrawn clause needs redrawn", {
  m <- caption_of(ggplot2::autoplot(us_flow(), type = "matrix"))
  expect_match(gsub("\n", " ", m), "each cell counts the seats that went from the row party to the column party",
               fixed = TRUE)
  expect_no_match(m, "ribbon")
  expect_match(m, "20 seats changed hands (11 in redrawn districts).", fixed = TRUE)
  nr <- seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA")
  expect_match(caption_of(ggplot2::autoplot(nr)), "20 seats changed hands.", fixed = TRUE)
  expect_no_match(caption_of(ggplot2::autoplot(nr)), "redrawn")
  expect_no_match(caption_of(ggplot2::autoplot(nr, type = "matrix")), "redrawn")
})

test_that("the matrix keys do not collide for names with spaces", {
  before <- data.frame(id = 1:3, w = c("A B", "A", "A"))
  now <- data.frame(id = 1:3, w = c("C", "B C", "A"))
  x <- seat_flow(now, before, id, w)
  p <- ggplot2::autoplot(x, type = "matrix")
  d <- ggplot2::layer_data(p, 2)
  expect_equal(sort(as.integer(d$label[d$label != ""])), c(1L, 1L, 1L))
})

test_that("autoplot argument errors have a class", {
  expect_error(ggplot2::autoplot(us_flow(), labels = NA), class = "ggpolsci_error_autoplot_args")
  x <- as.data.frame(us_flow())[, c("from", "to")]
  class(x) <- c("ggpolsci_seat_flow", "data.frame")
  expect_error(ggplot2::autoplot(x), "lacks the columns", class = "ggpolsci_error_autoplot_args")
})

# a flow where the order by seats makes a ribbon cross another one
cross_flow <- function() {
  before <- data.frame(id = 1:28, w = rep(c("A", "B", "C"), c(15, 10, 3)))
  now <- before
  now$w[1:5] <- "C"
  suppressMessages(seat_flow(now, before, id, w))
}

test_that("the party order makes the ribbons cross less, and keeps ties in seat order", {
  x <- cross_flow()
  fl <- as.data.frame(x)
  # seats before and now: A 15 + 10, B 10 + 10, C 3 + 8; A to C crosses B
  by_seats <- c("A", "B", "C")
  ord <- seat_flow_order(fl, by_seats)
  expect_lt(seat_flow_crossings(fl, ord), seat_flow_crossings(fl, by_seats))
  expect_equal(seat_flow_crossings(fl, ord), 0)
  # the US flow: two parties, nothing to gain, the order by seats stays
  pd <- seat_flow_plot_data(us_flow(), NULL, theme_polsci())
  expect_identical(seat_flow_order(pd$fl, pd$cats), pd$cats)
  # "Other" and the like stay at the top (the end of the order)
  fl2 <- rbind(fl, data.frame(from = "Other", to = "A", seats = 3L, held = FALSE, redrawn = 0L))
  expect_identical(utils::tail(seat_flow_order(fl2, c(by_seats, "Other")), 1), "Other")
})

test_that("with more than 6 parties the order is improved by swaps and never made worse", {
  p <- LETTERS[1:8]
  before <- data.frame(id = 1:80, w = rep(p, each = 10))
  now <- before
  now$w[c(1:4, 71:74)] <- c(rep("H", 4), rep("A", 4))
  x <- suppressMessages(seat_flow(now, before, id, w))
  fl <- as.data.frame(x)
  ord <- seat_flow_order(fl, p)
  expect_setequal(ord, p)
  expect_lte(seat_flow_crossings(fl, ord), seat_flow_crossings(fl, p))
})

test_that("view = 'changed' drops the held seats and labels the sides", {
  p <- ggplot2::autoplot(us_flow(), view = "changed", periods = c("2022", "2024"))
  expect_match(gsub("\n", " ", caption_of(p)), "Seats that a party kept are left out.", fixed = TRUE)
  alphas <- vapply(poly_layers(p), function(d) unique(d$alpha)[1], 0)
  expect_false(0.25 %in% alphas)
  b <- ggplot2::ggplot_build(p)
  expect_equal(b$layout$panel_params[[1]]$x$get_labels(), c("2022\nlost by", "2024\nwon by"))
  # each side has its own order: the two swaps do not cross
  pd <- seat_flow_changed_only(seat_flow_plot_data(us_flow(), NULL, theme_polsci()), "autoplot")
  s <- seat_flow_order_sides(pd$fl, pd$cats)
  expect_equal(seat_flow_crossings(pd$fl, s$left, s$right), 0)
  expect_gt(seat_flow_crossings(pd$fl, pd$cats, pd$cats), 0)
  # with no change, the full flow and a message
  expect_message(q <- ggplot2::autoplot(no_change(), view = "changed"),
                 class = "ggpolsci_message_flow_view")
  expect_match(caption_of(q), "No seat changed hands.", fixed = TRUE)
})

test_that("periods label the two elections, in the flow and the matrix", {
  p <- ggplot2::autoplot(us_flow(), periods = c("2022", "2024"))
  b <- ggplot2::ggplot_build(p)
  expect_equal(b$layout$panel_params[[1]]$x$get_labels(), c("2022", "2024"))
  m <- ggplot2::autoplot(us_flow(), type = "matrix", periods = c("2022", "2024"))
  expect_equal(ggplot2::get_labs(m)$x, "2024")
  expect_equal(ggplot2::get_labs(m)$y, "2022")
})

test_that("lump draws small parties as Other and keeps their swaps as changes", {
  before <- data.frame(id = 1:40, w = c(rep("A", 20), rep("B", 15), "s1", "s1", "s2", "s3", "s3"))
  now <- before
  now$w[36] <- "s2"   # s1 to s2: a change between two small parties
  now$w[1:3] <- "B"
  x <- suppressMessages(seat_flow(now, before, id, w))
  pd <- suppressMessages(seat_flow_plot_data(x, NULL, theme_polsci(), lump = 3))
  expect_false(any(c("s1", "s2", "s3") %in% c(pd$fl$from, pd$fl$to)))
  oo <- pd$fl[pd$fl$from == "Other" & pd$fl$to == "Other", ]
  expect_equal(sort(oo$held), c(FALSE, TRUE))
  expect_equal(sum(oo$seats), 5)
  expect_equal(pd$changed, 4)
  # lump = 0 changes nothing
  expect_identical(suppressMessages(seat_flow_plot_data(x, NULL, theme_polsci()))$fl$from,
                   as.data.frame(x)$from)
})

test_that("small changes are faint, unlabeled and named in the caption", {
  before <- data.frame(id = 1:200, w = rep(c("A", "B"), c(120, 80)))
  now <- before
  now$w[1:40] <- "B"   # a large change
  now$w[121:122] <- "A" # a small one: 2 of 200 seats, under 1.5%
  x <- suppressMessages(seat_flow(now, before, id, w))
  p <- suppressMessages(ggplot2::autoplot(x))
  alphas <- vapply(poly_layers(p), function(d) unique(d$alpha)[1], 0)
  expect_true(0.45 %in% alphas)
  expect_match(caption_of(p), "Faint ribbons: changes of fewer than 3 seats.", fixed = TRUE)
  d <- ggplot2::layer_data(p, which(layer_geoms(p) == "GeomLabel"))
  expect_false(any(grepl(" 2$", d$label)))
  expect_true("A to B 40" %in% d$label)
})

test_that("every block is labeled when the labels fit", {
  p <- ggplot2::autoplot(us_flow())
  d <- ggplot2::layer_data(p, which(layer_geoms(p) == "GeomText"))
  expect_setequal(d$label, c("Dem 213", "Rep 222", "Dem 215", "Rep 220"))
})

test_that("view, periods and lump are checked", {
  expect_error(ggplot2::autoplot(us_flow(), view = "kept"), class = "ggpolsci_error_autoplot_args")
  expect_error(ggplot2::autoplot(us_flow(), periods = "2024"), class = "ggpolsci_error_autoplot_args")
  expect_error(ggplot2::autoplot(us_flow(), periods = c("a", NA)), class = "ggpolsci_error_autoplot_args")
  expect_error(ggplot2::autoplot(us_flow(), lump = -1), class = "ggpolsci_error_autoplot_args")
  expect_error(ggplot2::autoplot(us_flow(), lump = c(1, 2)), class = "ggpolsci_error_autoplot_args")
})

test_that("snapshots of the redesigned views", {
  expect_doppelganger_skip("seat flow US changed",
                           ggplot2::autoplot(us_flow(), view = "changed", periods = c("2022", "2024")))
  expect_doppelganger_skip("seat flow crossing order", suppressMessages(ggplot2::autoplot(cross_flow())))
})

test_that("the matrix keeps every seat after lump, when a pair has a held and a changed row", {
  before <- data.frame(id = 1:200, w = c(rep("A", 120), rep("B", 70), rep("c", 5), rep("d", 5)))
  now <- before
  now$w[191:195] <- "d"   # c to d: two small parties swap seats
  x <- suppressMessages(seat_flow(now, before, id, w))
  m <- suppressMessages(ggplot2::autoplot(x, type = "matrix", lump = 10))
  d <- ggplot2::layer_data(m, 2)
  expect_equal(sum(as.integer(d$label[d$label != ""])), 200L)
})
