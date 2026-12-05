# seat_flow(): the transition table of seats between two elections

us_flow <- function() {
  seat_flow(us_house_2024, us_house_2022, id, winner, country = "USA", redrawn = redrawn)
}

test_that("US House 2022 to 2024 gives the flow of 435 seats", {
  x <- us_flow()
  expect_s3_class(x, "ggpolsci_seat_flow")
  expect_s3_class(x, "data.frame")
  expect_named(x, c("from", "to", "seats", "held", "redrawn"))
  expect_type(x$seats, "integer")
  expect_type(x$redrawn, "integer")
  expect_equal(sum(x$seats), 435L)
  expect_equal(sum(x$seats[!x$held]), length(attr(x, "flipped")))
  expect_equal(attr(x, "n_new"), 0L)
  expect_equal(attr(x, "n_abolished"), 0L)
  expect_equal(attr(x, "n_seats"), 435L)
  expect_equal(attr(x, "country"), "USA")
  # what the data gives: 20 changes, 11 of them in redrawn districts
  expect_equal(length(attr(x, "flipped")), 20L)
  expect_equal(sum(x$redrawn[!x$held]), 11L)
  expect_true(all(c("GA-06", "GA-07") %in% attr(x, "flipped")))
  expect_equal(x$seats[x$from == "Rep" & x$to == "Dem"], 11L)
  expect_equal(x$seats[x$from == "Dem" & x$to == "Rep"], 9L)
  # the parties in the order of their seats before: Rep (222) first
  expect_equal(x$from[1], "Rep")
})

test_that("a bare name and a string give identical results", {
  a <- seat_flow(us_house_2024, us_house_2022, id, winner, redrawn = redrawn)
  b <- seat_flow(us_house_2024, us_house_2022, "id", "winner", redrawn = "redrawn")
  expect_identical(a, b)
})

test_that("redrawn = NULL gives 0 in every row", {
  x <- seat_flow(us_house_2024, us_house_2022, id, winner)
  expect_true(all(x$redrawn == 0L))
})

test_that("new and abolished seats are kept and reported", {
  before <- data.frame(id = c("a", "b", "c"), w = c("Lab", "Lab", "Con"))
  now <- data.frame(id = c("a", "b", "d"), w = c("Lab", "Con", "Con"))
  expect_message(x <- seat_flow(now, before, id, w), class = "ggpolsci_message_seat_flow")
  expect_equal(attr(x, "n_new"), 1L)
  expect_equal(attr(x, "n_abolished"), 1L)
  expect_equal(attr(x, "n_seats"), 3L)
  expect_equal(attr(x, "flipped"), "b")
  expect_equal(sum(x$seats), 4L)
  expect_equal(x$seats[x$from == "New seat" & x$to == "Con"], 1L)
  expect_equal(x$seats[x$from == "Con" & x$to == "Abolished"], 1L)
  # no message when the seats match
  expect_no_message(seat_flow(now[1:2, ], before[1:2, ], id, w))
})

test_that("a duplicated id is an error that names the ids", {
  before <- data.frame(id = c("a", "a", "b"), w = c("Lab", "Lab", "Con"))
  now <- data.frame(id = c("a", "b"), w = c("Lab", "Con"))
  expect_error(seat_flow(now, before, id, w), class = "ggpolsci_error_seat_flow_args")
  expect_error(seat_flow(now, before, id, w), "a")
  expect_error(seat_flow(before, now, id, w), "`now`", fixed = TRUE,
               class = "ggpolsci_error_seat_flow_args")
})

test_that("a winner of NA is an error, not a dropped seat", {
  before <- data.frame(id = c("a", "b"), w = c("Lab", "Con"))
  now <- data.frame(id = c("a", "b"), w = c("Lab", NA))
  expect_error(seat_flow(now, before, id, w), class = "ggpolsci_error_seat_flow_args")
  expect_error(seat_flow(now, before, id, w), "filled in")
  expect_error(seat_flow(now, before, id, w), "b")
})

test_that("bad arguments are errors of the right class", {
  d <- data.frame(id = "a", w = "Lab")
  expect_error(seat_flow(1, d, id, w), class = "ggpolsci_error_seat_flow_args")
  expect_error(seat_flow(d, 1, id, w), class = "ggpolsci_error_seat_flow_args")
  expect_error(seat_flow(d, d, id, nope), "nope", class = "ggpolsci_error_seat_flow_args")
  expect_error(seat_flow(d, d, id, w, redrawn = nope), "nope",
               class = "ggpolsci_error_seat_flow_args")
  d$r <- "yes"
  expect_error(seat_flow(d, d, id, w, redrawn = r), "logical",
               class = "ggpolsci_error_seat_flow_args")
})

test_that("both data frames empty is an error, one empty is not", {
  e <- data.frame(id = character(), w = character())
  expect_error(seat_flow(e, e, id, w), "no seats", class = "ggpolsci_error_seat_flow_args")
  d <- data.frame(id = c("a", "b"), w = c("Lab", "Con"))
  x <- suppressMessages(seat_flow(e, d, id, w))
  expect_equal(attr(x, "n_abolished"), 2L)
})

test_that("redrawn_given says whether redrawn was given", {
  expect_true(attr(us_flow(), "redrawn_given"))
  expect_false(attr(seat_flow(us_house_2024, us_house_2022, id, winner), "redrawn_given"))
  # the header leaves the redrawn clause out when it was not given
  out <- capture.output(print(seat_flow(us_house_2024, us_house_2022, id, winner)))
  expect_match(out[1], "20 changed hands", fixed = TRUE)
  expect_no_match(out[1], "redrawn")
  expect_match(capture.output(print(us_flow()))[1], "11 in redrawn districts", fixed = TRUE)
})

test_that("print works on a column subset", {
  x <- us_flow()
  expect_no_error(out <- capture.output(print(x[, c("from", "to")])))
  expect_match(out[1], "from")
  expect_no_error(capture.output(print(x[1:2, ])))
})

test_that("print gives a header and the table", {
  expect_snapshot(print(us_flow()))
})
