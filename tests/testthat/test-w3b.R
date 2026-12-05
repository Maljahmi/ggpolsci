# Wave 3b: election_indices(), party_change(), volatility(), swing(),
# allocate_seats().

uk <- elections_example[elections_example$country == "GBR", ]
de <- elections_example[elections_example$country == "DEU", ]

# Hand computation from the raw table (no package code), 2026-12-04: shares of
# valid votes, Taagepera bounds treat "Others" as one party (lower) or drop
# its squared term (upper); Golosov, Gallagher and LH treat it as one party.
# Values to 7 significant digits.
test_that("election_indices matches hand computation for UK 2024 and DE 2025 (bounds)", {
  r <- election_indices(uk, party, votes, seats, valid_votes, others = "bounds")
  expect_equal(nrow(r), 1L)
  expect_equal(r$enp_votes_lower, 4.750366, tolerance = 1e-6)
  expect_equal(r$enp_votes_upper, 4.751632, tolerance = 1e-6)
  expect_equal(r$enp_seats_lower, 2.235426, tolerance = 1e-6)
  expect_equal(r$enp_seats_upper, 2.235426, tolerance = 1e-6)
  expect_equal(r$golosov, 4.100044, tolerance = 1e-6)
  expect_equal(r$gallagher, 23.65788, tolerance = 1e-6)
  expect_equal(r$lh, 30.12021, tolerance = 1e-6)
  expect_equal(r$largest_party, "Lab")
  expect_equal(r$largest_seat_bonus, 29.53088, tolerance = 1e-6)
  expect_equal(r$advantage_ratio, 1.87629, tolerance = 1e-6)

  d <- election_indices(de, party, votes, seats, valid_votes, others = "bounds")
  expect_equal(d$enp_votes_lower, 6.640792, tolerance = 1e-6)
  expect_equal(d$enp_votes_upper, 6.64111, tolerance = 1e-6)
  expect_equal(d$enp_seats_lower, 5.110871, tolerance = 1e-6)
  expect_equal(d$golosov, 6.56585, tolerance = 1e-6)
  expect_equal(d$gallagher, 6.495128, tolerance = 1e-6)
  expect_equal(d$lh, 13.72855, tolerance = 1e-6)
  expect_equal(d$largest_party, "CDU")
  expect_equal(d$largest_seat_bonus, 3.480922, tolerance = 1e-6)
  expect_equal(d$advantage_ratio, 1.154359, tolerance = 1e-6)
  expect_named(attr(d, "formulas"), c("enp", "golosov", "gallagher", "lh",
                                      "largest_seat_bonus", "advantage_ratio",
                                      "enp_bounds"))
})

test_that("others = 'drop' computes on the rest and says so once", {
  local_once_messages()
  expect_message(r <- election_indices(uk, party, votes, seats, others = "drop"),
                 class = "ggpolsci_message_lumped_dropped")
  expect_equal(r$enp_votes, 4.680726, tolerance = 1e-6)
  expect_equal(r$enp_seats, 2.235426, tolerance = 1e-6)
  expect_equal(r$golosov, 4.026813, tolerance = 1e-6)
  expect_equal(r$gallagher, 23.55331, tolerance = 1e-6)
  expect_equal(r$lh, 29.85295, tolerance = 1e-6)
  expect_equal(r$largest_seat_bonus, 29.27659, tolerance = 1e-6)
  expect_equal(r$advantage_ratio, 1.862238, tolerance = 1e-6)
  expect_no_message(election_indices(uk, party, votes, seats, others = "drop"))
  d <- suppressMessages(election_indices(de, party, votes, seats, others = "drop"))
  expect_equal(d$enp_votes, 6.605455, tolerance = 1e-6)
  expect_equal(d$gallagher, 6.454616, tolerance = 1e-6)
  expect_equal(d$lh, 13.49602, tolerance = 1e-6)
  expect_equal(d$golosov, 6.51051, tolerance = 1e-6)
})

test_that("a lumped row is an error by default, by column, name or party_lump()", {
  expect_error(election_indices(uk, party, votes, seats),
               class = "ggpolsci_error_lumped_party")
  # no lumped column: the name is enough
  nolump <- uk[, setdiff(names(uk), "lumped")]
  expect_error(election_indices(nolump, party, votes, seats),
               class = "ggpolsci_error_lumped_party")
  # the lumped column wins over the name
  expect_no_error(election_indices(transform(nolump, party = ifelse(party == "Others", "Misc", party),
                                             lumped = FALSE), party, votes, seats))
  # a factor from party_lump() counts
  small <- uk[!uk$lumped, ]
  small$grouped <- party_lump(small$party, small$seats, min = 10, country = "GBR")
  expect_error(election_indices(small, grouped, votes, seats),
               class = "ggpolsci_error_lumped_party")
  # same data without lumping is fine
  expect_no_error(election_indices(small, party, votes, seats))
})

test_that("election_indices handles groups, valid_votes and bad input", {
  both <- election_indices(elections_example, party, votes, seats, valid_votes,
                           others = "bounds", by = c(country, election_date))
  expect_equal(both$country, c("GBR", "DEU"))
  expect_equal(both$enp_votes_lower, c(4.750366, 6.640792), tolerance = 1e-6)
  str_by <- election_indices(elections_example, party, votes, seats, valid_votes,
                             others = "bounds", by = "country")
  expect_equal(str_by$gallagher, both$gallagher)
  expect_equal(attr(both, "shares_of"), "valid_votes")
  # exact hand values: two parties, 60/40 votes, 70/30 seats
  d <- data.frame(p = c("A", "B"), v = c(60, 40), s = c(7, 3))
  r <- election_indices(d, p, v, s)
  expect_equal(r$enp_votes, 1 / (0.36 + 0.16))
  expect_equal(r$enp_seats, 1 / (0.49 + 0.09))
  expect_equal(r$gallagher, 10)
  expect_equal(r$lh, 10)
  expect_equal(r$largest_seat_bonus, 10)
  expect_equal(r$advantage_ratio, 0.7 / 0.6)
  expect_equal(r$golosov, 0.6 / (0.6 + 0.36 - 0.36) + 0.4 / (0.4 + 0.36 - 0.16))
  # valid_votes bigger than the listed votes: the rest is a lumped row (an
  # error by default); shares are of valid votes
  expect_error(election_indices(transform(d, vv = 200), p, v, s, vv),
               class = "ggpolsci_error_lumped_party")
  r2 <- election_indices(transform(d, vv = 200), p, v, s, vv, others = "bounds")
  expect_equal(r2$enp_votes_lower, 1 / (0.3^2 + 0.2^2 + 0.5^2))
  expect_equal(r2$enp_votes_upper, 1 / (0.3^2 + 0.2^2))
  expect_error(election_indices(transform(d, vv = 50), p, v, s, vv),
               class = "ggpolsci_error_valid_votes")
  expect_error(election_indices(transform(d, v = c(60, NA)), p, v, s),
               class = "ggpolsci_error_votes")
  expect_error(election_indices(d, p, v, s, others = "x"), "others")
  expect_error(election_indices(d, p, v, s, by = nope), "not found")
  expect_error(election_indices(list(), p, v, s), "data frame")
})

# ---- party_change ----------------------------------------------------------

now <- data.frame(party = c("A", "B", "C", "Others"), partyfacts_id = c(1L, 2L, 3L, NA),
                  seats = c(50, 30, 20, 0), votes = c(400, 350, 250, 0))
before <- data.frame(party = c("A", "Bee", "D"), partyfacts_id = c(1L, 2L, 4L),
                     seats = c(45, 25, 30), votes = c(450, 300, 250))

test_that("party_change matches by Party Facts ID, flags the rest, and computes volatility", {
  ch <- party_change(now, before, party, seats, votes)
  expect_equal(ch$party, c("A", "B", "C", "D", "Others"))
  expect_equal(ch$match, c("both", "both", "new", "gone", "lumped"))
  expect_equal(ch$party_before, c("A", "Bee", NA, "D", NA))
  expect_equal(ch$seats_change, c(5, 5, NA, NA, NA))
  expect_equal(ch$share_now, c(40, 35, 25, NA, 0))
  expect_equal(ch$share_before, c(45, 30, NA, 25, NA))
  expect_equal(ch$share_change, c(-5, 5, NA, NA, NA))
  expect_equal(ch$rank_now, c(1, 2, 3, NA, NA))
  expect_equal(ch$rank_before, c(1, 3, NA, 2, NA))
  expect_equal(ch$rank_change, c(0, 1, NA, NA, NA))
  expect_equal(ch$basis, rep("as given", 5))
  v <- volatility(ch)
  # type B = 0.5 * (5 + 5) = 5; type A = 0.5 * (25 + 25) = 25
  expect_equal(v$type_b, 5)
  expect_equal(v$type_a, 25)
  expect_equal(v$total, 30)
  expect_equal(c(v$n_new, v$n_gone, v$n_lumped), c(1, 1, 1))
  expect_identical(attr(ch, "volatility"), v)
  expect_true("volatility" %in% names(attr(ch, "formulas")))
  expect_error(volatility(now), class = "ggpolsci_error_not_party_change")
})

test_that("party_change never matches names fuzzily", {
  b2 <- before
  b2$partyfacts_id <- NA_integer_
  n2 <- now
  n2$partyfacts_id <- NA_integer_
  ch <- party_change(n2, b2, party, seats, votes)
  # exact text only: A matches, B/Bee do not
  expect_equal(ch$match[ch$party == "A"], "both")
  expect_equal(ch$matched_on[ch$party == "A"], "party")
  expect_equal(ch$match[ch$party == "B"], "new")
  expect_equal(ch$match[ch$party == "Bee"], "gone")
  # case matters
  b3 <- before
  b3$party[1] <- "a"
  b3$partyfacts_id <- NA_integer_
  expect_equal(party_change(n2, b3, party, seats, votes)$match[1:2], c("new", "new"))
  # by = "party" ignores IDs
  ch2 <- party_change(now, before, party, seats, votes, by = "party")
  expect_equal(ch2$match[ch2$party == "B"], "new")
  expect_equal(ch2$matched_on[ch2$party == "A"], "party")
})

test_that("party_change checks its input", {
  dup <- rbind(now, now[1, ])
  expect_error(party_change(dup, before, party, seats, votes),
               class = "ggpolsci_error_duplicate_party")
  expect_error(party_change(now[, -2], before, party, seats, votes), "partyfacts_id")
  expect_error(party_change(transform(now, votes = c(1, NA, 2, 3)), before, party, seats, votes),
               class = "ggpolsci_error_votes")
  expect_error(party_change(now, before, party, seats, votes, by = "x"), "by")
})

test_that("party_change on DE 2025 uses basis_prev and gives hand-checked values", {
  prev <- data.frame(party = de$party, partyfacts_id = de$partyfacts_id,
                     seats = de$seats_prev, votes = de$votes_prev)
  prev <- prev[!is.na(prev$votes), ]
  ch <- party_change(de, prev, party, seats, votes)
  expect_equal(unique(ch$basis), "actual")
  cdu <- ch[ch$party == "CDU", ]
  expect_equal(cdu$seats_change, 12)
  expect_equal(cdu$share_now, 100 * 11196374 / 49649512)
  expect_equal(sort(ch$party[ch$match == "new"]), c("BD", "BSW"))
  v <- volatility(ch)
  expect_equal(v$total, v$type_a + v$type_b)
  expect_equal(v$type_a, 0.5 * 100 * (2472947 + 76372) / 49649512)
})

test_that("swing follows Butler and Steed", {
  ch <- party_change(now, before, party, seats, votes)
  b <- swing(ch, "A", "B")
  expect_equal(names(b)[1:2], c("party_a", "party_b"))
  expect_equal(b$swing, ((40 - 45) - (35 - 30)) / 2)
  expect_equal(b$type, "butler")
  expect_match(attr(b, "formula"), "a_now - a_before")
  expect_equal(b$formula, attr(b, "formula"))
  s <- swing(ch, "A", "B", type = "steed")
  expect_equal(s$swing, 100 * 40 / 75 - 100 * 45 / 75)
  # swing towards a is the opposite sign of swing towards b
  expect_equal(swing(ch, "B", "A")$swing, -b$swing)
  expect_error(swing(ch, "A", "C"), class = "ggpolsci_error_swing_party")
  expect_error(swing(ch, "A", "zzz"), class = "ggpolsci_error_swing_party")
  expect_error(swing(ch, "A", "A"), "different")
  expect_error(swing(ch, "A", "B", type = "x"), "type")
  expect_error(swing(now, "A", "B"), "party_change")
})

# ---- allocate_seats --------------------------------------------------------

test_that("allocate_seats gives the DE 2025 counterfactual", {
  v <- stats::setNames(de$votes, de$party)
  vv <- de$valid_votes[1]
  sl <- allocate_seats(v, 630, "sainte_lague", threshold = 5, exempt = "SSW", valid_votes = vv)
  got <- stats::setNames(sl$seats, sl$party)
  expect_equal(got[c("CDU", "AfD", "SPD", "B90/Gr", "Linke", "CSU", "SSW")],
               c(CDU = 164, AfD = 152, SPD = 120, "B90/Gr" = 85, Linke = 64, CSU = 44, SSW = 1))
  expect_equal(sum(sl$seats), 630)
  expect_equal(sum(sl$seats > 0), 7L)
  expect_false(sl$passed[sl$party == "BSW"])
  expect_true(sl$exempt[sl$party == "SSW"])
  expect_match(attr(sl, "note"), "upper apportionment only")
  dh <- allocate_seats(v, 630, "dhondt", threshold = 5, exempt = "SSW", valid_votes = vv)
  expect_equal(dh$seats[dh$party == "CDU"], 165)
  expect_equal(dh$seats[dh$party == "CSU"], 43)
  expect_equal(sum(dh$seats), 630)
  # without SSW exempt it gets nothing, and the others have the seats
  no <- allocate_seats(v, 630, "sainte_lague", threshold = 5, valid_votes = vv)
  expect_equal(no$seats[no$party == "SSW"], 0)
  expect_equal(sum(no$seats), 630)
})

test_that("allocate_seats methods match hand computations", {
  v <- c(A = 100000, B = 80000, C = 30000, D = 20000)
  expect_equal(allocate_seats(v, 8, "dhondt")$seats, c(4, 3, 1, 0))
  expect_equal(allocate_seats(v, 8, "sainte_lague")$seats, c(3, 3, 1, 1))
  # modified Sainte-Lague: A's 4th (100000/7) ties D's 1st (20000/1.4)
  expect_error(allocate_seats(v, 8, "modified_sainte_lague"),
               class = "ggpolsci_error_seat_tie")
  expect_equal(allocate_seats(v, 8, "modified_sainte_lague", ties = "votes")$seats,
               c(4, 3, 1, 0))
  expect_equal(allocate_seats(v, 7, "modified_sainte_lague")$seats, c(3, 3, 1, 0))
  # largest remainder: 100 votes, 7 seats: Hare quota 14.29, Droop quota 13
  w <- c(A = 51, B = 33, C = 16)
  expect_equal(allocate_seats(w, 7, "hare")$seats, c(4, 2, 1))
  expect_equal(allocate_seats(w, 7, "droop")$seats, c(4, 2, 1))
  # Hare, 10 seats: quota 10, remainders 1, 3, 6 give the last seat to C
  expect_equal(allocate_seats(w, 10, "hare")$seats, c(5, 3, 2))
  # a remainder tie
  expect_error(allocate_seats(c(A = 30, B = 55, C = 15), 8, "hare"),
               class = "ggpolsci_error_seat_tie")
  expect_equal(allocate_seats(c(A = 30, B = 55, C = 15), 8, "hare", ties = "votes")$seats, c(2, 5, 1))
  expect_error(allocate_seats(c(A = 30, B = 30), 3, "dhondt", ties = "votes"),
               class = "ggpolsci_error_seat_tie")
})

test_that("allocate_seats threshold, exemptions and input checks", {
  v <- c(A = 50, B = 30, C = 15, D = 5)
  r <- allocate_seats(v, 10, "dhondt", threshold = 10)
  expect_equal(r$passed, c(TRUE, TRUE, TRUE, FALSE))
  expect_equal(r$seats[4], 0)
  # exactly the threshold passes
  expect_true(allocate_seats(v, 10, "dhondt", threshold = 5)$passed[4])
  expect_true(allocate_seats(v, 10, "dhondt", threshold = 10, exempt = "D")$passed[4])
  expect_equal(r$vote_share, c(50, 30, 15, 5))
  expect_error(allocate_seats(v, 10, exempt = "Z"), "exempt")
  expect_error(allocate_seats(unname(v), 10), "name")
  expect_error(allocate_seats(c(A = 1, A = 2), 10), "name")
  expect_error(allocate_seats(c(A = -1, B = 2), 10), class = "ggpolsci_error_votes")
  expect_error(allocate_seats(v, 0), "seats")
  expect_error(allocate_seats(v, 2.5), "seats")
  expect_error(allocate_seats(v, 10, threshold = 120), "threshold")
  expect_error(allocate_seats(v, 10, threshold = 60), "no party")
  expect_error(allocate_seats(v, 10, valid_votes = 10), "valid_votes")
  expect_error(allocate_seats(v, 10, method = "x"), "method")
})
