# seat_flow_widget(): the interactive seat flow

test_that("the widget carries the flow, both orders and the texts", {
  skip_if_not_installed("htmlwidgets")
  flow <- seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA", redrawn = redrawn)
  w <- seat_flow_widget(flow, periods = c("2022", "2024"))
  expect_s3_class(w, "htmlwidget")
  expect_s3_class(w, "seatflow")
  x <- w$x
  expect_setequal(unique(x$rows$kind), c("held", "changed"))
  expect_equal(sum(x$rows$seats), 435)
  expect_equal(x$changed, 20)
  expect_equal(x$n, 435)
  expect_true(x$redrawn_given)
  expect_equal(unlist(x$periods), c("2022", "2024"))
  expect_equal(x$view, "all")
  expect_equal(x$title_all, "20 of 435 seats changed hands")
  expect_equal(x$title_changed, "Where the 20 seats that changed hands went")
  expect_false(grepl("\n", x$caption_all, fixed = TRUE))
  expect_match(x$caption_changed, "Seats that a party kept are left out.", fixed = TRUE)
  # the browser draws from the top: the orders are those of autoplot(), reversed
  pd <- seat_flow_plot_data(flow, NULL, theme_polsci())
  expect_equal(unlist(x$order_all), rev(seat_flow_order(pd$fl, pd$cats)))
  expect_false(identical(unlist(x$order_changed_left), unlist(x$order_changed_right)))
  expect_true(all(grepl("^#[0-9A-F]{6}$", unlist(x$colors))))
  expect_match(x$ink, "^#[0-9A-F]{6}$")
  # the JavaScript ships with the package
  js <- system.file("htmlwidgets", "seatflow.js", package = "ggpolsci")
  expect_true(nzchar(js))
  expect_true(file.exists(system.file("htmlwidgets", "seatflow.yaml", package = "ggpolsci")))
})

test_that("the widget starts in the view asked, and a flow with no change has one view", {
  skip_if_not_installed("htmlwidgets")
  flow <- seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA")
  expect_equal(seat_flow_widget(flow, view = "changed")$x$view, "changed")
  d <- data.frame(id = paste0("s", 1:6), w = rep(c("Lab", "Con"), 3))
  same <- seat_flow(d, d, id, w, country = "GBR")
  x <- seat_flow_widget(same)$x
  expect_equal(x$changed, 0)
  expect_equal(x$title_all, "No seat changed hands")
})

test_that("small changes are marked small, and lump works as in autoplot()", {
  skip_if_not_installed("htmlwidgets")
  before <- data.frame(id = 1:200, w = c(rep("A", 120), rep("B", 78), "c", "c"))
  now <- before
  now$w[1:40] <- "B"
  now$w[121:122] <- "A"
  x <- suppressMessages(seat_flow(now, before, id, w))
  r <- suppressMessages(seat_flow_widget(x))$x$rows
  expect_equal(r$small[r$from == "B" & r$to == "A"], TRUE)
  expect_equal(r$small[r$from == "A" & r$to == "B"], FALSE)
  r2 <- suppressMessages(seat_flow_widget(x, lump = 5))$x$rows
  expect_true("Other" %in% r2$from)
  expect_false("c" %in% r2$from)
})

test_that("seat_flow_widget() checks its arguments", {
  skip_if_not_installed("htmlwidgets")
  flow <- seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA")
  expect_error(seat_flow_widget(data.frame(a = 1)), "result of seat_flow",
               class = "ggpolsci_error_autoplot_args")
  expect_error(seat_flow_widget(flow, view = "x"), "seat_flow_widget()", fixed = TRUE)
  expect_error(seat_flow_widget(flow, periods = 1:2), class = "ggpolsci_error_autoplot_args")
  expect_error(seat_flow_widget(flow, lump = NA), class = "ggpolsci_error_autoplot_args")
})
