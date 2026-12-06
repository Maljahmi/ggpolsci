# Votes to seats: each party's share of the votes against its share of the seats

A ggplot2 layer that compares, party by party, the share of the votes
with the share of the seats. Map `votes` to the votes (or the vote
shares), `seats` to the seats and `fill` to the party; all three are
required. Every party in the data is drawn, parties with no seats
included: a party that won 5% of the votes and no seat is an arrow that
ends at 0.

## Usage

``` r
geom_seat_vote(
  mapping = NULL,
  data = NULL,
  ...,
  style = c("arrows", "scatter", "ribbon"),
  indices = NULL,
  min_label = 0.03,
  labels = TRUE,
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

  Other arguments passed on to the layer, such as `linewidth`, `size`
  (the text size of the labels, in mm), `family` or `ink` and `paper`
  (the theme's, by default).

- style:

  `"arrows"` (the default), `"scatter"` or `"ribbon"`. See the section
  "Styles".

- indices:

  `NULL` (the default) or names of indices from
  [`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)
  to print on the chart: `"gallagher"`, `"lh"`, `"enp"`, `"golosov"` or
  `"largest_seat_bonus"`.

- min_label:

  The share of the votes or the seats (0 to 1) below which a party is
  not named in the scatter and ribbon styles. 0.03 by default.

- labels:

  `TRUE` (the default) names the parties; `FALSE` leaves out the party
  labels (and the note on the small parties), for an animation or a
  chart you label yourself.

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

## Styles

- `style = "arrows"` (the default): one row for each party, with an
  arrow from its share of the votes to its share of the seats. Rows are
  sorted by the gap (seats minus votes, in percentage points), so the
  biggest winner of the system is on top and the biggest loser at the
  bottom. The y axis holds the rank, not a scale: the rows are labeled
  in the chart, so hide the axis
  (`theme(axis.text.y = element_blank())`).

- `style = "scatter"`: the share of the votes on x and of the seats on
  y, with the 45-degree line of proportionality and a stem from each
  party to the line. A party above the line has more seats than votes.
  Parties above `min_label` are named.

- `style = "ribbon"`: a bar of the votes on the left, a bar of the seats
  on the right and a ribbon from each party's share of the votes to its
  share of the seats. Both bars hold the parties in the same order, the
  order of the levels of `fill`. A party with no seats pinches to a
  point at the seats bar and is labeled "0 seats". Ribbons are mixed
  toward the paper of the theme, not made see-through. The x axis holds
  the layout, so replace its labels, for example
  `scale_x_continuous(breaks = c(1.55, 5.05), labels = c("Votes", "Seats"))`.
  Name the two bars in the caption, and say "shares, not transfers": a
  ribbon joins a party's share of the votes to its share of the seats,
  it does not follow voters.

## Shares

Shares are of the sum of `votes` and of `seats` in each panel (or state
of an animation), a lumped row included. Map `votes` to the votes rather
than to rounded vote shares when you have them. Rows with missing votes
or seats are removed by ggplot2 (with `na.rm = TRUE` without a warning),
so a party that did not run in one election is left out of it.

## Lumped rows

The hidden aesthetic `lumped` (`TRUE` for a pooled row such as "Others")
draws that row in a neutral gray, puts it last, and keeps it in the
denominators. A lumped row is never ranked by its gap and never a party.
A row named "Others" is not lumped unless `lumped` is mapped (unlike in
[`largest_party()`](https://maljahmi.github.io/ggpolsci/reference/largest_party.md)
and
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md),
which lump it by name). It needs no scale and has no legend. Legend keys
follow the fill scale.

## Labels

Labels are drawn only when they fit, measured with grid when the chart
is drawn: a long label falls back to a short one, and a label that does
not fit at all is left out. In the ribbon style, parties under
`min_label` (a share of 0 to 1, 0.03 by default) on both bars are not
labeled, and a line "N parties under 3%" says how many there are.

With `indices`, a line such as "Gallagher 23.6; ENP 4.7-4.9 votes, 2.2
seats" from
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)
is added to the chart. The names are `"gallagher"`, `"lh"`, `"enp"`,
`"golosov"` and `"largest_seat_bonus"`. With lumped rows, the effective
number of parties is given as a range (the lower bound treats the lumped
rows as one party), as in `election_indices(others = "bounds")`.

## Animation

Each party keeps a `group` from its place among the levels of `fill`, so
[`gganimate::transition_states()`](https://gganimate.com/reference/transition_states.html)
moves the same party from one state to the next. Use the same factor
levels in every state.

What this does not show: how many voters stood behind a seat, or where a
party's voters went. Vote shares are of the votes counted for the listed
parties; seats are the seats won, not the seats held later.

## See also

[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md),
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)

## Examples

``` r
gb <- subset(elections_example, country == "GBR")
gb$party <- party_factor(gb$party, country = "GBR")
#> party_factor(): 7 parties not found: Independent, TUV, Speaker, WPB, SGP, SDP, Others. Check the spelling; ?party_table says which parties are included.

# arrows from the share of the votes to the share of the seats
ggplot2::ggplot(gb, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                 lumped = lumped)) +
  geom_seat_vote(indices = c("gallagher", "enp")) +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  ggplot2::labs(x = "Share (%)", y = NULL) +
  ggplot2::theme(axis.text.y = ggplot2::element_blank(),
                 axis.ticks.y = ggplot2::element_blank())
#> scale_fill_party(): 4 parties not found: SDP, SGP, TUV, WPB. Check the spelling; ?party_table says which parties are included.


# the same election as ribbons between two bars
ggplot2::ggplot(gb, ggplot2::aes(votes = votes, seats = seats, fill = party,
                                 lumped = lumped)) +
  geom_seat_vote(style = "ribbon") +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  ggplot2::scale_x_continuous(breaks = c(1.55, 5.05),
                              labels = c("Votes", "Seats")) +
  ggplot2::labs(x = NULL, y = "Share (%)",
                caption = "Shares, not transfers.")
```
