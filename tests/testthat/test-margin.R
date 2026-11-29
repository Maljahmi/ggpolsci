test_that("party_margin() writes the bin into each value", {
  m <- party_margin(c("Lab", "Con", "Lab", NA), c(3, 12, 7.5, 2))
  expect_equal(as.character(m), c("Lab|under 5", "Con|10 or more", "Lab|5 to 10", NA))
  expect_equal(levels(m), c("Con|under 5", "Con|5 to 10", "Con|10 or more",
                            "Lab|under 5", "Lab|5 to 10", "Lab|10 or more"))
  expect_true(is.na(party_margin("Lab", NA)))
  expect_equal(as.character(party_margin("Lab", 5)), "Lab|5 to 10")   # closed on the left
  expect_equal(margin_bin_labels(c(2.5, 10)), c("under 2.5", "2.5 to 10", "10 or more"))
})
test_that("names with | split at the last one, and bad values point to party_margin()", {
  s <- split_margin_values(c("A|B|under 5", "C|10 or more"), "scale_fill_party_margin")
  expect_equal(s$party, c("A|B", "C"))
  expect_equal(s$bin_rank, c(1, 3))      # breaks {5, 10} imply the "5 to 10" bin
  expect_equal(attr(s, "bins"), c("under 5", "5 to 10", "10 or more"))
  expect_error(split_margin_values("Lab", "scale_fill_party_margin"), "party_margin")
})
test_that("all-NA margins give NA and no shares message", {
  expect_true(is.na(party_margin("Lab", NA)))
  expect_no_message(party_margin(c("A", "B"), c(NA, NA)), class = "ggpolsci_margin_shares")
})
test_that("shares give a message, and negative margins and bad breaks are errors", {
  expect_message(party_margin(c("A", "B"), c(0.03, 0.2)), class = "ggpolsci_margin_shares")
  expect_error(party_margin("A", -2), "0 or more")
  expect_error(party_margin("A", 3, breaks = c(10, 5)), "increasing")
  expect_error(party_margin(c("A", "B"), 3), "same length")
})
lab_l <- function(x) colors_to_lab(x)[, 1]
steps <- function(r) color_distance(r[-length(r)], r[-1])
test_that("a party with room lightens in equal steps to L* 80", {
  r <- margin_ramp("#DC241F", 3, "grey60")                    # GBR Lab
  expect_equal(r[3], "#DC241F")
  expect_lt(abs(lab_l(r[1]) - 80), 1)
  expect_true(all(steps(r) >= 10))
  expect_lt(abs(diff(steps(r))), 1)                           # equal steps
  expect_true(all(diff(lab_l(r)) < 0))                        # lighter = closer
})
test_that("light parties keep the party color and step darker", {
  ld <- margin_ramp("#FAA61A", 3, "grey60")                   # GBR LD: one step up, one down
  expect_equal(ld[2], "#FAA61A")
  snp <- margin_ramp("#FFF95D", 3, "grey60")                  # GBR SNP: no room to lighten
  expect_equal(snp[1], "#FFF95D")
  for (r in list(ld, snp)) {
    expect_true(all(steps(r) >= 10))
    expect_true(all(diff(lab_l(r)) < 0))
  }
  expect_lte(lab_l(ld[1]), 116 * (1.05 / 1.5 - 0.05)^(1 / 3) - 16 + 0.5)   # under the pale limit
})
test_that("black stays clear of a light unknown", {
  k <- margin_ramp("#000000", 3, "grey80")
  expect_gte(color_distance(k[1], "grey80"), 10)
  expect_true(all(steps(k) >= 10))
})
test_that("every table color gets steps the check accepts", {
  skip_on_cran()
  cols <- unique(stats::na.omit(party_table$color))
  for (n_bins in 2:4) {
    ramps <- lapply(cols, function(cl) margin_ramp(cl, n_bins, "grey60"))
    worst <- vapply(ramps, function(r) min(steps(r)), numeric(1))
    expect_gte(min(worst), 10)
    # no shade the ramp makes is pale (a party color can be pale itself)
    made_pale <- vapply(seq_along(cols), function(i) {
      r <- ramps[[i]]
      sum(contrast_ratio(r) < 1.5 & toupper(r) != toupper(cols[i]))
    }, numeric(1))
    expect_equal(sum(made_pale), 0)
  }
})
test_that("a raised min_contrast lowers the closest bin so it is not pale", {
  withr::local_options(ggpolsci.min_contrast = 1.8, rlib_message_verbosity = "verbose")
  r <- margin_ramp("#DC241F", 3, "grey60")                    # GBR Lab, rule 1
  expect_equal(r[3], "#DC241F")
  expect_gte(contrast_ratio(r[1]), 1.8)
  d <- data.frame(id = 1:3, f = party_margin(rep("Lab", 3), c(2, 7, 12)))
  expect_no_message(ggplot2::ggplot_build(ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) +
                                            ggplot2::geom_tile() +
                                            scale_fill_party_margin(country = "GBR")),
                    class = "ggpolsci_readability")
})
test_that("the color-blindness sentence needs a color-blind pair of two parties", {
  withr::local_options(rlib_message_verbosity = "verbose")
  v <- as.character(party_margin(c("Aa", "Bb"), c(2, 2)))
  s <- split_margin_values(v, "scale_fill_party_margin")
  msg <- tryCatch(inform_margin_problems(s, c("#DC241F", "#DC2420"), "scale_fill_party_margin"),
                  ggpolsci_readability = function(m) conditionMessage(m))
  expect_match(msg, "hard to tell apart")
  expect_no_match(msg, "color blindness")
})
test_that("the legend has one full row per party, keys drawn, name on the last key", {
  d <- data.frame(id = 1:4, w = c("Lab", "Lab", "Con", "LD"), m = c(2, 7, 12, 30))  # all 3 bins occur
  d$f <- party_margin(d$w, d$m)
  p <- ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) + ggplot2::geom_tile(show.legend = TRUE) +
    scale_fill_party_margin(country = "GBR", check = FALSE)
  gd <- ggplot2::get_guide_data(p, "fill")
  expect_equal(nrow(gd), 9)                                   # 3 parties x 3 bins
  expect_equal(gd$.label, c("", "", "Con", "", "", "LD", "", "", "Lab"))
  expect_doppelganger_skip("margin-tiles", p + ggplot2::theme_void())
})
test_that("a bin missing from the whole map keeps the shades of the full map", {
  fill_of <- function(d) ggplot2::layer_data(ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) +
    ggplot2::geom_tile() + scale_fill_party_margin(country = "GBR", check = FALSE))$fill
  full <- data.frame(id = 1:3, f = party_margin(rep("Lab", 3), c(2, 7, 12)))
  part <- data.frame(id = 1:2, f = party_margin(rep("Lab", 2), c(7, 12)))
  expect_equal(fill_of(part), fill_of(full)[2:3])
})
test_that("the targeted checks name pale bins, and many winners get a message", {
  d <- data.frame(id = 1:2, f = party_margin(c("SNP", "SNP"), c(1, 20)))
  expect_message(ggplot2::ggplot_build(ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) +
                                         ggplot2::geom_tile() + scale_fill_party_margin(country = "GBR")),
                 "pale", class = "ggpolsci_readability")
  many <- data.frame(id = 1:9, f = party_margin(paste0("Zq", 1:9), rep(3, 9)))   # match nothing
  expect_message(ggplot2::ggplot_build(ggplot2::ggplot(many, ggplot2::aes(id, 1, fill = f)) +
                                         ggplot2::geom_tile() + scale_fill_party_margin(check = FALSE)),
                 class = "ggpolsci_many_winners")
})

# Final fix wave
mplot <- function(d, ...) {
  ggplot2::ggplot(d, ggplot2::aes(id, 1, fill = f)) +
    ggplot2::geom_tile(show.legend = TRUE) + scale_fill_party_margin(...)
}
fill_scale <- function(p) ggplot2::ggplot_build(p)$plot$scales$get_scales("fill")
test_that("a factor keeps every bin, so a map in one end bin gets the shades of the full map", {
  full <- data.frame(id = 1:3, f = party_margin(rep("Lab", 3), c(2, 7, 12)))
  low <- data.frame(id = 1:2, f = party_margin(rep("Lab", 2), c(1, 2)))
  high <- data.frame(id = 1:2, f = party_margin(rep("Lab", 2), c(11, 20)))
  shades <- ggplot2::layer_data(mplot(full, country = "GBR", check = FALSE))$fill
  expect_equal(ggplot2::layer_data(mplot(low, country = "GBR", check = FALSE))$fill, rep(shades[1], 2))
  expect_equal(ggplot2::layer_data(mplot(high, country = "GBR", check = FALSE))$fill, rep(shades[3], 2))
  expect_equal(nrow(ggplot2::get_guide_data(mplot(low, country = "GBR", check = FALSE), "fill")), 3)
  four <- data.frame(id = 1:2, f = party_margin(rep("Lab", 2), c(1, 7), breaks = c(5, 10, 20)))
  expect_equal(nrow(ggplot2::get_guide_data(mplot(four, country = "GBR", check = FALSE), "fill")), 4)
})
test_that("the default title is short and on two lines, and the keys are packed", {
  full <- data.frame(id = 1:3, f = party_margin(rep("Lab", 3), c(2, 7, 12)))
  sc <- fill_scale(mplot(full, country = "GBR", check = FALSE))
  expect_equal(sc$name, "Winning margin\n(points)")
  th <- sc$guide$params$theme
  expect_equal(as.numeric(th$legend.key.spacing.x), 1)
  expect_equal(as.numeric(th$legend.text$margin)[4], 4)        # left margin of the labels
  expect_equal(fill_scale(mplot(full, "My title", country = "GBR", check = FALSE))$name, "My title")
})
test_that("a winner not in the table gets a gray ramp, and NA a flat shade named in the title", {
  d <- data.frame(id = 1:4, f = party_margin(c("Zq", "Zq", "Zq", NA), c(2, 7, 12, 3)))
  p <- mplot(d, check = FALSE)
  fills <- suppressMessages(ggplot2::layer_data(p))$fill
  gray <- margin_ramp("grey60", 3, "grey60")
  expect_equal(fills[1:3], gray)
  expect_gte(min(color_distance(fills[4], gray)), 10)          # NA is not one of the grays
  gd <- suppressMessages(ggplot2::get_guide_data(p, "fill"))
  # the NA key has no label, so the first key column stays as narrow as the rest
  expect_equal(gd$.label, c("", "", "Zq", ""))
  expect_equal(suppressMessages(fill_scale(p))$name,
               "Winning margin\n(points)\npale gray: no margin")
  # with no NA the title has no such line
  full <- data.frame(id = 1:3, f = party_margin(rep("Zq", 3), c(2, 7, 12)))
  expect_equal(suppressMessages(fill_scale(mplot(full, check = FALSE)))$name,
               "Winning margin\n(points)")
})
test_that("the NA shade stays visible on white for any unknown color", {
  d <- data.frame(id = 1:4, f = party_margin(c("Zq", "Zq", "Zq", NA), c(2, 7, 12, 3)))
  for (u in c("grey80", "black")) {
    p <- mplot(d, unknown = u, check = FALSE)
    fills <- suppressMessages(ggplot2::layer_data(p))$fill
    expect_gte(color_distance(fills[4], "#FFFFFF"), 3)
    expect_gte(min(color_distance(fills[4], fills[1:3])), 10)
    expect_match(suppressMessages(fill_scale(p))$name, "gray: no margin$")
  }
})
test_that("the first margin legend gives the show.legend hint, whatever check says", {
  withr::local_options(rlib_message_verbosity = "default")
  forget_shown_messages()
  withr::defer(forget_shown_messages())
  full <- data.frame(id = 1:3, f = party_margin(rep("Lab", 3), c(2, 7, 12)))
  expect_message(ggplot2::ggplot_build(mplot(full, country = "GBR", check = FALSE)),
                 "show.legend = TRUE", class = "ggpolsci_margin_legend_hint")
  expect_no_message(ggplot2::ggplot_build(mplot(full, country = "GBR", check = TRUE)),
                    class = "ggpolsci_margin_legend_hint")      # once per session
  forget_shown_messages()
  expect_no_message(ggplot2::ggplot_build(mplot(full, country = "GBR", guide = "none")),
                    class = "ggpolsci_margin_legend_hint")      # no legend, no hint
})
test_that("odd breaks round-trip, with no scientific notation", {
  for (br in list(c(5, 1e5), c(1e-4, 5), c(0.5, 2.25, 1e6))) {
    m <- party_margin(rep("A", 3), c(1e-5, 3, 2e6), breaks = br)
    s <- split_margin_values(m, "scale_fill_party_margin")
    expect_equal(attr(s, "bins"), margin_bin_labels(br))
  }
  expect_equal(margin_bin_labels(c(5, 1e5)), c("under 5", "5 to 100000", "100000 or more"))
  expect_equal(margin_bin_labels(c(1e-4, 5)), c("under 0.0001", "0.0001 to 5", "5 or more"))
})
test_that("no winner makes no empty-party levels, and a blank winner is NA", {
  expect_equal(levels(party_margin(character(), numeric())), character())
  expect_equal(levels(party_margin(NA, 3)), character())
  expect_true(is.na(party_margin("", 3)))
  expect_true(is.na(party_margin(" ", 3)))
  expect_equal(levels(party_margin(c("", "Lab"), c(3, 4))),
               c("Lab|under 5", "Lab|5 to 10", "Lab|10 or more"))
})
test_that("odd threshold options: min_contrast above 21 is an error, a tiny min_distance keeps the steps", {
  withr::local_options(ggpolsci.min_contrast = 25)
  expect_error(margin_ramp("#000000", 3, "grey60"), "21")
  withr::local_options(ggpolsci.min_contrast = 1.5, ggpolsci.min_distance = 0.001)
  expect_true(all(steps(margin_ramp("#DC241F", 3, "grey60")) >= 10))
})
