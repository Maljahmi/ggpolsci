# Wave 5d fix round: blank ballots out of us_house_2024, partial matching in
# per-seat mode, the ghost ring with `id`, seats_at_swing(hold = ), the
# changed-seat look, and input checks of vote_use(), closest_flip() and
# threshold_gaps().

w5d_long <- function(d) {
  # every district; a district with no counted votes gets 1 vote for its
  # winner (it is held fixed anyway)
  d$dem[is.na(d$dem)] <- ifelse(d$winner[is.na(d$dem)] == "Dem", 1L, 0L)
  d$rep[is.na(d$rep)] <- ifelse(d$winner[is.na(d$rep)] == "Rep", 1L, 0L)
  d$other[is.na(d$other)] <- 0L
  data.frame(id = rep(d$id, 3), party = rep(c("Dem", "Rep", "Other"), each = nrow(d)),
             votes = c(d$dem, d$rep, d$other), held = rep(d$uncontested, 3),
             stringsAsFactors = FALSE)
}

test_that("us_house_2024 leaves blank, void, over- and under-votes out", {
  d <- us_house_2024
  # NY-01: the file's total is 410,100 (Avlon's two lines added up)
  expect_equal(d$total[d$id == "NY-01"], 410100L)
  # MA-04 had 113,853 blank ballots in `other` before
  expect_equal(d$other[d$id == "MA-04"], 8378L)
  expect_equal(d$total[d$id == "MA-04"], 297725L)
  expect_equal(d$margin[d$id == "MA-04"], 282068L)
  # all the removed ballots: 45 districts, 1,155,283 ballots
  expect_equal(sum(d$total, na.rm = TRUE), 147996542L)
  # ME-02: the 11,340 exhausted ballots of the ranked choice count are out
  expect_equal(d$other[d$id == "ME-02"], 0L)
  expect_equal(d$total[d$id == "ME-02"], 391596L)
  # the certified result is unchanged
  expect_equal(sum(d$winner == "Rep"), 220L)
  expect_equal(sum(d$winner == "Dem"), 215L)
  ok <- !is.na(d$total)
  expect_equal(d$total[ok], d$dem[ok] + d$rep[ok] + d$other[ok])
  # write-ins and scattering stay: Alabama's third district has 5,160 of them
  expect_equal(d$other[d$id == "AL-03"], 5160L)
})

test_that("data-raw/us_house_build.R drops the pseudo-candidates", {
  f <- test_path("..", "..", "data-raw", "us_house_build.R")
  skip_if_not(file.exists(f), "data-raw is not available")
  src <- paste(readLines(f, warn = FALSE), collapse = "\n")
  expect_true(grepl("pseudo <- c(\"BLANK\", \"BLANKS\", \"BLANK VOTES\", \"VOID\"", src, fixed = TRUE))
  expect_true(grepl("stopifnot(!any(toupper(trimws(x$candidate)) %in% pseudo))", src, fixed = TRUE))
  expect_false(grepl("\"SCATTERING\"|\"WRITEIN\"", sub("^.*pseudo <- c[(][^)]*[)]", "", src)))
})

test_that("seats_at_swing(hold = ) keeps held districts at their swing-0 result", {
  d <- w5d_long(us_house_2024)
  s <- seats_at_swing(d, c("Dem", "Rep"), c(-5, 0, 5), type = "uniform",
                      by = "district", id = "id", hold = d$held)
  hid <- unique(d$id[d$held])
  h <- s[s$id %in% hid, ]
  expect_true(all(is.na(h$margin)))
  expect_false(any(h$changed))
  base <- us_house_2024
  expect_equal(h$winner, base$winner[match(h$id, base$id)])
  # WA-04 (two Republicans) stays Republican; without hold it goes to Other
  expect_true(all(s$winner[s$id == "WA-04"] == "Rep"))
  free <- seats_at_swing(d, c("Dem", "Rep"), 5, type = "uniform", by = "district", id = "id")
  expect_equal(free$winner[free$id == "WA-04"], "Other")
  # a swing of 0 is the 2024 result in all 435 districts
  z <- s[s$swing == 0, ]
  expect_equal(nrow(z), 435L)
  expect_equal(sum(z$winner == "Rep"), 220L)
  expect_equal(attr(s, "held"), length(hid))
})

test_that("hold agrees between by = 'district' and by = 'party', and in each type", {
  d <- w5d_long(us_house_2024)
  for (ty in c("uniform", "proportional")) {
    for (sw in c(-12, -5, 0, 4)) {
      a <- seats_at_swing(d, c("Dem", "Rep"), sw, type = ty, by = "district",
                          id = "id", hold = d$held)
      b <- seats_at_swing(d, c("Dem", "Rep"), sw, type = ty, by = "party",
                          id = "id", hold = d$held)
      tab <- table(a$winner)
      for (p in b$party) expect_equal(b$seats[b$party == p], if (p %in% names(tab)) as.integer(tab[[p]]) else 0L)
    }
  }
  # type = "margin" counts one party's seats, with the held ones as they are
  m <- seats_at_swing(d, "Dem", c(-20, 0), type = "margin", id = "id", hold = d$held)
  m0 <- seats_at_swing(d, "Dem", -20, type = "margin", id = "id")
  expect_gte(m$seats[m$swing == -20], m0$seats[1])
  expect_equal(m$seats[m$swing == 0], 215L)
})

test_that("hold takes district ids, and rejects what it cannot use", {
  d <- w5d_long(us_house_2024)
  ids <- unique(d$id[d$held])
  a <- seats_at_swing(d, c("Dem", "Rep"), 5, type = "uniform", by = "district",
                      id = "id", hold = ids)
  b <- seats_at_swing(d, c("Dem", "Rep"), 5, type = "uniform", by = "district",
                      id = "id", hold = d$held)
  expect_equal(a, b)
  expect_error(seats_at_swing(d, c("Dem", "Rep"), 5, id = "id", type = "uniform", hold = "ZZ-99"),
               class = "ggpolsci_error_swing_args")
  expect_error(seats_at_swing(d, c("Dem", "Rep"), 5, id = "id", type = "uniform", hold = c(TRUE, FALSE)),
               class = "ggpolsci_error_swing_args")
  mixed <- d$held
  mixed[which(mixed)[1]] <- FALSE
  expect_error(seats_at_swing(d, c("Dem", "Rep"), 5, id = "id", type = "uniform", hold = mixed),
               class = "ggpolsci_error_swing_args")
  expect_error(seats_at_swing(d, c("Dem", "Rep"), 5, id = "id", type = "uniform", hold = 1),
               class = "ggpolsci_error_swing_args")
  # no hold: as before
  n <- seats_at_swing(districts_votes, c("Lab", "Con"), -5, type = "uniform", by = "district")
  expect_equal(attr(n, "held"), 0L)
})

test_that("an `id` layer with seats_prev mapped does not stop on a partial match", {
  d <- data.frame(id = letters[1:6], party = rep(c("A", "B"), each = 3),
                  prev = c(4, 0, 0, 2, 0, 0))
  p <- ggplot2::ggplot(d, ggplot2::aes(id = id, fill = party, seats_prev = prev)) +
    geom_parliament()
  expect_equal(nrow(ggplot2::layer_data(p)), 6L)
})

test_that("a ghost ring with `id` is a classed error that says it is not supported", {
  d <- data.frame(id = letters[1:6], party = rep(c("A", "B"), each = 3),
                  prev = c(4, 0, 0, 2, 0, 0))
  for (g in c("ring", "ticks")) {
    p <- ggplot2::ggplot(d, ggplot2::aes(id = id, fill = party, seats_prev = prev)) +
      geom_parliament(ghost = g)
    expect_error(ggplot2::layer_data(p), class = "ggpolsci_error_ids")
    expect_error(ggplot2::layer_data(p), "not supported with `id` yet")
  }
})

test_that("the changed-seat look keeps the party fill visible", {
  d <- us_house_2024
  d$ch <- d$margin < 20000 & !d$uncontested
  d$w <- factor(d$winner, levels = c("Dem", "Rep"))
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = w, id = id, alpha = ch, colour = ch, linewidth = ch)) +
    geom_parliament() +
    scale_fill_party(country = "USA", check = FALSE, guide = "none") +
    ggplot2::scale_alpha_manual(values = c(`FALSE` = 0.4, `TRUE` = 1), guide = "none") +
    ggplot2::scale_colour_manual(values = c(`FALSE` = "white", `TRUE` = "grey20"), guide = "none") +
    ggplot2::scale_linewidth_manual(values = c(`FALSE` = 0.2, `TRUE` = 0.15), guide = "none") +
    ggplot2::theme_void()
  ld <- ggplot2::layer_data(p)
  expect_equal(sort(unique(ld$alpha)), c(0.4, 1))
  # the changed seats keep the full party color
  expect_true(all(ld$fill[ld$alpha == 1] %in% suppressMessages(party_colors(c("Dem", "Rep"), country = "USA"))))
  ch <- sum(ld$alpha == 1)
  expect_gt(ch, 5L)
  expect_doppelganger_skip("changed-seats-house", p)
})

test_that("vote_use() works for a district named with an empty string", {
  d <- data.frame(s = c("", "", "x"), p = c("A", "B", "A"), v = c(5, 3, 2),
                  stringsAsFactors = FALSE)
  u <- vote_use(d, s, p, v)
  a <- u[u$party == "A", ]
  expect_equal(a$needed, 5)
  expect_equal(a$surplus, 2)
  expect_equal(a$lost, 0)
  expect_silent(vote_use(d, s, p, v))
  # the same as with a normal name
  d$s[d$s == ""] <- "z"
  expect_equal(vote_use(d, s, p, v), u)
})

test_that("closest_flip() checks target, fixed_ev and margins", {
  d <- us_president_2024
  held <- c(Democratic = sum(d$ev_fixed_dem), Republican = sum(d$ev_fixed_rep))
  go <- function(...) closest_flip(d, state, ev_flip, margin, winner, ...)
  expect_error(go(fixed_ev = held, target = 269.5), class = "ggpolsci_error_args")
  expect_error(go(fixed_ev = c(Democratic = 0.5, Republican = 3)), class = "ggpolsci_error_args")
  expect_error(go(fixed_ev = c(Democratic = 1, Democratic = 3)), class = "ggpolsci_error_args")
  d2 <- d
  d2$margin[1] <- Inf
  expect_error(closest_flip(d2, state, ev_flip, margin, winner, fixed_ev = held),
               class = "ggpolsci_error_args")
  expect_equal(attr(go(fixed_ev = held), "total_ev"), 270)
})

test_that("threshold_gaps() rejects empty names and infinite seats", {
  expect_error(threshold_gaps(c(R = 50, 47, I = 3), "Senate"), class = "ggpolsci_error_args")
  expect_error(threshold_gaps(c(R = Inf, D = 3), "Senate"), class = "ggpolsci_error_args")
  expect_s3_class(threshold_gaps(c(R = 50, D = 47, I = 3), "Senate"), "data.frame")
})

test_that("a marginal ring in a pale party color gets the ink edge", {
  d <- data.frame(id = 1:6, p = rep(c("Pale", "Dark"), each = 3), m = TRUE)
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id, marginal = m)) +
    geom_parliament() +
    ggplot2::scale_fill_manual(values = c(Pale = "#FFFFE0", Dark = "#102040"), guide = "none")
  g <- ggplot2::ggplot_gtable(ggplot2::ggplot_build(p))
  collect <- function(x) {
    if (inherits(x, "circle")) return(list(x))
    kids <- if (inherits(x, "gtable")) x$grobs else if (inherits(x, "gTree")) x$children else list()
    unlist(lapply(kids, collect), FALSE)
  }
  circles <- collect(g)
  expect_length(circles, 1L)
  edge <- grDevices::col2rgb(rep_len(circles[[1]]$gp$col, 6))
  # the pale ring is edged in ink (black), the dark one in its own color
  expect_true(all(edge[, 1:3] < 30))
  expect_true(all(edge[3, 4:6] > edge[1, 4:6]))
})

test_that("no literal line break is left inside a string in R/", {
  f <- test_path("..", "..", "R", "geom-parliament.R")
  skip_if_not(file.exists(f), "R/ is not available")
  lines <- readLines(f, warn = FALSE)
  expect_false(any(grepl("sep = \"$", lines)))
  expect_false(any(grepl("\":$", lines)))
})
