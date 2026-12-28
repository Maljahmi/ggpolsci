test_that("every row is complete and valid", {
  expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", party_table$color)))
  expect_false(anyNA(party_table$checked_on))
  expect_true(all(nzchar(party_table$source_url)))
  expect_equal(anyDuplicated(party_table$partyfacts_id), 0)
  expect_true(all(party_table$family %in% party_family_colors$family))
})
test_that("all 79 countries are present", {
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
  uk <- subset(elections_example, country == "GBR" & seats > 0)
  won <- table(districts_example$winner)
  expect_setequal(names(won), uk$party)
  expect_equal(as.vector(won[uk$party]), uk$seats)
})
test_that("districts_example makes a margin map with only the expected messages", {
  d <- districts_example
  d$result <- party_margin(d$winner, d$margin)
  p <- ggplot2::ggplot(d, ggplot2::aes(margin, winner_share, fill = result)) +
    ggplot2::geom_tile() +
    scale_fill_party_margin(country = "GBR")
  got <- list()
  ld <- withCallingHandlers(ggplot2::layer_data(p), message = function(m) {
    got[[length(got) + 1]] <<- m
    invokeRestart("muffleMessage")
  })
  expect_false(anyNA(ld$fill))
  classes <- vapply(got, function(m) {
    hit <- intersect(class(m), c("ggpolsci_unmatched", "ggpolsci_many_winners",
                                 "ggpolsci_readability"))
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

test_that("the documented facts about the imputed scores, GPEW and the journal rules hold", {
  # DUP, Sinn Fein, Alliance, Reform UK and the AfD carry their family's value:
  # the most common score of the party's family among the ParlGov-linked rows
  pt <- party_table
  linked <- pt[!is.na(pt$parlgov_id) & !is.na(pt$left_right), ]
  family_value <- function(f) {
    tb <- table(linked$left_right[linked$family == f])
    as.numeric(names(tb)[which.max(tb)])
  }
  five <- rbind(pt[pt$country == "GBR" & pt$name_short %in% c("DUP", "SF", "All", "Reform"), ],
                pt[pt$country == "DEU" & pt$name_short == "AfD", ])
  expect_equal(nrow(five), 5)
  expect_equal(five$left_right, unname(vapply(five$family, family_value, numeric(1))))
  # the UK "GP" row of elections_example is the Green Party of England and Wales
  gp <- elections_example[elections_example$country == "GBR" & elections_example$party == "GP", ]
  expect_equal(gp$seats, 4)
  expect_equal(pt$name_english[match(gp$partyfacts_id, pt$partyfacts_id)],
               "Green Party of England and Wales")
  # the table holds no width rules, as the documentation says
  expect_setequal(unique(journal_specs$rule), c("min_dpi", "file_types", "font", "color_note"))
})

test_that("elections_example has the documented columns and totals", {
  e <- elections_example
  expect_identical(names(e), c("country", "election_date", "party", "partyfacts_id", "votes",
                               "vote_share", "seats", "valid_votes", "seats_prev",
                               "votes_prev", "vote_share_prev", "basis_prev", "lumped",
                               "source_url", "license", "checked_on", "checked_by"))
  # ParlGov's shares of the previous election: percent, none for the Others
  # rows, and the UK keeps votes_prev missing (ParlGov has no counts)
  expect_true(all(e$vote_share_prev >= 0 & e$vote_share_prev <= 100, na.rm = TRUE))
  expect_true(all(is.na(e$vote_share_prev[e$lumped])))
  expect_true(all(is.na(e$votes_prev[e$country == "GBR"])))
  expect_equal(e$vote_share_prev[e$country == "GBR" & e$party == "Lab"], 32.16)
  expect_equal(e$vote_share_prev[e$country == "DEU" & e$party == "AfD"], 10.34)
  expect_type(e$lumped, "logical")
  valid <- c(GBR = 28809340L, DEU = 49649512L)
  for (cc in names(valid)) {
    d <- e[e$country == cc, ]
    expect_equal(sum(d$votes), valid[[cc]])
    expect_true(all(d$valid_votes == valid[[cc]]))
    # shares are recomputed from the votes
    expect_equal(d$vote_share, round(100 * d$votes / valid[[cc]], 1))
    # one Others row, and it is the only lumped row
    expect_identical(d$party[d$lumped], "Others")
    expect_true(all(d$votes[!d$lumped] >= 0.001 * valid[[cc]] | d$party[!d$lumped] == "Speaker"))
  }
  expect_equal(sum(e$seats[e$country == "GBR"]), 650)
  expect_equal(sum(e$seats[e$country == "DEU"]), 630)
  expect_equal(e$seats[e$lumped & e$country == "DEU"], 0)
  expect_setequal(e$basis_prev[e$country == "GBR"], "actual (2019 boundaries)")
  expect_setequal(e$basis_prev[e$country == "DEU"], "actual")
  # the 2021 Bundestag had 736 seats; the 2019 House of Commons 650
  de <- subset(e, country == "DEU")
  expect_equal(sum(de$seats_prev, na.rm = TRUE), 736)
  expect_true(is.na(de$seats_prev[de$party == "BSW"]))
  expect_true(all(is.na(e$votes_prev[e$country == "GBR"])))
  expect_equal(sum(subset(e, country == "GBR")$seats_prev, na.rm = TRUE), 650 - 0)
})
test_that("the lumped row is not a party", {
  e <- elections_example
  expect_false(any(e$party[!e$lumped] == "Others"))
  expect_true(all(is.na(e$partyfacts_id[e$lumped])))
  expect_true(all(e$party[!e$lumped] %in% c(party_table$name_short, "Independent", "Speaker",
                                             "TUV", "WPB", "SGP", "SDP", "BSW", "FW", "Tier",
                                             "Volt", "PARTEI", "dieBasis", "BD", "ODP")))
})
test_that("districts_votes has every candidate of the 650 seats", {
  d <- districts_votes
  expect_identical(names(d), c("ons_code", "constituency", "region", "nation", "party",
                               "votes", "share"))
  expect_equal(length(unique(d$ons_code)), 650)
  expect_equal(sum(d$votes), 28809340)
  expect_false(anyNA(d))
  # the first row of each seat is the winner
  first <- d[!duplicated(d$ons_code), ]
  w <- districts_example[match(first$ons_code, districts_example$ons_code), "winner"]
  expect_identical(first$party, w)
  expect_true(all(first$votes == tapply(d$votes, d$ons_code, max)[first$ons_code]))
  # shares add up to about 100 in every seat
  expect_true(all(abs(tapply(d$share, d$ons_code, sum) - 100) < 0.5))
  # the seats per party equal elections_example
  uk <- subset(elections_example, country == "GBR" & seats > 0)
  expect_equal(as.vector(table(first$party)[uk$party]), uk$seats)
  # the party codes are those of elections_example
  expect_true(all(subset(elections_example, country == "GBR" & !lumped)$party %in% d$party))
})
test_that("election_sources.csv names a source for every newer election", {
  f <- system.file("extdata", "election_sources.csv", package = "ggpolsci")
  skip_if(!nzchar(f), "election_sources.csv is not installed")
  s <- utils::read.csv(f, stringsAsFactors = FALSE)
  expect_named(s, c("country", "election_date", "source_name", "url", "licence", "attribution"))
  expect_false(anyNA(s$url))
  expect_true(all(nzchar(s$licence)))
  p <- parlgov_elections
  newer <- unique(paste(p$country, p$election_date)[p$source != "ParlGov 2024 Release"])
  expect_true(all(newer %in% paste(s$country, s$election_date)))
  # the body named on the rows is the body named in the table
  expect_true(all(unique(p$source[p$source != "ParlGov 2024 Release"]) %in%
                    c(s$source_name, "Rigsombudsmanden (Greenland and the Faroe Islands)")))
})

test_that("parlgov_elections is parliament-only, CC0 ParlGov data with lumped rows marked", {
  p <- parlgov_elections
  expect_identical(names(p), c("country", "election_date", "election_type", "party_id_parlgov",
                               "party_name_short", "party_name_english", "partyfacts_id",
                               "vote_share", "seats", "seats_total", "lumped", "source", "partyfacts_shared"))
  expect_true(all(p$election_type == "parliament"))
  expect_s3_class(p$election_date, "Date")
  # ParlGov's rows end in mid-2023; the newer elections, from official results, run to 2026
  pg <- p$source == "ParlGov 2024 Release"
  expect_true(max(p$election_date[pg]) < as.Date("2023-07-01"))
  expect_equal(max(p$election_date), as.Date("2026-11-07"))
  expect_false(anyNA(p$source))
  expect_equal(sum(!pg), 425L)
  expect_equal(length(unique(paste(p$country, p$election_date)[!pg])), 37L)
  expect_equal(length(unique(p$country[!pg])), 31L)
  expect_true(all(p$country %in% party_table$country))
  expect_false(anyDuplicated(paste(p$country, p$election_date, p$party_id_parlgov)[pg]) > 0)
  # newer rows with no ParlGov ID are told apart by Party Facts ID, then ParlGov ID, then name
  nk <- ifelse(!is.na(p$partyfacts_id), paste0("pf:", p$partyfacts_id),
               ifelse(!is.na(p$party_id_parlgov), paste0("pg:", p$party_id_parlgov),
                      paste0("nm:", p$party_name_short)))
  expect_false(anyDuplicated(paste(p$country, p$election_date, nk)[!pg]) > 0)
  # lumped rows are ParlGov's pseudo-parties, and they have no Party Facts ID
  expect_setequal(unique(p$party_name_short[p$lumped]), c("etc", "one-seat", "no-seat", "none", "ethnic", "etnice"))
  expect_true(all(is.na(p$partyfacts_id[p$lumped])))
  expect_false(any(p$party_name_short[!p$lumped] %in% c("etc", "one-seat", "no-seat", "none", "ethnic", "etnice")))
  # the Croatian minority seats are a bloc of seats, not a party
  expect_true(all(p$lumped[p$party_id_parlgov %in% 2192L]))
  # and so are the Romanian ones (ParlGov party 425, "etnice")
  expect_true(all(p$lumped[p$party_id_parlgov %in% 425L]))
  # two ParlGov parties with one Party Facts ID in an election are flagged
  expect_type(p$partyfacts_shared, "logical")
  expect_false(anyNA(p$partyfacts_shared))
  expect_true(all(is.na(p$partyfacts_id[!p$partyfacts_shared & p$lumped]) ))
  k <- paste(p$country, p$election_date, p$partyfacts_id)
  dup <- !is.na(p$partyfacts_id) & (duplicated(k) | duplicated(k, fromLast = TRUE))
  expect_identical(p$partyfacts_shared, dup)
  expect_true(any(p$partyfacts_shared[p$country == "GBR" & p$party_name_short == "Con" &
                                        format(p$election_date, "%Y") == "1950"]))
  expect_equal(sum(p$partyfacts_shared), 28)
  # the seats of an election add up to seats_total (lumped rows included)
  key <- paste(p$country, p$election_date)
  ok <- !tapply(is.na(p$seats), key, any)
  expect_equal(tapply(p$seats, key, sum)[ok], tapply(p$seats_total, key, function(v) v[1])[ok])
  # counting parties leaves the lumped rows out
  gbr19 <- subset(p, country == "GBR" & election_date == as.Date("2019-12-12") & !lumped)
  expect_equal(sum(gbr19$seats), 650)
  expect_true(all(gbr19$partyfacts_id[match(c("Lab", "Con"), gbr19$party_name_short)] %in% c(1516, 1567)))
  # Party Facts IDs agree with party_table where the party is there
  i <- match(p$party_id_parlgov, party_table$parlgov_id)
  i[is.na(p$party_id_parlgov)] <- NA
  # one newer row keeps ParlGov's party ID but has its own Party Facts ID, as Party Facts
  # treats it: The Centre (Die Mitte, 2023), the CVP after its merger with the BDP
  centre <- p$country == "CHE" & p$election_date == as.Date("2023-10-22") & p$party_id_parlgov %in% 531L
  expect_identical(p$partyfacts_id[centre], 9024L)
  i[centre] <- NA
  expect_identical(p$partyfacts_id[!is.na(i)], party_table$partyfacts_id[i[!is.na(i)]])
})
