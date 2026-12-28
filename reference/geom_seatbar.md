# Seat bars: one stacked bar of seats per parliament or coalition

A ggplot2 layer that draws seats as a stacked bar, from left to right in
the order of the parties. Map `seats` to the number of seats and `fill`
to the party; both are required. Map `y` to draw one bar for each
election, chamber or coalition, and `total` to the number of seats in
the chamber.

## Usage

``` r
geom_seatbar(
  mapping = NULL,
  data = NULL,
  ...,
  majority = FALSE,
  majority_label = NULL,
  non_voting = 0,
  share = FALSE,
  layout = c("stack", "tug"),
  labels = FALSE,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE,
  key_glyph = NULL
)
```

## Arguments

- mapping:

  Set of aesthetic mappings created by
  [`aes()`](https://ggplot2.tidyverse.org/reference/aes.html). If
  specified and `inherit.aes = TRUE` (the default), it is combined with
  the default mapping at the top level of the plot. You must supply
  `mapping` if there is no plot mapping.

- data:

  The data to be displayed in this layer. There are three options:

  If `NULL`, the default, the data is inherited from the plot data as
  specified in the call to
  [`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html).

  A `data.frame`, or other object, will override the plot data. All
  objects will be fortified to produce a data frame. See
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for which variables will be created.

  A `function` will be called with a single argument, the plot data. The
  return value must be a `data.frame`, and will be used as the layer
  data. A `function` can be created from a `formula` (e.g.
  `~ head(.x, 10)`).

- ...:

  Other arguments passed on to the layer, such as `colour` (the outline,
  the theme's paper by default; `NA` for none), `linewidth` (0.2 by
  default), `alpha`, `size` (the text size of the label, in mm),
  `family`, `ink` or `paper`, as in
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md).

- majority:

  `TRUE` draws a dashed tick where a majority (more than half of the
  total) is reached, with a label such as "Majority: 316 of 630". A
  number of seats, or a share between 0 and 1 (not 1) such as `2/3`,
  sets another threshold, labeled "Threshold". `FALSE` (the default)
  draws no tick.

- majority_label:

  The label of the majority line. `NULL` (the default) gives "Majority:
  N of M", or "Threshold: N of M" for a number. A text with `{need}` and
  `{total}`, a function of `need` and `total` that returns one string,
  or `FALSE` for no label.

- non_voting:

  The number of seats of each bar's total that do not vote (0 by
  default). They are taken out of the total before the majority is
  worked out, and the default label reads "Majority: N of M voting
  seats".

- share:

  `TRUE` draws every bar as a percent of its total, from 0 to 100.
  `FALSE` (the default) draws seats.

- layout:

  `"stack"` (the default) stacks the parties from the left; `"tug"`
  stacks the government from the left and the opposition from the right,
  and needs `side` mapped. See the section "Tug of war".

- labels:

  `TRUE` writes the name and seats of each party in its segment, where
  they fit. `FALSE` (the default) writes none.

- na.rm:

  If `FALSE`, the default, missing values are removed with a warning. If
  `TRUE`, missing values are silently removed.

- show.legend:

  logical. Should this layer be included in the legends? `NA`, the
  default, includes if any aesthetics are mapped. `FALSE` never
  includes, and `TRUE` always includes. It can also be a named logical
  vector to finely select the aesthetics to display. To include legend
  keys for all levels, even when no data exists, use `TRUE`. If `NA`,
  all levels are shown in legend, but unobserved levels are omitted.

- inherit.aes:

  If `FALSE`, overrides the default aesthetics, rather than combining
  with them. This is most useful for helper functions that define both
  data and aesthetics and shouldn't inherit behaviour from the default
  plot specification, e.g.
  [`annotation_borders()`](https://ggplot2.tidyverse.org/reference/annotation_borders.html).

- key_glyph:

  A legend key drawing function or a string providing the function name
  minus the `draw_key_` prefix. See
  [draw_key](https://ggplot2.tidyverse.org/reference/draw_key.html) for
  details.

## Value

A ggplot2 layer, which `+` adds to a plot.

## Aesthetics

- `seats` (required): the number of seats of each party, whole numbers
  of 0 or more.

- `fill` (required): the party.

- `y` (optional): which bar a row belongs to: text, a factor, or numbers
  such as years or dates. Without it, all rows go in one bar. As in
  [`ggplot2::geom_tile()`](https://ggplot2.tidyverse.org/reference/geom_tile.html),
  each bar is 0.9 of the smallest gap between bars tall, so bars at
  dates five years apart are drawn as tall as bars at 1, 2 and 3.

- `total` (optional): the number of seats in the chamber, the same for
  every row of a bar, and at least the seats of the bar.

- `status` (optional): `TRUE` for parties in the cabinet and `FALSE` for
  the rest, or `"cabinet"`, `"support"` and `"opposition"`. Support
  segments are mixed 0.35 of the way toward the theme's paper and
  opposition segments 0.65, as in
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  (see its section "Government status"); the legend keys are not faded,
  and the readability check of the party scales does not look at faded
  colors.

- `label` (optional): the text of `labels = TRUE`, when it is not the
  party of `fill`.

- `side` (required for `layout = "tug"`): `"government"`,
  `"opposition"`, `"cross"` or `"speaker"`, one for each party of a bar.

Parties stack from left to right in the order of the levels of `fill`,
as in
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md):
a text column keeps the order of the data, and the legend follows the
same order. The bars are always horizontal, so `orientation` is an
error. Rows with the same party in the same bar are added up, with one
message. To show separate bars, map `y`.

## Why `total` matters

A majority is more than half of the seats of the chamber, not of the
seats in the bar. A coalition of the SPD (120 seats) and the CDU/CSU
(208 seats) holds 328 seats of 630 in the German Bundestag. Half of the
bar's own seats is 165, which would be wrong; the majority is 316 of
630. Map `total` to the size of the chamber to get the right majority.
Without `total`, the bar's own seats count as the total, which suits a
bar that shows a whole chamber.

## Majority tick

With `majority = TRUE`, a dashed tick crosses each bar in the middle of
the seat that reaches the majority, at `need - 0.5` seats. The tick is
the line of
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md):
ink dashes with the paper between them, from the theme, so it shows on
dark and light colors alike. A label such as "Majority: 316 of 630" sits
above the top bar when every bar has the same majority and total. When
they differ, each bar gets its own label at its right end. A number of
seats or a share (as in
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md))
sets another threshold, labeled "Threshold", for example "Threshold: 420
of 630" for `majority = 2/3`: only `majority = TRUE` is labeled
"Majority". A threshold above a bar's total is an error. The label is
0.8 times the theme's text size, in the theme's ink and font; set
`size`, `ink` or `family` to change it. `majority_label` and
`non_voting` work as in
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md):
with `non_voting`, the seats that do not vote are taken out of `total`
before the majority is worked out, and the label reads, for example,
"Majority: 320 of 639 voting seats" for 650 seats with
`non_voting = 11`.

One seat of 650 is too thin to see on a bar 3.5 inches wide, whatever
the tick looks like. To show whether a bar just reaches the majority,
label its end with the seats, for example "328 (+12)" from `total_seats`
and `seats_over_majority` of
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md).

## Tug of war

`layout = "tug"` pulls the two sides apart. The government stacks from
the left end of the bar and the opposition from the right end, each in
the order of the levels of `fill`, and the gap between them holds the
cross benches and the Speaker (centered in it) and any seats that the
data leaves out of `total` (vacancies, abstainers). Map `side` for every
party; it is never guessed, and a missing or unknown value is an error
of class `ggpolsci_error_side`.

With `majority`, two ticks cross each bar, at `need` seats from the left
end and at `need` seats from the right end, so either side can be read
against its own tick. For a simple majority the two ticks nearly meet in
the middle. A label after the end of the bar says how the government
stands: "Majority +12" when it has 12 seats more than it needs, or "23
short" when it needs 23 more (a threshold reads "Threshold +6"). A
`majority_label` template may hold `{need}`, `{total}`, `{government}`
and `{over}` (the government's seats over the need, below 0 when short).
The x axis runs past the chamber to make room for the label, so set the
breaks (as in the section "Share axis") to keep the axis to the chamber.

Each party keeps its own segment, keyed by the party, so a tug-of-war of
one coalition per state animates with
[`gganimate::transition_states()`](https://gganimate.com/reference/transition_states.html);
between two states, the labels show whole seats.

What this does not show: how members vote. The tug of war is a picture
of two sides; parties that cross the floor, abstain or support the
government from outside (use `status` for them) are not in it.

## Party names

Many party colors print as nearly the same gray. `labels = TRUE` writes
the name and the seats of each party in its segment, running up when the
segment is narrow, or the name alone. A name with no room is left out,
and a name stays clear of the majority tick. The name is the level of
`fill`; map `label` to write another text.

## Outline

Segments are outlined in the theme's paper. A party color that hardly
stands out from the paper (a WCAG contrast below 1.5, such as the black
of the CDU on a dark paper) gets a hairline outline in the ink instead,
on its segments and its legend key.

## Axis titles and small parties

The layer sets no axis titles: the x axis has none, and the y axis shows
the name of the column mapped to `y`. Set both with
[`ggplot2::labs()`](https://ggplot2.tidyverse.org/reference/labs.html),
for example `labs(x = "Seats", y = NULL)`, or `x = "Share of seats (%)"`
with `share = TRUE`.

A party with 1 seat of 630 is narrower than the outline between parties,
so it does not show in the bar. Name such parties in a label, or draw
the bars with `colour = NA`.

## Share axis

With `share = TRUE`, every bar runs from 0 to its seats as a percent of
its total, so bars of chambers of different sizes can be compared. The
tick sits at `100 * (need - 0.5) / total`. Without `total`, a bar always
runs to 100. Each bar still gets its own majority, so two chambers of
different sizes have ticks at nearly, but not exactly, the same place.
When each bar gets its own label, the x scale extends past 100 to make
room for the labels, so set the breaks (for example
`ggplot2::scale_x_continuous(breaks = seq(0, 100, by = 25))`) to keep
the ticks at 0 to 100.

## See also

[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)

## Examples

``` r
# two coalitions in the Bundestag of 2025 (630 seats); the parties are in
# left-right order, and SPD + B90/Gr (205 seats) falls short of the tick
coal <- data.frame(
  party = factor(c("SPD", "CDU/CSU", "B90/Gr", "SPD"),
                 levels = c("B90/Gr", "SPD", "CDU/CSU")),
  seats = c(120, 208, 85, 120),
  option = c("SPD + CDU/CSU", "SPD + CDU/CSU", "B90/Gr + SPD", "B90/Gr + SPD"),
  chamber = 630
)
ggplot2::ggplot(coal, ggplot2::aes(seats = seats, fill = party, y = option,
                                   total = chamber)) +
  geom_seatbar(majority = TRUE, labels = TRUE) +
  scale_fill_party(country = "DEU", name = "Party", check = FALSE,
                   extra = c("CDU/CSU" = "black")) +
  ggplot2::labs(x = "Seats", y = NULL)


# two chambers of different sizes as shares of their seats (made-up
# numbers); each bar gets its own label, so keep the breaks at 0 to 100
two <- data.frame(
  chamber = rep(c("Chamber A", "Chamber B"), each = 2),
  party = factor(rep(c("Left", "Right"), 2), levels = c("Left", "Right")),
  seats = c(330, 320, 300, 330)
)
ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, y = chamber)) +
  geom_seatbar(majority = TRUE, share = TRUE) +
  ggplot2::scale_x_continuous(breaks = seq(0, 100, by = 25)) +
  ggplot2::labs(x = "Share of seats (%)", y = NULL, fill = "Party")


# a tug of war: two possible governments in the Bundestag of 2025, the
# government from the left and the opposition from the right
de <- subset(elections_example, country == "DEU" & seats > 0)
de$party <- party_factor(de$party, country = "DEU")
two <- rbind(
  transform(de, option = "CDU/CSU + SPD",
            side = ifelse(party %in% c("CDU", "CSU", "SPD"),
                          "government", "opposition")),
  transform(de, option = "CDU/CSU + B90/Gr",
            side = ifelse(party %in% c("CDU", "CSU", "B90/Gr"),
                          "government", "opposition"))
)
ggplot2::ggplot(two, ggplot2::aes(seats = seats, fill = party, side = side,
                                  y = option)) +
  geom_seatbar(layout = "tug", majority = TRUE, labels = TRUE) +
  scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
  ggplot2::scale_x_continuous(breaks = seq(0, 600, by = 200)) +
  ggplot2::labs(x = "Seats", y = NULL)
```
