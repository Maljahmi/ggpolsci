# Wave 5b: chamber_thresholds, threshold_gaps(), us_president_2024 and
# closest_flip().

# the cheapest set of rows with at least `need` electors, by trying every set
brute_cover <- function(ev, cost, need) {
  n <- length(ev)
  best <- Inf
  for (k in seq_len(2^n - 1)) {
    s <- which(bitwAnd(k, 2^(seq_len(n) - 1)) > 0)
    if (sum(ev[s]) >= need) best <- min(best, sum(cost[s]))
  }
  best
}

test_that("closest_flip matches brute force on random small cases", {
  set.seed(42)
  for (t in 1:60) {
    n <- sample(5:11, 1)
    d <- data.frame(state = paste0("S", seq_len(n)), ev = sample(1:12, n, TRUE),
                    margin = sample(1:5000, n, TRUE),
                    winner = sample(c("A", "B"), n, TRUE, prob = c(0.7, 0.3)),
                    stringsAsFactors = FALSE)
    tot <- tapply(d$ev, d$winner, sum)
    if (length(tot) < 2 || tot[["A"]] == tot[["B"]]) next
    win <- names(tot)[which.max(tot)]
    lose <- setdiff(c("A", "B"), win)
    target <- ceiling(sum(d$ev) / 2) + 1
    need <- max(0, target - tot[[lose]])
    cand <- d[d$winner == win, ]
    if (sum(cand$ev) < need) next
    p <- closest_flip(d, state, ev, margin, winner, target = target)
    cost <- floor(cand$margin / 2) + 1
    expect_equal(attr(p, "total_cost"), brute_cover(cand$ev, cost, need))
    expect_gte(attr(p, "total_ev"), min(target, tot[[lose]] + sum(cand$ev)))
    expect_equal(sum(p$cost[p$chosen]), attr(p, "total_cost"))
  }
})

test_that("closest_flip prices a state at the voters who would have to switch", {
  d <- data.frame(s = c("a", "b", "c"), e = c(10, 10, 10), m = c(1, 2, 3),
                  w = c("X", "X", "X"), stringsAsFactors = FALSE)
  p <- closest_flip(d, s, e, m, w, target = 10, fixed_ev = c(Y = 5))
  expect_equal(p$cost, c(1, 2, 2))
  expect_equal(attr(p, "loser"), "Y")
  expect_equal(attr(p, "needed_ev"), 5)
  expect_equal(sum(p$chosen), 1)
  expect_equal(attr(p, "total_cost"), 1)
})

test_that("closest_flip reproduces the 2024 result and a valid path", {
  d <- us_president_2024
  held <- c(Democratic = sum(d$ev_fixed_dem), Republican = sum(d$ev_fixed_rep))
  p <- closest_flip(d, state, ev_flip, margin, winner, fixed_ev = held)
  expect_equal(attr(p, "winner"), "Republican")
  expect_equal(unname(attr(p, "start_ev")[["Republican"]]), 312)
  expect_equal(unname(attr(p, "start_ev")[["Democratic"]]), 226)
  expect_equal(attr(p, "needed_ev"), 44)
  expect_gte(attr(p, "total_ev"), 270)
  expect_equal(sum(p$ev[p$chosen]), attr(p, "total_ev") - 226)
  expect_true(all(p$state %in% d$state[d$winner == "Republican"]))
  # no cheaper path exists among the cheapest-first greedy sets
  o <- p[order(p$cost / p$ev), ]
  k <- which(cumsum(o$ev) >= 44)[1]
  expect_lte(attr(p, "total_cost"), sum(o$cost[seq_len(k)]))
  # the rows are cheapest first and the running totals add up
  expect_false(is.unsorted(p$cost))
  expect_equal(p$cum_ev, 226 + cumsum(p$ev))
})

test_that("closest_flip stops on bad input", {
  d <- data.frame(s = c("a", "b"), e = c(5, 4), m = c(10, NA), w = c("X", "Y"), stringsAsFactors = FALSE)
  expect_error(closest_flip(d, s, e, m, w), class = "ggpolsci_error_args")
  d$m <- c(10, 20)
  d$e <- c(5, 5)
  expect_error(closest_flip(d, s, e, m, w), class = "ggpolsci_error_args")   # tie
  d$e <- c(5, 4)
  expect_error(closest_flip(d, s, e, m, w, target = 100), class = "ggpolsci_error_args")
})

test_that("threshold_gaps does the arithmetic", {
  g <- threshold_gaps(c(Republican = 53, Democratic = 47), "Senate")
  r <- g[g$party == "Republican", ]
  expect_equal(r$need, c(51, 60, 67, 67, 67, 67))
  expect_equal(r$gap, c(-2, 7, 14, 14, 14, 14))
  expect_equal(r$has, c(TRUE, rep(FALSE, 5)))
  dem <- g[g$party == "Democratic" & g$rule == "Cloture on legislation", ]
  expect_equal(dem$gap, 13)
  expect_equal(attr(g, "as_of"), as.Date("2026-12-04"))
  h <- threshold_gaps(data.frame(party = c("R", "D"), seats = c(220, 215)), "House")
  expect_equal(h$need[h$party == "R"], c(218, 290, 290, 290))
  expect_equal(h$gap[h$party == "D"], c(3, 75, 75, 75))
  expect_error(threshold_gaps(c(R = 300, D = 200), "House"), class = "ggpolsci_error_args")
  expect_error(threshold_gaps(c(R = 1), "Congress"), class = "ggpolsci_error_args")
})

test_that("chamber_thresholds and us_president_2024 are sound", {
  t <- chamber_thresholds
  expect_true(all(nzchar(t$source)) && all(grepl("Art[.]|Rule XXII", t$source)))
  expect_true(all(t$as_of == as.Date("2026-12-04")))
  n <- c(House = 435, Senate = 100)[t$chamber]
  want <- ifelse(t$fraction == 0.5, floor(n / 2) + 1, ceiling(t$fraction * n - 1e-9))
  expect_equal(t$seats_at_full_membership, as.integer(unname(want)))
  d <- us_president_2024
  expect_equal(nrow(d), 51)
  expect_true("DC" %in% d$state)
  expect_equal(sum(d$ev), 538)
  expect_equal(d$ev, d$ev_flip + d$ev_fixed_dem + d$ev_fixed_rep)
  expect_equal(d$margin, abs(d$rep - d$dem))
  expect_equal(d$winner, ifelse(d$rep > d$dem, "Republican", "Democratic"))
  expect_equal(c(sum(d$dem), sum(d$rep)), c(75017613, 77302580))
})
