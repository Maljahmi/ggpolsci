# us_house_2024: shape, the certified result, and the swing at 0

house_long <- function(d) {
  d <- d[!d$uncontested, ]
  data.frame(id = rep(d$id, 3), party = rep(c("Dem", "Rep", "Other"), each = nrow(d)),
             votes = c(d$dem, d$rep, d$other), stringsAsFactors = FALSE)
}

test_that("us_house_2024 has the right shape", {
  d <- us_house_2024
  expect_equal(nrow(d), 435L)
  expect_equal(names(d), c("state", "district", "id", "dem", "rep", "other",
                           "total", "winner", "runner_up", "margin", "uncontested", "redrawn"))
  expect_false(anyDuplicated(d$id) > 0)
  expect_equal(length(unique(d$state)), 50L)
  expect_true(all(grepl("^[A-Z]{2}-([0-9]{2}|AL)$", d$id)))
  expect_equal(sum(d$district == 0L), 6L)
  expect_true(all(grepl("-AL$", d$id[d$district == 0L])))
  expect_false("DC" %in% d$state)
})

test_that("us_house_2024 has the certified 2024 result", {
  d <- us_house_2024
  expect_equal(sum(d$winner == "Rep"), 220L)
  expect_equal(sum(d$winner == "Dem"), 215L)
  expect_true(all(d$winner %in% c("Dem", "Rep")))
  # the winner has the most votes among the candidates
  ok <- !is.na(d$total)
  expect_true(all(d$margin[ok] >= 0))
  expect_equal(sum(is.na(d$total)), 2L)
  expect_true(all(d$uncontested[is.na(d$total)]))
  expect_equal(d$total[ok], d$dem[ok] + d$rep[ok] + d$other[ok])
  # winner codes are party_table codes
  expect_true(all(c("Dem", "Rep") %in% party_table$name_short[party_table$country == "USA"]))
})

test_that("a swing of 0 reproduces the winners of contested seats", {
  d <- us_house_2024
  s <- seats_at_swing(house_long(d), c("Dem", "Rep"), c(0, 5, -5),
                      type = "uniform", by = "district", id = "id")
  z <- s[s$swing == 0, ]
  expect_equal(nrow(z), sum(!d$uncontested))
  expect_equal(z$winner, d$winner[match(z$id, d$id)])
  expect_false(any(z$changed))
  # a swing toward the Democrats can only move seats to them
  up <- s[s$swing == 5 & s$changed, ]
  expect_true(all(up$winner == "Dem"))
  dn <- s[s$swing == -5 & s$changed, ]
  expect_true(all(dn$winner == "Rep"))
})
