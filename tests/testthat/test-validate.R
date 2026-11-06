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
