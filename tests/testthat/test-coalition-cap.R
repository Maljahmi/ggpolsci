# max_coalitions, the classed result and its print method.

equal14 <- data.frame(p = paste0("P", 1:14), s = 1)

test_that("too many coalitions stop before any row is built", {
  # 14 parties of one seat, 8 needed: the sum of C(14, k) for k >= 8
  n <- sum(choose(14, 8:14))
  expect_equal(n, 6476)
  built <- FALSE
  local_mocked_bindings(coalition_rows = function(...) {
    built <<- TRUE
    stop("rows were built")
  })
  err <- expect_error(coalition_options(equal14, p, s, type = "winning", order = equal14$p),
                      class = "ggpolsci_error_too_many_coalitions")
  expect_false(built)
  expect_match(conditionMessage(err), "6,476", fixed = TRUE)
  expect_match(conditionMessage(err), "type = \"minimal\"", fixed = TRUE)
  expect_match(conditionMessage(err), "max_coalitions", fixed = TRUE)
  expect_match(conditionMessage(err), "fewer parties", fixed = TRUE)
})

test_that("max_coalitions can be raised, and it applies to every type", {
  co <- coalition_options(equal14, p, s, type = "winning", order = equal14$p,
                          max_coalitions = 10000)
  expect_equal(nlevels(co$coalition), 6476)
  # minimal winning: choose(14, 8) = 3003, under the default of 5000
  mn <- coalition_options(equal14, p, s, order = equal14$p)
  expect_equal(nlevels(mn$coalition), 3003)
  expect_error(coalition_options(equal14, p, s, order = equal14$p, max_coalitions = 3002),
               class = "ggpolsci_error_too_many_coalitions")
  expect_error(coalition_options(equal14, p, s, order = equal14$p, type = "connected",
                                 max_coalitions = 3),
               class = "ggpolsci_error_too_many_coalitions")
})

test_that("max_coalitions is checked as an argument", {
  for (bad in list(0, -1, NA, "a", 1.5, c(1, 2), -Inf)) {
    expect_error(coalition_options(equal14, p, s, order = equal14$p, max_coalitions = bad),
                 "`max_coalitions` must be a whole number", fixed = TRUE)
  }
})

test_that("the result has class ggpolsci_coalitions and prints a summary line", {
  de <- subset(elections_example, country == "DEU")
  co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                          blocs = list("CDU/CSU" = c("CDU", "CSU")))
  expect_s3_class(co, c("ggpolsci_coalitions", "data.frame"), exact = TRUE)
  out <- cli::ansi_strip(capture.output(print(co)))
  expect_equal(out[1], "2 coalitions; minimum: SPD + CDU/CSU (328 seats)")
  expect_true(any(grepl("SPD + CDU/CSU", out[-1], fixed = TRUE)))
  # one coalition
  one <- co[co$label == "SPD + CDU/CSU", ]
  expect_equal(cli::ansi_strip(capture.output(print(one)))[1],
               "1 coalition; minimum: SPD + CDU/CSU (328 seats)")
})

test_that("an empty result prints as a plain empty table", {
  lcrx <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
  none <- suppressMessages(coalition_options(lcrx, p, s, exclude = c("L", "X"),
                                             order = lcrx$p))
  expect_s3_class(none, "ggpolsci_coalitions")
  expect_equal(cli::ansi_strip(capture.output(print(none)))[1], "0 coalitions")
})

test_that("every method also works on a plain data frame", {
  lcrx <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
  co <- coalition_options(lcrx, p, s, order = lcrx$p)
  plain <- as.data.frame(co)
  expect_false(inherits(plain, "ggpolsci_coalitions"))
  expect_s3_class(plain, "data.frame")
  expect_equal(nrow(plain), nrow(co))
  expect_equal(dim(co), dim(plain))
  expect_equal(nrow(co[co$is_minimum, ]), 2)
  expect_equal(names(co[, c("label", "party")]), c("label", "party"))
  # the summary line needs the coalition columns: without them, plain printing
  sub <- co[, c("label", "party")]
  expect_false(any(grepl("coalitions?;", capture.output(print(sub)))))
  # a plain data frame with the class stripped prints without a summary line
  expect_false(any(grepl("coalitions?;", capture.output(print(plain)))))
  # the print method works on a plain data frame carrying the class
  fake <- structure(data.frame(a = 1:2), class = c("ggpolsci_coalitions", "data.frame"))
  expect_no_error(capture.output(print(fake)))
  # ggplot2 takes the result
  expect_no_error(ggplot2::ggplot_build(
    ggplot2::ggplot(co, ggplot2::aes(seats = seats, fill = party, y = coalition,
                                     total = chamber_seats)) + geom_seatbar()))
})

test_that("dplyr verbs work on the result", {
  skip_if_not_installed("dplyr")
  lcrx <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
  co <- coalition_options(lcrx, p, s, order = lcrx$p)
  f <- dplyr::filter(co, is_minimum)
  expect_equal(nrow(f), 2)
  expect_equal(nrow(dplyr::mutate(co, z = seats * 2)), nrow(co))
  expect_equal(names(dplyr::select(co, label, seats)), c("label", "seats"))
  expect_no_error(capture.output(print(dplyr::arrange(co, dplyr::desc(seats)))))
  expect_equal(nrow(dplyr::as_tibble(co)), nrow(co))
})

test_that("the numbers in the max_coalitions documentation are right", {
  k <- 11:20
  expect_equal(sum(choose(20, k)), 431910)
  expect_equal(sum(k * choose(20, k)), 5242880)
  # the same counts from a small case that can be run: 8 parties of one seat
  eq <- data.frame(p = paste0("P", 1:8), s = 1)
  co <- coalition_options(eq, p, s, type = "winning", order = eq$p)
  expect_equal(nlevels(co$coalition), sum(choose(8, 5:8)))
  expect_equal(nrow(co), sum((5:8) * choose(8, 5:8)))
})
