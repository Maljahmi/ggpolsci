# Seat charts

A seat chart draws one dot for each seat of a parliament, on rows of a
half circle.
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
makes it. This guide draws the House of Commons after the 2024 election,
and then Germany next to it. Later sections draw a small council as a
grid, parliaments as bars, and the coalitions that could form a
majority.

## A first chart

Map `seats` to the number of seats and `fill` to the party. Both are
needed.

``` r

library(ggpolsci)
library(ggplot2)

uk <- subset(elections_example, country == "GBR" & seats > 0)

ggplot(uk, aes(seats = seats, fill = party)) +
  geom_parliament() +
  scale_fill_party(country = "GBR", name = "Party") +
  theme_seats()
#> scale_fill_party(): 1 party not found: TUV. Check the spelling; ?party_table says which parties are included.
#> ℹ This message is shown once per session.
#> scale_fill_party(): some colors may be hard to tell apart: LD and All look alike with deuteranopia (distance 4.9); DUP and GP look alike with deuteranopia (distance 5.7); and 8 more; run check_colorblind() for the list. Add direct labels, set colors by hand with a manual scale, or use `check = FALSE`.
```

![](seat-charts_files/figure-html/first-1.png)

The scale printed two messages. The first says that the TUV has no Party
Facts entry, so it is not in the table and its seats are drawn in gray.
The independents and the Speaker are not parties, so they get a neutral
gray with no message. All of them still count. The second message is the
readability check. It names at most two pairs of colors that look alike
or are pale on white and counts the rest, and the [readable-figures
guide](https://maljahmi.github.io/ggpolsci/articles/readable-figures.md)
explains it. With so many small parties there are many pairs, so from
here on we turn it off with `check = FALSE`. That hides the message, not
the problem: the colors still look alike.

By default the seats follow the order of the rows: the first party in
the data sits at the left end, and the legend follows the same order.
Here the rows run from the largest party to the smallest, so the order
says nothing about politics.

## From left to right

[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
makes a factor whose levels run from the party with the lowest
`left_right` score to the party with the highest. The score is
ParlGov’s, from 0 (left) to 10 (right), and it orders parties within one
country. A seat chart seats the parties in the order of the levels, from
the left edge of the arc to the right edge.

``` r

uk$party <- party_factor(uk$party, country = "GBR")
#> party_factor(): 3 parties not found: Independent, TUV, Speaker. Check the spelling; ?party_table says which parties are included.
#> 4 parties (All, DUP, Reform, SF) have family-level left-right scores, not expert scores; their order may not be meaningful.

ggplot(uk, aes(seats = seats, fill = party)) +
  geom_parliament() +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()
```

![](seat-charts_files/figure-html/left-right-1.png)

Parties with no score, and values that match no party, come last, in
alphabetical order. Here that is Independent, Speaker and TUV, so the
gray seats sit at the right end.
(`scale_fill_party(order = "left_right")` sorts the legend only. It does
not move the seats.) The not-found message now comes from
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md).
The scale has the same message, but each message is shown once per
session, and the scale’s was shown above. Keep those rows: they are 8 of
the 650 seats, and the majority line below needs them. The message is a
reminder that those seats are gray.

ParlGov’s scores put the Liberal Democrats (4.3) just left of Labour
(4.4), so the chart seats them on Labour’s left. If you expect the
reverse, remember that the order is ParlGov’s, not the package’s.

## The majority line

`majority = TRUE` marks where a majority is reached. A majority is more
than half of the seats: here 326 of 650. Count that many seats from the
left end of the arc; the dashed line runs through the last of them, and
the label gives the number.

``` r

ggplot(uk, aes(seats = seats, fill = party)) +
  geom_parliament(majority = TRUE) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()
```

![](seat-charts_files/figure-html/majority-1.png)

Labour holds 411 of 650 seats, more than 326, so it has a majority on
its own. Here the line is at the middle, because the seat that reaches
the majority is one of the middle seats. Several seats sit on the line,
so the eye cannot say where a group of parties ends. Parties seated
together from the left edge have a majority when they hold at least the
number in the label: count their seats.

For another threshold, give a number of seats or a share. Some
parliaments need two thirds to change the constitution:

``` r

ggplot(uk, aes(seats = seats, fill = party)) +
  geom_parliament(majority = 2/3) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()
```

![](seat-charts_files/figure-html/two-thirds-1.png)

Two thirds of 650 is 434 seats (a share is rounded up to whole seats),
so Labour alone falls short. The label says “Threshold”, not “Majority”,
so the line is not read as a simple majority: only `majority = TRUE` is
labeled “Majority”. With facets, each panel gets its own line and label.

### Seats that do not vote

Not every seat votes. The Speaker and the three deputy speakers do not,
and Sinn Féin’s 7 MPs do not take their seats. `non_voting` takes such
seats out of the count, so the majority is more than half of the voting
seats. The line counts seats from the left end, so seat the non-voting
members at the right end: here they become the last levels of the party
factor. The three deputy speakers sit inside the Labour and Conservative
rows, so they cannot be seated at the right end, and the line can be up
to 3 seats off.

``` r

silent <- c("SF", "Speaker")
deputies <- 3   # the deputy speakers, who also do not vote
uk_voting <- uk
uk_voting$party <- factor(uk_voting$party,
                          levels = c(setdiff(levels(uk$party), silent), silent))

ggplot(uk_voting, aes(seats = seats, fill = party)) +
  geom_parliament(majority = TRUE,
                  non_voting = sum(uk$seats[uk$party %in% silent]) + deputies) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()
```

![](seat-charts_files/figure-html/working-majority-1.png)

The label reads “Majority: 320 of 639 voting seats”. `majority_label`
changes the label: a text such as `"{need} seats to govern"`, where
`{need}` and `{total}` are replaced by the numbers, a function of the
two numbers, or `FALSE` for the line alone.

The chart takes its colors from the theme: the outline between the dots
and the band under the dashed line are the theme’s paper, and the dashes
and the label are its ink.
`theme_polsci(ink = "grey90", paper = "grey10")` gives a dark chart with
no other change.

## Two countries

Use
[`facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
for several parliaments. Every panel is laid out on its own. Give the
scale both countries, and give
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
both too, as a list that holds the set (`list(c("GBR", "DEU"))`): a
plain vector of codes there would mean one code per row. With two
countries,
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
sorts the parties of both by score in one list, so the legend mixes the
countries. The order is not a ranking of the countries, and the scores
of different countries are not comparable. Each panel seats its own
parties in that order.

``` r

both <- subset(elections_example, seats > 0)
both$party <- party_factor(both$party, country = list(c("GBR", "DEU")))
#> 5 parties (AfD, All, DUP, Reform, SF) have family-level left-right
#> scores, not expert scores; their order may not be meaningful.

ggplot(both, aes(seats = seats, fill = party)) +
  geom_parliament() +
  facet_wrap(~ country,
             labeller = as_labeller(c(GBR = "United Kingdom", DEU = "Germany"))) +
  scale_fill_party(country = c("GBR", "DEU"), name = "Party", check = FALSE) +
  theme_seats()
```

![](seat-charts_files/figure-html/facets-1.png)

The not-found messages do not come again: they are the same as above,
and each message is shown once per session (a message hidden with
[`suppressMessages()`](https://rdrr.io/r/base/message.html) or
`message = FALSE` also counts as shown). Germany’s one seat for the SSW,
a party with no `left_right` score, sits at the right end of its half
circle, where unscored parties go. Both countries share one legend, so
the chart needs a color for each party of both. Lab and SPD are both
red, but each sits in its own panel.

## A grid for a small body

A half circle suits a big chamber. In a small body, such as a committee
or a council of less than about 100 seats, readers want to count the
seats, and squares in a grid are easier to count. `type = "grid"` draws
them. Here is a made-up council of 51 seats.

``` r

council <- data.frame(party = c("Lab", "Con", "LD", "GP", "Reform"),
                      seats = c(20, 14, 11, 4, 2))
council$party <- party_factor(council$party, country = "GBR")
#> 1 party (Reform) has a family-level left-right score, not an expert
#> score; its order may not be meaningful.

ggplot(council, aes(seats = seats, fill = party)) +
  geom_parliament(type = "grid", majority = TRUE) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()
```

![A grid of 51 squares in 6 rows, filled column by column with GP, LD,
Lab, Con and Reform seats from left to right. A dashed line steps
through Labour's columns after seat 26, labeled 'Majority: 26 of
51'.](seat-charts_files/figure-html/grid-1.png)

The grid has 6 rows. Seats fill it column by column from the left, each
column from the top down, so a party fills whole columns and then part
of one. The parties sit in the same left-right order as on the arc. A
majority is 26 of 51 seats, and the dashed line steps between the seat
that reaches it and the next one. No party has a majority alone. Counted
from the left, the seats of GP, LD and Lab reach it.

## One bar per parliament

A seat bar stacks the seats of each party in one bar, from left to right
in the order of the parties. Bars side by side share one axis, so they
compare parliaments better than two half circles do.
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
draws them; map `y` to the parliament. Here are the two elections of
`both`, from above.

``` r

both$total <- ave(both$seats, both$country, FUN = sum)

ggplot(both, aes(seats = seats, fill = party, y = country, total = total)) +
  geom_seatbar(majority = TRUE, share = TRUE) +
  scale_y_discrete(labels = c(GBR = "United Kingdom", DEU = "Germany")) +
  # the labels need room past 100; keep the ticks at 0-100
  scale_x_continuous(breaks = seq(0, 100, by = 25)) +
  scale_fill_party(country = c("GBR", "DEU"), name = "Party", check = FALSE) +
  labs(x = "Share of seats (%)", y = NULL) +
  theme_polsci() +
  theme(legend.position = "bottom")
```

![Two stacked bars of seat shares, the United Kingdom above Germany,
each running from 0 to 100 percent in party colors. A dashed tick near
50 percent crosses both bars, and each bar has its own label: 'Majority:
326 of 650' and 'Majority: 316 of
630'.](seat-charts_files/figure-html/seatbar-1.png)

`share = TRUE` draws each bar as a percent of its chamber, so the 650
seats of the Commons and the 630 of the Bundestag both run to 100.
`total` gives each bar the size of its chamber. Here each bar is a whole
chamber, so [`ave()`](https://rdrr.io/r/stats/ave.html) adds up the
seats of each country.

The chambers differ in size, so each bar has its own majority and gets
its own label at its right end: 326 of 650 for the Commons, and 316 of
630 for the Bundestag. On the share axis both majorities sit just above
50%.

## Coalition options

Which parties could form a majority together?
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
lists the coalitions that coalition theory picks out, one row per
coalition and party, ready for seat bars. Take Germany in 2025. The CDU
and the CSU sit together in the Bundestag, so `blocs` makes them one
member, the CDU/CSU. The other parties ruled out governing with the AfD,
a cordon sanitaire, so `exclude` leaves it out. Its seats still count in
the chamber.

``` r

de <- subset(elections_example, country == "DEU" & seats > 0)
co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                        blocs = list("CDU/CSU" = c("CDU", "CSU")))
#> 1 party (AfD) has a family-level left-right score, not an expert score;
#> its order may not be meaningful.
unique(co[, c("label", "total_seats", "need")])
#>                      label total_seats need
#> 1            SPD + CDU/CSU         328  316
#> 4 Linke + B90/Gr + CDU/CSU         357  316
```

The default type is `"minimal"`: minimal winning coalitions, in which
every member is needed. If any one party leaves, the coalition loses its
majority. There are 2: SPD + CDU/CSU and Linke + B90/Gr + CDU/CSU.

`type = "connected"` asks for something else: the members must be
neighbors on the left-right line, with no party skipped between them,
and losing either end party loses the majority. A party in the middle
need not be needed.

``` r

cn <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                        blocs = list("CDU/CSU" = c("CDU", "CSU")),
                        type = "connected")
#> coalition_options(): no left-right score, so left out of connected
#> coalitions: SSW. To place them, give the parties from left to right with `order
#> =`.
unique(cn$label)
#> [1] "SPD + CDU/CSU"
```

Linke + B90/Gr + CDU/CSU skips the SPD, which sits between the Greens
and the CDU/CSU, so only SPD + CDU/CSU is left. The message names the
SSW. It has 1 seat and no left-right score, so it cannot be put on the
line and is left out of connected coalitions. Its seat still counts in
the chamber. To place it, give the order of the parties yourself with
`order =`.

The result plots with
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md),
one bar per coalition:

``` r

ggplot(co, aes(seats = seats, fill = party, y = coalition,
               total = chamber_seats)) +
  geom_seatbar(majority = TRUE) +
  scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
  # two rows of keys, so the legend fits a narrow column
  guides(fill = guide_legend(nrow = 2)) +
  labs(x = "Seats", y = NULL) +
  theme_polsci()
```

![Two stacked seat bars for German coalitions: Linke + B90/Gr + CDU/CSU
with 357 seats on top, SPD + CDU/CSU with 328 seats below. A dashed tick
at 316 seats crosses both bars, labeled 'Majority: 316 of
630'.](seat-charts_files/figure-html/coalition-bars-1.png)

`total = chamber_seats` sets the majority to more than half of all 630
seats, the AfD’s too, not half of the bar. The largest coalition is on
top. The CDU and the CSU keep their own colors.

These are the sets that coalition theory picks out, not a forecast of
the next government. Minority governments and oversized coalitions are
common, investiture and confidence rules differ from country to country,
and the left-right line uses one score, ParlGov’s, while parties compete
on more than one dimension.

## When not to use a seat chart

A seat chart shows the make-up of one parliament: who holds the most
seats, and how big the blocs are when the order from left to right means
something. It is weak at other jobs. Angles and areas are hard to
compare, so small parties are hard to tell apart, and two half circles
side by side are hard to compare party by party.

- To compare parties, and small ones above all, use a sorted dot or bar
  chart of seat shares.
- To compare two parliaments, put both on one axis: for each party, one
  dot per parliament, or one dot for the change.
- For a small body, such as a committee or a council of less than about
  100 seats, use the grid of [A grid for a small
  body](#a-grid-for-a-small-body): squares are easier to count.

Here is the House of Commons as a dot chart of seat shares, in the same
party colors:

``` r

shares <- subset(uk, !is.na(partyfacts_id))
shares$share <- 100 * shares$seats / sum(uk$seats)
shares$party <- reorder(as.character(shares$party), shares$share)

ggplot(shares, aes(share, party, colour = party)) +
  geom_point(size = 2.5, show.legend = FALSE) +
  geom_text(aes(label = seats), nudge_x = 2.5, size = 3, colour = "grey20") +
  scale_color_party(country = "GBR", check = FALSE) +
  expand_limits(x = 0) +
  labs(x = "Share of seats (%)", y = NULL) +
  theme_polsci()
```

![](seat-charts_files/figure-html/dot-chart-1.png)

The shares are of all 650 seats, so the independents, the Speaker and
the TUV count in the total but get no dot. The numbers next to the dots
are seats. The party names are on the axis, so the chart does not depend
on its colors and reads in gray too. The small parties share a thin
wedge of the half circle; here the sorted axis and the seat counts rank
them.
