lv <- c("Lab", "Con", "LD", "Grn", "SNP")
gbr <- data.frame(party = factor(lv, levels = lv), v = c(34, 24, 12, 7, 3))
bars <- function(d, ...) {
  ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) + ggplot2::geom_col() + scale_fill_party(...)
}
test_that("the scale maps parties to their colors", {
  local_party_table()
  ld <- ggplot2::layer_data(bars(gbr, country = "GBR", check = FALSE))
  expect_equal(ld$fill[order(ld$x)], c("#E4003B", "#0087DC", "#FAA61A", "#02A95B", "#FDF38E"))
  expect_s3_class(scale_colour_party(), "ScaleDiscrete")
  expect_doppelganger_skip("party-scale-bars", bars(gbr, country = "GBR", check = FALSE))
})
test_that("NA and unknown values get the unknown color; unused levels are skipped", {
  local_party_table()
  d <- data.frame(party = factor(c("Lab", "Foo", NA), levels = c("Lab", "Foo", "Zzz")), v = 1:3)
  msgs <- testthat::capture_messages(ld <- ggplot2::layer_data(bars(d, country = "GBR", check = FALSE)))
  expect_length(msgs, 1)
  expect_match(msgs, "1 party not found: Foo", fixed = TRUE)
  expect_equal(sort(ld$fill), sort(c("#E4003B", "grey60", "grey60")))
})
test_that("order = 'left_right' sorts the legend", {
  local_party_table()
  b <- ggplot2::ggplot_build(bars(gbr, country = "GBR", order = "left_right", check = FALSE))
  expect_equal(b@plot@scales$get_scales("fill")$get_limits(), c("Grn", "Lab", "SNP", "LD", "Con"))
})
test_that("readability problems give one message per plot", {
  local_party_table()
  p <- bars(gbr, country = "GBR") + ggplot2::geom_point(shape = 21)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(p))
  expect_length(msgs, 1)
  expect_match(msgs, "Lab and Grn look alike with deuteranopia", fixed = TRUE)
  expect_match(msgs, "SNP is pale", fixed = TRUE)
  expect_length(testthat::capture_messages(ggplot2::ggplot_build(p)), 1)  # again on the next build
  quiet <- bars(gbr, country = "GBR", check = FALSE)
  expect_no_message(ggplot2::ggplot_build(quiet))
})
test_that("long problem lists are capped and thresholds follow options", {
  tbl <- fixture_table()[rep(1, 12), ]
  tbl$partyfacts_id <- 9101:9112
  tbl$name_short <- tbl$name_english <- tbl$name_native <- paste0("P", 1:12)
  tbl$aliases <- NA
  local_party_table(tbl)
  d <- data.frame(party = factor(paste0("P", 1:12), levels = paste0("P", 1:12)), v = 1)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(bars(d)))
  expect_length(msgs, 1)
  expect_match(msgs, "and 64 more; run check_colorblind() for the list", fixed = TRUE)
  local_party_table()
  withr::local_options(ggpolsci.min_distance = 5, ggpolsci.min_contrast = 1.1)
  p <- bars(gbr, country = "GBR")
  expect_no_message(ggplot2::ggplot_build(p))
})
test_that("the aliases and the fill scale use the right aesthetics", {
  local_party_table()
  expect_identical(scale_colour_party, scale_color_party)
  expect_equal(scale_color_party()$aesthetics, "colour")
  expect_equal(scale_fill_party()$aesthetics, "fill")
})
test_that("tint mixes party colors with white but not the unknown color", {
  local_party_table()
  d <- data.frame(party = c("Lab", "Foo"), v = 1:2)
  ld <- suppressMessages(ggplot2::layer_data(bars(d, country = "GBR", tint = 0.5, check = FALSE)))
  expect_equal(ld$fill, c("#F2809D", "grey60"))
})
test_that("bad arguments fail when the scale is made", {
  local_party_table()
  expect_error(scale_fill_party(by = "oops"), "scale_fill_party(): `by`", fixed = TRUE)
  expect_error(scale_fill_party(order = "oops"), "scale_fill_party(): `order`", fixed = TRUE)
  expect_error(scale_fill_party(tint = 2), "scale_fill_party(): `tint`", fixed = TRUE)
  expect_error(scale_fill_party(tint = c(0, 1)), "one number", fixed = TRUE)
  expect_error(scale_fill_party(check = "yes"), "`check`", fixed = TRUE)
  expect_error(scale_fill_party(unknown = 1), "`unknown`", fixed = TRUE)
  expect_error(scale_color_party(country = "XX"), "scale_color_party(): unknown country code", fixed = TRUE)
  expect_error(scale_fill_party(country = "ZZZ"), "no parties for country code ZZZ", fixed = TRUE)
})
test_that("an ambiguous name names the scale when the plot is drawn", {
  tbl <- fixture_table()[c(1, 1), ]
  tbl$partyfacts_id <- 9101:9102
  tbl$name_short <- "Same"
  local_party_table(tbl)
  d <- data.frame(party = "Same", v = 1)
  p <- bars(d, check = FALSE)
  expect_error(ggplot2::ggplot_build(p), "scale_fill_party(): \"Same\" matches 2 parties", fixed = TRUE)
})
test_that("a limits argument beats order = 'left_right'", {
  local_party_table()
  p <- bars(gbr, country = "GBR", order = "left_right", limits = c("Con", "Lab"), check = FALSE)
  b <- suppressMessages(ggplot2::ggplot_build(p))
  expect_equal(b@plot@scales$get_scales("fill")$get_limits(), c("Con", "Lab"))
})
test_that("ID input needs by, and the not-found message hints at it", {
  local_party_table()
  d <- data.frame(party = c("9001", "9002"), v = 1:2)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(bars(d, check = FALSE)))
  expect_length(msgs, 1)
  expect_match(msgs, "by = \"partyfacts\"", fixed = TRUE)
})
test_that("twenty or more parties still give one capped message", {
  tbl <- fixture_table()[rep(1, 25), ]
  tbl$partyfacts_id <- 9101:9125
  tbl$name_short <- tbl$name_english <- tbl$name_native <- paste0("P", 1:25)
  tbl$aliases <- NA
  local_party_table(tbl)
  d <- data.frame(party = factor(paste0("P", 1:25), levels = paste0("P", 1:25)), v = 1)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(bars(d)))
  expect_length(msgs, 1)
  expect_match(msgs, "and 298 more; run check_colorblind() for the list", fixed = TRUE)
  expect_equal(lengths(regmatches(msgs, gregexpr("look alike", msgs))), 2L)
})

# ---- readability message ----
test_that("a pair that is close in normal vision is named for normal vision", {
  p <- color_problems(c(Lab = "#E4003B", SPD = "#E3000F"))
  expect_equal(p$vision, "normal")
  expect_lt(p$value, 10)
  gbr_pair <- c(Lab = "#E4003B", Grn = "#02A95B")
  expect_equal(color_problems(gbr_pair)$vision, "deutan")
  local_party_table()
  d <- data.frame(party = factor(c("Lab", "SPD")), v = 1:2)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(bars(d)))
  expect_length(msgs, 1)
  expect_match(msgs, "Lab and SPD look alike (distance", fixed = TRUE)
  expect_no_match(msgs, "deuteranopia")
})
test_that("NA keeps its legend key under order = 'left_right'", {
  local_party_table()
  d <- data.frame(party = c("Lab", "Con", NA), v = 1:3)
  b <- ggplot2::ggplot_build(bars(d, country = "GBR", order = "left_right", check = FALSE))
  expect_equal(b@plot@scales$get_scales("fill")$get_limits(), c("Lab", "Con", NA))
})
test_that("na.translate = FALSE leaves NA unfilled but keeps unknown for unmatched limits", {
  local_party_table()
  d <- data.frame(party = factor(c("Lab", "Foo", NA), levels = c("Lab", "Foo")), v = 1:3)
  ld <- suppressMessages(ggplot2::layer_data(bars(d, country = "GBR", check = FALSE, na.translate = FALSE)))
  expect_equal(ld$fill[order(ld$x)], c("#E4003B", "grey60", NA))
})
test_that("a first unnamed argument is the legend title", {
  local_party_table()
  sc <- scale_fill_party("Party", country = "GBR")
  expect_equal(sc$name, "Party")
  expect_error(scale_fill_party("A", name = "B"), "scale_fill_party(): give the legend title once", fixed = TRUE)
})
test_that("aesthetics in ... colors both aesthetics with one scale and one message", {
  local_party_table()
  p <- ggplot2::ggplot(gbr, ggplot2::aes(party, v, fill = party, colour = party)) +
    ggplot2::geom_col() +
    scale_fill_party(country = "GBR", aesthetics = c("colour", "fill"))
  msgs <- testthat::capture_messages(ld <- ggplot2::layer_data(p))
  expect_length(msgs, 1)
  expect_match(msgs, "scale_fill_party(): some colors", fixed = TRUE)
  expect_equal(ld$colour, ld$fill)
})
test_that("the color scale colors a plot", {
  local_party_table()
  p <- ggplot2::ggplot(gbr, ggplot2::aes(party, v, colour = party)) + ggplot2::geom_point() +
    scale_colour_party(country = "GBR", check = FALSE)
  ld <- ggplot2::layer_data(p)
  expect_equal(ld$colour[order(ld$x)], c("#E4003B", "#0087DC", "#FAA61A", "#02A95B", "#FDF38E"))
})
test_that("ggplot2's own errors name the function the user called", {
  local_party_table()
  cnd <- tryCatch(scale_fill_party(breaks = c("a", "b"), labels = "a"), error = function(e) e)
  expect_s3_class(cnd, "error")
  expect_equal(rlang::call_name(cnd$call), "scale_fill_party")
})
test_that("na.value, palette and a bad unknown color stop early", {
  expect_error(scale_fill_party(na.value = "red"), "scale_fill_party(): use `unknown` instead of `na.value`", fixed = TRUE)
  expect_error(scale_fill_party(palette = identity), "scale_fill_party(): the colors come from the party table", fixed = TRUE)
  expect_error(scale_fill_party(unknown = "gray6O"), "`unknown` must be one color", fixed = TRUE)
})
test_that("a rebuilt plot and a direct map() call do not change the messages", {
  local_party_table()
  d <- data.frame(party = factor(c("Lab", "Foo")), v = 1:2)
  p <- bars(d, country = "GBR", check = FALSE)
  b <- suppressMessages(ggplot2::ggplot_build(p))
  expect_length(testthat::capture_messages(ggplot2::ggplot_build(b$plot)), 1)
  sc <- p$scales$get_scales("fill")
  expect_silent(sc$map(c("Lab", "Foo")))
  expect_length(testthat::capture_messages(ggplot2::ggplot_build(p)), 1)
  empty <- scale_fill_party(country = "GBR")
  expect_silent(empty$map("Lab"))
})
test_that("wide characters do not wrap the message", {
  wide <- vapply(1:8, function(i) intToUtf8(c(0x65e5, 0x672c, 0x515a, 0x5e2d + i)), "")
  tbl <- fixture_table()[rep(1, 8), ]
  tbl$partyfacts_id <- 9201:9208
  tbl$name_short <- tbl$name_english <- tbl$name_native <- wide
  tbl$aliases <- NA
  local_party_table(tbl)
  d <- data.frame(party = factor(wide, levels = wide), v = 1)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(bars(d)))
  expect_length(msgs, 1)
  expect_length(readLines(textConnection(msgs)), 1)
  d2 <- data.frame(party = factor(c(wide, "zz")), v = 1)
  msgs2 <- testthat::capture_messages(ggplot2::ggplot_build(bars(d2, check = FALSE)))
  expect_length(readLines(textConnection(msgs2)), 1)
})
test_that("the unknown color is compared when the plot shows it, and never called pale", {
  tbl <- fixture_table()[1, ]
  tbl$name_short <- tbl$name_english <- tbl$name_native <- "Ind"
  tbl$aliases <- NA
  tbl$color <- "#A0A0A0"
  local_party_table(tbl)
  shown <- data.frame(party = c("Ind", NA, "Foo"), v = 1:3)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(bars(shown)))
  expect_length(msgs, 2)  # not found, then readability
  expect_match(msgs[2], "Ind and the unknown color look alike (distance 2.", fixed = TRUE)
  only_na <- data.frame(party = c("Ind", NA), v = 1:2)
  expect_match(testthat::capture_messages(ggplot2::ggplot_build(bars(only_na))),
               "the unknown color look alike", fixed = TRUE)
  none <- data.frame(party = "Ind", v = 1)
  expect_no_message(ggplot2::ggplot_build(bars(none)))
  expect_no_message(ggplot2::ggplot_build(bars(only_na, unknown = "white")))
})
test_that("the 'and N more' ending points to check_colorblind()", {
  tbl <- fixture_table()[rep(1, 8), ]
  tbl$partyfacts_id <- 9301:9308
  tbl$name_short <- tbl$name_english <- tbl$name_native <- paste0("P", 1:8)
  tbl$aliases <- NA
  tbl$color <- c(rep("#B00020", 6), "#FFFFF0", "#F0FFFF")
  local_party_table(tbl)
  d <- data.frame(party = factor(paste0("P", 1:8), levels = paste0("P", 1:8)), v = 1)
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(bars(d)))
  expect_length(msgs, 1)
  expect_match(msgs, "and [0-9]+ more; run check_colorblind[(][)] for the list")
})
test_that("displayed numbers round down", {
  v <- data.frame(type = "similar", a = "A", b = "B", vision = "normal", value = 9.96)
  expect_match(describe_problem(v), "distance 9.9)", fixed = TRUE)
  p <- data.frame(type = "pale", a = "A", b = NA, vision = NA, value = 1.4996)
  expect_match(describe_problem(p), "contrast 1.49)", fixed = TRUE)
})
test_that("the not-found ending can be replaced, and the ID hint is for parties only", {
  expect_message(inform_unmatched("x", "f", hint = "Use family names."), "Use family names.", fixed = TRUE)
  sc <- lookup_scale("fill", lookup = function(v) rep(NA_character_, length(v)),
                     unknown = "grey60", check = FALSE, fn_name = "scale_fill_family",
                     kind = "family", hint = "Use family names.")
  d <- data.frame(g = factor("123"), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(g, v, fill = g)) + ggplot2::geom_col() + sc
  msgs <- testthat::capture_messages(ggplot2::ggplot_build(p))
  expect_match(msgs, "scale_fill_family(): 1 party not found: 123. Use family names.", fixed = TRUE)
  expect_no_match(msgs, "partyfacts")
})

test_that("add_party_colors() reads a vector per row, and a list as a set", {
  local_party_table()
  three <- data.frame(p = c("Lab", "Con", "SPD"))
  two <- data.frame(p = c("Lab", "SPD"))
  set <- list(c("DEU", "GBR"))
  a <- add_party_colors(three, p, country = set)$party_color
  expect_equal(a, party_colors(c("Lab", "Con", "SPD"), country = set) |> unname())
  expect_error(add_party_colors(three, p, country = c("DEU", "GBR")),
               class = "ggpolsci_error_country_length")
  b <- add_party_colors(two, p, country = set)$party_color
  expect_equal(b, party_colors(c("Lab", "SPD"), country = set) |> unname())
  expect_false(any(b == "#999999"))
  # one code per row, written out: the same as a column
  expect_equal(add_party_colors(two, p, country = c("GBR", "DEU"))$party_color, b)
  two$iso <- c("GBR", "DEU")
  expect_equal(add_party_colors(two, p, country = iso)$party_color,
               party_colors(c("Lab", "SPD"), country = c("GBR", "DEU")) |> unname())
})

test_that("add_party_colors() reads .data$col and .data[[\"col\"]] per row", {
  local_party_table()
  two <- data.frame(p = c("Lab", "SPD"), iso = c("GBR", "DEU"))
  want <- party_colors(c("Lab", "SPD"), country = c("GBR", "DEU")) |> unname()
  expect_equal(add_party_colors(two, p, country = .data$iso)$party_color, want)
  expect_equal(add_party_colors(two, p, country = .data[["iso"]])$party_color, want)
})
