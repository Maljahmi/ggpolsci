# Party names on the seat charts, and the shapes of the seats

de <- subset(elections_example, country == "DEU" & seats > 0)
de$party <- factor(de$party, unique(de$party))

# every text of a plot, drawn at `width` by `height` inches
drawn_text <- function(p, width = 7, height = 4.6) {
  grDevices::pdf(NULL, width = width, height = height)
  on.exit(grDevices::dev.off())
  g <- grid::grid.force(ggplot2::ggplotGrob(p))
  out <- character()
  walk <- function(x) {
    if (inherits(x, "text")) out <<- c(out, as.character(x$label))
    for (k in x$children) walk(k)
    if (inherits(x, "gtable")) for (k in x$grobs) walk(k)
  }
  walk(g)
  out
}
seat_chart <- function(..., data = de) {
  ggplot2::ggplot(data, ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament(...) + ggplot2::theme_void() +
    ggplot2::scale_fill_grey(guide = "none")
}

test_that("spread_apart() keeps the order, the distance and the limits", {
  expect_equal(spread_apart(c(1, 5, 9), c(1, 1), 0, 10), c(1, 5, 9))
  got <- spread_apart(c(4, 4, 4.1, 9.9), c(1, 1, 1), 0, 10)
  expect_true(all(diff(got) >= 1 - 1e-9))
  expect_true(all(got >= 0 & got <= 10))
  expect_equal(mean(got[1:3]), mean(c(4, 4, 4.1)))
  expect_equal(spread_apart(c(0, 0), 2, 0, 10), c(0, 2))
  expect_null(spread_apart(c(1, 1, 1), c(6, 6), 0, 10))
  expect_equal(spread_apart(3, numeric(), 0, 10), 3)
})

test_that("labels = TRUE names every party with its seats; FALSE names none", {
  want <- paste(de$party, de$seats)
  expect_true(all(want %in% drawn_text(seat_chart(labels = TRUE))))
  expect_true(all(want %in% drawn_text(seat_chart(type = "grid", labels = TRUE))))
  expect_false(any(want %in% drawn_text(seat_chart())))
})

test_that("a small chart drops the counts, then the smallest parties", {
  small <- drawn_text(seat_chart(labels = TRUE), 2, 1.3)
  expect_false(any(paste(de$party, de$seats) %in% small))
  tiny <- drawn_text(seat_chart(labels = TRUE), 0.4, 0.3)
  expect_lt(length(tiny), nrow(de))
})

test_that("a party with no seat beside the names is not named", {
  d <- data.frame(party = factor(c("A", "B", "C"), c("A", "B", "C")), seats = c(50, 1, 50))
  lay <- parliament_layout(stats::setNames(d$seats, d$party))
  outer <- lay$party[abs(sqrt(lay$x^2 + lay$y^2) - 1) < 1e-6]
  got <- drawn_text(seat_chart(labels = TRUE, data = d))
  expect_setequal(got, paste(d$party, d$seats)[d$party %in% outer])
})

test_that("a ghost ring is named outside with its own seats, the seats inside", {
  d <- transform(de, prev = seats + 7)
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = seats, seats_prev = prev, fill = party)) +
    geom_parliament(ghost = "ring", labels = TRUE) + ggplot2::theme_void() +
    ggplot2::scale_fill_grey(guide = "none")
  got <- drawn_text(p)
  big <- de$seats > 20
  expect_true(all(paste(de$party, de$seats)[big] %in% got))
  expect_true(all(paste(de$party, de$seats + 7) %in% got))
})

test_that("aes(label = ) sets the text", {
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party, label = rev(LETTERS[seq_along(party)]))) +
    geom_parliament(labels = TRUE) + ggplot2::theme_void()
  expect_true(all(paste(rev(LETTERS[seq_len(nrow(de))]), de$seats) %in% drawn_text(p)))
})

test_that("shapes differ between neighbors and change nothing else", {
  d <- ggplot2::layer_data(seat_chart(shapes = TRUE))
  by_party <- tapply(paste(d$shape, d$marginal), d$group, unique)
  expect_true(all(lengths(by_party) == 1))
  expect_false(anyDuplicated(unlist(by_party)) > 0)
  plain <- ggplot2::layer_data(seat_chart())
  expect_null(plain$shape)
  expect_equal(d[names(plain)], plain)
  expect_no_error(drawn_text(seat_chart(shapes = TRUE, type = "grid", labels = TRUE)))
})

test_that("wrong labels and shapes stop", {
  expect_error(geom_parliament(labels = "left"), class = "ggpolsci_error_args")
  expect_error(geom_parliament(type = "grid", labels = "inside"), class = "ggpolsci_error_args")
  expect_error(geom_parliament(shapes = NA), class = "ggpolsci_error_args")
  expect_error(geom_seatbar(labels = "yes"), class = "ggpolsci_error_args")
})

test_that("seat bars name their segments, clear of the majority tick", {
  p <- ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
    geom_seatbar(majority = TRUE, labels = TRUE) + ggplot2::theme_void()
  big <- de$seats > 100
  expect_true(all(paste(de$party, de$seats)[big] %in% drawn_text(p)))
  # the tick at 0.5 cuts a segment from 0 to 0.8: the name goes to its left
  g <- segment_names_grob(0, 0.8, 0, 1, "A", 10, "#000000", 8, cut = list(0.5))
  expect_equal(g$x, 0.25)
  expect_equal(g$col, "#FFFFFF")
})

test_that("coalition bars and cabinets name more than the first party", {
  co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD")
  got <- drawn_text(ggplot2::autoplot(co, type = "bars"))
  expect_true(all(c("SPD 120", "CDU 164") %in% got))
  cab <- drawn_text(ggplot2::autoplot(cabinet_timeline("DEU", from = 1990, to = 2024)))
  expect_gt(sum(cab == "FDP"), 1)
})

# the boxes of the names of a plot, in inches, with their text
name_box <- function(p, width = 7, height = 4.6) {
  grDevices::pdf(NULL, width = width, height = height)
  on.exit(grDevices::dev.off())
  grid::grid.draw(ggplot2::ggplotGrob(p))
  grid::grid.force()
  g <- grid::grid.grab(wrap.grobs = FALSE)
  out <- NULL
  walk <- function(x) {
    if (inherits(x, "ggpolsci_party_names")) {
      for (k in x$children) if (inherits(k, "text")) {
        out <<- rbind(out, data.frame(text = k$label, x = as.numeric(k$x), y = as.numeric(k$y)))
      }
    }
    for (k in x$children) walk(k)
  }
  walk(g)
  out
}
abc <- function(seats, label = LETTERS[seq_along(seats)]) {
  data.frame(party = factor(LETTERS[seq_along(seats)]), seats = seats, label = label)
}

test_that("names go with parties, not with equal or missing texts", {
  p <- ggplot2::ggplot(abc(c(30, 40, 30), c("Oth", "Mid", "Oth")),
                       ggplot2::aes(seats = seats, fill = party, label = label)) +
    geom_parliament(labels = TRUE) + ggplot2::theme_void()
  got <- name_box(p)
  expect_equal(sort(got$text), c("Mid 40", "Oth 30", "Oth 30"))
  q <- ggplot2::ggplot(abc(c(40, 20, 30), c("A", NA, "C")),
                       ggplot2::aes(seats = seats, fill = party, label = label))
  expect_setequal(name_box(q + geom_parliament(labels = TRUE) + ggplot2::theme_void())$text,
                  c("A 40", "C 30"))
  expect_false(any(grepl("NA", drawn_text(q + geom_seatbar(labels = TRUE) + ggplot2::theme_void()))))
})

test_that("names follow a reversed coord", {
  base <- ggplot2::ggplot(abc(c(30, 40, 30)), ggplot2::aes(seats = seats, fill = party)) +
    ggplot2::theme_void()
  usual <- name_box(base + geom_parliament(labels = TRUE))
  turned <- suppressMessages(name_box(base + geom_parliament(labels = TRUE) +
    ggplot2::coord_cartesian(ratio = 1, reverse = "x")))
  expect_lt(usual$x[usual$text == "A 30"], usual$x[usual$text == "C 30"])
  expect_gt(turned$x[turned$text == "A 30"], turned$x[turned$text == "C 30"])
  bar <- base + geom_seatbar(labels = TRUE) + ggplot2::scale_x_reverse()
  expect_true(all(c("A 30", "B 40", "C 30") %in% drawn_text(bar)))
})

test_that("names never overlap, inside or outside", {
  set.seed(1)
  for (i in 1:12) {
    d <- abc(sample(5:120, sample(3:9, 1), TRUE))
    levels(d$party) <- paste0("P", strrep("x", sample(0:9, nrow(d), TRUE)), levels(d$party))
    where <- c("inside", "outside")[i %% 2 + 1]
    p <- ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party)) +
      geom_parliament(labels = where) + ggplot2::theme_void() +
      ggplot2::scale_fill_grey(guide = "none")
    b <- name_box(p, 4, 2.4)
    if (is.null(b) || nrow(b) < 2) next
    grDevices::pdf(NULL)
    gp <- grid::gpar(fontsize = 0.8 * 11)
    w <- vapply(b$text, function(s) grid::convertWidth(grid::grobWidth(grid::textGrob(s, gp = gp)),
                                                       "inches", valueOnly = TRUE), 0)
    grDevices::dev.off()
    hit <- abs(outer(b$x, b$x, "-")) < outer(w, w, "+") / 2 - 0.01 & abs(outer(b$y, b$y, "-")) < 0.08
    expect_equal(sum(hit), nrow(b))
  }
})

test_that("each bench names its own parties; facets and one seat work", {
  b <- data.frame(party = factor(LETTERS[1:5]), seats = c(210, 280, 80, 180, 25),
                  side = c("government", "opposition", "opposition", "cross", "cross"))
  p <- ggplot2::ggplot(b, ggplot2::aes(seats = seats, side = side, fill = party)) +
    geom_parliament(type = "benches", labels = TRUE) + ggplot2::theme_void()
  expect_true(all(c("A 210", "B 280", "C 80") %in% name_box(p)$text))
  f <- rbind(transform(abc(c(60, 40)), panel = "big"), transform(abc(c(8, 2)), panel = "small"))
  q <- ggplot2::ggplot(f, ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament(type = "grid", majority = TRUE, labels = TRUE) +
    ggplot2::facet_wrap(ggplot2::vars(panel)) + ggplot2::theme_void()
  expect_setequal(name_box(q, 6, 4)$text, c("A 60", "B 40", "A 8", "B 2"))
  expect_equal(name_box(seat_chart(labels = TRUE, data = abc(1)))$text, "A 1")
})

test_that("stat_parliament() reads labels as geom_parliament() does", {
  base <- ggplot2::ggplot(abc(c(30, 40)), ggplot2::aes(seats = seats, fill = party)) +
    ggplot2::theme_void()
  expect_null(name_box(base + stat_parliament(labels = FALSE)))
  expect_setequal(name_box(base + stat_parliament(labels = TRUE))$text, c("A 30", "B 40"))
  expect_error(stat_parliament(labels = 3), class = "ggpolsci_error_args")
})

test_that("shapes: hollow marks for parties six to ten, or for those out of the cabinet", {
  d <- ggplot2::layer_data(seat_chart(shapes = TRUE, data = abc(c(5, 0, 5, 5, 5, 5, 5, 0))))
  one <- d[!duplicated(d$group), ]
  expect_equal(one$shape, c(1:5, 1))
  expect_equal(one$marginal, c(0, 0, 0, 0, 0, 1))
  s <- transform(abc(c(5, 5, 5)), who = c("cabinet", "support", "opposition"))
  p <- ggplot2::ggplot(s, ggplot2::aes(seats = seats, fill = party, status = who)) +
    geom_parliament(shapes = TRUE)
  got <- ggplot2::layer_data(p)
  expect_null(got$fade)
  expect_equal(got$marginal[!duplicated(got$group)], c(0, 0.35 / 0.65, 1))
})

test_that("a cabinet table without IDs still gets readable labels", {
  x <- cabinet_timeline("ITA", from = 1990, to = 2024)
  x$partyfacts_id <- NULL
  expect_no_warning(p <- ggplot2::autoplot(x))
  expect_false(anyNA(ggplot2::layer_data(p, 2)$colour))
})

test_that("faded seats keep an edge of their color, and pale arrows are darkened", {
  d <- data.frame(fill = c("#FFF95D", "#82CFEC", "#E3000F"), colour = "white", paper = "white",
                  ink = "black", fade = c(0, 0.65, 0))
  got <- seat_draw_colors(d)
  expect_equal(got$colour[3], "white")
  expect_gt(contrast_ratio(got$colour[2], "white"), contrast_ratio(got$fill[2], "white"))
  v <- data.frame(party = "SNP", votes = 40, seats = 60)
  p <- ggplot2::ggplot(v, ggplot2::aes(votes = votes, seats = seats, fill = party)) +
    geom_seat_vote() + ggplot2::scale_fill_manual(values = c(SNP = "#FFF95D"))
  arrow <- Filter(function(k) inherits(k, "segments"), ggplot2::layer_grob(p)[[1]]$children)[[1]]
  expect_gte(contrast_ratio(arrow$gp$col, "white"), 2.9)
})
