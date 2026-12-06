js <- data.frame(journal = "Test Journal", abbreviation = "TJ",
                 rule = c("single_width_in", "double_width_in", "min_dpi", "file_types"),
                 value = c("3.3", "6.9", "600", "pdf,tiff"),
                 source_url = "https://example.org/tj", checked_on = as.Date("2026-11-01"))
test_that("default sizes", {
  s <- figure_settings("a.png", NULL, "single", NULL)
  expect_equal(c(s$width, s$height, s$dpi), c(3.5, 2.625, 300))
  expect_equal(figure_settings("a.pdf", NULL, "double", NULL)$width, 7)
})
test_that("journal rules apply and say where they come from", {
  local_mocked_bindings(js_table = function() js)
  expect_message(s <- figure_settings("a.tiff", "tj", "single", NULL),
                 "Test Journal figure rules from https://example.org/tj", fixed = TRUE)
  expect_equal(c(s$width, s$dpi), c(3.3, 600))
  expect_error(figure_settings("a.png", "TJ", "single", NULL), "pdf, tiff", fixed = TRUE)
  expect_error(figure_settings("a.pdf", "Nature", "single", NULL), "Test Journal", fixed = TRUE)
})
test_that("save_figure writes a 3.5-inch PNG at 300 dpi", {
  f <- withr::local_tempfile(fileext = ".png")
  save_figure(ggplot2::ggplot(), f)
  b <- readBin(f, "raw", 24)
  expect_equal(sum(as.integer(b[17:20]) * 256^(3:0)), 1050)
})
test_that("theme_polsci", {
  th <- theme_polsci()
  expect_s3_class(th, "theme")
  expect_equal(th$legend.position, "bottom")
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point() +
    ggplot2::labs(title = "Title", caption = "Source: mtcars")
  expect_doppelganger_skip("theme-polsci", p + th)
})
test_that("theme_polsci lets theme(panel.grid = element_blank()) remove the grid", {
  th <- theme_polsci() + ggplot2::theme(panel.grid = ggplot2::element_blank())
  expect_s3_class(ggplot2::calc_element("panel.grid.major.x", th), "element_blank")
  expect_s3_class(ggplot2::calc_element("panel.grid.major.y", th), "element_blank")
})

js2 <- rbind(
  js,
  data.frame(journal = "Test Journal", abbreviation = "TJ", rule = c("font", "color_note"),
             value = c("Arial", "Grayscale"), source_url = "https://example.org/other",
             checked_on = as.Date(NA))
)
js2$source_url[js2$rule == "file_types"] <- "https://example.org/types"
js2$checked_on[js2$rule == "file_types"] <- as.Date("2026-11-02")
js_font <- data.frame(journal = "Font Journal", abbreviation = "FJ", rule = "font",
                      value = "Arial", source_url = "https://example.org/fj",
                      checked_on = as.Date(NA))
js_nodpi <- data.frame(journal = "Plain Journal", abbreviation = "PJ", rule = "file_types",
                       value = "png,pdf", source_url = "https://example.org/pj",
                       checked_on = as.Date("2026-11-03"))

test_that("rules from two sources are both named, with dates", {
  local_mocked_bindings(js_table = function() js2)
  msg <- tryCatch(figure_settings("a.tiff", "tj", "single", NULL),
                  message = function(m) conditionMessage(m))
  expect_match(msg, "https://example.org/tj (checked 2026-11-01) and https://example.org/types (checked 2026-11-02)",
               fixed = TRUE)
  expect_match(msg, "TJ also gives font and color advice, which save_figure() does not apply; see journal_specs.",
               fixed = TRUE)
  expect_false(grepl("Package defaults", msg, fixed = TRUE))
})
test_that("defaults are listed, only those used", {
  local_mocked_bindings(js_table = function() js_nodpi)
  m <- tryCatch(figure_settings("a.png", "pj", "double", NULL),
                message = function(m) conditionMessage(m))
  expect_match(m, "Package defaults: width 7 in, 300 dpi.", fixed = TRUE)
  m <- tryCatch(figure_settings("a.pdf", "pj", "single", NULL),
                message = function(m) conditionMessage(m))
  expect_match(m, "Package defaults: width 3.5 in.", fixed = TRUE)
  expect_false(grepl("dpi", m, fixed = TRUE))
})
test_that("a journal with only a font rule uses the defaults and says so", {
  local_mocked_bindings(js_table = function() js_font)
  m <- tryCatch(figure_settings("a.png", "FJ", "single", NULL),
                message = function(m) conditionMessage(m))
  expect_match(m, "journal_specs has no size, resolution or file-type rules for Font Journal",
               fixed = TRUE)
  expect_match(m, "FJ also gives font advice, which save_figure() does not apply",
               fixed = TRUE)
})
test_that("a missing check date is not printed as NA", {
  local_mocked_bindings(js_table = function() transform(js_nodpi, checked_on = as.Date(NA)))
  m <- tryCatch(figure_settings("a.png", "pj", "single", NULL),
                message = function(m) conditionMessage(m))
  expect_match(m, "(check date not recorded)", fixed = TRUE)
  expect_false(grepl("NA", m, fixed = TRUE))
})
test_that("no message without a journal", {
  expect_silent(figure_settings("a.png", NULL, "single", NULL))
})
test_that("bad sizes are errors", {
  for (w in list(-3, 0, Inf, NA_real_, "5")) {
    expect_error(figure_settings("a.png", NULL, w, NULL),
                 "width must be \"single\", \"double\" or a number of inches above 0.", fixed = TRUE)
  }
  expect_error(figure_settings("a.png", NULL, "single", -1),
               "height must be a number of inches above 0.", fixed = TRUE)
  expect_error(save_figure(ggplot2::ggplot(), withr::local_tempfile(fileext = ".png"), width = -3),
               "save_figure(): width must be", fixed = TRUE)
})
test_that("numeric width and tif/tiff", {
  expect_equal(figure_settings("a.png", NULL, 5, NULL)$height, 3.75)
  js3 <- js; js3$value[js3$rule == "file_types"] <- "tif,tiff"
  local_mocked_bindings(js_table = function() js3)
  suppressMessages({
    expect_equal(figure_settings("a.tif", "TJ", "single", NULL)$dpi, 600)
    expect_equal(figure_settings("a.tiff", "TJ", "single", NULL)$dpi, 600)
  })
})
test_that("dpi and units in ...", {
  f <- withr::local_tempfile(fileext = ".png")
  save_figure(ggplot2::ggplot(), f, dpi = 600)
  b <- readBin(f, "raw", 24)
  expect_equal(sum(as.integer(b[17:20]) * 256^(3:0)), 2100)
  local_mocked_bindings(js_table = function() js)
  expect_error(save_figure(ggplot2::ggplot(), f, journal = "tj", dpi = 300),
               "TJ asks for at least 600 dpi; dpi = 300 is lower.", fixed = TRUE)
  expect_error(save_figure(ggplot2::ggplot(), f, units = "cm"),
               "sizes are in inches, so units = cannot be used.", fixed = TRUE)
})
test_that("file name needs an extension, plot cannot be NULL", {
  expect_error(figure_settings("noext", NULL, "single", NULL),
               "the file name needs an extension, such as .pdf or .png.", fixed = TRUE)
  local_mocked_bindings(js_table = function() js)
  expect_error(figure_settings("noext", "tj", "single", NULL),
               "the file name needs an extension", fixed = TRUE)
  expect_error(save_figure(NULL, "a.png"), "plot is NULL", fixed = TRUE)
})
test_that("without cairo, PDF and EPS fall back to ggplot2's default device", {
  withr::local_options(rlib_message_verbosity = "verbose")
  local_mocked_bindings(has_cairo = function() FALSE)
  expect_message(s <- figure_settings("a.pdf", NULL, "single", NULL),
                 class = "ggpolsci_no_cairo")
  expect_null(s$device)
  expect_message(s <- figure_settings("a.eps", NULL, "single", NULL),
                 class = "ggpolsci_no_cairo")
  expect_null(s$device)
  expect_no_message(figure_settings("a.pdf", NULL, "single", NULL, device_given = TRUE),
                    class = "ggpolsci_no_cairo")
  expect_no_error(figure_settings("a.png", NULL, "single", NULL))
  p <- withr::local_tempfile(fileext = ".pdf")
  suppressMessages(save_figure(ggplot2::ggplot(), p))
  expect_identical(readBin(p, "raw", 4), charToRaw("%PDF"))
})
test_that("the cairo check gives one TRUE or FALSE and leaves devices alone", {
  before <- grDevices::dev.cur()
  ok <- cairo_probe()
  expect_true(isTRUE(ok) || isFALSE(ok))
  expect_identical(grDevices::dev.cur(), before)
})
test_that("TIFFs are LZW-compressed and PDF/EPS use cairo", {
  f <- withr::local_tempfile(fileext = ".tiff")
  save_figure(ggplot2::ggplot(), f)
  expect_lt(file.size(f), 1050 * 787 * 3 / 10)
  skip_if_not(has_cairo())
  p <- withr::local_tempfile(fileext = ".pdf")
  save_figure(ggplot2::ggplot(), p)
  r <- readBin(p, "raw", file.size(p))
  s <- rawToChar(replace(r, r == 0, as.raw(32)))
  nl <- intToUtf8(10)
  st <- as.integer(gregexpr(paste0(nl, "stream", nl), s, useBytes = TRUE)[[1]])
  en <- as.integer(gregexpr(paste0(nl, "endstream"), s, useBytes = TRUE)[[1]])
  boxes <- vapply(seq_along(st), function(k) {
    d <- tryCatch(rawToChar(replace(memDecompress(r[(st[k] + 8):(en[k] - 1)], "gzip", asChar = FALSE),
                                    0, as.raw(32))), error = function(e) "")
    m <- regmatches(d, regexpr("MediaBox[^]]*]", d, useBytes = TRUE))
    if (length(m)) m else ""
  }, character(1))
  expect_true("MediaBox [ 0 0 252 189 ]" %in% boxes)
  e <- withr::local_tempfile(fileext = ".eps")
  save_figure(ggplot2::ggplot(), e, width = "double")
  expect_match(paste(readLines(e, n = 20, warn = FALSE), collapse = " "),
               "BoundingBox: 0 0 504 378", fixed = TRUE)
})
test_that("on macOS with ragg, TIFFs are written by ragg", {
  local_mocked_bindings(use_ragg_tiff = function() TRUE, has_cairo = function() TRUE)
  s <- figure_settings("a.tiff", NULL, "single", NULL)
  expect_identical(s$device, "tiff")
  expect_length(s$device_args, 0L)
  seen <- NULL
  local_mocked_bindings(ggsave = function(...) { seen <<- list(...); invisible() },
                        .package = "ggplot2")
  save_figure(ggplot2::ggplot(), "a.tiff", device = grDevices::tiff)
  expect_identical(seen$device, "tiff")
  expect_equal(seen$compression, "lzw")
})
test_that("TIFFs use the cairo device so compression works on macOS", {
  local_mocked_bindings(use_ragg_tiff = function() FALSE)
  local_mocked_bindings(has_cairo = function() TRUE)
  s <- figure_settings("a.tiff", NULL, "single", NULL)
  expect_identical(s$device, grDevices::tiff)
  expect_equal(s$device_args, list(type = "cairo"))
  expect_identical(figure_settings("a.tif", NULL, "single", NULL)$device,
                   grDevices::tiff)
  local_mocked_bindings(has_cairo = function() FALSE)
  s <- figure_settings("a.tiff", NULL, "single", NULL)
  expect_null(s$device)
  expect_length(s$device_args, 0L)
})
test_that("save_figure() sends type only with the device it picks", {
  local_mocked_bindings(use_ragg_tiff = function() FALSE)
  seen <- NULL
  local_mocked_bindings(ggsave = function(...) { seen <<- list(...); invisible() },
                        .package = "ggplot2")
  local_mocked_bindings(has_cairo = function() TRUE)
  save_figure(ggplot2::ggplot(), "a.tiff")
  expect_identical(seen$device, grDevices::tiff)
  expect_equal(seen$type, "cairo")
  expect_equal(seen$compression, "lzw")
  save_figure(ggplot2::ggplot(), "a.tiff", device = "tiff")
  expect_equal(seen$device, "tiff")
  expect_false("type" %in% names(seen))
  save_figure(ggplot2::ggplot(), "a.tiff", type = "Xlib")
  expect_equal(seen$type, "Xlib")
  save_figure(ggplot2::ggplot(), "a.png")
  expect_false("type" %in% names(seen))
})

test_that("save_figure(\"fig.pdf\") says to pass the plot first", {
  expect_error(save_figure("fig.pdf"),
               "pass the plot first, then the file name", fixed = TRUE)
  expect_error(save_figure("fig.pdf"), "file = \"fig.pdf\"", fixed = TRUE)
})

test_that("compression goes only with the TIFF device save_figure() chose", {
  local_mocked_bindings(use_ragg_tiff = function() FALSE)
  seen <- NULL
  local_mocked_bindings(ggsave = function(...) { seen <<- list(...); invisible() },
                        .package = "ggplot2")
  local_mocked_bindings(has_cairo = function() TRUE)
  save_figure(ggplot2::ggplot(), "a.tiff", device = "png")
  expect_false("compression" %in% names(seen))
  save_figure(ggplot2::ggplot(), "a.tiff", device = function(...) NULL)
  expect_false("compression" %in% names(seen))
  save_figure(ggplot2::ggplot(), "a.tiff", device = "tiff")
  expect_equal(seen$compression, "lzw")
  save_figure(ggplot2::ggplot(), "a.tiff")
  expect_equal(seen$compression, "lzw")
})

test_that("save_figure() gives clear errors for a swapped or missing file", {
  f <- withr::local_tempfile(fileext = ".png")
  expect_error(save_figure(f, ggplot2::ggplot()), "save_figure(plot, file)", fixed = TRUE)
  expect_error(save_figure(ggplot2::ggplot()), "`file` is missing", fixed = TRUE)
  expect_error(save_figure(ggplot2::ggplot()), "save_figure(plot, file)", fixed = TRUE)
})

test_that("TIFFs keep LZW compression with a TIFF device function", {
  f <- withr::local_tempfile(fileext = ".tiff")
  save_figure(ggplot2::ggplot(), f, device = grDevices::tiff)
  expect_lt(file.size(f), 1050 * 787 * 3 / 10)
  g <- withr::local_tempfile(fileext = ".tiff")
  expect_no_error(save_figure(ggplot2::ggplot(), g, device = grDevices::png))
})
