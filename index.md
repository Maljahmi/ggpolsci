# ggpolsci

Political science charts in ggplot2: seat charts, party colors for 1,360
parties in 79 countries, and election figures in a few lines.

``` r

# install.packages("pak")
pak::pak("Maljahmi/ggpolsci")
```

(`remotes::install_github("Maljahmi/ggpolsci")` works too.)

``` r

library(ggpolsci)
library(ggplot2)
de <- subset(elections_example, country == "DEU" & !lumped & (seats > 0 | seats_prev %in% 1:1000))
ggplot(de, aes(seats = seats, seats_prev = seats_prev, fill = party_factor(party, country = "DEU"))) +
  geom_parliament(ghost = "ring", majority = TRUE, colour = "#FAF7F2") +
  scale_fill_party(country = "DEU", name = NULL, check = FALSE) +
  guides(fill = guide_legend(nrow = 1)) +
  labs(title = "Bundestag 2025, with the 2021 result as a ring") +
  theme_seats(paper = "#FAF7F2")
```

![A half-circle seat chart of the German Bundestag elected in 2025, one
dot per seat in each party's color, inside a faded outer ring that shows
the seats of the 2021 election as shares of its total. The Left, Greens,
SPD, CDU, CSU and AfD are in left-right order, with majority tick marks
and the label Majority: 316 of
630.](reference/figures/README-hero-1.png)

[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
orders the parties from left to right, and
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
seats them in that order. Every color is keyed to a Party Facts ID and
has a source link and a check date. How much does this save over plain
ggplot2? [Six figures drawn both
ways](https://maljahmi.github.io/ggpolsci/articles/vs-ggplot2.html) show
it.

Functions take both spellings
([`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
or
[`party_colours()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
[`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
or
[`scale_colour_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md));
data columns use `color`. Parties that are not in the table plot in gray
with a “not found” message.

## Start here

| To draw | Use |
|:---|:---|
| Party-colored bars | [`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md) |
| A seat chart | [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md) |
| Party lifelines over many elections | `autoplot(party_history("GBR"))` |
| Where the votes sit from left to right | `vote_spectrum(c("DEU", "GBR"))` |
| How safe every seat is | `seat_safety(seats, winner, margin)` |
| The number of parties over time | `autoplot(party_system("DEU"))` |
| Which seats changed hands | `autoplot(seat_flow(new, old, id, winner))` |
| A figure ready for a journal | [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md) |

A bar chart of the vote share in the 2024 general election in the United
Kingdom, with each bar in its party’s color:

``` r

uk <- subset(elections_example, country == "GBR" & party %in% c("Lab", "Con", "LD", "GP", "SNP", "Reform"))
p_bars <- ggplot(uk, aes(party_factor(party, country = "GBR"), vote_share, fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR") +
  labs(x = NULL, y = "Share of the vote (%)")
p_bars
```

![](reference/figures/README-example-1.png)

The scale also checks that the colors can be told apart and prints a
message when two look alike or one is pale on white. Here it says that
the SNP yellow is pale. Pass `check = FALSE` to turn the check off.

### Party lifelines

Each party’s vote share across every election of a country, in its own
color and named at the end of the line:

``` r

autoplot(party_history("GBR", from = 1945))
```

![](reference/figures/README-lifelines-1.png)

### Seat flow

Which seats of the UK changed hands between the notional 2019 result and
the 2024 election:

``` r

other <- c("TUV", "PPC")
uk19 <- constituency_winners[constituency_winners$country == "GBR", ]
uk24 <- transform(districts_example, id = ons_code)
uk19$winner[uk19$winner %in% other] <- "Other"
uk24$winner[uk24$winner %in% other] <- "Other"
flow <- seat_flow(uk24, uk19, id, winner, country = "GBR")
autoplot(flow, periods = c("2019", "2024"), lump = 10)
```

![](reference/figures/README-flow-1.png)

`autoplot(flow, view = "changed")` draws only the seats that changed
hands, and `seat_flow_widget(flow)` draws the same chart as an
interactive one for HTML reports: hover a party or a ribbon for its
counts, and switch between the two views.

### The closest path to 270

The states of the 2024 US presidential election that would have had to
change hands, at the fewest switched voters, to give the loser 270
electoral votes:

``` r

d <- us_president_2024
held <- c(Democratic = sum(d$ev_fixed_dem), Republican = sum(d$ev_fixed_rep))
p <- closest_flip(d, state, ev_flip, margin, winner, fixed_ev = held)
top <- head(p, 16)
top$state <- factor(top$state, levels = rev(top$state))
top$lab <- ifelse(top$chosen, paste0(top$state, ": ", top$ev, " EV, total ", top$cum_ev_chosen), NA)
red <- suppressMessages(party_colors("Republican", country = "USA"))
ggplot(top, aes(cost, state, fill = chosen)) +
  geom_col(width = 0.75) +
  geom_text(aes(label = lab), hjust = -0.05, size = 3, na.rm = TRUE) +
  scale_fill_manual(values = c(`TRUE` = unname(red), `FALSE` = "#E9C9CA"), guide = "none") +
  scale_x_continuous(breaks = seq(0, 150000, by = 50000),
                     labels = function(x) format(x, big.mark = ",", scientific = FALSE),
                     expand = expansion(mult = c(0, 0.45))) +
  labs(title = "The closest path to 270 for the 2024 loser",
       x = "Voters who would have to switch (half the margin, plus one)", y = NULL,
       caption = "A lower bound, not a campaign plan: states do not swing one by one.") +
  theme_polsci() +
  theme(plot.caption = element_text(hjust = 0, size = 7))
```

![](reference/figures/README-us-1.png)

More charts are in the
[articles](https://maljahmi.github.io/ggpolsci/articles/): galleries,
margin maps, swing tools, a living parliament, animation and tables.
What is new in each release is in
[NEWS.md](https://maljahmi.github.io/ggpolsci/NEWS.md).

## Who it is for

- **Researchers:** journal-ready figures
  ([`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md),
  `journal_specs`) with colors that have a source.
- **Teachers:** a chart in five lines, in the colors students know.
- **Data journalists:** an election-night chart from a data frame of
  seats, with the readability check on.

## Related packages

Two older ggplot2 extensions also draw parliaments. As of 2026-12-05,
their CRAN pages say that both were removed from CRAN and archived
(ggparliament on 2024-05-03, ggpol on 2025-12-04), so check how you can
install them before you choose.
[ggparliament](https://rdrr.io/cran/ggparliament/) describes itself as
simple parliament plots built with ggplot2, and its functions include
overhang seats, highlighting the government, a majority threshold and
party labels. [ggpol](https://rdrr.io/cran/ggpol/) is a general ggplot2
extension whose functions include a parliament diagram, an arc bar chart
and a hybrid box plot. Both are worth a look for charts that ggpolsci
does not make. What ggpolsci adds is the table of checked party colors,
the left-right order of parties, and the election tools around the seat
charts (lifelines, seat flow, coalitions, swing).

## Citing the colors and the package

[`cite_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
writes one sentence for a figure note. For the bar chart above it
prints:

> Party colors from ggpolsci 1.5.0: 6 parties; sources: Wikidata (6);
> checked 2026-11-05 to 2026-11-26. Party IDs, names, families and
> left-right scores: Party Facts (Döring and Regel 2019) and ParlGov
> (Döring and Manow 2024).

To cite the package itself, use `citation("ggpolsci")`. It also gives
the Party Facts (Doring and Regel 2019) and ParlGov (Doring and Manow
2024) references. The package has no DOI yet.

## Coverage and licenses

The table has only parties that have a Party Facts entry, so it is not a
full list of the parties that won seats. The families and left-right
scores come from ParlGov, and the color of each party comes from a
source that is linked in its row. The [coverage and
licenses](https://maljahmi.github.io/ggpolsci/articles/coverage-and-licenses.html)
page says which parties are covered and gives the license and
attribution of every dataset.

## A wrong color

If a color looks wrong or a party is missing, please fill in the form at
<https://github.com/Maljahmi/ggpolsci/issues/new?template=wrong-color.yml>.
It asks for the country (ISO3 code), the party name, a Party Facts ID if
you have one, the color you propose as a hex code, and a link to a page
that shows the party using it. Please file one party per report.
