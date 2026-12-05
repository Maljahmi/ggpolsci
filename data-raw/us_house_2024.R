# Builds `us_house_2024`: the 2024 US House result in each of the 435
# districts. Run from the package root:
#   Rscript data-raw/us_house_2024.R
# The rules and the source (MEDSL, doi:10.7910/DVN/IG0UN2, CC0 1.0) are
# described in data-raw/us_house_build.R, which does the work.
# Writes data-raw/us_house_2024.csv and data/us_house_2024.rda.
# Stops, and writes nothing, if a check fails.

source("data-raw/us_house_build.R")
d <- build_house(2024)

print(table(d$winner))
print(d[d$uncontested, ], row.names = FALSE)
print(d[!d$winner %in% c("Dem", "Rep") | !(d$runner_up %in% c("Dem", "Rep", NA)), ])
stopifnot(nrow(d) == 435L, !anyDuplicated(d$id),
          length(unique(d$state)) == 50L,
          sum(d$winner == "Rep") == 220L, sum(d$winner == "Dem") == 215L,
          sum(d$redrawn) == 67L)
utils::write.csv(d, "data-raw/us_house_2024.csv", row.names = FALSE, na = "")
us_house_2024 <- d
save(us_house_2024, file = "data/us_house_2024.rda", version = 2, compress = "xz")
cat("wrote us_house_2024:", nrow(d), "rows\n")
