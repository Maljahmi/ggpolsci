# "Did you mean" in the not-found message: close names from the same
# countries, only when they are close.

test_that("a close name is suggested", {
  local_party_table()
  expect_message(party_lookup("Labor", country = "GBR"),
                 paste0("party_lookup(): 1 party not found: Labor. Did you mean \"Labour\"? ",
                        "Check the spelling; ?party_table says which parties are included."),
                 fixed = TRUE)
  expect_message(party_lookup("Conservatves", country = "GBR"),
                 "Did you mean \"Conservatives\"?", fixed = TRUE)
  # accents and case are folded before the names are compared
  expect_message(party_lookup("GRUNEN", country = "DEU"), "Did you mean \"Gr\u00fcne\"?",
                 fixed = TRUE)
})

test_that("only names from the given countries are suggested", {
  local_party_table()
  expect_message(party_lookup("Democrat", country = "USA"), "Did you mean \"Democrats\"?",
                 fixed = TRUE)
  msg <- testthat::capture_messages(party_lookup("Democrat", country = "GBR"))
  expect_false(grepl("Did you mean", msg, fixed = TRUE))
  # without a country, every country is searched
  expect_message(party_lookup("Democrat"), "Did you mean \"Democrats\"?", fixed = TRUE)
})

test_that("at most three names, one per party, closest first", {
  local_party_table()
  # two parties (FRA and PRT) share the name: it is shown once
  s <- party_suggestions("Socialist Part", NA_integer_)
  expect_equal(s, list(`Socialist Part` = "Socialist Party"))
  # many parties hold the word "Party": the three shortest names
  many <- party_suggestions("Party", NA_integer_, country = "GBR")
  expect_equal(many[[1]], c("Green Party", "Brexit Party", "Labour Party"))
  expect_equal(close_names("Labour Part", name_keys(pc_table()), n = 1), "Labour Party")
})

test_that("names that are not close get no suggestion", {
  local_party_table()
  expect_message(party_lookup("Foo", country = "GBR"),
                 paste0("party_lookup(): 1 party not found: Foo. ",
                        "Check the spelling; ?party_table says which parties are included."),
                 fixed = TRUE)
  expect_equal(party_suggestions("Nonesuch", NA_integer_), list())
  # short names are too close to many others
  expect_equal(party_suggestions("Lav", NA_integer_, country = "GBR"), list())
  # two changes in a five-letter name is too many
  expect_equal(party_suggestions("Labxr", NA_integer_, country = "GBR"), list())
  # IDs get no suggestions
  expect_equal(party_suggestions(9009, NA_integer_), list())
  expect_equal(party_suggestions("9009", NA_integer_, by = "partyfacts"), list())
  expect_equal(party_suggestions("9009", NA_integer_), list())
})

test_that("a name that holds the value as words is suggested", {
  local_party_table()
  expect_message(party_lookup("Reform", country = "GBR"), "Did you mean \"Reform UK\"?",
                 fixed = TRUE)
})

test_that("the whole-word rule needs a country", {
  local_party_table()
  # without a country, a generic word would bring up parties anywhere
  expect_equal(party_suggestions("Party", NA_integer_), list())
  expect_equal(party_suggestions("Reform", NA_integer_), list())
  msg <- testthat::capture_messages(party_lookup("Reform"))
  expect_false(grepl("Did you mean", msg, fixed = TRUE))
  # close spellings are still suggested without a country
  expect_equal(party_suggestions("Labour Part", NA_integer_),
               list(`Labour Part` = "Labour Party"))
  # with a country, the whole-word rule applies
  expect_equal(party_suggestions("Reform", NA_integer_, country = "GBR"),
               list(Reform = "Reform UK"))
  # a country per value: only values with a country use it
  s <- party_suggestions(c("Reform", "Party"), c(NA_integer_, NA_integer_),
                         country = list(NA, "GBR"))
  expect_equal(names(s), "Party")
})

test_that("ParlGov catch-all rows are never suggested", {
  tbl <- fixture_table()
  extra <- tbl[tbl$country == "FRA", , drop = FALSE][1, ]
  extra$partyfacts_id <- 99126L
  extra$parlgov_id <- NA_integer_
  extra$manifesto_id <- NA_integer_
  extra$name_short <- "d-g"
  extra$name_english <- "other left"
  extra$name_native <- "divers gauche"
  extra$aliases <- NA_character_
  tbl <- rbind(tbl, extra)
  local_party_table(tbl)
  # one change away, and the value as a whole word: neither is suggested
  expect_equal(party_suggestions("other lft", NA_integer_), list())
  expect_equal(party_suggestions("other lft", NA_integer_, country = "FRA"), list())
  expect_equal(party_suggestions("Other", NA_integer_, country = "FRA"), list())
  msg <- testthat::capture_messages(party_lookup("divers gauch", country = "FRA"))
  expect_false(grepl("Did you mean", msg, fixed = TRUE))
  # the row itself still matches
  expect_equal(party_lookup("other left", country = "FRA")$name_short, "d-g")
})

test_that("several values each get their own suggestions", {
  local_party_table()
  expect_message(party_lookup(c("Labor", "Foo", "Grens"), country = "GBR"),
                 paste0("3 parties not found: Labor, Foo, Grens. For Labor, did you mean ",
                        "\"Labour\"? For Grens, did you mean \"Greens\"? Check the spelling"),
                 fixed = TRUE)
})

test_that("each value uses its own country in add_party_colors()", {
  local_party_table()
  d <- data.frame(p = c("Labor", "Republcans"), iso = c("GBR", "USA"))
  expect_message(add_party_colors(d, p, country = iso),
                 "For Labor, did you mean \"Labour\"? For Republcans, did you mean \"Republicans\"?",
                 fixed = TRUE)
  d2 <- data.frame(p = c("Labor", "Republcans"), iso = c("USA", "GBR"))
  msg <- testthat::capture_messages(add_party_colors(d2, p, country = iso))
  expect_false(grepl("Did you mean|did you mean", msg))
})

test_that("the other lookup functions and the party scales suggest too", {
  local_party_table()
  expect_message(party_colors("Labor", country = "GBR"), "Did you mean \"Labour\"?", fixed = TRUE)
  expect_message(party_factor("Labor", country = "GBR"), "Did you mean \"Labour\"?", fixed = TRUE)
  d <- data.frame(party = c("Lab", "Labor"), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", check = FALSE)
  expect_message(ggplot2::ggplot_build(p),
                 "scale_fill_party(): 1 party not found: Labor. Did you mean \"Labour\"?",
                 fixed = TRUE)
  # family scales give their own hint, no party names
  f <- ggplot2::ggplot(data.frame(f = "Social democracyy", v = 1),
                       ggplot2::aes(f, v, fill = f)) + ggplot2::geom_col() +
    scale_fill_family(check = FALSE)
  msg <- testthat::capture_messages(ggplot2::ggplot_build(f))
  expect_false(grepl("Did you mean", msg, fixed = TRUE))
})

test_that("the message with suggestions is still shown once per session", {
  local_party_table()
  withr::local_options(rlib_message_verbosity = "default")
  forget_shown_messages()
  withr::defer(forget_shown_messages())
  expect_message(party_lookup("Labor", country = "GBR"), "Did you mean \"Labour\"?",
                 fixed = TRUE)
  expect_no_message(party_lookup("Labor", country = "GBR"))
  # another country gives other suggestions, so another message
  expect_message(party_lookup("Labor", country = "USA"), class = "ggpolsci_unmatched")
})
