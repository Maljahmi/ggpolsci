# Wave 3a: extra colors, party_lump(), check_parties(), role and bg.

fill_of <- function(p) ggplot2::ggplot_build(p)@data[[1]]$fill

oklch_of <- function(hex) {
  farver::convert_colour(t(grDevices::col2rgb(hex)), "rgb", "oklch")[1, ]
}
hue_gap <- function(a, b) {
  d <- abs(oklch_of(a)[3] - oklch_of(b)[3]) %% 360
  min(d, 360 - d)
}

test_that("extra gives colors to values with no match, and they count as found", {
  local_party_table()
  expect_no_message(
    out <- party_colors(c("Lab", "My party", "zzz"), country = "GBR",
                        extra = c("My party" = "#336699", ZZZ = "red")),
    class = "ggpolsci_unmatched")
  expect_equal(unname(out), c("#E4003B", "#336699", "#FF0000"))
  expect_equal(names(out), c("Lab", "My party", "zzz"))
  # other values still give the message
  expect_message(party_colors(c("Lab", "Other"), country = "GBR",
                              extra = c("My party" = "#336699")),
                 class = "ggpolsci_unmatched")
  # names are cleaned like party names: case and punctuation
  expect_equal(unname(party_colors("MY PARTY.", extra = c("My Party" = "#336699"))),
               "#336699")
  # tint applies to user colors
  expect_equal(unname(party_colors("X", extra = c(X = "#000000"), tint = 1)), "#FFFFFF")
})

test_that("extra checks its input", {
  local_party_table()
  expect_error(party_colors("X", extra = c("X" = "notacolor")),
               class = "ggpolsci_error_extra_color")
  expect_error(party_colors("X", extra = c("X" = "1")),
               class = "ggpolsci_error_extra_color")
  expect_error(party_colors("X", extra = c("X" = NA_character_)),
               class = "ggpolsci_error_extra_color")
  expect_error(party_colors("X", extra = "#336699"), class = "ggpolsci_error_extra_names")
  expect_error(party_colors("X", extra = c(X = "red", x = "blue")),
               class = "ggpolsci_error_extra_names")
  expect_error(party_colors("Lab", country = "GBR", extra = c(Lab = "#000000")),
               class = "ggpolsci_error_extra_conflict")
  # a name of another country does not conflict when country limits the search
  expect_no_error(party_colors("X", country = "DEU", extra = c(X = "red", Lab = "blue")))
})

test_that("extra works in the party scales and the margin scale", {
  local_party_table()
  d <- data.frame(p = c("Lab", "Mine"), v = 1)
  extra <- c(Mine = "#336699")
  p <- ggplot2::ggplot(d, ggplot2::aes(p, v, fill = p)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", extra = extra, check = FALSE)
  expect_equal(fill_of(p), c("#E4003B", "#336699"))
  expect_no_message(ggplot2::ggplot_build(p), class = "ggpolsci_unmatched")
  q <- ggplot2::ggplot(d, ggplot2::aes(p, v, colour = p)) + ggplot2::geom_point() +
    scale_colour_party(country = "GBR", extra = extra, check = FALSE)
  expect_equal(ggplot2::ggplot_build(q)@data[[1]]$colour, c("#E4003B", "#336699"))
  expect_error(scale_fill_party(country = "GBR", extra = c(Lab = "red")),
               class = "ggpolsci_error_extra_conflict")
  expect_error(scale_fill_party(extra = c(Mine = "nope")),
               class = "ggpolsci_error_extra_color")
  # the readability check covers user colors
  twin <- c(Mine = "#E4003C")
  r <- ggplot2::ggplot(d, ggplot2::aes(p, v, fill = p)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", extra = twin)
  expect_message(ggplot2::ggplot_build(r), class = "ggpolsci_readability")
  # margin scale
  m <- data.frame(x = 1:2, y = 1, w = c("Lab", "Mine"), margin = c(3, 12))
  m$res <- party_margin(m$w, m$margin)
  mp <- ggplot2::ggplot(m, ggplot2::aes(x, y, fill = res)) + ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR", extra = extra, check = FALSE)
  expect_no_message(f <- fill_of(mp), class = "ggpolsci_unmatched")
  expect_false(anyNA(f))
  expect_equal(f[2], margin_ramp("#336699", 3, "grey60")[3])
})

test_that("cite_party_colors reports user-supplied colors", {
  local_party_table()
  d <- data.frame(p = c("Lab", "Con", "Mine"), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(p, v, fill = p)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", extra = c(Mine = "#336699"), check = FALSE)
  txt <- cite_party_colors(p)
  expect_match(txt, ": 2 parties; sources: manual (2); 1 user-supplied color; checked",
               fixed = TRUE)
  p2 <- ggplot2::ggplot(d, ggplot2::aes(p, v, fill = p)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", extra = c(Mine = "#336699", Con = "red")[1], check = FALSE)
  expect_match(cite_party_colors(p2), "2 parties", fixed = TRUE)
  only <- ggplot2::ggplot(data.frame(p = "Mine", v = 1), ggplot2::aes(p, v, fill = p)) +
    ggplot2::geom_col() + scale_fill_party(extra = c(Mine = "#336699"), check = FALSE)
  expect_match(cite_party_colors(only), ": 0 parties; 1 user-supplied color.", fixed = TRUE)
})

test_that("role darkens pale colors at the same hue, and leaves others alone", {
  snp <- party_colors("SNP", country = "GBR")
  expect_lt(contrast_ratio(snp), 4.5)
  txt <- party_colors("SNP", country = "GBR", role = "text")
  expect_gte(contrast_ratio(txt), 4.5)
  expect_lt(hue_gap(snp, txt), 2)
  line <- party_colors("SNP", country = "GBR", role = "line")
  expect_gte(contrast_ratio(line), 3)
  expect_lt(contrast_ratio(line), contrast_ratio(txt))
  expect_lt(hue_gap(snp, line), 2)
  # fill and passing colors are unchanged
  expect_equal(party_colors("SNP", country = "GBR", role = "fill"), snp)
  local_party_table()
  cdu <- party_colors("CDU", country = "DEU", role = "text")
  expect_equal(unname(cdu), "#000000")
  lab <- party_colors("Lab", country = "GBR")
  expect_equal(party_colors("Lab", country = "GBR", role = "line"), lab)
  # one hue for every party that gets darkened
  cols <- party_colors(c("LD", "FDP", "Ref"), country = c("GBR", "DEU", "GBR"))
  dark <- party_colors(c("LD", "FDP", "Ref"), country = c("GBR", "DEU", "GBR"),
                       role = "text")
  expect_true(all(contrast_ratio(dark) >= 4.5))
  for (i in 1:3) expect_lt(hue_gap(cols[[i]], dark[[i]]), 2)
  # a dark background lightens
  on_black <- party_colors("CDU", country = "DEU", role = "text", bg = "black")
  expect_gte(contrast_ratio(on_black, "#000000"), 4.5)
  # extra colors and the unmatched gray follow the role too
  g <- suppressMessages(party_colors("nothing", role = "text"))
  expect_gte(contrast_ratio(g), 4.5)
  e <- party_colors("X", extra = c(X = "#FFFF00"), role = "line")
  expect_gte(contrast_ratio(e), 3)
  expect_error(party_colors("Lab", role = "bold"), "`role`")
  expect_error(party_colors("Lab", role = "text", bg = "nonsense"), "`bg`")
})

test_that("scale_colour_party takes role and bg", {
  d <- data.frame(p = c("SNP", "Lab"), v = 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(p, v, colour = p)) + ggplot2::geom_point() +
    scale_colour_party(country = "GBR", role = "text", check = FALSE)
  cols <- ggplot2::ggplot_build(p)@data[[1]]$colour
  expect_true(all(contrast_ratio(cols) >= 4.5))
  expect_equal(cols, unname(party_colors(c("SNP", "Lab"), country = "GBR", role = "text")))
  plain <- ggplot2::ggplot(d, ggplot2::aes(p, v, colour = p)) + ggplot2::geom_point() +
    scale_colour_party(country = "GBR", check = FALSE)
  expect_equal(ggplot2::ggplot_build(plain)@data[[1]]$colour,
               unname(party_colors(c("SNP", "Lab"), country = "GBR")))
  expect_error(scale_colour_party(role = "x"), "`role`")
})

test_that("party_lump groups by seats, keeps input order and marks the rows", {
  local_party_table()
  x <- c("Lab", "Con", "LD", "Grn", "Con")
  s <- c(300, 100, 10, 0, 20)
  out <- party_lump(x, s, min = 50, country = "GBR")
  expect_s3_class(out, "factor")
  expect_equal(levels(out), c("Lab", "Con", "Other"))
  expect_equal(as.character(out), c("Lab", "Con", "Other", "Other", "Con"))
  expect_equal(attr(out, "lumped"), c(FALSE, FALSE, TRUE, TRUE, FALSE))
  # default min = 1 lumps only parties with no seats; no lumping, no level
  d <- party_lump(x, s, country = "GBR")
  expect_equal(levels(d), c("Lab", "Con", "LD", "Other"))
  expect_equal(levels(party_lump(c("Lab", "Con"), c(1, 2), country = "GBR")), c("Lab", "Con"))
  # label, NA, errors
  expect_equal(levels(party_lump(x, s, min = 50, other = "Rest", country = "GBR"))[3], "Rest")
  expect_true(is.na(party_lump(c("Lab", NA), c(5, 5), country = "GBR")[2]))
  expect_error(party_lump(x, s[1:2]), class = "ggpolsci_error_seats")
  expect_error(party_lump(x, c(1, NA, 1, 1, 1)), class = "ggpolsci_error_seats")
  expect_error(party_lump(x, s, other = "Lab", min = 50, country = "GBR"), "`other`")
})

test_that("party_lump lumps a party whose color equals that of a larger party", {
  tbl <- fixture_table()
  tbl$color[tbl$name_short == "LD"] <- tbl$color[tbl$name_short == "Con"]
  local_party_table(tbl)
  local_once_messages()
  x <- c("Con", "LD", "Lab")
  expect_message(out <- party_lump(x, c(100, 40, 5), country = "GBR"),
                 class = "ggpolsci_message_same_color")
  expect_equal(as.character(out), c("Con", "Other", "Lab"))
  expect_equal(attr(out, "lumped"), c(FALSE, TRUE, FALSE))
  # shown once per session
  expect_no_message(party_lump(x, c(100, 40, 5), country = "GBR"))
  # off: nothing is lumped for color
  expect_equal(as.character(party_lump(x, c(100, 40, 5), same_color = FALSE,
                                       country = "GBR")), x)
  # equal seats: both are kept
  expect_equal(as.character(party_lump(x, c(40, 40, 5), country = "GBR")), x)
  # a party under min goes to other whatever its color
  expect_equal(as.character(party_lump(x, c(100, 40, 5), min = 50, country = "GBR")),
               c("Con", "Other", "Other"))
})

test_that("check_parties reports the status of each value", {
  local_party_table()
  out <- check_parties(c("Lab", "Labor", "Con"), country = "GBR")
  expect_equal(names(out), c("value", "status", "partyfacts_id", "suggestion"))
  expect_equal(out$status, c("matched", "unmatched", "matched"))
  expect_equal(out$partyfacts_id, c(9001L, NA, 9002L))
  expect_equal(out$suggestion[2], "Labour")
  expect_true(is.na(out$suggestion[1]))
  # ambiguous: PS is in two countries; never an error
  amb <- check_parties(c("PS", "PS"), country = c(NA, "FRA"))
  expect_equal(amb$status, c("ambiguous", "matched"))
  expect_true(is.na(amb$partyfacts_id[1]))
  expect_match(amb$suggestion[1], "PS (FRA); PS (PRT)", fixed = TRUE)
  # NA and blank are unmatched; repeats repeat
  na <- check_parties(c(NA, "", "Lab", "Lab"), country = "GBR")
  expect_equal(na$status, c("unmatched", "unmatched", "matched", "matched"))
  # IDs
  ids <- check_parties(c(9001, 1), by = "partyfacts")
  expect_equal(ids$status, c("matched", "unmatched"))
  expect_no_message(check_parties(c("Zzz", "Lab"), country = "GBR"))
  expect_error(check_parties("Lab", country = "XXX"), "unknown country code|no parties")
})

test_that("check_parties finds aliases of predecessors in the real table", {
  out <- check_parties(c("UMP", "LR", "Forza Italia", "PDS"),
                       country = c("FRA", "FRA", "ITA", "DEU"))
  expect_equal(out$status[1:2], c("alias-of-predecessor", "matched"))
  expect_equal(out$suggestion[1], "LR")
  expect_equal(out$partyfacts_id[1], out$partyfacts_id[2])
  expect_equal(out$status[4], "alias-of-predecessor")
})
