# parlgov_cabinets, cabinet_timeline() and its autoplot()

layer_classes_cb <- function(p) vapply(p$layers, function(l) class(l$geom)[1], "")

test_that("parlgov_cabinets has the documented columns and the 37 countries", {
  d <- parlgov_cabinets
  expect_named(d, c("country", "cabinet_id", "cabinet_name", "start_date", "end_date",
                    "last_in_release", "caretaker", "prime_minister", "party_id_parlgov",
                    "partyfacts_id", "party_name_short", "seats"))
  expect_setequal(unique(d$country), unique(parlgov_elections$country))
  expect_s3_class(d$start_date, "Date")
  expect_type(d$caretaker, "logical")
  expect_type(d$prime_minister, "logical")
  expect_true(all(d$end_date > d$start_date))
})

test_that("each cabinet ends when the next one starts, but for six gaps, and the last ends in 2024", {
  gap <- c(1199L, 1241L, 1254L, 1474L, 1554L, 1578L)
  d <- parlgov_cabinets
  cab <- unique(d[, c("country", "cabinet_id", "start_date", "end_date", "last_in_release")])
  cab <- cab[order(cab$country, cab$start_date), ]
  for (cc in unique(cab$country)) {
    x <- cab[cab$country == cc, ]
    n <- nrow(x)
    before_gap <- x$cabinet_id[-n] %in% gap
    expect_equal(x$end_date[-n][!before_gap], x$start_date[-1][!before_gap])
    expect_true(all(x$end_date[-n][before_gap] < x$start_date[-1][before_gap]))
    expect_equal(x$end_date[n], as.Date("2024-08-12"))
    expect_equal(x$last_in_release, c(rep(FALSE, n - 1), TRUE))
  }
  expect_equal(sum(cab$last_in_release), length(unique(d$country)))
  expect_equal(unique(d$end_date[d$cabinet_name == "Hitler"]), as.Date("1945-04-30"))
})

test_that("known cabinets are right", {
  s <- parlgov_cabinets[parlgov_cabinets$country == "DEU" & parlgov_cabinets$cabinet_name == "Scholz", ]
  expect_equal(nrow(s), 3L)
  expect_setequal(s$party_name_short, c("SPD", "B90/Gru", "FDP"))
  expect_equal(s$seats[s$party_name_short == "SPD"], 206L)
  expect_equal(s$party_name_short[s$prime_minister], "SPD")
  expect_equal(s$start_date[1], as.Date("2021-12-08"))
  expect_equal(s$partyfacts_id[s$party_name_short == "SPD"], 383L)
  # at most one prime minister's party in a cabinet
  d <- parlgov_cabinets
  expect_true(all(tapply(d$prime_minister, paste(d$country, d$cabinet_id), sum) <= 1))
})

test_that("cabinet_timeline() keeps the cabinets in office in the window, PM party first", {
  x <- cabinet_timeline(country = "DEU", from = 1990, to = 2024)
  expect_s3_class(x, c("ggpolsci_cabinets", "data.frame"))
  expect_equal(attr(x, "country"), "DEU")
  # Kohl III ended in 1991 and took office before the window
  expect_true("Kohl III" %in% x$cabinet_name)
  expect_false("Kohl II" %in% x$cabinet_name)
  expect_equal(x$cabinet_name[1], "Kohl III")
  expect_true(all(x$end_date > as.Date("1990-01-01") & x$start_date <= as.Date("2024-12-31")))
  one <- x[x$cabinet_name == "Merkel III", ]
  expect_equal(one$party_name_short[1], "CDU+CSU")
  expect_true(one$prime_minister[1])
  expect_equal(one$seats, c(311L, 193L))
  expect_output(print(x), "Cabinets: DEU")
  expect_gt(nrow(cabinet_timeline(country = "NLD")), nrow(cabinet_timeline(country = "NLD", from = 2000)))
})

test_that("cabinet_timeline() checks its arguments", {
  bad <- function(...) expect_error(cabinet_timeline(...), class = "ggpolsci_error_cabinets_args")
  bad(country = "XXX")
  bad(country = c("DEU", "NLD"))
  bad()
  bad("nope", country = "DEU")
  bad(parlgov_cabinets[, c("country", "cabinet_id")], country = "DEU")
  bad(country = "DEU", from = "1990")
  bad(country = "DEU", from = 2000, to = 1990)
  e <- tryCatch(cabinet_timeline(country = "DEU", from = 2050), error = identity)
  expect_s3_class(e, "ggpolsci_error_cabinets_args")
  expect_match(conditionMessage(e), "1900-05-27|1919-02-13", perl = TRUE)
  expect_match(conditionMessage(e), "2024-08-12", fixed = TRUE)
})

test_that("autoplot() draws one block per cabinet party and names the parties", {
  x <- cabinet_timeline(country = "DEU", from = 1990, to = 2024)
  p <- ggplot2::autoplot(x)
  expect_s3_class(p, "ggplot")
  expect_no_error(ggplot2::ggplot_build(p))
  expect_true(all(c("GeomRect", "GeomText") %in% layer_classes_cb(p)))
  b <- ggplot2::layer_data(p, 1)
  expect_equal(nrow(b), nrow(x))
  # the parts of a cabinet fill the band from 0 to 1
  expect_equal(min(b$ymin), 0)
  expect_equal(max(b$ymax), 1)
  # the window cuts the first cabinet at 1990
  expect_equal(min(b$xmin), as.numeric(as.Date("1990-01-01")))
  txt <- ggplot2::layer_data(p, 2)
  expect_true(all(txt$label %in% x$party_name_short))
  # the partners too, not only the party of the prime minister
  expect_true(any(!txt$label %in% x$party_name_short[x$prime_minister]))
  expect_gt(nrow(txt), 3L)
  # no labels when asked, and the data ends in mid-2024 in the caption
  q <- ggplot2::autoplot(x, labels = FALSE)
  expect_false("GeomText" %in% layer_classes_cb(q))
  expect_match(ggplot2::get_labs(p)$caption, "mid-2024", fixed = TRUE)
  expect_s3_class(ggplot2::autoplot(x, theme = ggplot2::theme_minimal()), "ggplot")
})

test_that("party colors and caretaker cabinets", {
  x <- cabinet_timeline(country = "DEU", from = 1990, to = 2024)
  p <- ggplot2::autoplot(x)
  b <- ggplot2::layer_data(p, 1)
  # SPD red, FDP yellow, the CDU+CSU as black
  expect_true(all(c("#E3000F", "#FFED00", "#000000") %in% toupper(b$fill)))
  # the caretaker cabinet (Merkel IV) is lighter
  expect_true(any(b$alpha < 1) && any(b$alpha == 1))
  expect_equal(sum(b$alpha < 1), sum(x$caretaker))
  # a country with no caretaker cabinet in the window has no caretaker key
  y <- ggplot2::autoplot(cabinet_timeline(country = "DEU", from = 1990, to = 1997))
  expect_true(all(ggplot2::layer_data(y, 1)$alpha == 1))
})

test_that("autoplot() checks its arguments", {
  x <- cabinet_timeline(country = "DEU", from = 1990)
  expect_error(ggplot2::autoplot(x, labels = "yes"), class = "ggpolsci_error_autoplot_args")
  expect_error(ggplot2::autoplot(x, theme = "dark"))
  expect_error(ggplot2::autoplot(x[, c("country", "cabinet_id")]),
               class = "ggpolsci_error_autoplot_args")
})

test_that("snapshots of Germany 1990-2024 and the Netherlands 2000-2024", {
  expect_doppelganger_skip("cabinets DEU 1990-2024",
                           ggplot2::autoplot(cabinet_timeline(country = "DEU", from = 1990, to = 2024)))
  expect_doppelganger_skip("cabinets NLD 2000-2024",
                           ggplot2::autoplot(cabinet_timeline(country = "NLD", from = 2000, to = 2024)))
})

test_that("parties outside the table are gray, with no 'not found' message", {
  x <- cabinet_timeline(country = "BEL", from = 1990)
  p <- ggplot2::autoplot(x)
  expect_no_message(print(p))
  expect_no_message(ggplot2::ggplot_build(p))
})
