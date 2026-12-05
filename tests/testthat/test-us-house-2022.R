# us_house_2022: shape, the certified result, ME-02 final round, and `redrawn`

test_that("us_house_2022 has the same districts as us_house_2024", {
  d <- us_house_2022
  expect_equal(nrow(d), 435L)
  expect_identical(d$id, us_house_2024$id)
  expect_equal(names(d), names(us_house_2024))
  expect_equal(names(d)[ncol(d)], "redrawn")
  expect_equal(length(unique(d$state)), 50L)
})

test_that("us_house_2022 has the certified 2022 result", {
  d <- us_house_2022
  expect_equal(sum(d$winner == "Rep"), 222L)
  expect_equal(sum(d$winner == "Dem"), 213L)
  expect_true(all(d$winner %in% c("Dem", "Rep")))
  ok <- !is.na(d$total)
  expect_equal(d$total[ok], d$dem[ok] + d$rep[ok] + d$other[ok])
  expect_true(all(d$margin[ok] >= 0))
})

test_that("us_house_2022 ME-02 is the final round of the ranked choice count", {
  m <- us_house_2022[us_house_2022$id == "ME-02", ]
  expect_equal(m$dem, 165136L)
  expect_equal(m$rep, 146142L)
  expect_equal(m$other, 0L)
  expect_equal(m$total, 311278L)
  expect_equal(m$margin, 18994L)
  expect_equal(m$winner, "Dem")
  expect_equal(m$runner_up, "Rep")
})

test_that("us_house_2022 codes the unopposed winners the source counts as 1 vote", {
  d <- us_house_2022
  u <- d[d$id %in% c("FL-05", "LA-04"), ]
  expect_true(all(u$uncontested))
  expect_true(all(is.na(u$total) & is.na(u$margin)))
  expect_equal(u$winner, c("Rep", "Rep"))
  expect_equal(sum(is.na(d$total)), 2L)
})

test_that("redrawn marks the five states with new 2024 districts", {
  expect_type(us_house_2024$redrawn, "logical")
  expect_equal(sum(us_house_2024$redrawn), 67L)
  expect_setequal(unique(us_house_2024$state[us_house_2024$redrawn]),
                  c("AL", "GA", "LA", "NC", "NY"))
  expect_equal(as.vector(table(us_house_2024$state[us_house_2024$redrawn])[c("AL", "GA", "LA", "NC", "NY")]),
               c(7L, 14L, 6L, 14L, 26L))
  expect_false(any(us_house_2022$redrawn))
})
