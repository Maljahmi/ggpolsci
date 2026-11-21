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

test_that("year_last_problems flags a year_last before a later seat win", {
  tbl <- data.frame(country = c("AAA", "AAA", "AAA"), name_short = c("X", "Y", "Z"),
                    partyfacts_id = c(1L, 2L, 3L), parlgov_id = c(10L, NA, 30L),
                    year_last = c(2010L, 2010L, 2010L),
                    notes = c(NA, NA, "year_last 2010 kept: a successor"))
  wins <- list(parlgov = c(`10` = 2015L, `30` = 2020L), partyfacts = c(`2` = 2008L))
  p <- year_last_problems(tbl, wins)
  expect_length(p, 1)
  expect_match(p, "AAA, X: year_last 2010, but the party won seats in 2015")
})

test_that("seat_win_years uses parliament seats and recent elections", {
  el <- data.frame(election_type = c("parliament", "parliament", "ep"),
                   seats = c("3", "0", "5"), party_id = c("10", "11", "10"),
                   election_date = c("2019-05-01", "2023-01-01", "2024-06-09"))
  re <- data.frame(seats = c("2", "0"), partyfacts_id = c("7", "8"),
                   election_date = c("2025-02-23", "2025-02-23"))
  w <- seat_win_years(el, re)
  expect_equal(unname(w$parlgov[["10"]]), 2019L)
  expect_false("11" %in% names(w$parlgov))
  expect_equal(unname(w$partyfacts[["7"]]), 2025L)
})

test_that("not_covered_table joins deferred rows and parties missing from Party Facts", {
  def <- data.frame(country = "BBB", name_short = "Q", name_english = "Q party",
                    partyfacts_id = "5", notes = "defer: no published color found")
  miss <- data.frame(country = "AAA", name_short = "R", name_english = "R party",
                     partyfacts_id = NA, reason = "no Party Facts entry", source_url = "u")
  nc <- not_covered_table(def, miss)
  expect_equal(nc$country, c("AAA", "BBB"))
  expect_equal(nc$reason[2], "no published color found")
  expect_named(nc, c("country", "name_short", "name_english", "partyfacts_id", "reason"))
})
