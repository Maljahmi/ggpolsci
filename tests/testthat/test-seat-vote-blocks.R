# Votes to seats (geom_seat_vote), region blocks (geom_seat_blocks) and the
# shared helpers: fit_label(), the hidden `lumped` rule, stable groups.

w4c_uk <- function() {
  d <- subset(elections_example, country == "GBR")
  d$party <- suppressMessages(party_factor(d$party, country = "GBR"))
  d
}
w4c_vote <- function(d, style = "arrows", ...) {
  ggplot2::ggplot(d, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                  lumped = lumped)) +
    geom_seat_vote(style = style, ...)
}
w4c_vote_data <- function(d, style = "arrows", ...) {
  ggplot2::layer_data(w4c_vote(d, style, ...))
}
w4c_blocks_data <- function() {
  uk <- as.data.frame(table(region = districts_example$region,
                            party = districts_example$winner),
                      responseName = "seats")
  uk <- uk[uk$seats > 0, ]
  uk$party <- as.character(uk$party)
  uk$region <- as.character(uk$region)
  uk
}
w4c_blocks <- function(uk = w4c_blocks_data(), orientation = "x", ...) {
  aes <- if (orientation == "x") {
    ggplot2::aes(x = region, weight = seats, fill = party)
  } else {
    ggplot2::aes(y = region, weight = seats, fill = party)
  }
  ggplot2::ggplot(uk, aes) + geom_seat_blocks(orientation = orientation, ...)
}
w4c_draw <- function(p) {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  grid::grid.newpage()
  grid::grid.draw(ggplot2::ggplotGrob(p))
  invisible(TRUE)
}

test_that("every party is a row, zero-seat parties included, and shares add up to 100", {
  d <- w4c_uk()
  ld <- w4c_vote_data(d)
  expect_equal(nrow(ld), nrow(d))
  expect_true(any(ld$n_seats == 0))
  expect_equal(sum(ld$vote), 100)
  expect_equal(sum(ld$seat), 100)
  # the lumped row stays in the denominator: vote shares are of all the votes
  expect_equal(ld$vote[ld$label == "Lab"], 100 * d$votes[d$party == "Lab"] / sum(d$votes))
  expect_equal(ld$gap, ld$seat - ld$vote)
})

test_that("arrows are sorted by the gap and the lumped row is last", {
  d <- w4c_uk()
  ld <- w4c_vote_data(d)
  ld <- ld[order(-ld$y), ]
  expect_equal(ld$label[1], "Lab")
  expect_equal(ld$label[nrow(ld)], "Others")
  body <- ld[!ld$lumped, ]
  expect_false(is.unsorted(rev(body$gap)))
  expect_equal(ld$x, ld$vote)
  expect_equal(ld$xend, ld$seat)
  # a lumped row with the biggest gap is still last, never the winner
  d2 <- data.frame(votes = c(10, 30, 60), seats = c(1, 1, 98),
                   party = factor(c("A", "B", "Others"), levels = c("A", "B", "Others")),
                   lumped = c(FALSE, FALSE, TRUE))
  l2 <- w4c_vote_data(d2)
  expect_equal(l2$label[which.min(l2$y)], "Others")
  expect_equal(l2$label[which.max(l2$y)], "A")
})

test_that("a lumped row is drawn in neutral gray", {
  expect_equal(lumped_fill(c("#112233", "#445566"), c(FALSE, TRUE)),
               c("#112233", lumped_gray))
  expect_equal(lumped_flag(NULL, 3), c(FALSE, FALSE, FALSE))
  expect_equal(lumped_flag(c(TRUE, NA), 2), c(TRUE, FALSE))
  ld <- w4c_vote_data(w4c_uk(), "ribbon")
  expect_true(ld$lumped[ld$label == "Others"])
  expect_equal(sum(ld$lumped), 1)
})

test_that("scatter puts votes on x and seats on y with square limits", {
  ld <- w4c_vote_data(w4c_uk(), "scatter")
  expect_equal(ld$x, ld$vote)
  expect_equal(ld$y, ld$seat)
  expect_equal(unique(ld$xmax), unique(ld$ymax))
  expect_equal(unique(ld$xmin), 0)
  expect_gte(unique(ld$lim), max(ld$x, ld$y))
})

test_that("ribbons: same order on both bars, one vertex count, zero seats pinch", {
  d <- w4c_uk()
  ld <- w4c_vote_data(d, "ribbon")
  # bars run from 100 down to 0 in the same party order
  expect_equal(max(ld$vmax), 100)
  expect_equal(min(ld$vmin), 0)
  expect_equal(max(ld$smax), 100)
  expect_equal(min(ld$smin), 0)
  o <- order(-ld$vmax)
  expect_equal(o, order(-ld$smax, -ld$smin, -ld$vmax))
  expect_equal(ld$vmax[o][-1], ld$vmin[o][-nrow(ld)])
  expect_equal(ld$smax[o][-1], ld$smin[o][-nrow(ld)])
  lev <- levels(d$party)
  expect_equal(ld$label[o], c(lev[lev != "Others"], "Others"))
  zero <- ld[ld$n_seats == 0, ]
  expect_gt(nrow(zero), 0)
  expect_equal(zero$smin, zero$smax)
  # every ribbon has 2 * 30 points, whatever its span
  lens <- vapply(seq_len(nrow(ld)), function(i) {
    nrow(ribbon_polygon(ld$vmin[i], ld$vmax[i], ld$smin[i], ld$smax[i]))
  }, 0L)
  expect_equal(unique(lens), 60L)
  p <- ribbon_polygon(10, 30, 50, 52)
  expect_equal(p$x[1], ribbon_frame$votes[2])
  expect_equal(p$x[30], ribbon_frame$seats[1])
})

test_that("indices print the numbers of election_indices()", {
  d <- w4c_uk()
  ld <- w4c_vote_data(d, indices = c("gallagher", "enp"))
  idx <- suppressMessages(election_indices(d, party, votes, seats, others = "bounds"))
  txt <- ld$index_label[1]
  expect_match(txt, paste0("Gallagher ", formatC(idx$gallagher, digits = 1, format = "f")),
               fixed = TRUE)
  expect_match(txt, "ENP ", fixed = TRUE)
  expect_true(all(is.na(w4c_vote_data(d)$index_label)))
  expect_error(geom_seat_vote(indices = "nope"), "election_indices")
  expect_error(geom_seat_vote(style = "pie"), "style")
  expect_error(geom_seat_vote(min_label = 2), "min_label")
})

test_that("parties keep a stable group from their level, not their row", {
  d <- w4c_uk()
  a <- w4c_vote_data(d)
  b <- w4c_vote_data(d[rev(seq_len(nrow(d))), ])
  expect_equal(a$group[match(c("Lab", "Con"), a$label)],
               b$group[match(c("Lab", "Con"), b$label)])
  expect_equal(sort(a$group), match(levels(d$party), levels(d$party))[sort(a$group)])
})

test_that("bad votes and seats are errors", {
  d <- w4c_uk()
  d$votes[1] <- -1
  expect_error(w4c_vote_data(d), "votes")
  d <- w4c_uk()
  d$seats[1] <- 1.5
  expect_error(w4c_vote_data(d), "seats")
})

test_that("the three styles draw on every theme", {
  d <- w4c_uk()
  for (th in list(theme_polsci(), theme_polsci(paper = "#FAF7F2"),
                  theme_polsci(ink = "grey90", paper = "grey10"))) {
    for (s in c("arrows", "scatter", "ribbon")) {
      expect_no_error(w4c_draw(w4c_vote(d, s, indices = "gallagher") + th))
    }
  }
})

test_that("blocks: area is seats, in both orientations", {
  uk <- w4c_blocks_data()
  for (o in c("x", "y")) {
    ld <- ggplot2::layer_data(w4c_blocks(uk, o))
    area <- (ld$xmax - ld$xmin) * (ld$ymax - ld$ymin)
    expect_equal(area, ld$n)
    expect_equal(sum(area), 650)
    expect_equal(sum(ld$region_seats[!duplicated(ld$region)]), 650)
  }
  ld <- ggplot2::layer_data(w4c_blocks(uk))
  # the seats of a region add up to the width of its column
  w <- tapply(ld$xmax - ld$xmin, ld$region, max)
  expect_equal(as.numeric(w), as.numeric(tapply(ld$n, ld$region, sum)))
  # columns touch: no gaps
  cols <- ld[!duplicated(ld$region), ]
  cols <- cols[order(cols$xmin), ]
  expect_equal(cols$xmin[-1], cols$xmax[-nrow(cols)])
})

test_that("blocks: region order and party order", {
  uk <- w4c_blocks_data()
  ld <- ggplot2::layer_data(w4c_blocks(uk))
  cols <- ld[!duplicated(ld$region), ]
  cols <- cols[order(cols$xmin), ]
  expect_false(is.unsorted(rev(cols$region_seats)))
  ld2 <- ggplot2::layer_data(w4c_blocks(uk, order = "data"))
  c2 <- ld2[!duplicated(ld2$region), ]
  c2 <- c2[order(c2$xmin), ]
  expect_equal(c2$region, sort(unique(uk$region)))
  ld3 <- ggplot2::layer_data(w4c_blocks(uk, order = "lead_share"))
  c3 <- ld3[!duplicated(ld3$region), ]
  c3 <- c3[order(c3$xmin), ]
  lead <- vapply(c3$region, function(r) {
    d <- ld3[ld3$region == r, ]
    max(d$share)
  }, 0)
  expect_false(is.unsorted(rev(lead)))
  # left to right: Lab sits before Con in a column of the party table order
  ld4 <- ggplot2::layer_data(w4c_blocks(uk, party_order = "left_right", country = "GBR"))
  se <- ld4[ld4$region == "South East", ]
  expect_lt(se$ymin[se$party == "Lab"], se$ymin[se$party == "Con"])
})

test_that("blocks: a lumped party is last and gray, and groups are stable", {
  uk <- w4c_blocks_data()
  uk$lumped <- uk$party %in% c("Lab")
  uk$party <- factor(uk$party)
  p <- ggplot2::ggplot(uk, ggplot2::aes(x = region, weight = seats, fill = party,
                                        lumped = lumped)) + geom_seat_blocks()
  ld <- ggplot2::layer_data(p)
  se <- ld[ld$region == "South East", ]
  expect_equal(se$party[which.max(se$ymin)], "Lab")
  a <- ggplot2::layer_data(w4c_blocks(uk))
  b <- ggplot2::layer_data(w4c_blocks(uk[rev(seq_len(nrow(uk))), ]))
  ka <- paste(a$region, a$party)
  kb <- paste(b$region, b$party)
  expect_equal(a$group[match(ka, ka)], b$group[match(ka, kb)])
})

test_that("blocks draw on every theme and orientation, with every label choice", {
  uk <- w4c_blocks_data()
  th <- theme_polsci(paper = "#FAF7F2")
  for (o in c("x", "y")) {
    for (l in c("count", "share", "none")) {
      expect_no_error(w4c_draw(w4c_blocks(uk, o, labels = l) + th))
    }
  }
  expect_no_error(w4c_draw(w4c_blocks(uk) + theme_polsci(ink = "grey90", paper = "grey10")))
})

test_that("blocks and votes check their arguments", {
  expect_error(geom_seat_blocks(orientation = "z"), "orientation")
  expect_error(geom_seat_blocks(order = "alpha"), "order")
  expect_error(geom_seat_blocks(labels = "all"), "labels")
  expect_error(geom_seat_blocks(min_label = 1), "min_label")
  uk <- w4c_blocks_data()
  uk$seats[1] <- 2.5
  expect_error(ggplot2::layer_data(w4c_blocks(uk)), "seats")
})

test_that("fit_label draws a label only if it fits", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  gp <- grid::gpar(fontsize = 10)
  expect_equal(fit_label(c("Labour 411"), width = 3, gp = gp), "Labour 411")
  expect_equal(fit_label(c("Labour 411"), width = 0.1, gp = gp), "")
  # falls back to the shorter label
  expect_equal(fit_label(c("Labour 411", "411"), width = 0.35, gp = gp), "411")
  # height counts too
  expect_equal(fit_label("411", width = 3, height = 0.01, gp = gp), "")
  # rotated text swaps width and height
  expect_equal(fit_label("Labour 411", width = 0.2, height = 3, gp = gp, rot = 90),
               "Labour 411")
  expect_equal(fit_label("Labour 411", width = 3, height = 0.2, gp = gp, rot = 90), "")
})

test_that("fit_labels_grob measures at draw time and leaves out labels that do not fit", {
  grDevices::pdf(NULL, width = 2, height = 2)
  on.exit(grDevices::dev.off())
  grid::grid.newpage()
  g <- fit_labels_grob(c(0.5, 0.5), c(0.3, 0.7), list("Lab 411", c("A very long label here", "x")),
                       room_w = 0.4, fontsize = 10)
  out <- makeContent.ggpolsci_fit_labels(g)
  expect_equal(length(out$children), 2)
  g2 <- fit_labels_grob(0.5, 0.5, list("A very long label here"), room_w = 0.1, fontsize = 10)
  expect_equal(length(makeContent.ggpolsci_fit_labels(g2)$children), 0)
  # avoid: two labels on the same spot, the second is left out
  g3 <- fit_labels_grob(c(0.5, 0.5), c(0.5, 0.5), list("aaa", "bbb"), fontsize = 10,
                        avoid = TRUE)
  expect_equal(length(makeContent.ggpolsci_fit_labels(g3)$children), 1)
})

test_that("an animation of two states keeps each party's group", {
  skip_if_not_installed("gganimate")
  de <- subset(elections_example, country == "DEU")
  de$party <- droplevels(suppressMessages(party_factor(de$party, country = "DEU")))
  now <- transform(de, state = "2025")
  before <- transform(de, votes = votes_prev, seats = seats_prev, state = "2021")
  both <- rbind(before, now)
  both <- both[!is.na(both$votes) & !is.na(both$seats), ]
  p <- ggplot2::ggplot(both, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                          lumped = lumped)) +
    geom_seat_vote(style = "ribbon", na.rm = TRUE) +
    gganimate::transition_states(state, 2, 1)
  expect_s3_class(p, "gganim")
  # the static plot of each state: the same party has the same group, and a
  # party with votes but no seat is a pinched ribbon
  a <- ggplot2::layer_data(w4c_vote(both[both$state == "2021", ], "ribbon", na.rm = TRUE))
  b <- ggplot2::layer_data(w4c_vote(both[both$state == "2025", ], "ribbon", na.rm = TRUE))
  both_parties <- intersect(a$label, b$label)
  expect_gt(length(both_parties), 5)
  expect_equal(a$group[match(both_parties, a$label)], b$group[match(both_parties, b$label)])
  expect_equal(b$smin[b$label == "BSW"], b$smax[b$label == "BSW"])
  # the gap and the shares are numbers, so they tween
  expect_true(is.numeric(a$vote) && is.numeric(b$seat))
  # the animation's states go through the stat on their own: markers in the
  # group split the layer by state, as gganimate does
  d <- both
  d$group <- paste0("-1<", d$state, ">")
  d$PANEL <- factor(1)
  d$fill <- fill_in_data_order(d$party)
  out <- StatSeatVote$compute_panel(d, list(), style = "ribbon")
  expect_equal(sum(grepl("<2021>", out$group)), nrow(a))
  expect_equal(sum(grepl("<2025>", out$group)), nrow(b))
  expect_equal(max(out$vmax[grepl("<2025>", out$group)]), 100)
})
