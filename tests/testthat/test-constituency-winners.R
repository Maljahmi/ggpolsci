# constituency_winners: GBR 2019 (notional), CAN 2019 and 2021

cw_part <- function(country, date) {
  d <- constituency_winners
  d[d$country == country & d$election_date == as.Date(date), ]
}
cw_seats <- function(d) {
  tab <- table(d$winner)
  stats::setNames(as.integer(tab), names(tab))
}
cw_same <- function(got, want) identical(got[sort(names(got))], want[sort(names(want))])

test_that("constituency_winners has the documented shape", {
  d <- constituency_winners
  expect_equal(names(d), c("country", "election_date", "id", "name", "region", "winner",
                           "winner_share", "runner_up", "runner_up_share", "margin",
                           "source_url", "license"))
  expect_s3_class(d$election_date, "Date")
  expect_type(d$id, "character")
  expect_false(anyNA(d))
  expect_equal(nrow(d), 1326L)
  expect_equal(nrow(cw_part("GBR", "2019-12-12")), 650L)
  expect_equal(nrow(cw_part("CAN", "2019-10-21")), 338L)
  expect_equal(nrow(cw_part("CAN", "2021-09-20")), 338L)
  expect_equal(anyDuplicated(paste(d$country, d$election_date, d$id)), 0L)
  expect_true(all(d$margin >= 0))
  expect_equal(d$margin, round(d$winner_share - d$runner_up_share, 2))
})

test_that("the UK ids are the ONS codes of districts_example", {
  g <- cw_part("GBR", "2019-12-12")
  expect_setequal(g$id, districts_example$ons_code)
  expect_equal(unique(g$license), "Open Parliament Licence v3.0")
})

test_that("Canada has the same 338 ridings in 2019 and 2021", {
  a <- cw_part("CAN", "2019-10-21")
  b <- cw_part("CAN", "2021-09-20")
  expect_setequal(a$id, b$id)
  expect_equal(unique(a$license), "Open Government Licence - Canada")
})

test_that("the seat totals are the official ones", {
  expect_true(cw_same(cw_seats(cw_part("CAN", "2019-10-21")),
                      c(LP = 157L, CPC = 121L, BQ = 32L, NDP = 24L, GPC = 3L, Ind = 1L)))
  expect_true(cw_same(cw_seats(cw_part("CAN", "2021-09-20")),
                      c(LP = 160L, CPC = 119L, BQ = 32L, NDP = 25L, GPC = 2L)))
  # the totals on electionresults.parliament.uk/general-elections/5
  expect_true(cw_same(cw_seats(cw_part("GBR", "2019-12-12")),
                      c(Con = 372L, Lab = 200L, SNP = 48L, LD = 8L, DUP = 8L, SF = 7L,
                        Plaid = 2L, SDLP = 2L, GP = 1L, All = 1L, Speaker = 1L)))
})

# "Independent", "Ind", "Speaker" and the 2024 winner TUV are not found in party_table
cw_no_party <- c("Independent", "Ind", "Speaker", "TUV")

test_that("seat_flow() runs on the UK 2019 notional result to 2024", {
  before <- cw_part("GBR", "2019-12-12")
  now <- districts_example
  now$id <- now$ons_code
  expect_no_message(x <- seat_flow(now, before, id, winner, country = "GBR"))
  expect_equal(attr(x, "n_new"), 0L)
  expect_equal(attr(x, "n_abolished"), 0L)
  expect_equal(sum(x$seats), 650L)
  expect_false(any(c("New seat", "Abolished") %in% c(x$from, x$to)))
  codes <- setdiff(unique(c(x$from, x$to)), cw_no_party)
  local_once_messages()
  expect_no_message(party_colors(codes, country = "GBR"))
})

test_that("seat_flow() runs on Canada 2019 to 2021", {
  expect_no_message(x <- seat_flow(cw_part("CAN", "2021-09-20"), cw_part("CAN", "2019-10-21"),
                                   id, winner, country = "CAN"))
  expect_equal(attr(x, "n_new"), 0L)
  expect_equal(attr(x, "n_abolished"), 0L)
  expect_equal(sum(x$seats), 338L)
  expect_false(any(c("New seat", "Abolished") %in% c(x$from, x$to)))
  codes <- setdiff(unique(c(x$from, x$to)), cw_no_party)
  local_once_messages()
  expect_no_message(party_colors(codes, country = "CAN"))
})
