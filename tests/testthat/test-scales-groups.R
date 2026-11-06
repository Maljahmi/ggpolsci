fam <- data.frame(family = c("Social democracy", "Conservative"), family_short = c("soc", "con"),
                  color = c("#E3000F", "#0087DC"))
ep <- data.frame(group = c("EPP", "S&D"),
                 name = c("European People's Party", "Progressive Alliance of Socialists and Democrats"),
                 aliases = c(NA, "Socialists and Democrats"), color = c("#3399FF", "#FF0000"))
test_that("family and EP group scales match names, codes and aliases", {
  local_mocked_bindings(pf_table = function() fam, ep_table = function() ep)
  d <- data.frame(f = factor(c("soc", "Conservative"), levels = c("soc", "Conservative")),
                  g = factor(c("epp", "Socialists and Democrats"), levels = c("epp", "Socialists and Democrats")),
                  v = 1:2)
  pf <- ggplot2::ggplot(d, ggplot2::aes(f, v, fill = f)) + ggplot2::geom_col() + scale_fill_family()
  pe <- ggplot2::ggplot(d, ggplot2::aes(g, v, fill = g)) + ggplot2::geom_col() + scale_fill_epgroup()
  expect_equal(ggplot2::layer_data(pf)$fill, c("#E3000F", "#0087DC"))
  expect_equal(ggplot2::layer_data(pe)$fill, c("#3399FF", "#FF0000"))
  vdiffr::expect_doppelganger("family-scale", pf)
})

real_ep <- data.frame(
  group = c("EPP", "S&D", "PfE", "ECR", "Renew", "Greens/EFA", "The Left", "ESN", "NI"),
  name = c("Group of the European People's Party (Christian Democrats)",
           "Group of the Progressive Alliance of Socialists and Democrats in the European Parliament",
           "Patriots for Europe", "European Conservatives and Reformists Group",
           "Renew Europe Group", "Group of the Greens/European Free Alliance",
           "The Left group in the European Parliament - GUE/NGL",
           "Europe of Sovereign Nations", "Non-attached Members"),
  aliases = c("European People's Party | EPP Group", "Socialists and Democrats | S&D Group",
              "Patriots for Europe Group | Patriots", "ECR Group | European Conservatives and Reformists",
              "Renew Europe | RE", "Greens-EFA | Greens/European Free Alliance",
              "GUE/NGL | The Left in the European Parliament",
              "ESN Group | Europe of Sovereign Nations Group",
              "Non-Inscrits | Non-attached | Non-attached Members"),
  color = c("#0155A0", "#FF0000", "#003366", "#1866A5", "#0099FF", "#008200",
            "#E42527", "#212F3C", "#666666"))

test_that("not-found messages use the right nouns and closing sentences", {
  local_mocked_bindings(pf_table = function() fam, ep_table = function() ep)
  d <- data.frame(x = c("soc", "Socialist", "Green"), v = 1:3)
  p <- ggplot2::ggplot(d, ggplot2::aes(x, v, fill = x)) + ggplot2::geom_col() +
    scale_fill_family()
  expect_message(ggplot2::ggplot_build(p), class = "ggpolsci_unmatched",
                 regexp = "scale_fill_family(): 2 families not found: Green, Socialist. Use ParlGov family names or codes, for example \"Social democracy\" or \"soc\".",
                 fixed = TRUE)
  d$x <- c("epp", "Foo", "s&d")
  p <- ggplot2::ggplot(d, ggplot2::aes(x, v, fill = x)) + ggplot2::geom_col() +
    scale_fill_epgroup()
  expect_message(ggplot2::ggplot_build(p), class = "ggpolsci_unmatched",
                 regexp = "scale_fill_epgroup(): 1 group not found: Foo. Use group names or abbreviations, for example \"EPP\" or \"S&D\".",
                 fixed = TRUE)
})

test_that("a group scale gives one message per build and ignores NA aliases", {
  local_mocked_bindings(pf_table = function() fam, ep_table = function() ep)
  d <- data.frame(x = c("epp", "Foo"), v = 1:2)
  p <- ggplot2::ggplot(d, ggplot2::aes(x, v, fill = x, colour = x)) +
    ggplot2::geom_col() + scale_fill_epgroup(aesthetics = c("colour", "fill"))
  n <- 0
  withCallingHandlers(ggplot2::ggplot_build(p),
                      ggpolsci_unmatched = function(m) { n <<- n + 1; rlang::cnd_muffle(m) })
  expect_equal(n, 1)
  # the NA alias of EPP is no alias: "NA" does not match it
  expect_equal(group_colors(c("na", "EPP"), "epgroup"), c(NA, "#3399FF"))
})

test_that("the readability message appears on an EP plot with the real colors", {
  local_mocked_bindings(ep_table = function() real_ep)
  d <- data.frame(g = factor(real_ep$group, levels = real_ep$group), v = 1:9)
  p <- ggplot2::ggplot(d, ggplot2::aes(g, v, fill = g)) + ggplot2::geom_col() +
    scale_fill_epgroup()
  expect_message(ggplot2::ggplot_build(p), class = "ggpolsci_readability")
  p0 <- ggplot2::ggplot(d, ggplot2::aes(g, v, fill = g)) + ggplot2::geom_col() +
    scale_fill_epgroup(check = FALSE)
  expect_no_message(ggplot2::ggplot_build(p0))
})

test_that("group scales refuse na.value, palette and arguments they do not have", {
  expect_error(scale_fill_family(na.value = "red"), "scale_fill_family(): use `unknown`", fixed = TRUE)
  expect_error(scale_fill_epgroup(palette = identity),
               "scale_fill_epgroup(): the colors come from the EP group table", fixed = TRUE)
  expect_error(scale_fill_family(palette = identity),
               "the colors come from the family table", fixed = TRUE)
  for (a in c("country", "by", "order", "tint")) {
    args <- stats::setNames(list("x"), a)
    expect_error(do.call(scale_fill_family, args),
                 paste0("scale_fill_family(): this scale has no `", a, "` argument."), fixed = TRUE)
  }
  expect_error(scale_color_epgroup(country = "GBR"),
               "scale_color_epgroup(): this scale has no `country` argument.", fixed = TRUE)
})
