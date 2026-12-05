test_that("names match exactly and after folding", {
  local_party_table()
  r <- party_lookup(c("Lab", "labour party", "Gr\u00fcne", "GRUNE", "Les Republicains"),
                    country = list(c("GBR", "DEU", "FRA")))
  expect_equal(r$partyfacts_id, c(9001, 9001, 9013, 9013, 9022))
  expect_equal(r$input[3], "Gr\u00fcne")
})
test_that("numbers are Party Facts IDs; other IDs need by =", {
  local_party_table()
  expect_equal(party_lookup(9012)$name_short, "SPD")
  expect_equal(party_lookup(9101, by = "parlgov")$partyfacts_id, 9001)
  expect_equal(party_lookup("51320", by = "manifesto")$partyfacts_id, 9001)
})
test_that("ambiguous names and bad country codes are errors", {
  local_party_table()
  expect_error(party_lookup("PS"), "Parti socialiste")
  expect_error(party_lookup("PS"), "Partido Socialista")
  expect_equal(party_lookup("PS", country = "PRT")$partyfacts_id, 9031)
  expect_error(party_lookup("Lab", country = "UK"), "alpha-3")
})
test_that("an exact match beats a folded one", {
  tbl <- fixture_table()[c(1, 4), ]
  tbl$name_short <- c("Lab", "LAB")
  local_party_table(tbl)
  expect_equal(party_lookup(c("Lab", "LAB"))$partyfacts_id, c(9001, 9004))
  expect_error(party_lookup("lab"), "2 parties")
})
test_that("unmatched values give NA rows and one message", {
  local_party_table()
  expect_message(r <- party_lookup(c("Lab", "Foo", "Bar"), country = "GBR"),
                 "2 parties not found: Foo, Bar", fixed = TRUE)
  expect_true(is.na(r$partyfacts_id[2]))
  expect_message(party_colors(c("9001", "9002")), "by = \"partyfacts\"", fixed = TRUE)
})
test_that("the not-found message says to check the spelling and ?party_table", {
  local_party_table()
  expect_message(
    party_lookup("Foo", country = "GBR"),
    paste0("party_lookup(): 1 party not found: Foo. ",
           "Check the spelling; ?party_table says which parties are included."),
    fixed = TRUE)
})
test_that("ambiguous names say which parties they are", {
  tbl <- fixture_table()[c(1, 4), ]
  tbl$name_short <- "PC"
  tbl$name_english <- c("Communist Party", "Civic Party")
  tbl$name_native <- c("Partido Comunista", "Civic Party")
  tbl$country <- "CHL"
  tbl$partyfacts_id <- c(162L, 7985L)
  tbl$aliases <- NA_character_
  tbl$name_short[2] <- "pc"
  local_party_table(tbl)
  e <- expect_error(party_lookup("Pc"), "2 parties")
  msg <- conditionMessage(e)
  expect_match(msg, "PC: Communist Party (Partido Comunista), CHL, Party Facts ID 162",
               fixed = TRUE)
  expect_match(msg, "pc: Civic Party, CHL, Party Facts ID 7985", fixed = TRUE)
})
test_that("non-Latin native names match exactly", {
  local_party_table()
  nd <- "\u039d\u03ad\u03b1 \u0394\u03b7\u03bc\u03bf\u03ba\u03c1\u03b1\u03c4\u03af\u03b1"
  expect_equal(party_lookup(nd)$partyfacts_id, 9051)
})
test_that("party_colors gives named hex codes, tints and gray for unknowns", {
  local_party_table()
  expect_equal(party_colors(c("Lab", "Con"), country = "GBR"), c(Lab = "#E4003B", Con = "#0087DC"))
  expect_equal(unname(party_colors("CDU", country = "DEU", tint = 0.5)), "#808080")
  expect_equal(unname(suppressMessages(party_colors("Foo", country = "GBR"))), "#999999")
})
test_that("add_party_colors works with a country column", {
  local_party_table()
  d <- data.frame(p = c("PS", "PS", "Lab"), iso = c("FRA", "PRT", "GBR"))
  expect_equal(add_party_colors(d, p, country = iso)$party_color, c("#ED1651", "#FF66FF", "#E4003B"))
})
test_that("party_factor orders left to right with unscored parties last", {
  local_party_table()
  f <- party_factor(c("Con", "Ref", "Lab", "Grn", "LD", NA), country = "GBR")
  expect_equal(levels(f), c("Grn", "Lab", "LD", "Con", "Ref"))
  expect_true(is.na(f[6]))
})

test_that("add_party_colors applies a single code, a set and an NA country", {
  local_party_table()
  d <- data.frame(p = c("Lab", "PS"))
  expect_message(r <- add_party_colors(d, p, country = "GBR", by = "name"), "1 party not found")
  expect_equal(r$party_color, c("#E4003B", "#999999"))
  expect_error(add_party_colors(d, p), "Parti socialiste")
  d3 <- data.frame(p = c("PS", "PS", "PS"))
  expect_equal(add_party_colors(d3, p, country = list(c("FRA", "GBR")))$party_color, rep("#ED1651", 3))
  d2 <- data.frame(p = c("Lab", "PS"), iso = c("GBR", NA))
  expect_error(add_party_colors(d2, p, country = iso), "Partido Socialista")
  d4 <- data.frame(p = c("Lab", "Grune"), iso = c(NA, NA))
  expect_equal(add_party_colors(d4, p, country = iso)$party_color, c("#E4003B", "#1AA037"))
})
test_that("messages start with the function and tints are checked", {
  local_party_table()
  expect_message(party_factor(c("Foo", "Lab"), country = "GBR"), "party_factor(): 1 party not found", fixed = TRUE)
  expect_message(add_party_colors(data.frame(p = "Foo"), p), "add_party_colors(): 1 party not found", fixed = TRUE)
  expect_error(party_colors("Lab", tint = 2), "party_colors(): `tint` must be numbers between 0 and 1", fixed = TRUE)
  expect_error(party_lookup("Lab", by = "nope"), "by")
  expect_equal(party_lookup(c("Lab", NA))$partyfacts_id, c(9001, NA))
  expect_equal(party_colors(9001:9002, tint = 1), c("9001" = "#FFFFFF", "9002" = "#FFFFFF"))
})

test_that("country codes: bad format, uncovered and several", {
  local_party_table()
  expect_error(party_lookup("Lab", country = "UK"), "unknown country code: UK. Use ISO 3166 alpha-3",
               fixed = TRUE)
  e <- expect_error(party_lookup("Lab", country = "NGA"), "no parties for country code NGA.",
                    fixed = TRUE)
  expect_match(conditionMessage(e),
               paste0("Codes are ISO 3166 alpha-3, such as \"DEU\" for Germany; ",
                      "?party_table lists the countries covered."), fixed = TRUE)
  expect_error(party_lookup("Lab", country = list(c("UK", "NGA"))), "unknown country code: UK.",
               fixed = TRUE)
  expect_error(party_lookup("Lab", country = list(c("NGA", "ARG"))), "country code NGA, ARG.",
               fixed = TRUE)
  expect_error(party_colors("Lab", country = "NGA"), "party_colors(): no parties", fixed = TRUE)
})

test_that("blank values are gray or NA but not reported", {
  local_party_table()
  expect_no_message(r <- party_lookup(c("", "  "), country = "GBR"))
  expect_true(all(is.na(r$partyfacts_id)))
  expect_no_message(g <- party_colors(c("", "Lab"), country = "GBR"))
  expect_equal(unname(g), c("#999999", "#E4003B"))
  expect_message(party_lookup(c("", "Foo"), country = "GBR"), "1 party not found: Foo.", fixed = TRUE)
  f <- party_factor(c("Lab", ""), country = "GBR")
  expect_equal(levels(f), c("Lab", ""))
})

test_that("same-country ambiguity only advises IDs", {
  local_party_table()
  tbl <- fixture_table()[c(1, 4), ]
  tbl$name_short <- c("Lab", "LAB")
  local_party_table(tbl)
  e <- expect_error(party_lookup("lab"), "2 parties")
  expect_match(conditionMessage(e), "Use IDs with `by = \"partyfacts\"`.", fixed = TRUE)
  expect_false(grepl("country =", conditionMessage(e), fixed = TRUE))
  local_party_table(fixture_table())
  e2 <- expect_error(party_lookup("PS"), "2 parties")
  expect_match(conditionMessage(e2), "Pass `country =`", fixed = TRUE)
})

test_that("large numeric IDs are found", {
  tbl <- fixture_table()
  tbl$partyfacts_id[1] <- 100000L
  local_party_table(tbl)
  expect_equal(party_lookup(100000)$name_short, "Lab")
  expect_equal(party_lookup("100000", by = "partyfacts")$name_short, "Lab")
})

test_that("regression checks for messages and matching", {
  local_party_table()
  expect_message(party_lookup("{Foo}", country = "GBR"), "1 party not found: {Foo}.", fixed = TRUE)
  expect_message(party_lookup("Foo"), "party_lookup(): 1 party not found", fixed = TRUE)
  tbl <- fixture_table()[1, ]
  tbl$aliases <- "Lab | lab"
  local_party_table(tbl)
  expect_equal(party_lookup("Lab")$partyfacts_id, 9001)
  local_party_table()
  m <- testthat::capture_messages(party_colors(c("9001", "Foo")))
  expect_false(grepl("look like IDs", m, fixed = TRUE))
  m2 <- testthat::capture_messages(party_colors(c("9001", "9002")))
  expect_equal(length(strsplit(m2, "\n")[[1]]), 1)
  expect_false(grepl("\n[^\n]", sub("\n$", "", m2)))
})

test_that("party_lookup(NULL) keeps the input column", {
  local_party_table()
  r <- party_lookup(NULL)
  expect_equal(names(r), c("input", party_table_columns()))
  expect_equal(nrow(r), 0L)
})
