# Builds `chamber_thresholds`: the vote thresholds of the US House and Senate,
# with the clause of the Constitution or the Senate rule behind each. Run from
# the package root:   Rscript data-raw/chamber_thresholds.R
# Writes data-raw/chamber_thresholds.csv and data/chamber_thresholds.rda.
# Stops, and writes nothing, if a check fails. Rules as of 2026-12-04.

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))
as_of <- as.Date("2026-12-04")
size <- c(House = 435L, Senate = 100L)
s <- function(x) paste0("U.S. Constitution, ", x)

rows <- list(
  list("Senate", "Majority of the full Senate", 1 / 2, "all senators",
       s("Art. I, s. 5, cl. 1 (a majority is a quorum); Art. I, s. 3, cl. 4 (the Vice President's tie-breaking vote)"),
       "51 is more than half of 100. With a 50-50 split the Vice President's vote decides, so 50 senators plus the Vice President also carry a vote; the table counts the 51."),
  list("Senate", "Cloture on legislation", 3 / 5, "senators duly chosen and sworn",
       "Standing Rules of the Senate, Rule XXII, paragraph 2",
       "Three-fifths of all senators sworn, not of those present. Cloture on nominations is a simple majority (a precedent of 2013 for lower-court and executive nominees, 2017 for the Supreme Court), and reconciliation bills avoid the filibuster. Precedents can change the rule. Cloture to change the Senate rules themselves needs two-thirds of the senators present and voting (67 at full attendance), which is not listed here."),
  list("Senate", "Override of a veto", 2 / 3, "members present and voting",
       s("Art. I, s. 7, cl. 2"),
       "Two-thirds of each House. 67 only if all 100 senators vote; fewer present means a lower number."),
  list("Senate", "Conviction after impeachment", 2 / 3, "members present",
       s("Art. I, s. 3, cl. 6"),
       "Two-thirds of the members present. 67 only if all 100 senators are present."),
  list("Senate", "Proposal of a constitutional amendment", 2 / 3, "members present and voting",
       s("Art. V"),
       "Two-thirds of both Houses; the number is of those present and voting once a quorum is there, so 67 holds at full attendance."),
  list("Senate", "Expulsion of a member", 2 / 3, "members present and voting",
       s("Art. I, s. 5, cl. 2"),
       "Two-thirds of the senators present and voting (the usual reading of the clause), so 67 at full attendance."),
  list("House", "Majority of the full House", 1 / 2, "all members",
       s("Art. I, s. 5, cl. 1 (a majority is a quorum)"),
       "218 is more than half of 435. A bill passes with a majority of the members voting once a quorum is present, so the number of the members in office and voting changes with vacancies and absences."),
  list("House", "Override of a veto", 2 / 3, "members present and voting",
       s("Art. I, s. 7, cl. 2"),
       "Two-thirds of each House. 290 only if all 435 members vote."),
  list("House", "Proposal of a constitutional amendment", 2 / 3, "members present and voting",
       s("Art. V"),
       "Two-thirds of both Houses; the number is of those present and voting once a quorum is there, so 290 holds at full attendance."),
  list("House", "Expulsion of a member", 2 / 3, "members present and voting",
       s("Art. I, s. 5, cl. 2"),
       "Two-thirds of the members present and voting (the usual reading of the clause), so 290 at full attendance.")
)
col <- function(i) vapply(rows, `[[`, if (i == 3) 0 else "", i)
chamber_thresholds <- data.frame(
  chamber = col(1), rule = col(2), fraction = col(3), base = col(4),
  stringsAsFactors = FALSE)
n <- unname(size[chamber_thresholds$chamber])
chamber_thresholds$seats_at_full_membership <-
  ifelse(chamber_thresholds$fraction == 0.5, n %/% 2L + 1L, as.integer(ceiling(chamber_thresholds$fraction * n - 1e-9)))
chamber_thresholds$source <- col(5)
chamber_thresholds$as_of <- rep(as_of, length(rows))
chamber_thresholds$caveat <- col(6)

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("chamber_thresholds: check failed: ", what, call. = FALSE)
}
t <- chamber_thresholds
check(!anyNA(t) && all(nzchar(t$source)) && all(nzchar(t$caveat)), "every row has a source and a caveat")
check(!anyDuplicated(t[, c("chamber", "rule")]), "rules are unique within a chamber")
check(identical(t$seats_at_full_membership, c(51L, 60L, 67L, 67L, 67L, 67L, 218L, 290L, 290L, 290L)),
      "seats at full membership: 51 60 67 67 67 67 218 290 290 290")
check(all(t$as_of == as_of), "as_of is 2026-12-04")
check(all(grepl("Art[.]|Rule XXII", t$source)), "every source names an article or a rule")

utils::write.csv(chamber_thresholds, "data-raw/chamber_thresholds.csv", row.names = FALSE)
save(chamber_thresholds, file = "data/chamber_thresholds.rda", version = 2, compress = "xz")
cat(sprintf("Wrote %d rows\n", nrow(t)))
