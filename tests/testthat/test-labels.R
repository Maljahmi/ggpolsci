test_that("label_party returns the chosen name and leaves unknowns alone", {
  local_party_table()
  expect_equal(label_party("english", country = "GBR")(c("Lab", "Foo")), c("Labour Party", "Foo"))
  expect_equal(label_party("native", country = "DEU")("Gr\u00fcne"), "B\u00fcndnis 90/Die Gr\u00fcnen")
  expect_equal(label_party()(9002), "Con")
})

test_that("label_party keeps NA and gives no message for unmatched values", {
  local_party_table()
  f <- label_party("english", country = "GBR")
  expect_no_message(out <- f(c("Lab", NA, "Foo")))
  expect_equal(out, c("Labour Party", NA, "Foo"))
})

test_that("label_party checks its arguments when it is called", {
  expect_error(label_party(by = "zzz"), "label_party(): `by` must be one of", fixed = TRUE)
  expect_error(label_party("long"))
})

test_that("label_party stops on a name that fits two countries", {
  tbl <- fixture_table()
  dup <- tbl[1:2, ]
  dup$name_short <- "Same"
  dup$country <- c("GBR", "DEU")
  dup$partyfacts_id <- c(1L, 2L)
  dup$parlgov_id <- NA_integer_
  dup$manifesto_id <- NA_integer_
  dup$name_english <- c("One", "Two")
  dup$name_native <- c("One", "Two")
  dup$aliases <- NA_character_
  local_party_table(dup)
  expect_error(label_party()("Same"), "label_party(): \"Same\" matches 2 parties", fixed = TRUE)
  expect_equal(label_party("english", country = "GBR")("Same"), "One")
})
