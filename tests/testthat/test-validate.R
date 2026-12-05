six <- c("GBR", "DEU", "FRA", "PRT", "USA", "GRC")
test_that("the fixture passes", {
  expect_length(validate_party_table(fixture_table(), countries = six), 0)
})
test_that("gaps are listed one by one", {
  bad <- fixture_table()
  bad$color[1] <- NA; bad$source_url[2] <- ""; bad$checked_on[3] <- NA
  bad$partyfacts_id[5] <- bad$partyfacts_id[4]; bad$color[6] <- "#12345"
  p <- validate_party_table(bad, countries = c(six, "ITA"))
  expect_length(p, 6)
  for (s in c("color", "source_url", "checked_on", "9004", "#12345", "ITA")) {
    expect_match(p, s, all = FALSE, fixed = TRUE)
  }
})
test_that("draft mode drops unchecked rows and skips country coverage", {
  bad <- fixture_table(); bad$checked_on[1] <- NA
  expect_length(validate_party_table(bad, countries = v1_countries(), draft = TRUE), 0)
})
test_that("colors, links, families, IDs, years and dates are checked", {
  bad <- fixture_table()
  bad$color[1] <- "#AABBCCDD"
  bad$source_url[2] <- "TODO"
  bad$family[3] <- "liberal"
  bad$partyfacts_id[4] <- 0L
  bad$year_first[5] <- 2000L; bad$year_last[5] <- 1990L
  bad$checked_on[6] <- Sys.Date() + 30
  p <- validate_party_table(bad, countries = six)
  expect_length(p, 6)
  for (s in c("#AABBCCDD", "'TODO'", "'liberal'", "not above 0", "after year_last",
              "in the future")) {
    expect_match(p, s, all = FALSE, fixed = TRUE)
  }
  expect_length(validate_party_table(fixture_table(), countries = six,
                                     families = "Liberal"), sum(!fixture_table()$family %in% "Liberal"))
})

# Two rows of one country that share a name: a lookup by that name is ambiguous
same_name_pair <- function(country = c("GBR", "GBR")) {
  tbl <- fixture_table()[c(1, 2), ]
  tbl$country <- country
  tbl$name_short <- "XX"
  tbl$name_english <- c("First Party", "Second Party")
  tbl$name_native <- c("First Party", "Second Party")
  tbl$aliases <- NA_character_
  tbl$partyfacts_id <- c(9101L, 9102L)
  tbl$parlgov_id <- NA_integer_
  tbl$manifesto_id <- NA_integer_
  attr(tbl, "sheet_row") <- c(12L, 40L)
  tbl
}
test_that("two rows of one country with the same name are one problem", {
  tbl <- same_name_pair()
  p <- validate_party_table(tbl, countries = "GBR")
  expect_length(p, 1)
  expect_match(p, "rows 12, 40 (GBR) share the name \"XX\"", fixed = TRUE)
  expect_match(p, "write \"same name\" in the notes of each row", fixed = TRUE)
})
test_that("\"same name\" in the notes of every row of the group passes", {
  tbl <- same_name_pair()
  tbl$notes <- c("Same name, different party", "same name")
  expect_length(validate_party_table(tbl, countries = "GBR"), 0)
  tbl$notes <- c("Same name, different party", NA)
  expect_length(validate_party_table(tbl, countries = "GBR"), 1)
})
test_that("the same name in two countries is not a clash", {
  tbl <- same_name_pair(c("GBR", "DEU"))
  expect_length(validate_party_table(tbl, countries = c("GBR", "DEU")), 0)
})
test_that("an alias against another row's English name, and case, accents and punctuation", {
  tbl <- same_name_pair()
  tbl$name_short <- c("AA", "BB")
  tbl$aliases <- c("Second Party", NA)
  expect_length(validate_party_table(tbl, countries = "GBR"), 1)
  tbl <- same_name_pair()
  tbl$name_short <- c("MIRA", "Mira")
  expect_length(validate_party_table(tbl, countries = "GBR"), 1)
  tbl$name_short <- c("Caf\u00e9-Party", "cafe-PARTY")
  expect_length(validate_party_table(tbl, countries = "GBR"), 1)
})
test_that("linked rows with different Party Facts IDs are caught too", {
  tbl <- same_name_pair()
  expect_false(anyNA(tbl$partyfacts_id))
  expect_length(validate_party_table(tbl, countries = "GBR"), 1)
})
test_that("one row's own repeated name is not a clash", {
  tbl <- fixture_table()[1, ]
  tbl$aliases <- "Lab | lab"
  expect_length(validate_party_table(tbl, countries = "GBR"), 0)
})

test_that("every row needs a checked_on date and a source_url, blank text included", {
  bad <- fixture_table()
  bad$checked_on[1] <- NA
  bad$source_url[2] <- "   "
  bad$source_url[3] <- NA
  p <- validate_party_table(bad, countries = six)
  expect_length(p, 3)
  expect_match(p, "missing checked_on", all = FALSE, fixed = TRUE)
  expect_equal(sum(grepl("missing source_url", p, fixed = TRUE)), 2)
})

test_that("the shipped party table passes the freeze check", {
  expect_equal(validate_party_table(ggpolsci::party_table), character())
  expect_false(anyNA(ggpolsci::party_table$checked_on))
  expect_true(all(nzchar(trimws(ggpolsci::party_table$source_url))))
})
