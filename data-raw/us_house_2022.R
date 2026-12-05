# Builds `us_house_2022`: the 2022 US House result in each of the 435
# districts, with the same columns as `us_house_2024`. Run from the package
# root:
#   Rscript data-raw/us_house_2022.R
# Reads the same MEDSL file as the 2024 build (see data-raw/us_house_build.R,
# which holds the rules). Writes data-raw/us_house_2022.csv and
# data/us_house_2022.rda. Stops, and writes nothing, if a check fails.
#
# 2022 specifics:
# * Unopposed winners are coded 1 vote and a total of 1 in the source (FL-05 and
#   LA-04), not -1 as in 2024. The builder treats
#   any total <= 1 as "no count was made".
# * ME-02: the source mixes rounds of the ranked choice count (Golden and
#   Poliquin at the final round, Bond at round 1, and an
#   exhausted-ballot row of 322,778). Documented override to the
#   final round: dem 165136, rep 146142, other 0, total 311278, winner Dem,
#   runner_up Rep, margin 18994. Source: Maine Secretary of State
#   tabulation, as reported by Ballotpedia, "Maine's 2nd Congressional
#   District election, 2022". Golden's and Poliquin's rows already equal the
#   final round; Bond (21,655) and 393 write-ins were eliminated in round 1.

source("data-raw/us_house_build.R")
me02 <- list(id = "ME-02", dem = 165136L, rep = 146142L, other = 0L,
             total = 311278L, winner = "Dem", runner_up = "Rep",
             margin = 18994L)
d <- build_house(2022, override = list(me02))

h24 <- new.env()
load("data/us_house_2024.rda", envir = h24)

print(table(d$winner))
print(d[d$uncontested, ], row.names = FALSE)
print(d[!d$winner %in% c("Dem", "Rep") | !(d$runner_up %in% c("Dem", "Rep", NA)), ])
stopifnot(nrow(d) == 435L, !anyDuplicated(d$id),
          identical(d$id, h24$us_house_2024$id),
          length(unique(d$state)) == 50L,
          sum(d$winner == "Rep") == 222L, sum(d$winner == "Dem") == 213L,
          !any(d$redrawn))
utils::write.csv(d, "data-raw/us_house_2022.csv", row.names = FALSE, na = "")
us_house_2022 <- d
save(us_house_2022, file = "data/us_house_2022.rda", version = 2, compress = "xz")
cat("wrote us_house_2022:", nrow(d), "rows\n")
