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

test_that("the flow labels the ribbons that changed hands with their counts", {
  p <- ggplot2::autoplot(us_flow())
  i <- which(layer_geoms(p) == "GeomLabel")
  expect_length(i, 1L)
  d <- ggplot2::layer_data(p, i)
  expect_setequal(d$label, c("11 Rep to Dem, 7 redrawn", "9 Dem to Rep, 4 redrawn"))
  expect_equal(unique(d$x), 1.5)
  # spread apart: the labels do not sit on each other
  expect_gt(abs(diff(d$y)), 0)
  # labels = FALSE: no counts
  q <- ggplot2::autoplot(us_flow(), labels = FALSE)
  expect_false("GeomLabel" %in% layer_geoms(q))
  # no redrawn: the label has no redrawn clause
  nr <- seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA")
  r <- ggplot2::autoplot(nr)
  j <- which(layer_geoms(r) == "GeomLabel")
  expect_setequal(ggplot2::layer_data(r, j)$label, c("11 Rep to Dem", "9 Dem to Rep"))
  expect_no_error(ggplot2::ggplot_build(r))
  expect_no_error(ggplot2::ggplot_build(p))
})

test_that("the matrix has its own caption, and the redrawn clause needs redrawn", {
  m <- caption_of(ggplot2::autoplot(us_flow(), type = "matrix"))
  expect_match(m, "each cell counts the seats that went from the row party to the column party",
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
