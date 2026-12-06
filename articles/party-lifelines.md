# Party lifelines

A party lifeline is one line for each party: its vote share (or seat
share) at every election of a country, in the party’s own color, named
at the end of the line.
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
prepares the data and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws it. The source is ParlGov (Doring and Manow 2024,
`parlgov_elections`), which runs to 2018 to 2023 depending on the
country; for 31 countries the later elections, up to 2026, are added
from official results (the `source` column of the data and
`election_sources.csv` say where each comes from).

Two things are done for you.

- **Parties are followed by their Party Facts ID.** ParlGov sometimes
  puts the votes and the seats of one party on two rows (the British
  Conservatives, 1950 to 1966); they are summed, so the party stays one
  line.
- **A line breaks where there is no figure.** A missing election is “no
  figure in ParlGov”, never “did not stand”. A line also breaks where
  the country had no election for more than `max_gap` years (7 by
  default), so it never runs across a war or a dictatorship.

## The UK, 1945 to 2024

ParlGov’s British rows stop in 2019; `parlgov_elections` has the 2024
election from the UK Parliament’s results website, so nothing needs to
be bound.
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
needs only five columns (`country`, `election_date`, `partyfacts_id`,
`party_name_short` and `vote_share`; seat shares also need `seats` and
`seats_total`), and the `source` column lets the chart say which years
are not ParlGov’s. For an election that the data does not have, bind its
rows with the same columns (and a `source`) under the data and give the
result as `data`.

``` r

uk <- parlgov_elections[parlgov_elections$country == "GBR", ]
tail(uk[, c("election_date", "party_name_short", "vote_share", "seats", "source")], 3)
#>      election_date party_name_short vote_share seats
#> 3710    2024-07-04              TUV       0.17     1
#> 3711    2024-07-04             none       1.96     6
#> 3712    2024-07-04              etc       1.60     0
#>                                        source
#> 3710 UK Parliament (House of Commons Library)
#> 3711 UK Parliament (House of Commons Library)
#> 3712 UK Parliament (House of Commons Library)

# 1950 to 1966: ParlGov has the joint vote of the Conservatives and the National
# Liberals on the row "CNL" and splits their seats ("Con", "NLP"), so the
# three are joined to count the National Liberals in both charts
blocs_uk <- list(Con = c("Con", "CNL", "NLP"))
top_vote <- 6
top_seat <- 4
h_uk <- party_history(uk, "GBR", from = 1945, top = top_vote, blocs = blocs_uk)
```

``` r

share <- function(h, who, year) {
  h$value[h$party %in% who & format(h$election_date, "%Y") == year]
}
two_1951 <- sum(share(h_uk, c("Lab", "Con"), "1951"))
two_2024 <- sum(share(h_uk, c("Lab", "Con"), "2024"))
n_elections <- length(unique(h_uk$election_date))
```

Labour and the Conservatives together took 96.8% of the votes in 1951
and 57.5% in 2024. The chart has 22 elections and 6 parties: the 6 with
the highest peak. The Conservative line includes the National Liberals,
who stood with them from 1950 to 1966 (ParlGov’s “CNL” and “NLP” rows).

``` r

autoplot(h_uk) +
  labs(title = paste0("Labour and the Conservatives together fell from ",
                      round(two_1951, 1), "% in 1951 to ", round(two_2024, 1),
                      "% in 2024"),
       subtitle = paste0("Share of the votes in each general election, the ", top_vote, " parties with the highest peak"),
       caption = "Source: ParlGov (Doring and Manow 2024); 2024 from official results (UK Parliament). A line breaks where there is no figure.")
```

![](party-lifelines_files/figure-html/uk-lifelines-1.png)

The `top` argument keeps the parties with the highest peak in the
window. The rest are dropped, not lumped into an “Other” line, because a
line for “all the rest” would mix different parties over time.

## Germany, 1949 to 2021

The CDU and the CSU run as separate lists in ParlGov and sit as one
group in the Bundestag. `blocs =` joins them into one line, named by the
bloc, as in
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md).

``` r

h_de <- party_history("DEU", from = 1949,
                      blocs = list("CDU/CSU" = c("CDU", "CSU")))
bloc <- h_de[h_de$party == "CDU/CSU", ]
peak <- bloc[which.max(bloc$value), ]
last <- bloc[which.max(bloc$election_date), ]
yr <- function(d) format(d, "%Y")
```

The CDU/CSU peaked at 50.2% in 1957 and took 28.5% in 2025, the last
election in ParlGov for Germany.

``` r

autoplot(h_de) +
  labs(title = paste0("The CDU/CSU fell from ", round(peak$value, 1), "% in ",
                      yr(peak$election_date), " to ", round(last$value, 1),
                      "% in ", yr(last$election_date)),
       subtitle = "Share of the votes in each Bundestag election; the CDU and the CSU are one line",
       caption = "Source: ParlGov (Doring and Manow 2024). A line breaks where there is no figure.")
```

![](party-lifelines_files/figure-html/de-lifelines-1.png)

Parties that ParlGov lists with a missing figure show up as breaks, and
a party with a single figure is drawn as a labeled point.

## Where lines break

Start the same chart in 1919 and the German lines meet a gap: no
election was held between 1933 and 1949. `max_gap` sets how long a
stretch with no election a line may cross. With the default of 7 years
the SPD line breaks; with a generous `max_gap` it is drawn straight
across, as if nothing had happened. (Only the SPD has figures on both
sides of the gap, so only its line changes.)

``` r

top_de <- 4
de_all <- function(max_gap) {
  party_history("DEU", from = 1919, top = top_de, max_gap = max_gap,
                blocs = list("CDU/CSU" = c("CDU", "CSU")))
}
brk <- de_all(7)
spd <- brk[brk$party == "SPD", ]
before <- max(spd$election_date[spd$election_date < as.Date("1940-01-01")])
after <- min(spd$election_date[spd$election_date > as.Date("1940-01-01")])
gap_years <- round(as.numeric(after - before) / 365.25)
```

The SPD has no figure between 1933 and 1949, a stretch of 16 years with
no election.

``` r

autoplot(brk, points = FALSE) +
  labs(title = paste0("With max_gap = 7 the lines break across the ", gap_years,
                      " years with no election"),
       subtitle = paste0("Germany, 1919 to 2021, the ", top_de, " parties with the highest peak"),
       caption = "Source: ParlGov (Doring and Manow 2024).")
```

![](party-lifelines_files/figure-html/gap-break-1.png)

``` r

autoplot(de_all(30), points = FALSE) +
  labs(title = "With max_gap = 30 the SPD is drawn straight across the gap",
       subtitle = "A straight line from 1933 to 1949, though there was no election in between",
       caption = "Source: ParlGov (Doring and Manow 2024).")
```

![](party-lifelines_files/figure-html/gap-bridge-1.png)

Leave `max_gap` at its default unless you have a reason. The same rule
breaks Austria’s lines from 1930 to 1945 and the British lines from 1935
to 1945.

## Vote share or seat share

`value = "seat_share"` draws each party’s seats as a share of the
chamber. For a country with first past the post the two charts are very
different.

``` r

h_seats <- party_history(uk, "GBR", from = 1945, top = top_seat, value = "seat_share",
                         blocs = blocs_uk)
seat_share <- function(who, year) share(h_seats, who, year)
lab_votes <- share(h_uk, "Lab", "2024")
lab_seats <- seat_share("Lab", "2024")
con_votes <- share(h_uk, "Con", "2024")
con_seats <- seat_share("Con", "2024")
ld_2005 <- c(votes = share(h_uk, "LD", "2005"), seats = seat_share("LD", "2005"))
```

In 2024 Labour won 33.8% of the votes and 63.4% of the seats. The
Conservatives won 23.7% of the votes and 18.6% of the seats. In 2005 the
Liberal Democrats had 22% of the votes and 9.6% of the seats.

``` r

autoplot(h_seats) +
  labs(title = paste0("Labour won ", round(lab_seats, 1), "% of the seats in 2024 with ",
                      round(lab_votes, 1), "% of the votes"),
       subtitle = paste0("Share of the seats in the House of Commons, the ", top_seat, " parties with the highest peak"),
       caption = "Source: ParlGov (Doring and Manow 2024); 2024 from official results (UK Parliament). A line breaks where there is no figure.")
```

![](party-lifelines_files/figure-html/uk-seats-1.png)

The seat-share lines are the first past the post story: the largest
party is paid in seats for its votes, and a party with a spread-out vote
is not. The chart shows seats and votes at each election, not what
voters would have done under another system.
