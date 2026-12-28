# Seat charts follow the theme: outline, majority line and label take the
# theme's paper, ink and font; majority_label and non_voting; the layer
# constructors; the seat order; the margin legend draws every key.

arc_plot <- function(n = c(A = 30, B = 20), ...) {
  d <- data.frame(party = factor(names(n), levels = names(n)), n = unname(n))
  ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_parliament(...)
}
bar_plot <- function(..., d = NULL) {
  if (is.null(d)) {
    d <- data.frame(party = factor(c("A", "B"), levels = c("A", "B")),
                    seats = c(300, 330), chamber = 650)
  }
  ggplot2::ggplot(d, ggplot2::aes(seats = seats, fill = party, total = chamber)) +
    geom_seatbar(...)
}
# The grobs of the first panel's layer
first_grob <- function(p) {
  withr::local_pdf(NULL)
  ggplot2::layer_grob(p)[[1]]
}
find_class <- function(g, cl) {
  out <- list()
  walk <- function(x) {
    if (inherits(x, cl)) out[[length(out) + 1]] <<- x
    if (!is.null(x$children)) for (k in x$children) walk(k)
    if (inherits(x, "gtable")) for (k in x$grobs) walk(k)
  }
  walk(g)
  out
}
dark <- function() theme_polsci(ink = "grey90", paper = "grey10")

test_that("the outline, ink, paper and font come from the theme", {
  ld <- ggplot2::layer_data(arc_plot() + theme_polsci())
  expect_equal(unique(ld$colour), "white")
  expect_equal(unique(ld$paper), "white")
  expect_equal(unique(ld$ink), "black")
  ld2 <- ggplot2::layer_data(arc_plot() + dark())
  expect_equal(unique(ld2$colour), "grey10")
  expect_equal(unique(ld2$ink), "grey90")
  ld3 <- ggplot2::layer_data(arc_plot() + theme_polsci(paper = "#FAF7F2", base_family = "serif"))
  expect_equal(unique(ld3$colour), "#FAF7F2")
  expect_equal(unique(ld3$family), "serif")
  lb <- ggplot2::layer_data(bar_plot() + dark())
  expect_equal(unique(lb$colour), "grey10")
  expect_equal(unique(lb$ink), "grey90")
})

test_that("a transparent or NA paper gives a white outline and band", {
  expect_equal(paper_or_white(c("transparent", NA, "#FF000000", "grey10")),
               c("white", "white", "white", "grey10"))
  ld <- ggplot2::layer_data(arc_plot() + ggplot2::theme_void())
  expect_equal(unique(ld$colour), "white")
  expect_equal(unique(ld$paper), "white")
  lb <- ggplot2::layer_data(bar_plot() + ggplot2::theme_void())
  expect_equal(unique(lb$colour), "white")
})

test_that("a color set on the layer still wins, and NA means no outline", {
  ld <- ggplot2::layer_data(arc_plot(colour = NA) + dark())
  expect_true(all(is.na(ld$colour)))
  expect_equal(unique(ld$paper), "grey10")                 # the band keeps the paper
  ld2 <- ggplot2::layer_data(arc_plot(colour = "grey25", ink = "red") + dark())
  expect_equal(unique(ld2$colour), "grey25")
  expect_equal(unique(ld2$ink), "red")
})

test_that("the majority line is ink dashes on a paper band, wider on arc and grid than on bars", {
  plots <- list(arc_plot(majority = TRUE, majority_style = "line"),
                arc_plot(majority = TRUE, type = "grid"),
                bar_plot(majority = TRUE))
  for (i in 1:3) {
    p <- plots[[i]]
    line <- find_class(first_grob(p + dark()), "ggpolsci_majority_line")
    expect_length(line, 1)
    kids <- line[[1]]$children
    expect_equal(unname(vapply(kids, function(k) k$gp$col, "")), c("grey10", "grey90"))
    expect_equal(kids[[2]]$gp$lty, 2)
    # a wide band on a bar would read as a gap between two parties
    expect_equal(c(kids[[1]]$gp$lwd, kids[[2]]$gp$lwd), c(c(3.5, 3.5, 1.2)[i], 1.2))
  }
  # theme_void(): a white band and black dashes
  kids <- find_class(first_grob(arc_plot(majority = TRUE, majority_style = "line") +
                                  ggplot2::theme_void()),
                     "ggpolsci_majority_line")[[1]]$children
  expect_equal(unname(vapply(kids, function(k) k$gp$col, "")), c("white", "black"))
  # the default ticks: solid ink on the paper band
  ticks <- find_class(first_grob(arc_plot(majority = TRUE) + dark()),
                      "ggpolsci_majority_ticks")
  expect_length(ticks, 1)
  kids <- ticks[[1]]$children
  expect_equal(unname(vapply(kids, function(k) k$gp$col, "")), c("grey10", "grey90"))
  expect_equal(kids[[2]]$gp$lty, 1)
})

test_that("majority marks on the arc never cross a seat", {
  p <- arc_plot(majority = TRUE)
  ld <- ggplot2::layer_data(p)
  m <- majority_spec(ld, TRUE)
  b <- arc_majority_bounds(ld, m$need)
  expect_s3_class(b, "data.frame")
  # every row's gap angle lies between the last seat counted and the next one
  dist <- round(sqrt(ld$x^2 + ld$y^2), 6)
  ang <- atan2(ld$y, ld$x)
  for (k in seq_len(nrow(b))) {
    i <- dist == b$r[k]
    expect_true(all(ang[i & ld$seat <= m$need] > b$a[k]))
    expect_true(all(ang[i & ld$seat > m$need] < b$a[k]))
  }
  expect_length(find_class(first_grob(p), "ggpolsci_majority_ticks"), 1)
  expect_length(find_class(first_grob(arc_plot(majority = TRUE, majority_style = "line")),
                           "ggpolsci_majority_ticks"), 0)
  # every seat needed: no row is split, so the line falls back to the seat
  n <- max(ld$seat)
  expect_null(arc_majority_bounds(ld, n))
  expect_length(find_class(first_grob(arc_plot(majority = n)), "ggpolsci_majority_line"), 1)
  expect_error(geom_parliament(majority = TRUE, majority_style = "dots"),
               "must be \"ticks\" or \"line\"", fixed = TRUE)
  expect_error(stat_parliament(majority_style = 1), class = "ggpolsci_error_args")
})

test_that("the labels use the theme's ink and font", {
  th <- theme_polsci(ink = "grey90", paper = "grey10", base_family = "serif")
  lab <- find_class(first_grob(arc_plot(majority = TRUE) + th), "ggpolsci_majority_label")[[1]]
  expect_equal(lab$col, "grey90")
  expect_equal(lab$family, "serif")
  withr::local_pdf(NULL)
  drawn <- grid::makeContent(lab)$children[[1]]
  expect_equal(drawn$gp$col, "grey90")
  expect_equal(drawn$gp$fontfamily, "serif")
  glab <- find_class(first_grob(arc_plot(majority = TRUE, type = "grid") + th),
                     "ggpolsci_majority_label")[[1]]
  expect_equal(glab$col, "grey90")
  btext <- find_class(first_grob(bar_plot(majority = TRUE) + th), "text")[[1]]
  expect_equal(btext$gp$col, "grey90")
  expect_equal(btext$gp$fontfamily, "serif")
})

test_that("legend keys are outlined in the paper color", {
  g <- ggplot2::get_guide_data(arc_plot() + dark(), "fill")
  expect_equal(nrow(g), 2)
  gt <- ggplot2::ggplotGrob(arc_plot() + dark())
  keys <- find_class(gt$grobs[[which(gt$layout$name == "guide-box-bottom")]], "circle")
  expect_gte(length(keys), 2)
  expect_true(all(vapply(keys, function(k) k$gp$col, "") == "grey10"))
})

test_that("theme_polsci passes ggplot2 4.0's arguments through", {
  expect_equal(names(formals(theme_polsci)),
               c("base_size", "base_family", "header_family", "base_line_size",
                 "base_rect_size", "ink", "paper", "accent"))
  th <- theme_polsci(ink = "grey90", paper = "grey10", accent = "red",
                     header_family = "serif")
  expect_equal(ggplot2::calc_element("plot.background", th)$fill, "grey10")
  expect_equal(ggplot2::calc_element("axis.text.x.bottom", th)$colour, "grey90")
  expect_equal(ggplot2::calc_element("geom", th)$accent, "red")
  expect_equal(ggplot2::calc_element("plot.title", th)$family, "serif")
  # the default grays are unchanged, and they move toward the paper
  def <- theme_polsci()
  expect_equal(toupper(ggplot2::calc_element("panel.grid.major.x", def)$colour), "#E0E0E0")
  expect_equal(toupper(ggplot2::calc_element("axis.ticks.x.bottom", def)$colour), "#666666")
  expect_equal(toupper(ggplot2::calc_element("plot.caption", def)$colour), "#4D4D4D")
  grid_dark <- ggplot2::calc_element("panel.grid.major.x", th)$colour
  expect_lt(color_distance(grid_dark, "grey10"), color_distance(grid_dark, "grey90"))
  expect_equal(theme_mix("black", "transparent", 1), "#FFFFFF")
})

test_that("majority_label: NULL, a template, a function or FALSE", {
  spec <- function(p, majority = TRUE, ...) {
    ld <- ggplot2::layer_data(p)
    majority_spec(ld, majority, ...)$label
  }
  p <- arc_plot(majority = TRUE)
  expect_equal(spec(p), "Majority: 26 of 50")
  expect_equal(spec(p, majority = 0.6), "Threshold: 30 of 50")
  expect_equal(spec(p, majority_label = "{need} of {total} needed"), "26 of 50 needed")
  expect_equal(spec(p, majority_label = function(need, total) paste(need, "/", total)),
               "26 / 50")
  expect_null(spec(p, majority_label = FALSE))
  # drawn: FALSE keeps the line and drops the label
  g <- first_grob(arc_plot(majority = TRUE, majority_label = FALSE))
  expect_length(find_class(g, "ggpolsci_majority_line"), 1)
  expect_length(find_class(g, "ggpolsci_majority_label"), 0)
  g2 <- first_grob(arc_plot(majority = TRUE, type = "grid", majority_label = "{need}!"))
  expect_equal(find_class(g2, "ggpolsci_majority_label")[[1]]$text, "26!")
  gb <- first_grob(bar_plot(majority = TRUE, majority_label = FALSE))
  expect_length(find_class(gb, "ggpolsci_majority_line"), 1)
  expect_length(find_class(gb, "text"), 0)
  gb2 <- first_grob(bar_plot(majority = 2 / 3, majority_label = function(need, total) {
    paste0("two thirds = ", need)
  }))
  expect_equal(find_class(gb2, "text")[[1]]$label, "two thirds = 434")
})

test_that("a bad majority_label is an error", {
  for (bad in list(TRUE, NA, c("a", "b"), 3, NA_character_)) {
    expect_error(geom_parliament(majority = TRUE, majority_label = bad),
                 class = "ggpolsci_error_majority_label")
  }
  expect_error(geom_seatbar(majority_label = 1), "geom_seatbar[(][)]",
               class = "ggpolsci_error_majority_label")
  p <- arc_plot(majority = TRUE, majority_label = function(need, total) c("a", "b"))
  expect_error(first_grob(p), "must return one string",
               class = "ggpolsci_error_majority_label")
})

test_that("non_voting comes off the total before the majority is worked out", {
  ld <- ggplot2::layer_data(arc_plot(c(A = 411, B = 239)))
  m <- majority_spec(ld, TRUE, non_voting = 8)
  expect_equal(m$total, 642)
  expect_equal(m$need, 322)                                # floor(642 / 2) + 1
  expect_equal(m$label, "Majority: 322 of 642 voting seats")   # the docs' example
  expect_equal(ld$seat[m$at], 322)
  expect_equal(majority_spec(ld, 2 / 3, non_voting = 8)$label,
               "Threshold: 428 of 642 voting seats")
  expect_equal(majority_spec(ld, TRUE, non_voting = 8,
                             majority_label = "{need}/{total}")$label, "322/642")
  lab <- find_class(first_grob(arc_plot(c(A = 411, B = 239), majority = TRUE,
                                        non_voting = 8)), "ggpolsci_majority_label")
  expect_equal(lab[[1]]$text, "Majority: 322 of 642 voting seats")
  # the seat bar: the tick and the label use the voting seats of the chamber
  lb <- ggplot2::layer_data(bar_plot(majority = TRUE, non_voting = 8))
  expect_equal(unique(lb$need), 322)
  expect_equal(unique(lb$voting), 642)
  expect_equal(unique(lb$total), 650)
  txt <- find_class(first_grob(bar_plot(majority = TRUE, non_voting = 8)), "text")
  expect_equal(txt[[1]]$label, "Majority: 322 of 642 voting seats")
})

test_that("bad non_voting values are errors", {
  for (bad in list(-1, 1.5, NA, c(1, 2), "2", Inf)) {
    expect_error(geom_parliament(non_voting = bad), class = "ggpolsci_error_non_voting")
    expect_error(geom_seatbar(non_voting = bad), class = "ggpolsci_error_non_voting")
  }
  expect_error(first_grob(arc_plot(c(A = 3, B = 2), majority = TRUE, non_voting = 5)),
               "leaves no voting seats", class = "ggpolsci_error_non_voting")
  expect_error(ggplot2::layer_data(bar_plot(majority = TRUE, non_voting = 650)),
               class = "ggpolsci_error_non_voting")
  expect_error(first_grob(arc_plot(c(A = 3, B = 2), majority = 4, non_voting = 2)),
               "more than the 3 voting seats")
  expect_no_error(ggplot2::layer_data(bar_plot(non_voting = 650)))   # no majority, no check
})

test_that("the layer constructors have real formals", {
  for (f in list(geom_parliament, geom_seatbar, stat_parliament)) {
    fm <- formals(f)
    expect_true(all(c("na.rm", "show.legend", "inherit.aes", "key_glyph") %in% names(fm)))
    expect_false(fm$na.rm)
    expect_true(is.na(fm$show.legend))
    expect_true(fm$inherit.aes)
    expect_null(fm$key_glyph)
  }
  l <- geom_seatbar(show.legend = FALSE, key_glyph = "point")
  expect_false(l$show.legend)
  expect_identical(environment(l$geom$draw_key)$f, ggplot2::draw_key_point)
  lp <- geom_parliament(key_glyph = "rect", na.rm = TRUE)[[1]]
  expect_identical(environment(lp$geom$draw_key)$f, ggplot2::draw_key_rect)
  expect_true(lp$stat_params$na.rm)
})

test_that("stat_parliament() is exported and works with another geom", {
  expect_true("stat_parliament" %in% getNamespaceExports("ggpolsci"))
  d <- data.frame(party = c("A", "B"), n = c(6, 4))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
    stat_parliament(geom = "point", shape = 21)
  ld <- ggplot2::layer_data(p)
  expect_equal(nrow(ld), 10)
  expect_equal(ld[, c("x", "y")], parliament_layout(c(6, 4))[, c("x", "y")],
               ignore_attr = TRUE)
  expect_s3_class(p$layers[[1]]$geom, "GeomPoint")
  expect_true(p$coordinates$ratio == 1)
  # the default geom is the seat chart's
  p2 <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + stat_parliament()
  expect_s3_class(p2$layers[[1]]$geom, "GeomParliament")
  lg <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
                              stat_parliament(type = "grid", rows = 2))
  expect_equal(max(lg$row), 2)
  expect_error(stat_parliament(type = "waffle"), "stat_parliament[(][)]")
})

test_that("geom_seatbar(orientation = ) is an error", {
  expect_error(geom_seatbar(orientation = "y"), "always horizontal",
               class = "ggpolsci_error_orientation")
})

test_that("more rows than seats is an error", {
  expect_error(parliament_layout(9, rows = 12), "`rows` is 12, more than the 9 seats.",
               fixed = TRUE, class = "ggpolsci_error_rows")
  expect_error(parliament_layout(9, rows = 12, type = "grid"), class = "ggpolsci_error_rows")
  expect_no_error(parliament_layout(9, rows = 9))
  s <- data.frame(party = c("A", "B"), n = c(5, 4))
  p <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) +
    geom_parliament(type = "grid", rows = 12, majority = TRUE)
  expect_error(ggplot2::layer_data(p), "more than the 9 seats in a panel",
               class = "ggpolsci_error_rows")
  pa <- ggplot2::ggplot(s, ggplot2::aes(seats = n, fill = party)) + geom_parliament(rows = 10)
  expect_error(ggplot2::layer_data(pa), "^geom_parliament[(][)]", class = "ggpolsci_error_rows")
})

test_that("a text fill keeps the order of the data, and the legend follows the seats", {
  d <- data.frame(party = c("Lab", "Con", "LD"), n = c(411, 121, 72))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_parliament()
  b <- ggplot2::ggplot_build(p)
  ld <- b$data[[1]]
  expect_equal(as.vector(table(factor(ld$group, levels = 1:3))), c(411, 121, 72))
  lim <- b@plot@scales$get_scales("fill")$get_limits()
  expect_equal(lim, c("Lab", "Con", "LD"))
  seat_order <- unique(as.character(b@plot@scales$get_scales("fill")$get_limits()[ld$group]))
  expect_equal(seat_order, lim)
  gd <- ggplot2::get_guide_data(p, "fill")
  expect_equal(gd$.label, c("Lab", "Con", "LD"))
  # the seat bar too
  bb <- ggplot2::ggplot_build(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
                                geom_seatbar())
  expect_equal(bb$data[[1]]$xmin, c(0, 411, 532))
  expect_equal(bb@plot@scales$get_scales("fill")$get_limits(), c("Lab", "Con", "LD"))
  # a logical fill keeps the data order too; NA does not make a level
  expect_equal(levels(fill_in_data_order(c(TRUE, NA, FALSE, TRUE))), c("TRUE", "FALSE"))
  expect_equal(levels(fill_in_data_order(c("b", NA, "a"))), c("b", "a"))
  f <- factor(c("x", "y"), levels = c("y", "x"))
  expect_identical(fill_in_data_order(f), f)
})

test_that("the lookup scale classes are prefixed", {
  expect_s3_class(scale_fill_party(country = "GBR"), "ScaleGgpolsciLookup")
  expect_s3_class(scale_fill_party_margin(country = "GBR"), "ScaleGgpolsciMargin")
  expect_false(exists("ScaleLookup", envir = asNamespace("ggpolsci"), inherits = FALSE))
  expect_false(exists("margin_scale_class", envir = asNamespace("ggpolsci"), inherits = FALSE))
})

# The margin legend
margin_data <- function() {
  # Lab has all three bins, Con and LD only one each
  d <- data.frame(id = 1:5, w = c("Lab", "Lab", "Lab", "Con", "LD"), m = c(2, 7, 12, 3, 30))
  d$f <- party_margin(d$w, d$m)
  d
}
drawn_keys <- function(p) {
  # theme_void() draws no key backgrounds, so each rect left is a key glyph
  gt <- suppressMessages(ggplot2::ggplotGrob(p + ggplot2::theme_void()))
  box <- grep("^guide-box", gt$layout$name)
  box <- box[vapply(box, function(i) !inherits(gt$grobs[[i]], "zeroGrob"), TRUE)]
  rects <- find_class(gt$grobs[[box[1]]], "rect")
  # the key fills: colors that are neither NA, white nor transparent
  fills <- unlist(lapply(rects, function(r) r$gp$fill))
  fills[!is.na(fills) & !toupper(fills) %in% c("WHITE", "#FFFFFF", "TRANSPARENT")]
}

test_that("the margin legend draws every key without show.legend = TRUE", {
  withr::local_pdf(NULL)
  d <- margin_data()
  p <- ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) + ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR", check = FALSE)
  sc <- ggplot2::ggplot_build(p)@plot@scales$get_scales("fill")
  expect_s3_class(sc$guide, "GuideGgpolsciMargin")
  expect_equal(sc$guide$params$ncol, 3)
  expect_length(drawn_keys(p), 9)                          # 3 parties x 3 bins
  # with ggplot2's own legend, keys for bins with no district stay empty
  p_own <- ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) + ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR", check = FALSE,
                            guide = ggplot2::guide_legend(ncol = 3))
  expect_length(drawn_keys(p_own), 5)
  sc_own <- ggplot2::ggplot_build(p_own)@plot@scales$get_scales("fill")
  expect_false(inherits(sc_own$guide, "GuideGgpolsciMargin"))
  # show.legend = FALSE still hides a layer
  p_off <- ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) +
    ggplot2::geom_tile(show.legend = FALSE) +
    scale_fill_party_margin(country = "GBR", check = FALSE)
  expect_length(drawn_keys(p_off), 0)
  # a layer that does not map fill does not join the legend
  p_txt <- p + ggplot2::geom_text(ggplot2::aes(label = id))
  expect_length(drawn_keys(p_txt), 9)
  gd <- ggplot2::get_guide_data(p_txt, "fill")
  expect_equal(nrow(gd), 9)
})

test_that("the margin scale gives no show.legend hint any more", {
  withr::local_options(rlib_message_verbosity = "default")
  forget_shown_messages()
  withr::defer(forget_shown_messages())
  d <- margin_data()
  p <- ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) + ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR", check = FALSE)
  expect_no_message(ggplot2::ggplot_build(p))
})

test_that("the vdiffr helper skips on CRAN and below ggplot2 4.0.0", {
  body_txt <- paste(deparse(body(expect_doppelganger_skip)), collapse = " ")
  expect_match(body_txt, "skip_on_cran", fixed = TRUE)
  expect_match(body_txt, "\"4.0.0\"", fixed = TRUE)
  expect_no_match(body_txt, "4.0.3", fixed = TRUE)
  withr::local_envvar(GGPOLSCI_SNAPSHOTS = "false", NOT_CRAN = "true")
  expect_condition(expect_doppelganger_skip("never-written", ggplot2::ggplot()),
                   class = "skip")
  withr::local_envvar(GGPOLSCI_SNAPSHOTS = "", NOT_CRAN = "true", CI = "true")
  if (!identical(.Platform$OS.type, "unix") || Sys.info()[["sysname"]] == "Darwin") {
    expect_condition(expect_doppelganger_skip("never-written", ggplot2::ggplot()),
                     class = "skip")
  }
})
