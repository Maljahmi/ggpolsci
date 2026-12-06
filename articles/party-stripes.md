# Party stripes: the largest party in each election

Party stripes show who held first place over time, one row per country.
Each stripe runs from one election to the next, so its width is calendar
time, not the number of elections. The colors are the parties’ own
colors from ggpolsci. This article builds the chart from
[`largest_party()`](https://maljahmi.github.io/ggpolsci/reference/largest_party.md).

## The data

The only data used is `parlgov_elections`. Its rows are ParlGov’s up to
2018-2023, depending on the country, and official results after that, so
the data runs to the latest election of each country, from 2020 to 2026.
For the six countries here the latest election is 2023-07-23 (ESP) to
2025-05-03 (AUS). The CDU and the CSU run as separate lists in ParlGov
and form one parliamentary group, so they are added up first (the CSU
alone is never the largest party).

``` r

countries <- six
all <- parlgov_elections[parlgov_elections$country %in% countries,
                         c("country", "election_date", "party_name_short", "seats", "lumped")]
names(all)[3] <- "party"
all$party[all$country == "DEU" & all$party == "CSU"] <- "CDU"
all <- aggregate(seats ~ country + election_date + party + lumped, data = all,
                 FUN = sum, na.action = stats::na.pass)
largest <- largest_party(all, party, size = "seats")
head(largest[, c("country", "election_date", "party", "runner_up", "margin_to_second", "tie")])
#>   country election_date party runner_up margin_to_second   tie
#> 1     AUS    1901-03-30    PP       FTP                6 FALSE
#> 2     AUS    1903-12-16    PP       FTP                1 FALSE
#> 3     AUS    1906-12-02   FTP       ALP                1 FALSE
#> 4     AUS    1910-04-13   ALP       CLP               12 FALSE
#> 5     AUS    1913-05-31   CLP       ALP                1 FALSE
#> 6     AUS    1914-09-05   ALP       CLP               10 FALSE
```

[`largest_party()`](https://maljahmi.github.io/ggpolsci/reference/largest_party.md)
leaves out lumped rows (“others”, “no seat”), so a group of small
parties is never the largest. `tie` is `TRUE` if two parties share the
top: that happens in 1 of the 191 elections here. `incomplete` is `TRUE`
where ParlGov lacks the seat count of some party (11 elections): the
largest party is then the largest of the parties with a count.

## Calendar widths

A stripe runs from its election to the next one in the same country. The
last stripe of each country runs to the date of the latest election in
the data, for any country (07 November 2026), so that stripe is the
party that won its country’s most recent election.

``` r

as_of <- max(parlgov_elections$election_date)
largest <- largest[order(largest$country, largest$election_date), ]
nxt <- ave(as.numeric(largest$election_date), largest$country,
           FUN = function(d) c(d[-1], NA))
largest$from <- largest$election_date
largest$to <- as.Date(nxt, origin = "1970-01-01")
largest$to[is.na(largest$to)] <- as_of
largest$to <- as.Date(largest$to, origin = "1970-01-01")

# one color per party and country, from the party table
col_of <- function(party, country) {
  out <- character(length(party))
  for (cc in unique(country)) {
    i <- country == cc
    out[i] <- suppressMessages(party_colors(party[i], country = cc))
  }
  out
}
largest$fill <- col_of(largest$party, largest$country)
largest$fill2 <- col_of(largest$runner_up, largest$country)
largest$fill2[is.na(largest$runner_up)] <- "#D9D4C7"
rows <- c("GBR", "DEU", "FRA", "ESP", "CAN", "AUS")
largest$row <- match(largest$country, rev(rows))
```

## The stripes

The upper 70% of each stripe is the largest party. The strip along its
bottom edge, the other 30%, is the runner-up, which makes close races
visible: where the runner-up’s color differs from the next stripe’s,
first place changed hands at the next election.

``` r

tile_text <- function(fill) {
  rgb <- grDevices::col2rgb(fill)
  lum <- (0.299 * rgb[1, ] + 0.587 * rgb[2, ] + 0.114 * rgb[3, ]) / 255
  ifelse(lum > 0.55, "black", "white")
}
start <- as.Date("1945-01-01")
# Abbreviations for print: one per run of the same party, only where the run is
# at least 6 years wide on the page (the part left of 1945 is not counted)
day <- function(x) as.numeric(x)
largest$vfrom <- pmax(day(largest$from), day(start))
largest$run <- ave(seq_len(nrow(largest)), largest$country,
                   FUN = function(i) cumsum(c(TRUE, largest$party[i][-1] != largest$party[i][-length(i)])))
runs <- do.call(rbind, lapply(split(largest, list(largest$country, largest$run), drop = TRUE),
  function(g) data.frame(row = g$row[1], party = g$party[1], fill = g$fill[1],
                         from = min(g$vfrom), to = max(day(g$to)))))
runs <- runs[(runs$to - runs$from) / 365.25 >= 6, ]
runs$mid <- (runs$from + runs$to) / 2
runs$text <- vapply(strsplit(runs$party, "|", fixed = TRUE), `[`, "", 1)
wide <- runs
labels <- c(GBR = "United Kingdom", DEU = "Germany", FRA = "France", ESP = "Spain",
            CAN = "Canada", AUS = "Australia")
ggplot() +
  geom_rect(data = largest,
            aes(xmin = from, xmax = to, ymin = row - 0.45 + 0.3, ymax = row + 0.45,
                fill = fill)) +
  geom_rect(data = largest,
            aes(xmin = from, xmax = to, ymin = row - 0.45, ymax = row - 0.45 + 0.3,
                fill = fill2)) +
  geom_text(data = wide, aes(x = as.Date(mid, origin = "1970-01-01"), y = row + 0.15, label = text),
            colour = tile_text(wide$fill), size = 2.6, fontface = "bold") +
  scale_fill_identity() +
  scale_x_date(limits = c(start, as_of), expand = c(0, 0),
               date_breaks = "10 years", date_labels = "%Y") +
  scale_y_continuous(breaks = seq_along(rows), labels = labels[rev(rows)],
                     expand = c(0.02, 0.02)) +
  labs(title = "Largest party in the election",
       subtitle = "Each stripe runs from one election to the next; thin lower strip: the runner-up",
       x = NULL, y = NULL,
       caption = paste0("Source: parlgov_elections (ParlGov, then official results). Size: seats; the CDU includes the CSU.\n",
                        "Gray: a party not in the color table. White: before the first election in the data. ",
                        "Largest is not in government.")) +
  theme_polsci() +
  theme(panel.grid = element_blank())
```

![Six rows of colored stripes from 1945 to 2026, one row each for the
United Kingdom, Germany, France, Spain, Canada and Australia. Each
stripe is a party's color from one election to the next, with a thin
strip along its bottom edge in the runner-up's color. The United Kingdom
alternates between Labour red and Conservative blue and ends with a long
Labour stripe from 2024. Germany alternates between the CDU's black and
the SPD's red. Every row runs to the right edge, the date of the latest
election in the data. Wide stripes carry the party's
abbreviation.](party-stripes_files/figure-html/stripes-1.png)

## What this does not show

- The largest party is not the government. It can sit in opposition, and
  a coalition of smaller parties can govern; use the coalition tools to
  look at who could form one.
- First place by seats and by votes can differ: set `size = "votes"` and
  compare.
- The width of a stripe is calendar time, not the strength of the
  majority: the runner-up strip shows who was second, and
  `margin_to_second` has the gap in seats.
- The last stripe of a country ends on the date of the latest election
  in any country in the data, not on a date of its own: it says who won
  the last election, not who would win after it.
- Names differ between sources and over time; a party that renamed
  itself can look like a new party in the colors.
