# Message rules: readability messages are keyed by their content, the
# "once per session" note comes with the first message only, and
# save_figure()'s rules and grayscale messages are classed and come once per
# journal.

count_class <- function(expr, class) {
  n <- 0L
  withCallingHandlers(expr, message = function(cnd) {
    if (inherits(cnd, class)) n <<- n + 1L
    rlang::cnd_muffle(cnd)
  })
  n
}

test_that("the readability message is keyed by its content, not by the function", {
  local_party_table()
  local_once_messages()
  d <- data.frame(party = factor(c("Lab", "SNP"), levels = c("Lab", "SNP")), v = 1)
  fill <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party(country = "GBR")
  colour <- ggplot2::ggplot(d, ggplot2::aes(party, v, colour = party)) +
    ggplot2::geom_point() + scale_color_party(country = "GBR")
  expect_equal(count_class(ggplot2::ggplot_build(fill), "ggpolsci_readability"), 1L)
  # the same problem from the other function stays quiet
  expect_equal(count_class(ggplot2::ggplot_build(colour), "ggpolsci_readability"), 0L)
  # another problem still comes
  d2 <- data.frame(party = factor(c("Lab", "Grn"), levels = c("Lab", "Grn")), v = 1)
  other <- ggplot2::ggplot(d2, ggplot2::aes(party, v, colour = party)) +
    ggplot2::geom_point() + scale_color_party(country = "GBR")
  expect_equal(count_class(ggplot2::ggplot_build(other), "ggpolsci_readability"), 1L)
})

test_that("inform_once keys on `key` when it is given", {
  local_once_messages()
  a <- count_class(inform_once("first text", "ggpolsci_test", key = "k"), "ggpolsci_test")
  b <- count_class(inform_once("second text", "ggpolsci_test", key = "k"), "ggpolsci_test")
  c2 <- count_class(inform_once("second text", "ggpolsci_test", key = "other"), "ggpolsci_test")
  d <- count_class(inform_once("second text", "ggpolsci_other", key = "other"), "ggpolsci_other")
  expect_equal(c(a, b, c2, d), c(1L, 0L, 1L, 1L))
})

test_that("the once-per-session note is on the first message only", {
  local_once_messages()
  m1 <- testthat::capture_messages(inform_once("one", "ggpolsci_test"))
  m2 <- testthat::capture_messages(inform_once("two", "ggpolsci_test"))
  expect_match(m1, "This message is shown once per session.", fixed = TRUE)
  expect_false(grepl("once per session", m2, fixed = TRUE))
  # forgetting the messages brings the note back
  forget_shown_messages()
  m3 <- testthat::capture_messages(inform_once("three", "ggpolsci_test"))
  expect_match(m3, "once per session", fixed = TRUE)
})

test_that("a held-back message does not use up the note", {
  local_once_messages()
  with_unmarked_messages("ggpolsci_test", {
    held <- testthat::capture_messages(inform_once("held", "ggpolsci_test"))
  })
  expect_match(held, "once per session", fixed = TRUE)
  later <- testthat::capture_messages(inform_once("held", "ggpolsci_test"))
  expect_match(later, "once per session", fixed = TRUE)
})

test_that("save_figure's rules message is classed and comes once per journal", {
  testthat::skip_if_not(has_cairo())
  local_once_messages()
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  f <- withr::local_tempfile(fileext = ".pdf")
  expect_equal(count_class(save_figure(p, f, journal = "PA"), "ggpolsci_journal_rules"), 1L)
  expect_equal(count_class(save_figure(p, f, journal = "PA"), "ggpolsci_journal_rules"), 0L)
  expect_equal(count_class(save_figure(p, f, journal = "BJPolS"), "ggpolsci_journal_rules"), 1L)
  # verbose shows it every time
  withr::with_options(list(rlib_message_verbosity = "verbose"), {
    expect_equal(count_class(save_figure(p, f, journal = "PA"), "ggpolsci_journal_rules"), 1L)
    expect_equal(count_class(save_figure(p, f, journal = "PA"), "ggpolsci_journal_rules"), 1L)
  })
})

test_that("save_figure's grayscale message comes once per journal and problem", {
  testthat::skip_if_not(has_cairo())
  local_party_table()
  local_once_messages()
  d <- data.frame(party = factor(c("Lab", "Con", "LD"), levels = c("Lab", "Con", "LD")), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party(country = "GBR", check = TRUE)
  f <- withr::local_tempfile(fileext = ".pdf")
  suppressMessages(ggplot2::ggplot_build(p))
  expect_equal(count_class(save_figure(p, f, journal = "APSR"), "ggpolsci_grayscale"), 1L)
  expect_equal(count_class(save_figure(p, f, journal = "APSR"), "ggpolsci_grayscale"), 0L)
  # the same plot for another journal that asks for grayscale is a new message
  expect_equal(count_class(save_figure(p, f, journal = "PSRM"), "ggpolsci_grayscale"), 1L)
})

test_that("name_keys is built once per table", {
  local_party_table()
  tbl <- pc_table()
  tbl$name_short[1] <- "Cache test party"
  real <- fold_text
  n <- 0L
  local_mocked_bindings(fold_text = function(x) {
    n <<- n + 1L
    real(x)
  })
  k1 <- name_keys(tbl)
  after_first <- n
  k2 <- name_keys(tbl)
  expect_gt(after_first, 0L)
  expect_equal(n, after_first)
  expect_identical(k1, k2)
  # a different table gets its own keys
  k3 <- name_keys(tbl[1:3, ])
  expect_lt(nrow(k3), nrow(k1))
  expect_gt(n, after_first)
})
