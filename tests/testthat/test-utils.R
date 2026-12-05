test_that("fold_text folds case, accents and punctuation", {
  expect_equal(fold_text(c("Gr\u00fcne", "Les R\u00e9publicains", "S&D", "  Partido   Popular ",
                           "Fianna F\u00e1il", "Stra\u00dfe")),
               c("grune", "les republicains", "sd", "partido popular", "fianna fail", "strasse"))
  expect_equal(fold_text("\u039d\u0394"), "\u03bd\u03b4")
})
test_that("the fixture has the package's columns", {
  expect_equal(names(fixture_table()), party_table_columns())
  expect_length(v1_countries(), 64)
})

test_that("fold_text covers the extra letters and keeps NA", {
  expect_equal(fold_text(c("\u00c6on", "\u0153uvre", "\u00d8re", "\u0141\u00f3d\u017a",
                           "\u0111", "\u00f0", "\u00fe", "\u0131")),
               c("aeon", "oeuvre", "ore", "lodz", "d", "d", "th", "i"))
  expect_equal(fold_text(c("\u0218tiin\u021b\u0103", "\u015eahin", "\u010cesk\u00e1",
                           "\u00d1and\u00fa", "S\u00e3o Jo\u00e3o")),
               c("stiinta", "sahin", "ceska", "nandu", "sao joao"))
  expect_equal(fold_text(c(NA, "")), c(NA_character_, ""))
  expect_equal(fold_text("\u05e9\u05dc\u05d5\u05dd"), "\u05e9\u05dc\u05d5\u05dd")
})

test_that("fold_text handles Maltese h, odd spaces, decomposed accents and Turkish I", {
  expect_equal(fold_text(c("\u0126amrun", "\u0127bieb")), c("hamrun", "hbieb"))
  expect_equal(fold_text(c("a\u00a0b", "  a\u202fb\u3000 ", "\u3000x\u00a0\u00a0y\u3000")),
               c("a b", "a b", "x y"))
  expect_equal(fold_text(c("Gru\u0308ne", "Fa\u0301il", "Se\u0301ne\u0301")),
               c("grune", "fail", "sene"))
  expect_equal(fold_text("\u0130zmir"), "izmir")
  expect_equal(fold_text(c("\u0394\u03b7\u03bc\u03bf\u03ba\u03c1\u03b1\u03c4\u03af\u03b1",
                           "\u65e5\u672c\u7dad\u65b0\u306e\u4f1a", "\ud55c\uad6d")),
               c("\u03b4\u03b7\u03bc\u03bf\u03ba\u03c1\u03b1\u03c4\u03af\u03b1",
                 "\u65e5\u672c\u7dad\u65b0\u306e\u4f1a", "\ud55c\uad6d"))
})

test_that("fixture column types follow the package contract", {
  fx <- fixture_table()
  expect_equal(nrow(fx), 17)
  for (v in c("partyfacts_id", "parlgov_id", "manifesto_id", "year_first", "year_last"))
    expect_type(fx[[v]], "integer")
  for (v in c("checked_on", "valid_from", "valid_to")) expect_s3_class(fx[[v]], "Date")
  expect_type(fx$left_right, "double")
  expect_type(fx$wikidata_id, "character")
  expect_type(fx$notes, "character")
  expect_true(all(is.na(fx$valid_from)))
  expect_equal(fx$manifesto_id[1], 51320L)
  expect_equal(sum(!is.na(fx$manifesto_id)), 1)
  expect_equal(fx$aliases[2], "Conservatives | Tories")
  expect_equal(fx$name_short[9], "Gr\u00fcne")
  expect_equal(fx$name_native[17], "\u039d\u03ad\u03b1 \u0394\u03b7\u03bc\u03bf\u03ba\u03c1\u03b1\u03c4\u03af\u03b1")
  expect_equal(fx$checked_on[1], as.Date("2026-11-01"))
})

test_that("party_columns and v1_countries are fixed lists", {
  expect_length(party_columns(), 21)
  expect_equal(party_columns()[c(1, 10, 21)], c("partyfacts_id", "color", "notes"))
  expect_length(party_table_columns(), 26)
  expect_equal(setdiff(party_table_columns(), party_columns()),
               c("ches_id", "vparty_id", "name_common", "left_right_source",
                 "left_right_n_surveys"))
  expect_equal(intersect(party_table_columns(), party_columns()), party_columns())
  expect_equal(v1_countries()[c(1, 64)], c("AUS", "GEO"))
  expect_false(anyDuplicated(v1_countries()) > 0)
})

test_that("local_party_table swaps in the fixture", {
  local_party_table()
  expect_equal(pc_table(), fixture_table())
})
