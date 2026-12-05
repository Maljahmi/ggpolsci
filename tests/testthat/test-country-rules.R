# `country =` in the row-wise functions: length 1 applies to all values,
# length(x) applies per value, a list is a set, any other length is an error.
# The scales keep set semantics.

# Two parties with the same short name in two countries
same_name_table <- function() {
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
  dup$color <- c("#111111", "#222222")
  dup$left_right <- c(2, 8)
  dup
}

test_that("a country of length 1 applies to every value", {
  local_party_table()
  expect_equal(party_lookup(c("Lab", "Con"), country = "GBR")$country, c("GBR", "GBR"))
  expect_equal(unname(party_colors(c("Lab", "Con"), country = "GBR")),
               unname(party_colors(c("Lab", "Con"), country = c("GBR"))))
})

test_that("a country of length(x) applies per value", {
  local_party_table(same_name_table())
  x <- c("Same", "Same")
  lk <- party_lookup(x, country = c("GBR", "DEU"))
  expect_equal(lk$name_english, c("One", "Two"))
  expect_equal(unname(party_colors(x, country = c("GBR", "DEU"))), c("#111111", "#222222"))
  # a one-value call with one code works too
  expect_equal(party_lookup("Same", country = "DEU")$name_english, "Two")
  # NA means all countries (here: ambiguous)
  expect_error(party_lookup(x, country = c("GBR", NA)), "matches 2 parties")
  expect_equal(label_party("english", country = list("GBR", "DEU"))(x), c("One", "Two"))
  f <- party_factor(x, country = c("GBR", "DEU"))
  expect_equal(as.character(f), x)
})

test_that("a list is a set: length 1 for every value, length n one set per value", {
  local_party_table()
  one_set <- party_lookup(c("Lab", "SPD"), country = list(c("GBR", "DEU")))
  expect_equal(one_set$country, c("GBR", "DEU"))
  per <- party_lookup(c("Lab", "SPD"), country = list("GBR", c("DEU", "FRA")))
  expect_equal(per$country, c("GBR", "DEU"))
  expect_equal(party_lookup(c("Lab", "Con"), country = list("GBR"))$country, c("GBR", "GBR"))
  expect_equal(unname(party_colors(c("Lab", "SPD"), country = list(c("GBR", "DEU")))),
               unname(party_colors(c("Lab", "SPD"))))
})

test_that("any other length is an error of class ggpolsci_error_country_length", {
  local_party_table()
  bad <- c("GBR", "DEU")
  x <- c("Lab", "Con", "SPD")
  expect_error(party_lookup(x, country = bad), class = "ggpolsci_error_country_length")
  expect_error(party_colors(x, country = bad), class = "ggpolsci_error_country_length")
  expect_error(party_factor(x, country = bad), class = "ggpolsci_error_country_length")
  expect_error(label_party(country = as.list(bad))(x), class = "ggpolsci_error_country_length")
  expect_error(party_lookup(x, country = list("GBR", "DEU")),
               class = "ggpolsci_error_country_length")
  expect_error(party_colors(x, country = character()),
               class = "ggpolsci_error_country_length")
  expect_error(party_lookup(x, country = bad), "`country` has length 2")
  expect_error(party_lookup(x, country = bad), "3 values", fixed = TRUE)
  expect_error(add_party_colors(data.frame(party = x), party, country = bad),
               class = "ggpolsci_error_country_length")
})

test_that("add_party_colors gives the same result for a bare column and data$col", {
  local_party_table(same_name_table())
  d <- data.frame(party = c("Same", "Same", "Same"), iso = c("GBR", "DEU", "GBR"))
  a <- add_party_colors(d, party, country = iso)
  b <- add_party_colors(d, party, country = d$iso)
  cc <- add_party_colors(d, party, country = .data$iso)
  expect_equal(a$party_color, c("#111111", "#222222", "#111111"))
  expect_identical(a, b)
  expect_identical(a, cc)
  # a single code applies to every row; a vector of another length errors
  expect_equal(add_party_colors(d, party, country = "DEU")$party_color, rep("#222222", 3))
  expect_error(add_party_colors(d, party, country = c("GBR", "DEU")),
               class = "ggpolsci_error_country_length")
  # a data frame of one row
  one <- add_party_colors(d[1, ], party, country = iso)
  expect_equal(one$party_color, "#111111")
})

test_that("scales keep set semantics: a vector is a set", {
  local_party_table()
  s <- scale_fill_party(country = c("GBR", "DEU"), check = FALSE)
  expect_equal(unname(s$lookup(c("Lab", "SPD", "Con"))),
               unname(party_colors(c("Lab", "SPD", "Con"))))
  expect_no_error(scale_fill_party(country = c("GBR", "DEU", "FRA"), check = FALSE))
})

test_that("coalition_options takes country per row or for all rows", {
  local_party_table()
  de <- data.frame(p = c("SPD", "CDU", "Gr"), s = c(100, 150, 60))
  base <- suppressMessages(coalition_options(de, p, s, country = "DEU"))
  per <- suppressMessages(coalition_options(de, p, s, country = rep("DEU", 3)))
  expect_equal(base, per)
  lst <- suppressMessages(coalition_options(de, p, s, country = list("DEU")))
  expect_equal(base, lst)
  expect_error(coalition_options(de, p, s, country = c("DEU", "GBR")),
               class = "ggpolsci_error_country_length")
})
