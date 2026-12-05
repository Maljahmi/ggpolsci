# Wave 3c: power_index(), median_party(), autoplot() of coalition_options().

# Brute force by listing every coalition of the other players
brute_banzhaf <- function(w, q) {
  n <- length(w)
  swings <- vapply(seq_len(n), function(i) {
    others <- w[-i]
    sums <- vapply(0:(2^(n - 1) - 1), function(mask) {
      sum(others[bitwAnd(mask, 2^(seq_along(others) - 1)) != 0])
    }, numeric(1))
    sum(sums < q & sums + w[i] >= q)
  }, numeric(1))
  swings
}
# Every order of the players: the player whose weight takes the running total
# to the quota is pivotal
all_perms <- function(v) {
  if (length(v) <= 1) return(list(v))
  out <- list()
  for (i in seq_along(v)) {
    for (p in all_perms(v[-i])) out[[length(out) + 1]] <- c(v[i], p)
  }
  out
}
brute_shapley <- function(w, q) {
  perms <- all_perms(seq_along(w))
  piv <- numeric(length(w))
  for (p in perms) {
    run <- cumsum(w[p])
    j <- which(run >= q)[1]
    piv[p[j]] <- piv[p[j]] + 1
  }
  piv / length(perms)
}
game <- function(w) data.frame(p = paste0("P", seq_along(w)), s = w, stringsAsFactors = FALSE)

test_that("Banzhaf and Shapley on the textbook game 4, 3, 2, 1 with quota 6", {
  g <- game(c(4, 3, 2, 1))
  b <- power_index(g, p, s, quota = 6)
  # swings 5, 3, 3, 1 out of 12 (hand count); absolute index = swings / 8
  expect_equal(b$normalized, c(5, 3, 3, 1) / 12)
  expect_equal(b$value, c(5, 3, 3, 1) / 8)
  expect_equal(b$normalized, brute_banzhaf(c(4, 3, 2, 1), 6) / 12)
  sh <- power_index(g, p, s, quota = 6, index = "shapley")
  expect_equal(sh$value, c(5, 3, 3, 1) / 12)
  expect_equal(sh$value, brute_shapley(c(4, 3, 2, 1), 6))
  expect_equal(attr(b, "quota"), 6)
  expect_equal(names(b), c("party", "seats", "value", "normalized"))
})

test_that("the DP agrees with brute force on random games", {
  set.seed(20261204)
  for (rep in 1:12) {
    n <- sample(2:8, 1)
    w <- sample(1:9, n, replace = TRUE)
    q <- sample(seq(ceiling(sum(w) / 2), sum(w)), 1)
    g <- game(w)
    b <- power_index(g, p, s, quota = q)
    expect_equal(b$normalized, brute_banzhaf(w, q) / sum(brute_banzhaf(w, q)))
    expect_equal(b$value, brute_banzhaf(w, q) / 2^(n - 1))
    if (n <= 6) {
      sh <- power_index(g, p, s, quota = q, index = "shapley")
      expect_equal(sh$value, brute_shapley(w, q))
      expect_equal(sum(sh$value), 1)
    }
  }
})

test_that("default quota is more than half of all seats; dummies get 0", {
  g <- game(c(50, 30, 20, 1))   # 101 seats, quota 51
  r <- power_index(g, p, s)
  expect_equal(attr(r, "quota"), 51)
  expect_equal(attr(r, "total"), 101)
  expect_equal(r$normalized, brute_banzhaf(c(50, 30, 20, 1), 51) / sum(brute_banzhaf(c(50, 30, 20, 1), 51)))
  d <- power_index(game(c(60, 20, 10)), p, s)   # P1 alone wins; the others are dummies
  expect_equal(d$normalized, c(1, 0, 0))
  expect_equal(d$value, c(1, 0, 0))
})

test_that("blocs act as one player, and excluded parties are dummies of a restricted game", {
  g <- data.frame(p = c("A", "B", "C", "D"), s = c(4, 2, 1, 3))
  bl <- power_index(g, p, s, quota = 6, blocs = list(BC = c("B", "C")))
  merged <- power_index(data.frame(p = c("A", "BC", "D"), s = c(4, 3, 3)), p, s, quota = 6)
  expect_equal(bl$party, c("A", "BC", "D"))
  expect_equal(bl$seats, c(4, 3, 3))
  expect_equal(bl$value, merged$value)
  ex <- power_index(g, p, s, quota = 6, exclude = "D")
  expect_equal(ex$value[ex$party == "D"], 0)
  # the others play the game 4, 2, 1 with the quota of the full chamber
  rest <- power_index(game(c(4, 2, 1)), p, s, quota = 6)
  expect_equal(ex$value[ex$party != "D"], rest$value)
  expect_equal(attr(ex, "total"), 10)
  # an excluded bloc must be excluded whole
  expect_error(power_index(g, p, s, blocs = list(BC = c("B", "C")), exclude = "B"), "bloc")
})

test_that("power_index on Germany 2025 matches brute force on the restricted game", {
  de <- subset(elections_example, country == "DEU" & seats > 0)
  r <- power_index(de, party, seats, blocs = list("CDU/CSU" = c("CDU", "CSU")),
                   exclude = "AfD")
  expect_equal(r$party, c("CDU/CSU", "AfD", "SPD", "B90/Gr", "Linke", "SSW"))
  w <- c(208, 120, 85, 64, 1)
  expect_equal(r$normalized[r$party != "AfD"], brute_banzhaf(w, 316) / sum(brute_banzhaf(w, 316)))
  expect_equal(r$value[r$party == "AfD"], 0)
  # the SSW's single seat never turns a losing coalition into a winning one
  expect_equal(r$value[r$party == "SSW"], 0)
})

test_that("power_index checks its input and says when nobody has power", {
  g <- game(c(4, 3, 2, 1))
  expect_error(power_index(g, p, s, quota = 11), "quota")
  expect_error(power_index(g, p, s, quota = 0), "quota")
  expect_error(power_index(g, p, s, quota = 2.5), "quota")
  expect_error(power_index(g, p, s, index = "x"), "index")
  expect_error(power_index(g, "p", s), "bare name|not a column")
  expect_error(power_index(rbind(g, g[1, ]), p, s), "once")
  expect_error(power_index(g, p, s, exclude = "Z"), "not in `party`")
  expect_message(none <- power_index(g, p, s, quota = 7, exclude = c("P1", "P2")),
                 class = "ggpolsci_no_power")
  expect_equal(none$value, rep(0, 4))
  expect_true(all(is.na(none$normalized)))
  # errors name the right function
  expect_error(power_index(g, p, s, blocs = list(P1 = c("P2"))), "power_index\\(\\)")
})

# Hand count for median_party: seats 45 + 2 + 10 + 43 = 100; the middle seats
# are 50 and 51, counted from the left L(1-45), C(46-47), R(48-57), X(58-100):
# both are R's.
test_that("median_party: odd N, even N held by one party, and a split", {
  four <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
  r <- median_party(four, p, s, order = c("L", "C", "R", "X"))
  expect_equal(r$party, "R")
  expect_false(r$split)
  expect_equal(r$median_seat, 51)
  # odd N: 3 + 4 + 5 = 12 is even, so use 3, 4, 6 = 13, middle seat 7 (B: 4-7)
  odd <- data.frame(p = c("A", "B", "C"), s = c(3, 4, 6))
  ro <- median_party(odd, p, s, order = c("A", "B", "C"))
  expect_equal(ro$party, "B")
  expect_equal(ro$median_seat, 7)
  # even N = 10: seats 5 and 6 belong to B (3-5) and C (6-10): a split
  sp <- data.frame(p = c("A", "B", "C"), s = c(3, 2, 5))
  rs <- median_party(sp, p, s, order = c("A", "B", "C"))
  expect_equal(rs$party, c("B", "C"))
  expect_equal(rs$median_seat, c(5, 6))
  expect_true(all(rs$split))
  # the order of the rows in the data does not matter
  expect_equal(median_party(odd[3:1, ], p, s, order = c("A", "B", "C"))$party, "B")
})

test_that("median_party on Germany 2025 and imputed scores", {
  local_once_messages()
  de <- subset(elections_example, country == "DEU")
  # SSW has no score: left out, and a message says so
  expect_message(r <- median_party(de, party, seats, country = "DEU"),
                 "SSW", class = "ggpolsci_unscored")
  # hand count (seats of the scored parties, 629 in all): Linke 64 + B90/Gr 85
  # + SPD 120 = 269 < 315, and the CDU takes the count to 433
  expect_equal(r$party, "CDU")
  expect_equal(r$median_seat, 315)
  expect_equal(r$left_right, 6.3)
  # the AfD's score is a family value, and the median depends on it: with the
  # AfD at the far left the counts are AfD 152, Linke 216, B90/Gr 301, SPD 421
  # of 629, so seat 315 would be the SPD's
  expect_true(r$imputed)
  # a median party with a family-level score is flagged, with a message
  tbl <- pc_table()
  tbl$left_right_source[tbl$country == "DEU" & tbl$name_short == "CDU"] <- "parlgov_family"
  local_party_table(tbl)
  forget_shown_messages()
  expect_message(
    r2 <- withCallingHandlers(median_party(de, party, seats, country = "DEU"),
                              ggpolsci_unscored = function(m) invokeRestart("muffleMessage")),
    class = "ggpolsci_message_imputed_left_right")
  expect_true(r2$imputed)
})

test_that("median_party stops without any place and checks input", {
  g <- game(c(3, 4, 6))
  expect_error(median_party(g, p, s, order = "Z"), "not in `party`")
  expect_error(
    suppressMessages(median_party(data.frame(p = "Nope", s = 5), p, s, country = "DEU")),
    class = "ggpolsci_error_median_unplaced")
  expect_message(r <- median_party(g, p, s, order = c("P1", "P3")), "P2",
                 class = "ggpolsci_unscored")
  expect_equal(r$party, "P3")   # 3 + 6 = 9 seats, the middle seat 5 is P3's
})

co_de <- function(...) {
  de <- subset(elections_example, country == "DEU" & seats > 0)
  suppressMessages(coalition_options(de, party, seats, country = "DEU", ...))
}

test_that("autoplot builds the matrix and the bars from coalition_options()", {
  co <- co_de(exclude = "AfD", blocs = list("CDU/CSU" = c("CDU", "CSU")))
  expect_equal(attr(co, "country"), "DEU")
  for (ty in c("matrix", "bars")) {
    p <- ggplot2::autoplot(co, type = ty)
    expect_s3_class(p, "ggplot")
    expect_no_error(ggplot2::ggplot_build(p))
  }
  # the matrix is the default
  expect_equal(ggplot2::autoplot(co)$labels, ggplot2::autoplot(co, type = "matrix")$labels)
  b <- ggplot2::ggplot_build(ggplot2::autoplot(co, type = "matrix"))
  # one filled dot for each member of each coalition, a ring for each other cell
  pts <- b$data[vapply(b$plot@layers, function(l) inherits(l$geom, "GeomPoint"), logical(1))]
  expect_equal(nrow(pts[[1]]), 2 * 5 - nrow(pts[[2]]))
  expect_equal(nrow(pts[[2]]), nrow(co))
  # the member dots hold the party colors of the table
  expect_setequal(pts[[2]]$fill, unname(party_colors(c("Linke", "B90/Gr", "SPD", "CDU", "CSU"), country = "DEU")))
})

test_that("autoplot shows the n smallest coalitions and says so", {
  co <- co_de()
  total <- length(unique(co$label))
  expect_gt(total, 3)
  p <- ggplot2::autoplot(co, n = 3, type = "bars")
  cap <- p@labels$caption
  expect_match(cap, paste0("3 smallest of ", total))
  expect_match(cap, "316 of 630")
  b <- ggplot2::ggplot_build(p)
  rects <- b$data[[which(vapply(b$plot@layers, function(l) inherits(l$geom, "GeomRect"), logical(1)))[1]]]
  expect_equal(length(unique(rects$ymin)), 3)
  # the smallest is at the top
  small <- min(co$total_seats)
  top <- rects[rects$ymin == max(rects$ymin), ]
  expect_equal(max(top$xmax) - min(top$xmin), small)
  full <- ggplot2::autoplot(co, n = total)
  expect_false(grepl("smallest", full@labels$caption))
  labs_over <- ggplot2::ggplot_build(full)
  txt <- Filter(function(d) "label" %in% names(d), labs_over$data)[[1]]
  over <- sort(unique(co$seats_over_majority[!duplicated(co$coalition)]))
  expect_setequal(txt$label, ifelse(over == 0, "exactly majority", paste0("+", over, " over")))
})

test_that("autoplot uses the country again after a subset, and checks input", {
  co <- co_de(exclude = "AfD")
  sub <- co[co$total_seats > 0, ]
  expect_no_error(ggplot2::ggplot_build(ggplot2::autoplot(sub, country = "DEU")))
  expect_error(ggplot2::autoplot(co, type = "x"), "type")
  expect_error(ggplot2::autoplot(co, n = 0), "`n`")
  expect_error(ggplot2::autoplot(co, n = 2.5), "`n`")
  none <- suppressMessages(coalition_options(game(c(1, 1, 1)), p, s, exclude = c("P1", "P2"),
                                             order = c("P1", "P2", "P3")))
  expect_error(ggplot2::autoplot(none), class = "ggpolsci_error_no_coalitions")
  expect_error(ggplot2::autoplot(co[, 1:3]), "lacks")
})

test_that("autoplot works with made-up parties placed by order", {
  four <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
  co <- coalition_options(four, p, s, order = c("L", "C", "R", "X"))
  # "L" and "R" match several parties without a country: gray shades
  expect_message(p <- ggplot2::autoplot(co), class = "ggpolsci_no_party_colors")
  expect_no_error(ggplot2::ggplot_build(p))
  odd <- data.frame(p = c("Zq1", "Zq2", "Zq3"), s = c(40, 35, 25))
  co2 <- coalition_options(odd, p, s, order = odd$p)
  expect_message(ggplot2::autoplot(co2), class = "ggpolsci_unmatched")
})

test_that("autoplot of coalitions follows the theme (snapshots)", {
  co <- co_de(exclude = "AfD", blocs = list("CDU/CSU" = c("CDU", "CSU")))
  many <- co_de()
  themes <- list(default = theme_polsci(),
                 dark = theme_polsci(ink = "grey90", paper = "grey10"))
  for (th in names(themes)) {
    expect_doppelganger_skip(paste0("coalitions-matrix-", th),
                             ggplot2::autoplot(co, theme = themes[[th]]))
    expect_doppelganger_skip(paste0("coalitions-bars-", th),
                             ggplot2::autoplot(co, type = "bars", theme = themes[[th]]))
    expect_doppelganger_skip(paste0("coalitions-matrix-many-", th),
                             ggplot2::autoplot(many, n = 8, theme = themes[[th]]))
  }
})
