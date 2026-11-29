test_that("every row is complete and valid", {
  expect_true(all(is_hex(party_table$color)))
  expect_false(anyNA(party_table$checked_on))
  expect_true(all(nzchar(party_table$source_url)))
  expect_equal(anyDuplicated(party_table$partyfacts_id), 0)
  expect_true(all(party_table$family %in% party_family_colors$family))
})
test_that("all 64 countries are present", {
  skip_if(isTRUE(attr(party_table, "draft")), "draft table")
  expect_setequal(unique(party_table$country), v1_countries())
})
test_that("no near-identical colors within a country unless noted", {
  pairs <- do.call(rbind, lapply(split(party_table, party_table$country), function(d) {
    if (nrow(d) < 2) return(NULL)
    ij <- utils::combn(nrow(d), 2)
    data.frame(a = d$partyfacts_id[ij[1, ]], b = d$partyfacts_id[ij[2, ]],
               dist = color_distance(d$color[ij[1, ]], d$color[ij[2, ]]),
               noted = grepl("intentional", paste(d$notes[ij[1, ]], d$notes[ij[2, ]]), ignore.case = TRUE))
  }))
  expect_equal(nrow(pairs[pairs$dist < 3 & !pairs$noted, ]), 0)
})
test_that("the CSV matches the R data", {
  csv <- utils::read.csv(system.file("extdata", "party_colors.csv", package = "ggpolsci"), encoding = "UTF-8")
  expect_equal(csv$partyfacts_id, party_table$partyfacts_id)
  expect_equal(csv$color, party_table$color)
})
test_that("the small tables are sane", {
  expect_equal(nrow(color_problems(stats::setNames(party_family_colors$color, party_family_colors$family))), 0)
  expect_setequal(ep_group_colors$group, c("EPP", "S&D", "PfE", "ECR", "Renew", "Greens/EFA", "The Left", "ESN", "NI"))
  expect_true(all(journal_specs$rule %in% c("single_width_in", "double_width_in", "min_dpi",
                                             "file_types", "font", "color_note")))
  seats <- tapply(elections_example$seats, elections_example$country, sum)
  expect_equal(as.vector(seats[c("DEU", "GBR")]), c(630, 650))
  expect_true(all(stats::na.omit(elections_example$partyfacts_id) %in% party_table$partyfacts_id))
})
test_that("matching keys are unique in the small tables", {
  # Family and EP matching take the first row on a repeated key, so a repeat
  # would silently hide a row.
  fam_keys <- fold_text(c(party_family_colors$family, party_family_colors$family_short))
  expect_equal(anyDuplicated(fam_keys), 0)
  # A row may repeat its own key (for example "Greens/EFA" and "Greens-EFA"
  # fold to the same text), and an NA alias cell is no alias; only a key shared
  # by two rows is a problem.
  ep_keys <- unlist(lapply(seq_len(nrow(ep_group_colors)), function(i) {
    al <- if (is.na(ep_group_colors$aliases[i])) character() else
      strsplit(ep_group_colors$aliases[i], " | ", fixed = TRUE)[[1]]
    k <- fold_text(c(ep_group_colors$group[i], ep_group_colors$name[i], al))
    unique(k[!is.na(k) & nzchar(k)])
  }))
  expect_equal(anyDuplicated(ep_keys), 0)
})
test_that("required fields are present and well formed", {
  expect_identical(party_table$name_short[is.na(party_table$source_url)], character())
  expect_identical(party_table$name_short[is.na(party_table$partyfacts_id)], character())
  hex <- "^#[0-9A-F]{6}$"
  expect_identical(party_table$name_short[!grepl(hex, party_table$color)], character())
  expect_identical(party_family_colors$family[!grepl(hex, party_family_colors$color)], character())
  expect_identical(ep_group_colors$group[!grepl(hex, ep_group_colors$color)], character())
  for (id in c("parlgov_id", "manifesto_id")) {
    x <- party_table[[id]][!is.na(party_table[[id]])]
    expect_identical(unique(x[duplicated(x)]), x[0])
  }
  expect_setequal(party_family_colors$family, party_families())
})
test_that("the whole CSV matches the R data", {
  csv <- utils::read.csv(system.file("extdata", "party_colors.csv", package = "ggpolsci"),
                         na.strings = "", encoding = "UTF-8")
  for (d in c("checked_on", "valid_from", "valid_to")) csv[[d]] <- as.Date(csv[[d]])
  expect_equal(csv, party_table, ignore_attr = TRUE)
})
test_that("close colors within a country are named in an intentional note", {
  # Pairs closer than 3 in normal vision need a note on one of the two rows
  # that names the other party as a whole word and says "intentional" (not
  # "not intentional"). Pairs between 3 and 10 are left to the review flags
  # and the plot-time messages.
  escape <- function(x) gsub("([.|(){}^$*+?]|\\[|\\]|\\\\)", "\\\\\\1", x)
  names_other <- function(note, short, english) {
    pat <- function(nm) paste0("(^|[^[:alnum:]])", escape(nm), "([^[:alnum:]]|$)")
    grepl(pat(short), note) | (!is.na(english) & grepl(pat(english), note))
  }
  intentional <- function(note) {
    grepl("intentional", note, ignore.case = TRUE) &
      !grepl("not intentional", note, ignore.case = TRUE)
  }
  bad <- character()
  for (d in split(party_table, party_table$country)) {
    if (nrow(d) < 2) next
    ij <- utils::combn(nrow(d), 2)
    a <- ij[1, ]
    b <- ij[2, ]
    close <- color_distance(d$color[a], d$color[b]) < 3
    note <- ifelse(is.na(d$notes), "", d$notes)
    meant <- mapply(function(i, j) {
      (names_other(note[i], d$name_short[j], d$name_english[j]) && intentional(note[i])) ||
        (names_other(note[j], d$name_short[i], d$name_english[i]) && intentional(note[j]))
    }, a, b)
    bad <- c(bad, paste(d$name_short[a], d$name_short[b])[close & !meant])
  }
  expect_identical(bad, character())
})
test_that("the shipped table passes the whole validator", {
  expect_identical(
    validate_party_table(party_table, draft = isTRUE(attr(party_table, "draft"))),
    character())
})
test_that("districts_example has one row per UK seat, in the documented columns", {
  d <- districts_example
  expect_equal(nrow(d), 650)
  expect_identical(names(d), c("country", "election_date", "nation", "region",
                               "constituency", "ons_code", "winner", "runner_up",
                               "winner_share", "runner_up_share", "margin",
                               "source_url", "license"))
  expect_equal(anyDuplicated(d$ons_code), 0)
  expect_s3_class(d$election_date, "Date")
  expect_true(all(d$margin >= 0))
  expect_false(anyNA(d[c("winner", "runner_up", "margin")]))
  expect_setequal(unique(d$nation), c("England", "Scotland", "Wales", "Northern Ireland"))
  expect_true(all(d$margin <= d$winner_share))
})
test_that("districts_example winners match the seats in elections_example", {
  uk <- subset(elections_example, country == "GBR")
  won <- table(districts_example$winner)
  expect_setequal(names(won), uk$party)
  expect_equal(as.vector(won[uk$party]), uk$seats)
})
test_that("districts_example makes a margin map with only the expected messages", {
  d <- districts_example
  d$result <- party_margin(d$winner, d$margin)
  p <- ggplot2::ggplot(d, ggplot2::aes(margin, winner_share, fill = result)) +
    ggplot2::geom_tile(show.legend = TRUE) +
    scale_fill_party_margin(country = "GBR")
  got <- list()
  ld <- withCallingHandlers(ggplot2::layer_data(p), message = function(m) {
    got[[length(got) + 1]] <<- m
    invokeRestart("muffleMessage")
  })
  expect_false(anyNA(ld$fill))
  classes <- vapply(got, function(m) {
    hit <- intersect(class(m), c("ggpolsci_unmatched", "ggpolsci_many_winners",
                                 "ggpolsci_readability", "ggpolsci_margin_legend_hint"))
    if (length(hit)) hit[1] else "other"
  }, character(1))
  expect_false("other" %in% classes)
  # the parties not in the table: the independents, the Speaker and the TUV
  unmatched <- conditionMessage(got[[match("ggpolsci_unmatched", classes)]])
  expect_match(unmatched, "3 parties not found: Independent, Speaker, TUV", fixed = TRUE)
  # 15 winning parties make a long legend
  expect_true("ggpolsci_many_winners" %in% classes)
})
test_that("districts_example keeps two decimals, so seats near a break keep their true bin", {
  d <- districts_example
  bin <- function(seat) as.character(party_margin(d$winner, d$margin))[d$constituency == seat]
  expect_true(endsWith(bin("Boston and Skegness"), "|under 5"))      # 4.968 points
  expect_true(endsWith(bin("Burton and Uttoxeter"), "|under 5"))     # 4.966
  expect_true(endsWith(bin("East Wiltshire"), "|5 to 10"))           # 9.993
  expect_true(endsWith(bin("Stafford"), "|5 to 10"))                 # 9.987
  for (v in c("margin", "winner_share", "runner_up_share")) {
    expect_equal(d[[v]], round(d[[v]], 2))
    expect_false(isTRUE(all.equal(d[[v]], round(d[[v]], 1))))
  }
})
