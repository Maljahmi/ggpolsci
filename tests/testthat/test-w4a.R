# Wave 4a: aes(status = ) fades parties out of the cabinet toward the paper;
# a fill below 1.5 contrast with the paper gets an ink outline; Westminster
# benches (type = "benches"); the tug-of-war bar (layout = "tug"); stats
# that write need and total as numbers, a stable party group, and states of
# an animation laid out apart.

w4_grob <- function(p) {
  withr::local_pdf(NULL)
  ggplot2::layer_grob(p)[[1]]
}
# Every text in a grob tree: text grobs and the majority label
w4_texts <- function(g) {
  out <- character(0)
  walk <- function(x) {
    if (inherits(x, "text")) out <<- c(out, as.character(x$label))
    if (inherits(x, "ggpolsci_majority_label")) out <<- c(out, x$text)
    if (inherits(x, "gtable")) for (k in x$grobs) walk(k)
    if (!is.null(x$children)) for (k in x$children) walk(k)
  }
  walk(g)
  out
}
# The grobs of class `cl` in a grob tree
w4_find <- function(g, cl) {
  out <- list()
  walk <- function(x) {
    if (inherits(x, cl)) out[[length(out) + 1]] <<- x
    if (!is.null(x$children)) for (k in x$children) walk(k)
    if (inherits(x, "gtable")) for (k in x$grobs) walk(k)
  }
  walk(g)
  out
}
w4_dark <- function() theme_polsci(ink = "grey90", paper = "grey10")
hex6 <- function(x) toupper(substr(x, 1, 7))

test_that("mix_to_paper() mixes in sRGB, keeps NA and alpha", {
  expect_equal(mix_to_paper("#000000", 0.5, "#FFFFFF"), "#808080")
  expect_equal(mix_to_paper("#000000", 0.5), "#808080")
  expect_equal(mix_to_paper(c("#FF0000", NA), 0, "white"), c("#FF0000", NA))
  expect_equal(mix_to_paper("#FF0000", 1, "grey10"), "#1A1A1A")
  expect_equal(mix_to_paper("#FF000080", 0.5, "white"), "#FF808080")
  expect_equal(mix_to_paper("#000000", 0.5, NA), "#808080")
  expect_equal(mix_to_paper(c("#000000", "#000000"), c(0.35, 0.65), "white"),
               c("#595959", "#A6A6A6"))
  expect_length(mix_to_paper(character(0), 0.5), 0)
})

test_that("status: cabinet keeps its color, support 0.35 and opposition 0.65 toward the paper", {
  d <- data.frame(party = factor(c("A", "B", "C"), levels = c("A", "B", "C")),
                  n = c(5, 4, 3), st = c("cabinet", "support", "opposition"))
  black <- c(A = "#000000", B = "#000000", C = "#000000")
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, status = st)) +
    geom_parliament() + ggplot2::scale_fill_manual(values = black) + theme_polsci()
  ld <- ggplot2::layer_data(p)
  expect_equal(as.vector(tapply(ld$fade, ld$group, unique)), c(0, 0.35, 0.65))
  g <- w4_grob(p)
  fills <- hex6(g$gp$fill)
  expect_equal(unique(fills[ld$group == 1]), "#000000")
  expect_equal(unique(fills[ld$group == 2]), "#595959")
  expect_equal(unique(fills[ld$group == 3]), "#A6A6A6")
  # a logical status: TRUE is the cabinet, FALSE the opposition; the paper
  # of the theme is the one mixed toward
  d$cab <- c(TRUE, FALSE, FALSE)
  q <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, status = cab)) +
    geom_parliament() + ggplot2::scale_fill_manual(values = black) +
    theme_polsci(paper = "#FAF7F2")
  fills <- hex6(w4_grob(q)$gp$fill)
  expect_equal(unique(fills[ggplot2::layer_data(q)$group == 3]),
               toupper(mix_to_paper("#000000", 0.65, "#FAF7F2")))
  # the legend keys are not faded
  key <- ggplot2::get_guide_data(p, "fill")
  expect_equal(hex6(key$fill), rep("#000000", 3))
  kd <- data.frame(fill = "#000000", colour = "white", paper = "white",
                   ink = "black", linewidth = 0.2, alpha = NA)
  expect_equal(hex6(draw_key_parliament(kd, list(type = "arc"))$gp$fill), "#000000")
})

test_that("status works on geom_seatbar() too, and bad values are errors", {
  d <- data.frame(party = factor(c("A", "B"), levels = c("A", "B")), seats = c(6, 4),
                  st = c(TRUE, FALSE))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, status = st)) +
    geom_seatbar() + ggplot2::scale_fill_manual(values = c(A = "#000000", B = "#000000")) +
    theme_polsci()
  expect_equal(ggplot2::layer_data(p)$fade, c(0, 0.65))
  rects <- w4_find(w4_grob(p), "rect")[[1]]
  expect_equal(hex6(rects$gp$fill), c("#000000", "#A6A6A6"))
  d$st <- c("cabinet", "minister")
  bad <- ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, status = st)) +
    geom_seatbar()
  expect_error(ggplot2::layer_data(bad), "minister", class = "ggpolsci_error_status")
  d$st <- c(TRUE, NA)
  arc <- ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, status = st)) +
    geom_parliament()
  expect_error(ggplot2::layer_data(arc), class = "ggpolsci_error_status")
})

test_that("the readability check does not look at faded colors", {
  # the check of the party scale sees the party colors: the same message
  # (a pair too alike) with and without the fade, and no message about the
  # faded colors, which are pale by design
  d <- data.frame(party = factor(c("Zq1", "Zq2"), levels = c("Zq1", "Zq2")), n = c(5, 5))
  cols <- c(Zq1 = "#7F0000", Zq2 = "#800808")
  base <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_parliament()
  d$st <- c("opposition", "opposition")
  faded <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, status = st)) +
    geom_parliament()
  run <- function(p) {
    withr::local_options(rlib_message_verbosity = "verbose")
    msgs <- character(0)
    withCallingHandlers(
      ggplot2::ggplot_build(p + scale_fill_party(extra = cols, check = TRUE)),
      message = function(m) {
        msgs <<- c(msgs, conditionMessage(m))
        invokeRestart("muffleMessage")
      }
    )
    msgs
  }
  base_msgs <- run(base)
  expect_true(any(grepl("Zq1", base_msgs)))
  expect_identical(run(faded), base_msgs)
})

test_that("a fill below 1.5 contrast with the paper gets an ink outline", {
  d <- data.frame(party = factor(c("A", "B"), levels = c("A", "B")), n = c(5, 5))
  cols <- c(A = "#000000", B = "#E3000F")
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_parliament() +
    ggplot2::scale_fill_manual(values = cols)
  # dark paper: the black party is outlined in the ink, the red one in the paper
  g <- w4_grob(p + w4_dark())
  grp <- ggplot2::layer_data(p + w4_dark())$group
  expect_equal(unique(g$gp$col[grp == 1]), "grey90")
  expect_equal(unique(g$gp$col[grp == 2]), "grey10")
  # white paper: nothing changes
  expect_equal(unique(w4_grob(p + theme_polsci())$gp$col), "white")
  # an outline set by the user is kept
  q <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(colour = NA) + ggplot2::scale_fill_manual(values = cols) + w4_dark()
  expect_true(all(is.na(w4_grob(q)$gp$col)))
  # the legend key follows the seats, and so do the bar and its key
  kd <- data.frame(fill = "#000000", colour = "grey10", paper = "grey10",
                   ink = "grey90", linewidth = 0.2, alpha = NA)
  expect_equal(draw_key_parliament(kd, list(type = "arc"))$gp$col, "grey90")
  kb <- GeomSeatbar$draw_key(transform(kd, linetype = 1), list(), c(1, 1))
  expect_equal(kb$gp$col, "grey90")
  b <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_seatbar() +
    ggplot2::scale_fill_manual(values = cols) + w4_dark()
  rects <- w4_find(w4_grob(b), "rect")[[1]]
  expect_equal(rects$gp$col, c("grey90", "grey10"))
  # a faded black seat is outlined in a faded ink, not a bright one
  d$st <- c("opposition", "cabinet")
  f <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, status = st)) +
    geom_parliament() + ggplot2::scale_fill_manual(values = cols) + w4_dark()
  gf <- w4_grob(f)
  expect_equal(unique(hex6(gf$gp$col[grp == 1])),
               toupper(mix_to_paper("grey90", 0.65, "grey10")))
})

test_that("autoplot() of coalitions outlines a black party in the ink on a dark paper", {
  de <- subset(elections_example, country == "DEU" & seats > 0)
  co <- suppressMessages(coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                          blocs = list("CDU/CSU" = c("CDU", "CSU"))))
  p <- ggplot2::autoplot(co, type = "bars", theme = w4_dark())
  withr::local_pdf(NULL)
  ld <- ggplot2::layer_data(p, 1)
  g <- ggplot2::layer_grob(p, 1)[[1]]
  rects <- w4_find(g, "rect")[[1]]
  low <- contrast_ratio(ld$fill, "grey10") < 1.5
  expect_true(any(low))
  expect_equal(unique(rects$gp$col[low]), "grey90")
  expect_equal(unique(rects$gp$col[!low]), "grey10")
  lw <- ggplot2::layer_grob(ggplot2::autoplot(co, type = "bars"), 1)[[1]]
  expect_equal(unique(w4_find(lw, "rect")[[1]]$gp$col), "white")
})

uk_benches <- function(...) {
  uk <- subset(elections_example, country == "GBR" & seats > 0)
  uk$side <- ifelse(uk$party == "Lab", "government",
                    ifelse(uk$party == "Speaker", "speaker",
                           ifelse(uk$party %in% c("SF", "DUP"), "cross", "opposition")))
  uk$party <- factor(uk$party, levels = uk$party)
  ggplot2::ggplot(uk, ggplot2::aes(seats = seats, fill = party, side = side)) +
    geom_parliament(type = "benches", ...)
}

test_that("benches: equal length, depth by seats, government on the Speaker's right", {
  ld <- ggplot2::layer_data(uk_benches())
  expect_equal(nrow(ld), 650)
  gov <- ld[ld$side == "government", ]
  opp <- ld[ld$side == "opposition", ]
  cross <- ld[ld$side == "cross", ]
  spk <- ld[ld$side == "speaker", ]
  # default depth of the larger bench: ceiling(sqrt(411 / 4)) = 11 rows, so
  # the benches are ceiling(411 / 11) = 38 seats long
  expect_equal(length(unique(gov$y)), 11)
  expect_equal(max(gov$x), 38)
  # the opposition (226 seats) is as deep as it needs: ceiling(226 / 38) = 6
  expect_equal(nrow(opp), 226)
  expect_equal(length(unique(opp$y)), 6)
  expect_lte(max(opp$x), 38)
  # the government sits below the aisle (on the Speaker's right), the
  # opposition above, the Speaker at the head and the cross benches at the
  # far end
  expect_true(all(gov$y < 0) && all(opp$y > 0))
  expect_true(all(spk$x < 1))
  expect_true(all(cross$x > 38))
  # front rows by the aisle, both sides filled from the Speaker's end
  expect_equal(max(gov$y), -1.5)
  expect_equal(min(opp$y), 1.5)
  expect_equal(min(gov$x), 1)
  # parties sit together: within the opposition, each party's columns come
  # after those of the party before it (Con, the first, starts at column 1)
  con <- opp[opp$fill == opp$fill[opp$group == min(opp$group)][1], ]
  expect_equal(min(con$x), 1)
  first_cols <- tapply(opp$x, opp$group, min)
  expect_true(all(diff(first_cols) >= 0))
  # flip puts the government above
  lf <- ggplot2::layer_data(uk_benches(flip = TRUE))
  expect_true(all(lf$y[lf$side == "government"] > 0))
  expect_true(all(lf$y[lf$side == "opposition"] < 0))
  # rows sets the depth of the larger bench
  lr <- ggplot2::layer_data(uk_benches(rows = 8))
  expect_equal(length(unique(lr$y[lr$side == "government"])), 8)
  expect_error(ggplot2::layer_data(uk_benches(rows = 500)), class = "ggpolsci_error_rows")
  # squares, as in the grid
  expect_s3_class(w4_grob(uk_benches()), "rect")
})

test_that("benches label: government, majority of M, short, threshold", {
  lab <- function(majority = TRUE, ...) {
    g <- w4_grob(uk_benches(majority = majority, ...))
    w4_texts(g)
  }
  # 650 seats, 11 do not vote: 639 voting, Labour 411 - 228 others = 183
  expect_equal(lab(non_voting = 11), "Government 411, majority of 183")
  expect_equal(lab(), "Government 411, majority of 172")
  expect_equal(lab(majority = 434), "Government 411, threshold 434: 23 short")
  expect_equal(lab(majority_label = "{government} seats, {over} over {need}"),
               "411 seats, 85 over 326")
  expect_length(lab(majority_label = FALSE), 0)
  # a government short of a majority
  d <- data.frame(party = c("A", "B"), n = c(300, 339), side = c("government", "opposition"))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, side = side)) +
    geom_parliament(type = "benches", majority = TRUE)
  expect_equal(w4_texts(w4_grob(p)), "Government 300, 20 short of a majority")
  # the numbers in the help page
  expect_equal(side_majority_text(420, 434, 650, 434), "Government 420, threshold 434: 14 short")
  ld <- ggplot2::layer_data(uk_benches(majority = TRUE))
  expect_type(ld$need, "double")
  expect_type(ld$total, "double")
  expect_equal(unique(ld$government), 411)
})

test_that("benches: side is required, never guessed", {
  d <- data.frame(party = c("A", "B"), n = c(5, 4), side = c("government", "left"))
  base <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party))
  expect_error(ggplot2::layer_data(base + geom_parliament(type = "benches")),
               "needs `side`", class = "ggpolsci_error_side")
  expect_error(ggplot2::layer_data(base + ggplot2::aes(side = side) +
                                     geom_parliament(type = "benches")),
               "left", class = "ggpolsci_error_side")
  d$side <- c("government", NA)
  expect_error(ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, side = side)) +
                                     geom_parliament(type = "benches")),
               class = "ggpolsci_error_side")
  d2 <- data.frame(party = c("A", "A", "B"), n = c(5, 1, 4),
                   side = c("government", "opposition", "opposition"))
  expect_error(suppressMessages(ggplot2::layer_data(
    ggplot2::ggplot(d2, ggplot2::aes(seats = n, fill = party, side = side)) +
      geom_parliament(type = "benches"))),
    "more than one `side`", class = "ggpolsci_error_side")
  # side is not needed, and not used, by the other types
  expect_no_error(ggplot2::layer_data(base + geom_parliament()))
  expect_error(geom_parliament(flip = TRUE), "only with")
  expect_error(geom_parliament(type = "benches", flip = NA), "TRUE or FALSE")
  expect_error(parliament_layout(5, type = "benches"), "\"arc\" or \"grid\"")
})

de_tug <- function() {
  de <- subset(elections_example, country == "DEU" & seats > 0)
  de$party <- party_factor(de$party, country = "DEU")
  rbind(
    transform(de, option = "CDU/CSU + SPD",
              side = ifelse(party %in% c("CDU", "CSU", "SPD"), "government", "opposition")),
    transform(de, option = "CDU/CSU + B90/Gr",
              side = ifelse(party %in% c("CDU", "CSU", "B90/Gr"), "government", "opposition"))
  )
}

test_that("tug: government from the left, opposition from the right, middle gap", {
  two <- suppressMessages(de_tug())
  p <- ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, side = side, y = option)) +
    geom_seatbar(layout = "tug", majority = TRUE)
  ld <- suppressMessages(ggplot2::layer_data(p))
  for (b in unique(ld$y)) {
    bar <- ld[ld$y == b, ]
    gov <- bar[bar$side == "government", ]
    opp <- bar[bar$side == "opposition", ]
    expect_equal(min(gov$xmin), 0)
    expect_equal(max(gov$xmax), unique(bar$government))
    expect_equal(max(opp$xmax), 630)
    expect_equal(min(opp$xmin), 630 - sum(opp$xmax - opp$xmin))
    # each side in the order of the parties
    expect_true(all(diff(gov$xmin[order(gov$group)]) > 0))
    expect_true(all(diff(opp$xmin[order(opp$group)]) > 0))
  }
  expect_type(ld$need, "double")
  expect_type(ld$total, "double")
  # the labels: 328 seats is 12 over 316, 293 is 23 short
  g <- w4_grob(p)
  expect_setequal(w4_texts(g), c("Majority +12", "23 short"))
  # two ticks a bar, at need - 0.5 from each end
  lines <- w4_find(g, "ggpolsci_majority_line")[[1]]
  expect_length(lines$children[[1]]$x0, 4)
  # a threshold, and a cross-bench party centered in the gap
  d <- data.frame(party = factor(c("G", "X", "O"), levels = c("G", "X", "O")),
                  n = c(328, 10, 250), side = c("government", "cross", "opposition"))
  q <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, side = side, total = 630)) +
    geom_seatbar(layout = "tug", majority = 322)
  lq <- ggplot2::layer_data(q)
  expect_equal(lq$xmin, c(0, 328 + (630 - 250 - 328 - 10) / 2, 380))
  expect_equal(w4_texts(w4_grob(q)), "Threshold +6")
  # share = TRUE puts the ends at 0 and 100
  s <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party, side = side,
                                                           total = 630)) +
                             geom_seatbar(layout = "tug", share = TRUE))
  expect_equal(max(s$xmax), 100)
})

test_that("tug: side is required, layout is checked", {
  d <- data.frame(party = c("A", "B"), n = c(5, 4))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_seatbar(layout = "tug")
  expect_error(ggplot2::layer_data(p), class = "ggpolsci_error_side")
  expect_error(geom_seatbar(layout = "pull"), "\"stack\" or \"tug\"")
  # the stack layout ignores side
  expect_no_error(ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
                                        geom_seatbar()))
})

test_that("the group is the party's key, the same in every state", {
  two <- suppressMessages(de_tug())
  # one plain color per party, to read the party back from the layer data
  cols <- stats::setNames(grDevices::rainbow(nlevels(two$party)), levels(two$party))
  keys <- lapply(split(two, two$option), function(s) {
    ld <- suppressMessages(ggplot2::layer_data(
      ggplot2::ggplot(s, ggplot2::aes(seats = seats, fill = party, side = side)) +
        geom_seatbar(layout = "tug", majority = TRUE) +
        ggplot2::scale_fill_manual(values = cols)))
    stats::setNames(ld$group, names(cols)[match(ld$fill, cols)])
  })
  expect_equal(keys[[1]][sort(names(keys[[1]]))], keys[[2]][sort(names(keys[[2]]))])
  expect_equal(unname(keys[[1]]), match(names(keys[[1]]), levels(two$party)))
})

test_that("the majority label rounds tweened numbers", {
  withr::local_pdf(NULL)
  # numbers between two states of an animation: the labels show whole seats
  d <- data.frame(party = c("A", "B"), n = c(30, 21))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(majority = TRUE)
  b <- ggplot2::ggplot_build(p)
  b$data[[1]]$seat <- b$data[[1]]$seat * 51.3 / 51
  expect_true("Majority: 26 of 51" %in% w4_texts(ggplot2::ggplot_gtable(b)))
  # the tug-of-war label from tweened need, total and government seats
  t <- data.frame(party = c("G", "O"), n = c(300, 330), side = c("government", "opposition"))
  q <- ggplot2::ggplot(t, ggplot2::aes(seats = n, fill = party, side = side)) +
    geom_seatbar(layout = "tug", majority = TRUE)
  bq <- ggplot2::ggplot_build(q)
  bq$data[[1]]$need <- 336.26
  bq$data[[1]]$voting <- 670.5
  bq$data[[1]]$government <- 314.6
  expect_true("21 short" %in% w4_texts(ggplot2::ggplot_gtable(bq)))
  # and the stack label
  s <- ggplot2::ggplot(t, ggplot2::aes(seats = n, fill = party)) + geom_seatbar(majority = TRUE)
  bs <- ggplot2::ggplot_build(s)
  bs$data[[1]]$need <- 336.26
  bs$data[[1]]$voting <- 670.5
  expect_true("Majority: 336 of 670" %in% w4_texts(ggplot2::ggplot_gtable(bs)))
})

test_that("an animated tug of war lays out each state apart and labels whole seats", {
  skip_if_not_installed("gganimate")
  two <- suppressMessages(de_tug())
  two$chamber <- ifelse(two$option == "CDU/CSU + SPD", 630, 736)
  p <- ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, side = side,
                                         total = chamber)) +
    geom_seatbar(layout = "tug", majority = TRUE) +
    gganimate::transition_states(option, 2, 1)
  # each state alone is a static plot with its own seats and majority
  for (s in unique(two$option)) {
    one <- two[two$option == s, ]
    ld <- ggplot2::layer_data(ggplot2::ggplot(one, ggplot2::aes(seats = seats, fill = party,
                                                                side = side, total = chamber)) +
                                geom_seatbar(layout = "tug", majority = TRUE))
    expect_equal(max(ld$xmax), unique(one$chamber))
    expect_equal(unique(ld$need), floor(unique(one$chamber) / 2) + 1)
  }
  b <- suppressMessages(ggplot2::ggplot_build(p))
  frames <- b$data[[1]]
  # every frame has one segment per party, so the states were not added up
  expect_true(all(vapply(frames, nrow, 0L) == 7))
  # a frame between the states has tweened numbers, and whole-seat labels
  mid <- which(vapply(frames, function(f) abs(f$need[1] - round(f$need[1])) > 0.01, TRUE))
  expect_true(length(mid) > 0)
  fr <- b$scene$get_frame(b, mid[1])
  withr::local_pdf(NULL)
  gt <- ggplot2::ggplot_gtable(ggplot2::class_ggplot_built(data = fr$data, layout = fr$layout,
                                                           plot = fr$plot))
  lab <- grep("short|Majority", w4_texts(gt), value = TRUE)
  expect_length(lab, 1)
  expect_match(lab, "^(Majority [+][0-9]+|[0-9]+ short)$")
})
