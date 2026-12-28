# Grayscale: the lightness check, the grayscale preview panel, the check in
# save_figure() for journals that ask for grayscale, and the seat dot outline.

gray_bars <- function(parties, ...) {
  d <- data.frame(party = factor(parties, levels = parties), v = 1)
  ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party(...)
}
gray_fills <- function(g) {
  out <- if (!is.null(g$gp$fill)) as.character(g$gp$fill) else character()
  kids <- c(g$children, if (inherits(g, "gtable")) g$grobs)
  unique(c(out, unlist(lapply(kids, gray_fills))))
}

test_that("grayscale keeps lightness and alpha", {
  out <- simulate_cvd(c("#E4003B", "#0087DC", "#FFFFFF", "#000000", NA, "#FF000080"),
                      "grayscale")
  expect_equal(out[1:4], c("#727272", "#828282", "#FFFFFF", "#000000"))
  expect_true(is.na(out[5]))
  expect_match(out[6], "^#([0-9A-F]{2})\\1\\1(80)$")
  expect_equal(simulate_cvd(character(), "grayscale"), character())
})

test_that("the grayscale distance is the difference in L*", {
  lab <- farver::convert_colour(t(grDevices::col2rgb(c("#E4003B", "#0087DC"))),
                                from = "rgb", to = "lab")
  expect_equal(color_distance("#E4003B", "#0087DC", "grayscale"),
               unname(abs(lab[1, 1] - lab[2, 1])))
  expect_equal(color_distance("#000000", "#FFFFFF", "grayscale"), 100, tolerance = 1e-6)
  expect_equal(color_distance(character(), character(), "grayscale"), numeric())
})

test_that("color_problems finds grayscale pairs only when asked", {
  cols <- c(Lab = "#E4003B", Con = "#0087DC", Blk = "#000000")
  expect_false("grayscale" %in% color_problems(cols)$vision)
  g <- color_problems(cols, vision = "grayscale")
  expect_equal(g$vision, "grayscale")
  expect_equal(c(g$a, g$b), c("Lab", "Con"))
  expect_lt(g$value, 10)
  both <- color_problems(cols, vision = c("normal", "deutan", "protan", "grayscale"))
  expect_true("grayscale" %in% both$vision)
  # the cutoff comes from an option
  withr::local_options(ggpolsci.min_lightness = 5)
  expect_equal(nrow(color_problems(cols, vision = "grayscale")), 0)
  expect_error(color_problems(cols, vision = "gray"), "`vision` must be one or more of")
})

test_that("tritan works as a vision", {
  p <- color_problems(c(a = "#E4003B", b = "#E4003B"), vision = "tritan")
  expect_equal(p$vision, "tritan")
  expect_match(describe_problem(p[1, ]), "with tritanopia")
})

test_that("a grayscale problem is described as such", {
  p <- color_problems(c(Lab = "#E4003B", Con = "#0087DC"), vision = "grayscale")
  expect_equal(describe_problem(p[1, ]),
               "Lab and Con look alike in grayscale (lightness difference 6.5)")
})

test_that("check_colorblind shows a grayscale panel", {
  local_party_table()
  withr::local_pdf(NULL)
  out <- check_colorblind(gray_bars(c("Lab", "Con"), country = "GBR", check = FALSE))
  fills <- unlist(lapply(c("#E4003B", "#0087DC"), simulate_cvd, type = "grayscale"))
  g <- out$children$grayscale
  expect_equal(g$children$title$label, "Grayscale")
  expect_false("#E4003B" %in% gray_fills(g))
  expect_true(all(fills %in% gray_fills(g)))
  expect_equal(dim(out$vp$layout), c(2L, 3L))
})

test_that("the scale message does not check grayscale", {
  local_party_table()
  expect_no_message(ggplot2::ggplot_build(gray_bars(c("Lab", "Con"), country = "GBR")))
})

test_that("APSR and PSRM are the journals whose notes ask for grayscale", {
  js <- js_table()
  notes <- js[js$rule == "color_note", , drop = FALSE]
  asks <- notes$abbreviation[grepl("(readable in|other than) gr[ae]yscale",
                                   notes$value, ignore.case = TRUE)]
  expect_setequal(asks, grayscale_journals())
})

test_that("save_figure names pairs that print as the same gray for APSR", {
  local_party_table()
  testthat::skip_if_not(has_cairo())
  p <- gray_bars(c("Lab", "Con", "LD"), country = "GBR")
  f <- withr::local_tempfile(fileext = ".pdf")
  msgs <- testthat::capture_messages(save_figure(p, f, journal = "APSR"))
  gray <- msgs[grepl("grayscale", msgs, fixed = TRUE)]
  expect_length(gray, 1)
  expect_match(gray, "APSR asks for figures that read in grayscale", fixed = TRUE)
  expect_match(gray, "Lab and Con look alike in grayscale", fixed = TRUE)
  expect_match(gray, "Add outlines, direct labels (`labels = TRUE` in the seat charts)", fixed = TRUE)
  expect_true(file.exists(f))
  msgs <- testthat::capture_messages(save_figure(p, f, journal = "PSRM"))
  expect_true(any(grepl("PSRM", msgs, fixed = TRUE)))
})

test_that("the grayscale check stays quiet when it should", {
  local_party_table()
  testthat::skip_if_not(has_cairo())
  f <- withr::local_tempfile(fileext = ".pdf")
  quiet <- function(expr) {
    n <- 0L
    withCallingHandlers(expr, ggpolsci_grayscale = function(cnd) {
      n <<- n + 1L
      rlang::cnd_muffle(cnd)
    }, message = function(cnd) rlang::cnd_muffle(cnd))
    n
  }
  p <- gray_bars(c("Lab", "Con"), country = "GBR")
  # journals that accept color, and no journal
  expect_equal(quiet(save_figure(p, f, journal = "PA")), 0L)
  expect_equal(quiet(save_figure(p, f)), 0L)
  # check = FALSE on the scale, or the option off
  expect_equal(quiet(save_figure(gray_bars(c("Lab", "Con"), country = "GBR", check = FALSE),
                                 f, journal = "APSR")), 0L)
  withr::with_options(list(ggpolsci.check = FALSE),
                      expect_equal(quiet(save_figure(p, f, journal = "APSR")), 0L))
  # colors far apart in lightness
  expect_equal(quiet(save_figure(gray_bars(c("Lab", "SNP"), country = "GBR"), f,
                                 journal = "APSR")), 0L)
  # a plot with no party scale
  plain <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  expect_equal(quiet(save_figure(plain, f, journal = "APSR")), 0L)
})

test_that("for PSRM, save_figure says the journal asks for gray figures", {
  local_party_table()
  testthat::skip_if_not(has_cairo())
  f <- withr::local_tempfile(fileext = ".pdf")
  gray_msgs <- function(expr) {
    out <- character()
    withCallingHandlers(expr, ggpolsci_grayscale = function(cnd) {
      out <<- c(out, conditionMessage(cnd))
      rlang::cnd_muffle(cnd)
    }, message = function(cnd) rlang::cnd_muffle(cnd))
    out
  }
  # no pair is close, so only the note
  far <- gray_msgs(save_figure(gray_bars(c("Lab", "SNP"), country = "GBR"), f,
                               journal = "PSRM"))
  expect_length(far, 1)
  expect_match(far, "PSRM asks for figures in grays only", fixed = TRUE)
  # a plot with no party scale, and a manual scale, which is not checked
  plain <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  expect_length(gray_msgs(save_figure(plain, f, journal = "PSRM")), 1)
  d <- data.frame(party = c("Lab", "Con"), v = 1)
  manual <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() +
    ggplot2::scale_fill_manual(values = party_colors(c("Lab", "Con"), country = "GBR"))
  m <- gray_msgs(save_figure(manual, f, journal = "PSRM"))
  expect_length(m, 1)
  expect_false(grepl("look alike", m, fixed = TRUE))
  # close pairs: one message, which also says grays only
  close <- gray_msgs(save_figure(gray_bars(c("Lab", "Con"), country = "GBR"), f,
                                 journal = "PSRM"))
  expect_length(close, 1)
  expect_match(close, "PSRM asks for figures in grays only, and some colors", fixed = TRUE)
  expect_match(close, "Lab and Con look alike in grayscale", fixed = TRUE)
  # APSR gets no note when no pair is close
  expect_length(gray_msgs(save_figure(plain, f, journal = "APSR")), 0)
  # the option turns it off
  withr::with_options(list(ggpolsci.check = FALSE),
                      expect_length(gray_msgs(save_figure(plain, f, journal = "PSRM")), 0))
})

test_that("the PSRM note is shown once per session", {
  local_party_table()
  testthat::skip_if_not(has_cairo())
  withr::local_options(rlib_message_verbosity = "default")
  forget_shown_messages()
  withr::defer(forget_shown_messages())
  f <- withr::local_tempfile(fileext = ".pdf")
  plain <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  n_gray <- function(expr) {
    n <- 0L
    withCallingHandlers(expr, ggpolsci_grayscale = function(cnd) {
      n <<- n + 1L
      rlang::cnd_muffle(cnd)
    }, message = function(cnd) rlang::cnd_muffle(cnd))
    n
  }
  expect_equal(n_gray(save_figure(plain, f, journal = "PSRM")), 1L)
  expect_equal(n_gray(save_figure(plain, f, journal = "PSRM")), 0L)
})

test_that("seat dots and legend keys have a thin white outline by default", {
  d <- data.frame(party = c("A", "B"), n = c(3, 2))
  p <- ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) + geom_parliament()
  ld <- ggplot2::layer_data(p)
  expect_true(all(ld$colour == "white"))
  expect_true(all(ld$linewidth == 0.2))
  key <- draw_key_parliament(data.frame(fill = "red", colour = "white", linewidth = 0.2),
                             list(), NULL)
  expect_equal(key$gp$col, "white")
  expect_equal(key$gp$lwd, 0.2 * ggplot2::.pt)
  # the outline can be turned off
  ld_na <- ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(seats = n, fill = party)) +
                                 geom_parliament(colour = NA))
  expect_true(all(is.na(ld_na$colour)))
})

test_that("save_figure() checks every plot of a patchwork figure", {
  local_party_table()
  testthat::skip_if_not(has_cairo())
  testthat::skip_if_not_installed("patchwork")
  p <- gray_bars(c("Lab", "Con"), country = "GBR")
  plain <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  f <- withr::local_tempfile(fileext = ".pdf")
  msgs <- testthat::capture_messages(save_figure(plain + p, f, journal = "APSR"))
  expect_match(paste(msgs, collapse = ""), "Lab and Con look alike in grayscale", fixed = TRUE)
  msgs <- testthat::capture_messages(save_figure(p + plain, f, journal = "APSR"))
  expect_match(paste(msgs, collapse = ""), "Lab and Con look alike in grayscale", fixed = TRUE)
  # a part that is not a ggplot is reported, not silently skipped
  w <- p
  w$patches$plots <- list(grid::textGrob("x"))
  msgs <- testthat::capture_messages(save_figure(w, f, journal = "APSR"))
  expect_match(paste(msgs, collapse = ""), "could not look at 1 part", fixed = TRUE)
})

test_that("the grayscale check compares colors across the plots of a patchwork", {
  local_party_table()
  testthat::skip_if_not(has_cairo())
  testthat::skip_if_not_installed("patchwork")
  lab <- gray_bars("Lab", country = "GBR")
  con <- gray_bars("Con", country = "GBR")
  f <- withr::local_tempfile(fileext = ".pdf")
  msgs <- testthat::capture_messages(save_figure(lab + con, f, journal = "APSR"))
  expect_match(paste(msgs, collapse = ""), "look alike in grayscale", fixed = TRUE)
})

test_that("a bad ggpolsci.min_lightness stops before the file is written", {
  local_party_table()
  testthat::skip_if_not(has_cairo())
  p <- gray_bars(c("Lab", "Con"), country = "GBR")
  f <- withr::local_tempfile(fileext = ".pdf")
  withr::with_options(list(ggpolsci.min_lightness = "10"),
                      expect_error(save_figure(p, f, journal = "APSR"),
                                   "ggpolsci.min_lightness"))
  expect_false(file.exists(f))
})
