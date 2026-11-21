test_that("distance and contrast match known values", {
  expect_equal(color_distance("#000000", "#FFFFFF"), 100, tolerance = 1e-3)
  expect_equal(color_distance("#E4003B", "#E4003B"), 0)
  expect_equal(color_distance("#E4003B", "#02A95B", "deutan"), 8.4, tolerance = 0.05)
  expect_equal(contrast_ratio("#000000"), 21)
  expect_equal(contrast_ratio("#777777"), 4.478, tolerance = 1e-3)
  expect_equal(contrast_ratio("#FDF38E"), 1.14, tolerance = 0.01)
})
test_that("color-blind simulation matches colorspace 2.1", {
  expect_equal(simulate_cvd(c("#FF0000", "#00A651", "#E4003B", "#0087DC", "#FAA61A", "#777777"), "deutan"),
               c("#A39000", "#978C57", "#8F8133", "#3C7BDA", "#D7C021", "#777777"))
  expect_equal(simulate_cvd("#00FF00", "protan"), "#FFE500")
  expect_equal(simulate_cvd(c("#0087DC", "#E4003B"), "tritan"), c("#009CA7", "#FB0023"))
  expect_equal(simulate_cvd(c("white", NA, "#FF000080"), "deutan"), c("#FFFFFF", NA, "#A3900080"))
})
test_that("tints mix with white", {
  expect_equal(tint_color("#000000", 0.5), "#808080")
  expect_equal(tint_color("#E4003B", c(0, 0.5, 1)), c("#E4003B", "#F2809D", "#FFFFFF"))
  expect_error(tint_color("#E4003B", 1.2), "between 0 and 1")
})
test_that("color_problems finds look-alikes and pale colors", {
  gbr <- c(Lab = "#E4003B", Con = "#0087DC", LD = "#FAA61A", Grn = "#02A95B", SNP = "#FDF38E", Ref = "#12B6CF")
  p <- color_problems(gbr)
  expect_equal(p$type, c("similar", "pale"))
  expect_equal(c(p$a[1], p$b[1], p$vision[1]), c("Lab", "Grn", "deutan"))
  expect_equal(p$a[2], "SNP")
  expect_equal(nrow(color_problems(gbr[c("Lab", "Con")])), 0)
  withr::local_options(ggpolsci.min_contrast = 1.1)
  expect_equal(color_problems(gbr)$type, "similar")
})
test_that("empty input gives empty output", {
  expect_identical(simulate_cvd(character(0), "deutan"), character(0))
  expect_identical(tint_color(character(0), 0.5), character(0))
})
test_that("color_problems skips NA colors", {
  p <- color_problems(c(a = "#FF0000", b = NA, c = "#00FF00"))
  expect_false(any(c(p$a, p$b) %in% "b"))
  expect_equal(nrow(color_problems(c(a = NA_character_, b = NA_character_))), 0)
  expect_equal(color_problems(c(x = "#E4003B", y = NA, z = "#0087DC")), color_problems(c(x = "#E4003B", z = "#0087DC")))
})

test_that("the color-check options must be one positive number", {
  cols <- c(a = "#E4003B", b = "#E3000F")
  for (nm in c("ggpolsci.min_distance", "ggpolsci.min_contrast", "ggpolsci.min_lightness")) {
    for (bad in list("15", c(1, 2), NA_real_, -1, 0, Inf)) {
      withr::with_options(structure(list(bad), names = nm),
                          expect_error(color_problems(cols), nm, fixed = TRUE))
    }
  }
  withr::local_options(ggpolsci.min_distance = 15)
  expect_equal(nrow(color_problems(cols)), 1L)
})
