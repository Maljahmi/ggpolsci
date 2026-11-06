# Small tests of the freeze helpers in data-raw/ (skipped when data-raw is absent,
# for example under R CMD check).
skip_if_not(dir.exists(test_path("..", "..", "data-raw")))
for (f in c("universe", "fetch_colors", "review", "freeze")) {
  source(test_path("..", "..", "data-raw", "R", paste0(f, ".R")), local = TRUE)
}

test_that("prepare_party_table sets the column types", {
  sh <- read_chr(test_path("fixtures", "party_colors_fixture.csv"))[1:2, ]
  sh$checked_on <- c("11/5/2026", "2026-11-05")
  sh$family[2] <- NA
  res <- prepare_party_table(sh)
  expect_length(res$problems, 0)
  expect_s3_class(res$table$checked_on, "Date")
  expect_equal(format(res$table$checked_on[1]), "2026-11-05")
  expect_type(res$table$partyfacts_id, "integer")
  expect_type(res$table$left_right, "double")
  expect_equal(res$table$family[2], "no family")
})
test_that("to_number refuses 1e3 and oversize integers", {
  expect_true(to_number("1e3", integer = TRUE)$bad)
  expect_true(to_number("3000000000", integer = TRUE)$bad)
  expect_false(to_number("NA", integer = TRUE)$bad)
})
test_that("color_changes_md lists a changed color", {
  old <- tempfile(fileext = ".csv")
  tbl <- fixture_table()
  write_csv_lf(tbl, old)
  tbl$color[1] <- "#123456"
  md <- color_changes_md(tbl, old)
  expect_match(md, "1 changed", all = FALSE)
  expect_match(md, "#123456", all = FALSE, fixed = TRUE)
})
test_that("small-table source_url allows labeled links only", {
  expect_true(valid_links("https://a.org/x.csv (votes); https://b.org/p.html (seats)"))
  expect_false(valid_links("https://x.org TODO"))
  expect_false(valid_links("TODO"))
  expect_false(valid_links("https://a.org;https://b.org"))
})
