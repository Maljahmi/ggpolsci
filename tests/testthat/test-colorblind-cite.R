grob_fills <- function(g) {
  out <- if (!is.null(g$gp$fill)) as.character(g$gp$fill) else character()
  kids <- c(g$children, if (inherits(g, "gtable")) g$grobs)
  unique(c(out, unlist(lapply(kids, grob_fills))))
}
lab_plot <- function(parties = "Lab") {
  d <- data.frame(party = factor(parties, levels = parties), v = 1)
  ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", check = FALSE)
}
test_that("check_colorblind simulates every panel", {
  local_party_table()
  withr::local_pdf(NULL)
  out <- check_colorblind(lab_plot())
  expect_true("#E4003B" %in% grob_fills(out$children$as_is))
  expect_false("#E4003B" %in% grob_fills(out$children$deutan))
  expect_true("#8F8133" %in% grob_fills(out$children$deutan))
})
test_that("cite_party_colors reports sources and dates", {
  tbl <- fixture_table()
  tbl$color_source[1:2] <- c("wikidata", "wikipedia")
  tbl$checked_on[2] <- as.Date("2026-11-20")
  local_party_table(tbl)
  v <- as.character(utils::packageVersion("ggpolsci"))
  expect_equal(cite_party_colors(lab_plot(c("Lab", "Con", "LD"))),
               paste0("Party colors from ggpolsci ", v, ": 3 parties; sources: Wikidata (1), ",
                      "Wikipedia (1), manual (1); checked 2026-11-01 to 2026-11-20. ",
                      data_sources_text()))
  expect_error(cite_party_colors(ggplot2::ggplot()), "no ggpolsci party scale")
})

test_that("check_colorblind returns five named, titled panels", {
  local_party_table()
  withr::local_pdf(NULL)
  out <- check_colorblind(lab_plot())
  expect_s3_class(out, "gTree")
  expect_equal(names(out$children), c("as_is", "deutan", "protan", "tritan", "grayscale"))
  titles <- vapply(out$children, function(p) p$children$title$label, "")
  expect_equal(unname(titles),
               c("As is", "Deuteranopia", "Protanopia", "Tritanopia", "Grayscale"))
  expect_true("#8F8133" %in% grob_fills(out$children$deutan))
  expect_false("#E4003B" %in% grob_fills(out$children$protan))
  expect_false("#E4003B" %in% grob_fills(out$children$tritan))
  # the plot itself is not changed
  expect_equal(unname(ggplot2::layer_data(lab_plot())$fill), "#E4003B")
})

test_that("check_colorblind builds the plot once", {
  local_party_table()
  withr::local_pdf(NULL)
  d <- data.frame(party = factor(c("Lab", "Nonesuch"), levels = c("Lab", "Nonesuch")),
                  v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) +
    ggplot2::geom_col() + scale_fill_party(country = "GBR", check = FALSE)
  n <- 0L
  withCallingHandlers(
    check_colorblind(p),
    ggpolsci_unmatched = function(cnd) {
      n <<- n + 1L
      rlang::cnd_muffle(cnd)
    })
  expect_equal(n, 1L)
})

test_that("check_colorblind needs a plot", {
  withr::local_pdf(NULL)
  expect_error(check_colorblind("not a plot"), "must be a ggplot")
})

test_that("non-character fills pass through the simulation unchanged", {
  grad <- grid::linearGradient(c("#E4003B", "#0087DC"))
  g <- grid::gTree(children = grid::gList(
    grid::rectGrob(gp = grid::gpar(fill = grad, col = "#E4003B"), name = "a"),
    grid::rectGrob(gp = grid::gpar(fill = "#E4003B", col = NA), name = "b")),
    name = "root")
  out <- simulate_grob(g, "deutan")
  expect_identical(out$children$a$gp$fill, grad)
  expect_equal(out$children$a$gp$col, "#8F8133")
  expect_equal(out$children$b$gp$fill, "#8F8133")
  expect_true(is.na(out$children$b$gp$col))
})

test_that("a plot with a gradient fill is previewed", {
  local_party_table()
  withr::local_pdf(NULL)
  grad <- grid::linearGradient(c("#E4003B", "#0087DC"))
  p <- ggplot2::ggplot(data.frame(x = 1), ggplot2::aes(x, x)) +
    ggplot2::geom_point(shape = 22, size = 8, fill = grad)
  expect_no_error(out <- check_colorblind(p))
  expect_s3_class(out, "gTree")
})

test_that("cite_party_colors counts each party once and skips unmatched values", {
  local_party_table()
  d <- data.frame(party = factor(c("Lab", "Con", "Nonesuch", NA),
                                 levels = c("Lab", "Con", "Nonesuch")), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party, colour = party)) +
    ggplot2::geom_col() +
    scale_fill_party(country = "GBR", check = FALSE) +
    scale_color_party(country = "GBR", check = FALSE)
  out <- suppressMessages(cite_party_colors(p))
  expect_match(out, ": 2 parties; sources: manual (2); checked 2026-11-01.",
               fixed = TRUE)
  one <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party, colour = party)) +
    ggplot2::geom_col() +
    scale_fill_party(country = "GBR", aesthetics = c("colour", "fill"), check = FALSE)
  expect_match(suppressMessages(cite_party_colors(one)), ": 2 parties;", fixed = TRUE)
  expect_match(suppressMessages(cite_party_colors(lab_plot())), ": 1 party;",
               fixed = TRUE)
})

test_that("cite_party_colors orders the sources and adds the DOI when there is one", {
  tbl <- fixture_table()
  tbl$color_source[1:3] <- c("manual", "party", "wikidata")
  local_party_table(tbl)
  testthat::local_mocked_bindings(package_doi_text = function() " (doi:10.5281/zenodo.123)")
  v <- as.character(utils::packageVersion("ggpolsci"))
  expect_equal(cite_party_colors(lab_plot(c("Lab", "Con", "LD"))),
               paste0("Party colors from ggpolsci ", v, " (doi:10.5281/zenodo.123): ",
                      "3 parties; sources: Wikidata (1), party websites (1), manual (1); ",
                      "checked 2026-11-01. ", data_sources_text()))
})

test_that("the DOI is left out when the field is empty", {
  expect_equal(format_doi(NA_character_), "")
  expect_equal(format_doi(""), "")
  expect_equal(format_doi("  "), "")
  expect_equal(format_doi("10.5281/zenodo.123"), " (doi:10.5281/zenodo.123)")
  expect_equal(format_doi("https://doi.org/10.5281/zenodo.123"),
               " (doi:10.5281/zenodo.123)")
  expect_equal(format_doi("doi:10.5281/zenodo.123"), " (doi:10.5281/zenodo.123)")
})

test_that("cite_party_colors errors when no party matched", {
  local_party_table()
  expect_error(suppressMessages(cite_party_colors(lab_plot("Nonesuch"))),
               "show no party from the party table")
})

# ---- simulated colors in the drawn figure ----

grob_cols <- function(g) {
  out <- c(if (!is.null(g$gp$col)) as.character(g$gp$col),
           if (!is.null(g$gp$fill)) as.character(g$gp$fill))
  kids <- c(g$children, if (inherits(g, "gtable")) g$grobs)
  unique(c(out, unlist(lapply(kids, grob_cols))))
}
grob_rasters <- function(g) {
  out <- if (inherits(g, "rastergrob")) list(g$raster) else list()
  kids <- c(g$children, if (inherits(g, "gtable")) g$grobs)
  c(out, unlist(lapply(kids, grob_rasters), recursive = FALSE))
}

test_that("numeric palette colors are simulated, and as_is turns them into hex", {
  local_party_table()
  withr::local_pdf(NULL)
  p <- lab_plot() + ggplot2::theme(axis.text = ggplot2::element_text(colour = 2),
                                   panel.background = ggplot2::element_rect(fill = 3))
  out <- check_colorblind(p)
  as_is <- grob_cols(out$children$as_is)
  deutan <- grob_cols(out$children$deutan)
  rgb <- grDevices::col2rgb(c(2, 3))
  hex <- sprintf("#%02X%02X%02X", rgb[1, ], rgb[2, ], rgb[3, ])
  expect_true(all(hex %in% as_is))
  expect_false(any(hex %in% deutan))
  expect_true(all(simulate_cvd(hex, "deutan") %in% deutan))
  expect_false(any(grepl("^[0-9]+$", c(as_is, deutan))))
})

test_that("palette number 0 is read as transparent", {
  local_party_table()
  withr::local_pdf(NULL)
  p <- lab_plot() + ggplot2::theme(panel.background = ggplot2::element_rect(fill = 0))
  expect_no_error(out <- check_colorblind(p))
  expect_true("#FFFFFF00" %in% grob_fills(out$children$as_is))
  expect_equal(recolor(c(0, NA), NULL), c("#FFFFFF00", NA))
})

test_that("theme text and grid colors are simulated", {
  local_party_table()
  withr::local_pdf(NULL)
  p <- lab_plot() + ggplot2::theme(
    axis.text = ggplot2::element_text(colour = "#E4003B"),
    panel.grid = ggplot2::element_line(colour = "#0087DC"))
  out <- check_colorblind(p)
  expect_true(all(c("#E4003B", "#0087DC") %in% grob_cols(out$children$as_is)))
  d <- grob_cols(out$children$deutan)
  expect_false(any(c("#E4003B", "#0087DC") %in% d))
  expect_true(all(simulate_cvd(c("#E4003B", "#0087DC"), "deutan") %in% d))
})

test_that("raster colors are simulated", {
  local_party_table()
  withr::local_pdf(NULL)
  d <- data.frame(x = 1:2, y = 1, z = c("a", "b"))
  p <- ggplot2::ggplot(d, ggplot2::aes(x, y, fill = z)) + ggplot2::geom_raster() +
    ggplot2::scale_fill_manual(values = c(a = "#E4003B", b = "#0087DC"))
  out <- check_colorblind(p)
  r_as <- unlist(lapply(grob_rasters(out$children$as_is), as.vector))
  r_de <- unlist(lapply(grob_rasters(out$children$deutan), as.vector))
  expect_true(all(c("#E4003B", "#0087DC") %in% r_as))
  expect_false(any(c("#E4003B", "#0087DC") %in% r_de))
  expect_true(all(simulate_cvd(c("#E4003B", "#0087DC"), "deutan") %in% r_de))
  expect_s3_class(grob_rasters(out$children$deutan)[[1]], "raster")
})

test_that("an image that is not made of color names gives one message", {
  g <- grid::gTree(children = grid::gList(
    grid::rasterGrob(structure(1:4, dim = c(2L, 2L), class = "nativeRaster"),
                     name = "pic")), name = "root")
  seen <- new.env()
  out <- simulate_grob(g, "deutan", seen)
  expect_true(isTRUE(seen$image))
  expect_identical(out$children$pic$raster, g$children$pic$raster)

  local_party_table()
  withr::local_pdf(NULL)
  p <- lab_plot() + ggplot2::annotation_raster(
    structure(c(-16777216L, -1L, -1L, -16777216L), dim = c(2L, 2L),
              class = "nativeRaster"), 0, 1, 0, 1)
  n <- 0L
  withCallingHandlers(
    check_colorblind(p),
    ggpolsci_image = function(cnd) {
      n <<- n + 1L
      expect_match(conditionMessage(cnd),
                   "check_colorblind(): an image in this plot (such as an imported picture) was not changed in the preview.",
                   fixed = TRUE)
      rlang::cnd_muffle(cnd)
    })
  expect_equal(n, 1L)
})

test_that("patchwork figures are previewed whole and not cited", {
  skip_if_not_installed("patchwork")
  local_party_table()
  withr::local_pdf(NULL)
  pw <- lab_plot("Lab") + lab_plot("Con")
  out <- check_colorblind(pw)
  expect_true(all(c("#E4003B", "#0087DC") %in% grob_fills(out$children$as_is)))
  d <- grob_fills(out$children$deutan)
  expect_false(any(c("#E4003B", "#0087DC") %in% d))
  expect_true(all(simulate_cvd(c("#E4003B", "#0087DC"), "deutan") %in% d))
  expect_error(cite_party_colors(pw),
               "cite_party_colors(): patchwork figures are not supported yet. Cite each plot on its own, for example cite_party_colors(p1).",
               fixed = TRUE)
})

test_that("cite_party_colors holds back readability and repeated-party messages", {
  local_party_table()
  d <- data.frame(party = factor(c("Lab", "Con", "Nonesuch"),
                                 levels = c("Lab", "Con", "Nonesuch")), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", check = TRUE)
  # the drawn plot gives the readability message when the colors clash
  tbl <- fixture_table()
  tbl$color[2] <- tbl$color[1]
  local_party_table(tbl)
  expect_message(
    expect_message(ggplot2::ggplot_build(p), class = "ggpolsci_readability"),
    class = "ggpolsci_unmatched")
  seen <- character()
  out <- withCallingHandlers(
    cite_party_colors(p),
    message = function(cnd) {
      seen <<- c(seen, class(cnd)[1])
      rlang::cnd_muffle(cnd)
    })
  expect_false(any(grepl("readability", seen)))
  expect_true(any(grepl("unmatched", seen)))
  expect_match(out, ": 2 parties;", fixed = TRUE)

  q <- ggplot2::ggplot(data.frame(party = c("Lab", "Lab", "Con"), seats = c(5, 3, 2)),
                       ggplot2::aes(seats = seats, fill = party)) +
    geom_parliament() + scale_fill_party(country = "GBR", check = FALSE)
  expect_message(ggplot2::ggplot_build(q), class = "ggpolsci_repeated_party")
  expect_no_message(cite_party_colors(q))
})

test_that("cite_party_colors counts parties listed in limits", {
  local_party_table()
  p <- suppressMessages(lab_plot("Lab") + scale_fill_party(
    country = "GBR", check = FALSE, limits = c("Lab", "Con", "LD")))
  expect_match(suppressMessages(cite_party_colors(p)), ": 3 parties;", fixed = TRUE)
})

test_that("a party scale that shows no party gives its own error", {
  local_party_table()
  p <- ggplot2::ggplot(data.frame(x = 1, y = 1), ggplot2::aes(x, y)) +
    ggplot2::geom_point() + scale_fill_party(country = "GBR", check = FALSE)
  expect_error(cite_party_colors(p),
               "cite_party_colors(): the plot's party scales show no party from the party table.",
               fixed = TRUE)
})

test_that("a shown party with no recorded source is counted in the sources", {
  tbl <- fixture_table()
  tbl$color_source[2] <- NA
  local_party_table(tbl)
  out <- cite_party_colors(lab_plot(c("Lab", "Con", "LD")))
  expect_match(out, "sources: manual (2), source not recorded (1);", fixed = TRUE)
  expect_equal(source_counts_text(c("wikidata", NA, NA)),
               "Wikidata (1), source not recorded (2)")
})

test_that("the cite string names the ParlGov authors Doering and Manow only", {
  local_party_table()
  out <- cite_party_colors(lab_plot(c("Lab", "Con", "LD")))
  expect_match(out, "D\u00f6ring and Manow 2024", fixed = TRUE)
  expect_false(grepl("Huber", out, fixed = TRUE))
})

test_that("cite_party_colors cites the parties of a margin scale", {
  local_party_table()
  d <- data.frame(x = 1:3, y = 1, winner = c("Lab", "Con", "LD"), margin = c(3, 7, 12))
  d$value <- party_margin(d$winner, d$margin)
  p <- ggplot2::ggplot(d, ggplot2::aes(x, y, fill = value)) + ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR", check = FALSE)
  txt <- cite_party_colors(p)
  expect_match(txt, "3 parties", fixed = TRUE)
})
