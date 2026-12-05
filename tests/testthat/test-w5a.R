# Wave 5a: the per-seat mode of geom_parliament() (id, rank, marginal),
# seats_at_swing(by = "district"), vote_use() and the majority label under
# a small, void panel.

w5_levels <- c("Lab", "LD", "Con", "Reform", "SNP", "GP", "Plaid", "SF", "DUP",
               "SDLP", "All", "TUV", "UUP", "WPB", "Speaker", "Independent")
w5_districts <- function(swing, keep = NULL) {
  dv <- districts_votes
  if (!is.null(keep)) dv <- dv[dv$ons_code %in% unique(dv$ons_code)[seq_len(keep)], ]
  d <- seats_at_swing(dv, c("Lab", "Con"), swing, type = "uniform", by = "district")
  d$winner <- factor(d$winner, levels = w5_levels)
  d$marginal <- d$margin < 5
  # marginal seats at the edge toward the party they would lose to
  d$key <- ifelse(d$winner == "Lab", -d$margin, d$margin)
  d
}
w5_living <- function(swing = c(-5, 0, 5), marginal = FALSE, theme = theme_polsci()) {
  d <- w5_districts(swing)
  lab <- ifelse(swing == 0, "0 (2024 result)", sprintf("%+g", swing))
  d$swing_label <- factor(lab[match(d$swing, swing)], levels = lab)
  if (marginal) {
    aes_ <- ggplot2::aes(fill = winner, id = ons_code, rank = key, marginal = marginal)
  } else {
    aes_ <- ggplot2::aes(fill = winner, id = ons_code, rank = key)
  }
  ggplot2::ggplot(d, aes_) +
    geom_parliament() + ggplot2::facet_wrap(~swing_label, nrow = 1) +
    suppressMessages(scale_fill_party(country = "GBR", check = FALSE, guide = "none")) +
    ggplot2::labs(title = "Labour and the Conservatives, uniform swing",
                  subtitle = "Seats by party block, not by place") +
    theme +
    ggplot2::theme(axis.text = ggplot2::element_blank(), axis.title = ggplot2::element_blank(),
                   panel.grid = ggplot2::element_blank())
}
w5_bar <- function(theme = theme_polsci()) {
  l <- vote_use(districts_votes, ons_code, party, votes, shape = "long")
  l <- l[l$party %in% c("Lab", "Con", "LD", "Reform"), ]
  l$party <- factor(l$party, levels = c("Lab", "Con", "LD", "Reform"))
  ggplot2::ggplot(l, ggplot2::aes(party, share, fill = party, alpha = kind)) +
    ggplot2::geom_col(position = ggplot2::position_fill(reverse = TRUE)) +
    suppressMessages(scale_fill_party(country = "GBR", check = FALSE, guide = "none")) +
    ggplot2::scale_alpha_manual(values = c(needed = 1, surplus = 0.55, lost = 0.2)) +
    theme
}

# ---- seats_at_swing(by = "district") --------------------------------------

test_that("by = 'district' at swing 0 is the actual result of every district", {
  d <- seats_at_swing(districts_votes, c("Lab", "Con"), 0, type = "uniform", by = "district")
  expect_equal(nrow(d), 650)
  expect_named(d, c("swing", "ons_code", "winner", "runner_up", "margin", "changed"))
  expect_equal(d$winner, districts_example$winner[match(d$ons_code, districts_example$ons_code)])
  expect_false(any(d$changed))
  expect_true(all(d$margin >= 0))
})

test_that("by = 'district' counts equal by = 'party' for every type", {
  for (ty in c("uniform", "proportional")) {
    p <- seats_at_swing(districts_votes, c("Lab", "Con"), c(-5, 3), type = ty)
    d <- seats_at_swing(districts_votes, c("Lab", "Con"), c(-5, 3), type = ty, by = "district")
    for (s in c(-5, 3)) {
      by_p <- p[p$swing == s & p$seats > 0, ]
      tab <- table(d$winner[d$swing == s])
      expect_equal(as.integer(tab[by_p$party]), by_p$seats)
      expect_equal(sum(tab), 650)
    }
  }
  p <- seats_at_swing(districts_votes, "Lab", c(-5, 0), type = "margin")
  d <- seats_at_swing(districts_votes, "Lab", c(-5, 0), type = "margin", by = "district")
  expect_equal(as.integer(tapply(d$winner == "Lab", d$swing, sum)), p$seats[order(p$swing)])
})

test_that("changed marks the seats that differ from swing 0, and the margin is in points", {
  d <- seats_at_swing(districts_votes, c("Lab", "Con"), -5, type = "uniform", by = "district")
  base <- districts_example$winner[match(d$ons_code, districts_example$ons_code)]
  expect_equal(d$changed, d$winner != base)
  expect_equal(sum(d$changed), 106)
  expect_true(all(d$margin >= 0 & d$margin <= 100))
  # Workers Party of Britain wins seats at -5 that it never won, as the help says
  expect_equal(sum(d$winner == "WPB"), 3)
})

test_that("id names the district column, and by_region is not used with districts", {
  dv <- districts_votes
  names(dv)[names(dv) == "ons_code"] <- "district"
  dv$constituency <- NULL
  d <- seats_at_swing(dv, c("Lab", "Con"), 2, type = "uniform", by = "district", id = "district")
  expect_true("district" %in% names(d))
  expect_equal(nrow(d), 650)
  expect_error(seats_at_swing(dv, "Lab", 2, by = "district", id = "nope"),
               class = "ggpolsci_error_swing_args")
  expect_error(seats_at_swing(districts_votes, "Lab", 2, by = "district", by_region = "nation"),
               class = "ggpolsci_error_swing_args")
  expect_error(seats_at_swing(districts_votes, "Lab", 2, by = "seat"),
               class = "ggpolsci_error_args")
})

# ---- the per-seat mode ----------------------------------------------------

test_that("group is the seat's id, the same in every panel", {
  d <- w5_districts(c(-5, 0, 5))
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = winner, id = ons_code, rank = key)) +
    geom_parliament() + ggplot2::facet_wrap(~swing)
  ld <- ggplot2::layer_data(p)
  ids <- unique(d$ons_code)
  expect_equal(nrow(ld), 3 * 650)
  by_panel <- split(ld, ld$PANEL)
  for (pn in by_panel) {
    expect_equal(sort(pn$group), 1:650)
    expect_equal(nrow(pn), 650)
  }
  # the same seat has the same group whichever panel it is in
  sw <- sort(unique(d$swing))
  for (k in seq_along(sw)) {
    dk <- d[d$swing == sw[k], ]
    pk <- by_panel[[k]]
    # the fill of the seat with group g is the winner of ids[g]
    cols <- ggplot2::layer_data(p + ggplot2::scale_fill_manual(values = stats::setNames(
      grDevices::hcl.colors(length(w5_levels), "Dark 3"), w5_levels)))
    cols <- cols[cols$PANEL == k, ]
    want <- grDevices::hcl.colors(length(w5_levels), "Dark 3")[
      as.integer(dk$winner[match(ids[cols$group], dk$ons_code)])]
    expect_equal(cols$fill, want)
  }
})

test_that("seats are laid out by block, then rank, and rank moves seats inside a block", {
  d <- data.frame(id = letters[1:6], p = c("A", "B", "A", "B", "A", "B"),
                  r = c(3, 1, 1, 2, 2, 3))
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id, rank = r)) + geom_parliament()
  ld <- ggplot2::layer_data(p)
  lay <- parliament_layout(c(A = 3, B = 3))
  expect_equal(ld$x, lay$x)
  expect_equal(ld$y, lay$y)
  # block A in rank order: c (1), e (2), a (3)
  expect_equal(letters[ld$group][1:3], c("c", "e", "a"))
  expect_equal(letters[ld$group][4:6], c("b", "d", "f"))
  # without rank the rows keep their order inside the block
  p0 <- ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id)) + geom_parliament()
  expect_equal(letters[ggplot2::layer_data(p0)$group], c("a", "c", "e", "b", "d", "f"))
})

test_that("without id nothing changes: the group is the party", {
  d <- data.frame(p = c("A", "B", "C"), s = c(5, 3, 2))
  ld <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = s, fill = p)) +
                              geom_parliament())
  expect_equal(ld$group, rep(1:3, c(5, 3, 2)))
  expect_false(any(c("id_pos", "rank") %in% names(ld)))
  # seats = 1 on one row per seat, with no id, adds up the rows as before
  e <- data.frame(p = c("A", "A", "B"), s = 1)
  expect_message(ggplot2::layer_data(ggplot2::ggplot(e, ggplot2::aes(seats = s, fill = p)) +
                                       geom_parliament()), "added up")
})

test_that("per-seat mode keeps the other columns of each seat's own row", {
  d <- data.frame(id = 1:6, p = c("A", "A", "A", "B", "B", "B"),
                  a = c(0.1, 0.2, 0.3, 0.4, 0.5, 0.6))
  ld <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id, alpha = a)) +
                              geom_parliament() + ggplot2::scale_alpha_identity())
  expect_equal(ld$alpha[order(ld$group)], d$a)
})

test_that("per-seat mode errors are classed", {
  d <- data.frame(id = c(1, 1, 2), p = c("A", "B", "B"))
  expect_error(ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id)) +
                                     geom_parliament()), class = "ggpolsci_error_ids")
  d2 <- data.frame(id = 1:3, p = c("A", "B", "B"), s = c(1, 2, 1))
  expect_error(ggplot2::layer_data(ggplot2::ggplot(d2, ggplot2::aes(seats = s, fill = p, id = id)) +
                                     geom_parliament()), class = "ggpolsci_error_ids")
  d3 <- data.frame(id = 1:3, p = c("A", "B", "B"), r = c(1, NA, 2))
  expect_error(ggplot2::layer_data(ggplot2::ggplot(d3, ggplot2::aes(fill = p, id = id, rank = r)) +
                                     geom_parliament()), class = "ggpolsci_error_ids")
  d4 <- data.frame(id = 1:3, p = c("A", "B", "B"), side = "government")
  expect_error(ggplot2::layer_data(ggplot2::ggplot(d4, ggplot2::aes(fill = p, id = id, side = side)) +
                                     geom_parliament(type = "benches")), class = "ggpolsci_error_ids")
  d5 <- data.frame(id = 1:3, p = c("A", "B", "B"), m = c(0, 2, 0.5))
  expect_error(ggplot2::layer_data(ggplot2::ggplot(d5, ggplot2::aes(fill = p, id = id, marginal = m)) +
                                     geom_parliament()), class = "ggpolsci_error_marginal")
})

test_that("marginal seats are rings: the fill goes to the paper, the outline to the color", {
  d <- data.frame(id = 1:2, p = c("A", "A"), m = c(0, 1))
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id, marginal = m)) +
    geom_parliament() + ggplot2::scale_fill_manual(values = c(A = "#CC0000")) + theme_polsci()
  ld <- ggplot2::layer_data(p)
  expect_equal(ld$marginal, c(0, 1))
  gt <- ggplot2::ggplotGrob(p)
  find <- function(g) {
    if (inherits(g, "circle")) return(list(g))
    kids <- if (inherits(g, "gtable")) g$grobs else if (inherits(g, "gTree")) g$children else NULL
    unlist(lapply(kids, find), recursive = FALSE)
  }
  circ <- find(gt)
  circ <- circ[vapply(circ, function(g) length(g$x) == 2, NA)]
  expect_length(circ, 1)
  gp <- circ[[1]]$gp
  expect_equal(toupper(gp$fill[1]), "#CC0000")
  expect_equal(toupper(gp$fill[2]), "#FFFFFF")
  expect_equal(toupper(gp$col[2]), "#CC0000")
  expect_gt(gp$lwd[2], gp$lwd[1])
  # TRUE and FALSE work as 1 and 0
  d$m <- c(FALSE, TRUE)
  expect_equal(ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id, marginal = m)) +
                                     geom_parliament())$marginal, c(0, 1))
})

test_that("an animation follows each seat across the states and draws tweened frames", {
  skip_if_not_installed("gganimate")
  d <- w5_districts(c(-5, 5), keep = 60)
  expect_gt(sum(d$changed), 0)
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = winner, id = ons_code)) +
    geom_parliament() + gganimate::transition_states(swing, 2, 1)
  b <- suppressMessages(ggplot2::ggplot_build(p))
  frames <- b$data[[1]]
  expect_gt(length(frames), 10)
  # every frame has the 60 seats, once each, under their own keys
  ids <- lapply(frames, function(f) sort(f$.id))
  expect_true(all(vapply(ids, function(v) isTRUE(all.equal(as.numeric(v), as.numeric(1:60))), NA)))
  first <- frames[[1]]
  last <- frames[[length(frames)]]
  # a frame in between: some seats are between their two places
  mid <- frames[[ceiling(length(frames) / 2)]]
  x0 <- first$x[match(mid$.id, first$.id)]
  x1 <- last$x[match(mid$.id, last$.id)]
  between <- abs(mid$x - x0) > 1e-6 & abs(mid$x - x1) > 1e-6
  expect_true(any(between))
  # and a tweened frame is drawn
  fr <- b$scene$get_frame(b, ceiling(length(frames) / 2))
  withr::local_pdf(NULL)
  gt <- ggplot2::ggplot_gtable(ggplot2::class_ggplot_built(data = fr$data, layout = fr$layout,
                                                           plot = fr$plot))
  expect_s3_class(gt, "gtable")
  expect_no_error(grid::grid.draw(gt))
})

test_that("states with different seat totals are an error", {
  skip_if_not_installed("gganimate")
  d <- data.frame(id = c(1:3, 1:2), p = c("A", "B", "B", "A", "B"),
                  st = rep(c("x", "y"), c(3, 2)))
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = p, id = id)) + geom_parliament() +
    gganimate::transition_states(st, 2, 1)
  expect_error(suppressMessages(ggplot2::ggplot_build(p)), class = "ggpolsci_error_ids")
})

test_that("the pivot rank puts marginal seats at the edge facing the party they lose to", {
  d <- w5_districts(0)
  p <- ggplot2::ggplot(d, ggplot2::aes(fill = winner, id = ons_code, rank = key)) + geom_parliament()
  ld <- ggplot2::layer_data(p)
  d$slot <- match(match(d$ons_code, unique(d$ons_code)), ld$group)
  lab <- d[d$winner == "Lab", ]
  # inside the Labour block, the closest Lab seat is the last one
  expect_equal(lab$ons_code[which.max(lab$slot)], lab$ons_code[which.min(lab$margin)])
  con <- d[d$winner == "Con", ]
  expect_equal(con$ons_code[which.min(con$slot)], con$ons_code[which.min(con$margin)])
})

# ---- vote_use --------------------------------------------------------------

test_that("vote_use parts add up to each party's votes on districts_votes", {
  u <- vote_use(districts_votes, ons_code, party, votes)
  expect_named(u, c("party", "seats", "votes", "needed", "surplus", "lost"))
  expect_equal(u$needed + u$surplus + u$lost, u$votes)
  expect_equal(sum(u$votes), sum(districts_votes$votes))
  expect_equal(sum(u$seats), 650)
  expect_equal(sum(u$votes), 28809340)
  expect_true(all(diff(u$votes) <= 0))
  sh <- function(p) {
    r <- u[u$party == p, ]
    round(100 * c(r$needed, r$surplus, r$lost) / r$votes)
  }
  expect_equal(sh("Lab"), c(45, 33, 22))
  expect_gt(100 * u$lost[u$party == "Reform"] / u$votes[u$party == "Reform"], 97.9)
  expect_lt(100 * u$lost[u$party == "Reform"] / u$votes[u$party == "Reform"], 98.1)
  expect_match(attr(u, "rule"), "one more than the runner-up")
})

test_that("vote_use works on a hand count, with a sole candidate and string columns", {
  d <- data.frame(s = c(1, 1, 1, 2, 2, 3), p = c("A", "B", "C", "B", "A", "A"),
                  v = c(50, 30, 20, 60, 40, 10))
  u <- vote_use(d, "s", "p", "v")
  a <- u[u$party == "A", ]
  # seat 1: A needs 31, surplus 19; seat 2: lost 40; seat 3: needs 1, surplus 9
  expect_equal(c(a$needed, a$surplus, a$lost), c(32, 28, 40))
  b <- u[u$party == "B", ]
  expect_equal(c(b$needed, b$surplus, b$lost), c(41, 19, 30))
  l <- vote_use(d, s, p, v, shape = "long")
  expect_equal(levels(l$kind), c("needed", "surplus", "lost"))
  expect_equal(tapply(l$share, l$party, sum)[["A"]], 1)
  expect_equal(nrow(l), 9)
})

test_that("vote_use errors: a tie, bad votes, missing columns", {
  d <- data.frame(s = c(1, 1), p = c("A", "B"), v = c(10, 10))
  expect_error(vote_use(d, s, p, v), class = "ggpolsci_error_tie")
  d$v <- c(10, -1)
  expect_error(vote_use(d, s, p, v), class = "ggpolsci_error_votes")
  expect_error(vote_use(d, s, p), class = "ggpolsci_error_args")
  expect_error(vote_use(1:3, s, p, v), class = "ggpolsci_error_args")
})

# ---- the majority label under a small panel --------------------------------

test_that("the grid majority label stays whole inside a 7 x 1.8 in void panel", {
  u <- elections_example[elections_example$country == "GBR" & elections_example$seats > 0, ]
  p <- ggplot2::ggplot(u, ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament(type = "grid", rows = 6, majority = TRUE) +
    suppressMessages(scale_fill_party(country = "GBR", check = FALSE, guide = "none")) +
    ggplot2::theme_void()
  withr::local_pdf(NULL, width = 7, height = 1.8)
  gt <- ggplot2::ggplotGrob(p)
  grid::grid.newpage()
  grid::grid.draw(gt)
  find <- function(g) {
    if (inherits(g, "ggpolsci_majority_label")) return(list(g))
    kids <- if (inherits(g, "gtable")) g$grobs else if (inherits(g, "gTree")) g$children else NULL
    unlist(lapply(kids, find), recursive = FALSE)
  }
  lab <- find(gt)
  expect_length(lab, 1)
  # the label's box, in the panel's viewport, is inside the panel
  panel <- gt$grobs[[which(gt$layout$name == "panel")]]
  lab <- find(panel)[[1]]
  pos <- gt$layout[gt$layout$name == "panel", ]
  grid::seekViewport(paste0("panel.", pos$t, "-", pos$l, "-", pos$b, "-", pos$r))
  raw_in <- grid::convertY(grid::unit(lab$y, "npc"), "inches", valueOnly = TRUE)
  made <- grid::makeContent(lab)
  txt <- Filter(function(k) inherits(k, "text"), made$children)[[1]]
  y_in <- grid::convertY(txt$y, "inches", valueOnly = TRUE)
  h_in <- grid::convertHeight(grid::grobHeight(txt), "inches", valueOnly = TRUE)
  grid::upViewport(0)
  # the room under the seats is smaller than the text, so the label moved up
  expect_lt(raw_in, h_in)
  expect_gte(y_in - h_in, -1e-6)
})

# ---- snapshots -------------------------------------------------------------

w5_snap_themes <- function() {
  list(default = list(), paper = list(paper = "#FAF7F2"),
       dark = list(ink = "grey90", paper = "grey10"))
}
for (nm in names(w5_snap_themes())) {
  local({
    nm <- nm
    th <- w5_snap_themes()[[nm]]
    tt <- do.call(theme_polsci, th)
    test_that(paste("living parliament small multiples,", nm), {
      suppressMessages(expect_doppelganger_skip(paste("w5a living", nm), w5_living(theme = tt)))
    })
    test_that(paste("fragility parliament,", nm), {
      suppressMessages(expect_doppelganger_skip(paste("w5a fragility", nm), w5_living(0, marginal = TRUE, theme = tt)))
    })
    test_that(paste("vote use bars,", nm), {
      suppressMessages(expect_doppelganger_skip(paste("w5a vote use", nm), w5_bar(tt)))
    })
  })
}
