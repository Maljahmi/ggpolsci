# Coalition brackets around a seat chart

A ggplot2 layer that draws a bracket outside the half circle of
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
for each coalition: an ink arc over the seats of its member parties,
with a tick at each end, and a label with the seat arithmetic, such as
"328 of 630, +12 over". Brackets of different coalitions sit on their
own radii, stacked outward, so overlapping alternatives can be compared.

## Usage

``` r
geom_parliament_bracket(
  mapping = NULL,
  data = NULL,
  ...,
  parliament,
  rows = NULL,
  label = "{seats} of {total}",
  noncontiguous = c("split", "error"),
  max_brackets = 3,
  ghost = c("none", "ring", "ticks"),
  na.rm = FALSE,
  show.legend = FALSE,
  inherit.aes = FALSE
)
```

## Arguments

- mapping:

  Set of aesthetic mappings made with
  [`ggplot2::aes()`](https://ggplot2.tidyverse.org/reference/aes.html):
  `bloc`, `party` and `seats` are required; `need` and `total` are
  optional (see the section Data).

- data:

  A data frame with one row per coalition and member party, such as the
  output of
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md).

- ...:

  Other arguments passed on to the layer, such as `colour` (the ink of
  the arcs), `linewidth`, `size` (the label's text size, in mm as in
  [`ggplot2::geom_text()`](https://ggplot2.tidyverse.org/reference/geom_text.html))
  or `family`.

- parliament:

  The whole chamber: a data frame with the party and seats columns of
  the mapping, or a named vector of seats in seat order. See the section
  Layout.

- rows:

  The number of rows of the seat chart, as given to
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md):
  one whole number of 1 or more, or `NULL` (the default) for the same
  default.

- label:

  The label of each bracket: a template (see the section Labels), or
  `FALSE` for none.

- noncontiguous:

  `"split"` (the default) draws a coalition whose parties are not seated
  together as one arc per run, joined by a dotted arc; `"error"` makes
  it an error.

- max_brackets:

  The most coalitions to draw: one whole number of 1 or more (3 by
  default).

- ghost:

  `"none"` (the default), `"ring"` or `"ticks"`: set it to the `ghost`
  of the
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  layer, and the brackets start outside the ghost ring instead of
  running through it.

- na.rm:

  If `FALSE` (the default), rows with missing values are removed with a
  warning; if `TRUE`, without one.

- show.legend:

  logical. Should this layer be included in the legends? `NA`, the
  default, includes if any aesthetics are mapped. `FALSE` never
  includes, and `TRUE` always includes. It can also be a named logical
  vector to finely select the aesthetics to display. To include legend
  keys for all levels, even when no data exists, use `TRUE`. If `NA`,
  all levels are shown in legend, but unobserved levels are omitted.

- inherit.aes:

  If `FALSE` (the default), the layer does not use the plot's mapping,
  which is usually that of the seats.

## Value

A list of a ggplot2 layer and a coord, which `+` adds to a plot.

## Data

`data` has one row per coalition and member party, as the output of
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
has. Map `bloc` to the coalition (`coalition` in that output), `party`
to the member party and `seats` to its seats. Optional aesthetics:
`need`, the seats the coalition needs (by default more than half of the
chamber; map the `need` column of
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
for a threshold), and `total`, the chamber's seats (such as
`chamber_seats`), which is then checked against `parliament`.

To keep the CDU and the CSU as one actor, make the coalitions with
`coalition_options(blocs = list("CDU/CSU" = c("CDU", "CSU")))`: each
coalition with the bloc then holds both parties, each with its own
seats.

## Layout

A layer cannot see the seats of another layer, so `parliament` gives the
whole chamber again: the same data as the
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
layer (a data frame where the `party` and `seats` of the mapping, or
columns of those names, give each party's seats), or a named vector of
seats in seat order. The brackets are laid out on the same half circle,
with the same `rows`, so give `rows` here when you give it to
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md).
Parties are seated in the order of the levels of the party column (or of
first appearance, for text): use the same factor, for example from
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
in both layers. The layer cannot see the other layer, so it cannot check
`rows`, `type` or `non_voting`: the brackets fit only a `type = "arc"`
chart (the default) with the same `rows`, and a chart drawn with another
`type` or other `rows` puts the arcs between the wrong seats. A member
party missing from `parliament`, seats that differ from it, or a `total`
that differs from its seats is an error of class
`ggpolsci_error_layout_mismatch`.

Each end of a bracket sits halfway between the last seat of one party
and the first seat of the next, so the bracket covers the member
parties' dots exactly.

## Parties not seated together

When the members of a coalition do not sit next to each other (parties
with no seats do not count), the bracket is split into one arc per run
of neighboring members, joined by a dotted arc over the parties between
them, and the label goes on the run with the most seats. A dotted
stretch therefore skips parties outside the coalition. With
`noncontiguous = "error"`, such a coalition is an error of class
`ggpolsci_error_bracket_split`. Coalitions from
`coalition_options(type = "connected")`, seated in left-right order with
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
are seated together.

## Labels

`label` is a template with `{seats}` (the coalition's seats), `{total}`
(the chamber's seats), `{need}`, `{over}` (seats over the need, below 0
when short) and `{bloc}` (the coalition's name). Unless it holds
`{over}`, the label goes on with the margin: "+12 over" or "4 short".
`FALSE` draws no label. The label sits on the bracket, at the middle of
its longest run, on a patch of the paper. Numbers are rounded, so the
frames between two states of an animation show whole seats.

The brackets take the room outside the seats. To name the parties too,
use `geom_parliament(labels = "inside")`.

At most `max_brackets` coalitions are drawn (3 by default; 2 is better
on a chart 3.5 inches wide): the first ones in the order of the levels
of `bloc`, with one message naming how many were left out.

What this does not show: whether a coalition can or will form. A bracket
adds up seats; it says nothing about policy, about parties that will not
work together (such as a cordon sanitaire), or about which coalition is
likely.

## Theme

The brackets and labels are in the theme's ink, and the patch under a
label in its paper (the `geom` element of
[`ggplot2::theme()`](https://ggplot2.tidyverse.org/reference/theme.html),
ggplot2 4.0), so they read the same in grayscale. Give `colour`,
`linewidth`, `size` or `family` to the layer to change them.

## See also

[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md),
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)

Other coalitions:
[`autoplot.ggpolsci_coalitions()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_coalitions.md),
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md),
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md),
[`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md)

## Examples

``` r
# Germany, 2025: the smallest coalitions without the AfD, with the CDU and
# the CSU as one bloc, over the Bundestag in left-right order
de <- subset(elections_example, country == "DEU" & seats > 0)
de$party <- party_factor(de$party, country = "DEU")
co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                        blocs = list("CDU/CSU" = c("CDU", "CSU")))
ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
  geom_parliament(labels = "inside") +
  geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party,
                                       seats = seats),
                          data = co, parliament = de) +
  scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
  ggplot2::theme_void()
```
