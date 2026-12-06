alias_plot <- function(parties = "Lab") {
  d <- data.frame(party = factor(parties, levels = parties), v = 1)
  ggplot2::ggplot(d, ggplot2::aes(party, v, fill = party)) + ggplot2::geom_col() +
    scale_fill_party(country = "GBR", check = FALSE)
}

test_that("British aliases are the same function as the American one", {
  expect_identical(party_colours, party_colors)
  expect_identical(add_party_colours, add_party_colors)
  expect_identical(cite_party_colours, cite_party_colors)
  expect_identical(check_colourblind, check_colorblind)
  expect_identical(scale_colour_party, scale_color_party)
  expect_identical(scale_colour_family, scale_color_family)
  expect_identical(scale_colour_epgroup, scale_color_epgroup)
})

test_that("alias pairs give identical results", {
  local_party_table()
  expect_identical(party_colours(c("Lab", "Con"), country = "GBR"),
                   party_colors(c("Lab", "Con"), country = "GBR"))
  votes <- data.frame(party = c("Lab", "Con"), iso = "GBR")
  expect_identical(add_party_colours(votes, party, country = iso),
                   add_party_colors(votes, party, country = iso))
  p <- alias_plot(c("Lab", "Con", "LD"))
  expect_identical(cite_party_colours(p), cite_party_colors(p))
  withr::local_pdf(NULL)
  a <- check_colourblind(alias_plot())
  b <- check_colorblind(alias_plot())
  expect_identical(names(a$children), names(b$children))
})

test_that("party_lump takes same_colour and rejects a clash", {
  local_party_table()
  s <- c(10, 5, 0)
  p <- c("Lab", "Con", "LD")
  expect_identical(party_lump(p, s, min = 3, country = "GBR", same_colour = FALSE),
                   party_lump(p, s, min = 3, country = "GBR", same_color = FALSE))
  expect_identical(party_lump(p, s, min = 3, country = "GBR", same_colour = TRUE),
                   party_lump(p, s, min = 3, country = "GBR"))
  expect_identical(party_lump(p, s, country = "GBR", same_color = FALSE, same_colour = FALSE),
                   party_lump(p, s, country = "GBR", same_color = FALSE))
  expect_error(party_lump(p, s, country = "GBR", same_color = TRUE, same_colour = FALSE),
               "same_colour")
})

test_that("greyscale is accepted wherever grayscale is", {
  col <- c("#E4003B", "#0087DC")
  expect_identical(ggpolsci:::simulate_cvd(col, "greyscale"),
                   ggpolsci:::simulate_cvd(col, "grayscale"))
  expect_identical(ggpolsci:::color_distance(col[1], col[2], "greyscale"),
                   ggpolsci:::color_distance(col[1], col[2], "grayscale"))
  expect_identical(ggpolsci:::color_problems(col, vision = "greyscale"),
                   ggpolsci:::color_problems(col, vision = "grayscale"))
})
