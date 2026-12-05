# The fields added to party_table in 1.2.0: left_right_source,
# left_right_n_surveys, ches_id, vparty_id and name_common; the one-time
# message about family-level scores; label_party(style = "common").

test_that("party_table has the 26 columns, with the new types", {
  expect_identical(names(party_table), party_table_columns())
  expect_type(party_table$left_right_source, "character")
  expect_type(party_table$name_common, "character")
  for (v in c("ches_id", "vparty_id", "left_right_n_surveys")) {
    expect_type(party_table[[v]], "integer")
  }
})

test_that("left_right_source: 186 rows carry a family value, none is NA by mistake", {
  src <- party_table$left_right_source
  expect_setequal(unique(src), c("parlgov_expert", "parlgov_family", NA))
  expect_equal(sum(src %in% "parlgov_family"), 186)
  # a source exactly where there is a score
  expect_identical(is.na(src), is.na(party_table$left_right))
  # the family value comes with no expert survey, the expert value with at least one
  n <- party_table$left_right_n_surveys
  expect_true(all(n[src %in% "parlgov_family"] == 0))
  expect_true(all(n[src %in% "parlgov_expert"] >= 1 & n[src %in% "parlgov_expert"] <= 5))
  # every country outside ParlGov has no score and no survey count
  expect_true(all(is.na(n[is.na(party_table$parlgov_id)])))
  # the parties the documentation names
  at <- function(cty, short) party_table$left_right_source[party_table$country == cty &
                                                              party_table$name_short == short]
  expect_equal(at("DEU", "AfD"), "parlgov_family")
  expect_equal(at("GBR", "Reform"), "parlgov_family")
  expect_equal(at("GBR", "Lab"), "parlgov_expert")
})

test_that("ches_id and vparty_id are IDs only, and extra links are in the notes", {
  expect_gt(sum(!is.na(party_table$ches_id)), 400)
  expect_gt(sum(!is.na(party_table$vparty_id)), 600)
  expect_true(all(party_table$ches_id[!is.na(party_table$ches_id)] > 0))
  # the DUP has two CHES links; the lowest ID is kept and the other is in notes
  dup <- party_table[party_table$country == "GBR" & party_table$name_short == "DUP", ]
  expect_equal(dup$ches_id, 1115L)
  expect_match(dup$notes, "also ches_id: 1151", fixed = TRUE)
  # a note names the other IDs, never the kept one
  has <- grepl("also ches_id: ", party_table$notes, fixed = TRUE)
  other <- as.integer(sub("^.*also ches_id: ([0-9]+).*$", "\\1", party_table$notes[has]))
  expect_true(all(other > party_table$ches_id[has]))
})

test_that("name_common is set for GBR and DEU only", {
  expect_setequal(unique(party_table$country[!is.na(party_table$name_common)]), c("GBR", "DEU"))
  nm <- function(cty, short) party_table$name_common[party_table$country == cty &
                                                       party_table$name_short == short]
  expect_equal(nm("GBR", "Lab"), "Labour")
  expect_equal(nm("GBR", "LD"), "Lib Dems")
  expect_equal(nm("GBR", "SF"), "Sinn F\u00e9in")
  expect_equal(nm("DEU", "Linke"), "The Left")
  expect_equal(nm("DEU", "B90/Gr"), "Greens")
  expect_true(is.na(nm("GBR", "UKIP")))
})

test_that("label_party(style = 'common') falls back to the short name", {
  f <- label_party("common", country = "GBR")
  expect_equal(f(c("LD", "Lab", "UKIP", "Nonsense")), c("Lib Dems", "Labour", "UKIP", "Nonsense"))
  expect_equal(f(NA_character_), NA_character_)
  d <- label_party("common", country = "DEU")
  expect_equal(d(c("Linke", "CDU")), c("The Left", "CDU"))
  # a party with neither a common nor a short name falls back to the English name
  tbl <- fixture_table()
  tbl$name_short[tbl$name_short == "Con"] <- NA
  tbl$aliases[tbl$country == "GBR" & is.na(tbl$name_short)] <- "Tories"
  local_party_table(tbl)
  expect_equal(label_party("common", country = "GBR")("Tories"), "Conservative Party")
  expect_error(label_party("nickname"), "should be one of")
})

test_that("the family-level message comes once, for the order and for coalitions", {
  local_once_messages()
  expect_message(party_factor(c("AfD", "SPD", "CDU"), country = "DEU"),
                 "1 party (AfD) has a family-level left-right score, not an expert score",
                 fixed = TRUE, class = "ggpolsci_message_imputed_left_right")
  # the same call again stays quiet
  expect_no_message(party_factor(c("AfD", "SPD", "CDU"), country = "DEU"))
  # parties with expert scores give no message
  expect_no_message(party_factor(c("SPD", "CDU", "FDP"), country = "DEU"))
  # a different set of parties is a different message
  expect_message(party_factor(c("AfD", "DUP", "Lab"), country = c("DEU", "GBR", "GBR")),
                 "2 parties (AfD, DUP) have family-level left-right scores, not expert scores; their order may not be meaningful.",
                 fixed = TRUE, class = "ggpolsci_message_imputed_left_right")
})

test_that("the family-level message also comes from the scales and coalition_options()", {
  local_once_messages()
  d <- data.frame(party = c("AfD", "CDU", "SPD"), n = c(152, 208, 120))
  expect_message(
    ggplot2::ggplot_build(ggplot2::ggplot(d, ggplot2::aes(party, n, fill = party)) +
                            ggplot2::geom_col() +
                            scale_fill_party(country = "DEU", order = "left_right", check = FALSE)),
    class = "ggpolsci_message_imputed_left_right")
  forget_shown_messages()
  expect_message(
    coalition_options(d, party, n, country = "DEU", type = "connected"),
    "AfD", class = "ggpolsci_message_imputed_left_right")
  expect_no_message(coalition_options(d, party, n, country = "DEU", type = "connected"),
                    class = "ggpolsci_message_imputed_left_right")
  # an order given by the user does not use the table
  forget_shown_messages()
  expect_no_message(
    coalition_options(d, party, n, order = c("SPD", "CDU", "AfD"), type = "connected"),
    class = "ggpolsci_message_imputed_left_right")
})

test_that("no message when the table has no left_right_source", {
  local_once_messages()
  tbl <- fixture_table()
  tbl$left_right_source <- NULL
  local_party_table(tbl)
  expect_no_message(party_factor(c("Lab", "Con"), country = "GBR"),
                    class = "ggpolsci_message_imputed_left_right")
})

test_that("a fixture party with a family-level score gives the message", {
  local_once_messages()
  tbl <- fixture_table()
  tbl$left_right_source[tbl$name_short == "SNP"] <- "parlgov_family"
  tbl$left_right_n_surveys[tbl$name_short == "SNP"] <- 0L
  local_party_table(tbl)
  expect_message(party_factor(c("Lab", "SNP", "Con"), country = "GBR"),
                 "SNP", class = "ggpolsci_message_imputed_left_right")
  # a party with no score is not on the line, so it is not named here
  forget_shown_messages()
  expect_no_message(party_factor(c("Lab", "Ref"), country = "GBR"),
                    class = "ggpolsci_message_imputed_left_right")
})

test_that("the validator checks the new fields", {
  ok <- fixture_table()
  expect_length(validate_party_table(ok, countries = unique(ok$country)), 0)
  bad <- ok
  bad$left_right_source[1] <- "somewhere"
  bad$left_right_source[2] <- NA
  bad$left_right_n_surveys[3] <- 9L
  bad$left_right_source[4] <- "parlgov_family"
  bad$ches_id[5] <- -4L
  bad$name_common[11] <- "Les Verts"
  p <- validate_party_table(bad, countries = unique(bad$country))
  expect_match(p, "left_right_source 'somewhere'", all = FALSE)
  expect_match(p, "has a left_right score but no left_right_source", all = FALSE)
  expect_match(p, "left_right_n_surveys 9 is not", all = FALSE)
  expect_match(p, "parlgov_family needs left_right_n_surveys of 0", all = FALSE)
  expect_match(p, "ches_id -4", all = FALSE)
  expect_match(p, "name_common is only set for GBR and DEU", all = FALSE)
})

# The build helpers in data-raw/ (skipped when data-raw is absent)
test_that("left_right_fields counts the expert columns of ParlGov", {
  skip_if_not(dir.exists(test_path("..", "..", "data-raw")))
  for (f in c("universe", "fetch_colors", "review", "freeze")) {
    source(test_path("..", "..", "data-raw", "R", paste0(f, ".R")), local = TRUE)
  }
  pg <- data.frame(party_id = c("1", "2", "3"), left_right = c("3.0", "6.0", "8.7"),
                   castles_mair = c("3.1", NA, NA), huber_inglehart = c(NA, NA, NA),
                   ray = c("2.9", NA, NA), benoit_laver = NA_character_, chess = NA_character_,
                   stringsAsFactors = FALSE)
  tbl <- data.frame(parlgov_id = c(1L, 2L, 3L, NA, 99L), left_right = c(3, 6, NA, NA, 5))
  r <- left_right_fields(tbl, pg)
  expect_equal(r$source, c("parlgov_expert", "parlgov_family", NA, NA, NA))
  expect_equal(r$n, c(2L, 0L, 0L, NA, NA))
})

test_that("external_links keeps the lowest ID and lists the others", {
  skip_if_not(dir.exists(test_path("..", "..", "data-raw")))
  for (f in c("universe", "fetch_colors", "review", "freeze")) {
    source(test_path("..", "..", "data-raw", "R", paste0(f, ".R")), local = TRUE)
  }
  ext <- data.frame(dataset_key = c("ches", "ches", "ches", "vparty", "manifesto"),
                    dataset_party_id = c("30", "12", "40", "7", "1"),
                    partyfacts_id = c("5", "5", "6", "5", "5"), stringsAsFactors = FALSE)
  r <- external_links(c(5L, 6L, 7L), ext, "ches")
  expect_equal(r$id, c(12L, 40L, NA))
  expect_equal(r$extra, c("30", NA, NA))
  expect_equal(external_links(5L, ext, "vparty")$id, 7L)
})

test_that("add_party_fields adds the columns, the notes and name_common, and reports bad rows", {
  skip_if_not(dir.exists(test_path("..", "..", "data-raw")))
  for (f in c("universe", "fetch_colors", "review", "freeze")) {
    source(test_path("..", "..", "data-raw", "R", paste0(f, ".R")), local = TRUE)
  }
  tbl <- fixture_table()[, party_columns()]
  pg <- data.frame(party_id = as.character(tbl$parlgov_id[!is.na(tbl$parlgov_id)]),
                   stringsAsFactors = FALSE)
  pg$left_right <- as.character(tbl$left_right[!is.na(tbl$parlgov_id)])
  for (v in expert_columns()) pg[[v]] <- NA_character_
  pg$castles_mair[1] <- "3.4"
  ext <- data.frame(dataset_key = c("ches", "ches"), dataset_party_id = c("200", "100"),
                    partyfacts_id = c("9001", "9001"), stringsAsFactors = FALSE)
  nc <- data.frame(country = c("GBR", "GBR"), partyfacts_id = c("9001", "9999"),
                   name_common = c("Labour", "Ghost"), stringsAsFactors = FALSE)
  r <- add_party_fields(tbl, pg, ext, nc)
  expect_identical(names(r$table), party_table_columns())
  expect_equal(r$table$ches_id[1], 100L)
  expect_equal(r$table$notes[1], "also ches_id: 200")
  expect_equal(r$table$name_common[1], "Labour")
  expect_equal(r$table$left_right_source[1], "parlgov_expert")
  expect_equal(r$table$left_right_source[2], "parlgov_family")
  expect_true(is.na(r$table$left_right_source[tbl$name_short == "DEM"]))
  expect_match(r$problems, "9999 is not in the party table", all = FALSE)
  # the USA rows have a score and no ParlGov row
  expect_match(r$problems, "left_right 4 is not ParlGov", all = FALSE)
})
