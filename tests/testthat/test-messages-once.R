# The readability and not-found messages come once per session for each
# distinct message, and the option ggpolsci.check sets the default of `check`.

# Default verbosity and an empty cache for the rest of the calling test
local_once_messages <- function(env = parent.frame()) {
  withr::local_options(rlib_message_verbosity = "default", .local_envir = env)
  forget_shown_messages()
  withr::defer(forget_shown_messages(), envir = env)
}

once_bars <- function(parties, ...) {
  d <- data.frame(party = factor(parties, levels = parties), v = 1)
  ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party(...)
}

test_that("the readability message comes once for the same plot", {
  local_party_table()
  local_once_messages()
  p <- once_bars(c("Lab", "SNP"), country = "GBR")
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(p))
  expect_length(msgs, 1)
  expect_match(msgs, "SNP is pale on white", fixed = TRUE)
  expect_match(msgs, "This message is shown once per session.", fixed = TRUE)
  expect_no_message(ggplot2::ggplot_build(p))
  expect_no_message(ggplot2::ggplot_build(p))
})

test_that("a different problem still gives its message", {
  local_party_table()
  local_once_messages()
  expect_message(ggplot2::ggplot_build(once_bars(c("Lab", "SNP"), country = "GBR")),
                 class = "ggpolsci_readability")
  expect_message(ggplot2::ggplot_build(once_bars(c("Lab", "Lab-ish"), country = "GBR",
                                                 check = FALSE)),
                 class = "ggpolsci_unmatched")
  # same function, other problem
  d <- data.frame(party = c("Lab", "SNP", "Con"), v = 1)
  p2 <- ggplot2::ggplot(d, ggplot2::aes(party, v, colour = party)) +
    ggplot2::geom_point() + scale_color_party(country = "GBR")
  expect_message(ggplot2::ggplot_build(p2), "scale_color_party", class = "ggpolsci_readability")
})

test_that("the not-found message comes once, also from the lookup functions", {
  local_party_table()
  local_once_messages()
  p <- once_bars(c("Lab", "Nonesuch"), country = "GBR", check = FALSE)
  expect_message(ggplot2::ggplot_build(p), "1 party not found: Nonesuch",
                 class = "ggpolsci_unmatched")
  expect_no_message(ggplot2::ggplot_build(p))
  expect_message(party_lookup("Nonesuch"), class = "ggpolsci_unmatched")
  expect_no_message(party_lookup("Nonesuch"))
  expect_message(party_lookup("Other"), "Other", class = "ggpolsci_unmatched")
})

test_that("verbose shows every message every time, without the note", {
  local_party_table()
  local_once_messages()
  withr::local_options(rlib_message_verbosity = "verbose")
  p <- once_bars(c("Lab", "SNP"), country = "GBR")
  m1 <- testthat::capture_messages(ggplot2::ggplot_build(p))
  m2 <- testthat::capture_messages(ggplot2::ggplot_build(p))
  expect_length(m1, 1)
  expect_identical(m1, m2)
  expect_false(grepl("once per session", m1, fixed = TRUE))
})

test_that("quiet shows no message and does not mark it as shown", {
  local_party_table()
  local_once_messages()
  p <- once_bars(c("Lab", "SNP"), country = "GBR")
  withr::with_options(list(rlib_message_verbosity = "quiet"),
                      expect_no_message(ggplot2::ggplot_build(p)))
  expect_message(ggplot2::ggplot_build(p), class = "ggpolsci_readability")
})

test_that("the option ggpolsci.check sets the default of check", {
  local_party_table()
  local_once_messages()
  withr::local_options(ggpolsci.check = FALSE)
  expect_no_message(ggplot2::ggplot_build(once_bars(c("Lab", "SNP"), country = "GBR")))
  expect_false(scale_fill_family()$check)
  expect_false(scale_color_epgroup()$check)
  # an explicit argument wins over the option
  expect_message(ggplot2::ggplot_build(once_bars(c("Lab", "SNP"), country = "GBR",
                                                 check = TRUE)),
                 class = "ggpolsci_readability")
  withr::local_options(ggpolsci.check = TRUE)
  expect_true(scale_fill_party()$check)
})

test_that("errors are unchanged", {
  withr::local_options(ggpolsci.check = "yes")
  expect_error(scale_fill_party(), "`check` must be TRUE or FALSE", fixed = TRUE)
  expect_error(scale_fill_party(check = NA), "`check` must be TRUE or FALSE", fixed = TRUE)
})

test_that("citing a plot before it is drawn does not hide its readability message", {
  local_party_table()
  local_once_messages()
  p <- once_bars(c("Lab", "SNP"), country = "GBR")
  expect_no_message(cite_party_colors(p))
  expect_message(ggplot2::ggplot_build(p), "SNP is pale on white", class = "ggpolsci_readability")
  # after it was shown, the message stays once per session, also after citing
  expect_no_message(cite_party_colors(p))
  expect_no_message(ggplot2::ggplot_build(p))
  # the hold ends with cite_party_colors()
  expect_length(message_state$unmarked, 0)
})
