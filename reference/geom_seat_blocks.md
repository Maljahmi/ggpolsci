# Region blocks: seats by region and party, area equal to seats

A ggplot2 layer that draws a Marimekko of the seats of a parliament: one
column for each region, as wide as the region's seats, and inside it one
block for each party, as tall as the party's share of the region's
seats. The area of a block is therefore the party's seats in the region,
and the area of a column its seats. Map `x` to the region (or `y`, with
`orientation = "y"`), `fill` to the party and `weight` to the seats of
the party in the region. One row is one party in one region; a party
with no seats in a region has no block.

## Usage

``` r
geom_seat_blocks(
  mapping = NULL,
  data = NULL,
  ...,
  orientation = "x",
  order = c("seats", "lead_share", "data"),
  party_order = c("data", "left_right"),
  country = NULL,
  min_label = 0.01,
  labels = c("count", "share", "none"),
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
  the paper by default), `linewidth`, `size` (the text size of the
  labels, in mm) or `family`.

- orientation:

  `"x"` (the default) draws columns, with `x` the region; `"y"` draws
  rows, with `y` the region, for narrow pages.

- order:

  How to order the regions: `"seats"` (the default), `"lead_share"` or
  `"data"`. See the section "Order".

- party_order:

  How to order the blocks of a column: `"data"` (the default) or
  `"left_right"`.

- country:

  ISO 3166 alpha-3 code of the country of the parties, used by
  `party_order = "left_right"`.

- min_label:

  The share of all the seats (0 to 1) a block needs to be labeled. 0.01
  by default.

- labels:

  What a block says: `"count"` (the default, its seats), `"share"` (its
  share of the region) or `"none"`.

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

## Area is seats

The width of a column is its seats and the height of a block its share,
both on the data scale (seats on the long axis, a share from 0 to 1 on
the other), so `(xmax - xmin) * (ymax - ymin)` of every block in
[`ggplot2::layer_data()`](https://ggplot2.tidyverse.org/reference/ggplot_build.html)
is the party's seats in the region. The layer draws seats, not voters: a
region of 18 seats is narrow, whatever its population. Blocks are
outlined in the paper of the theme, with no gaps.

## Order

`order` sets the order of the regions: `"seats"` (the default) puts the
regions with most seats first, `"lead_share"` the regions where the
leading party has the highest share of the seats first, and `"data"`
keeps the order of the region scale (the order of the data for text, the
levels for a factor). The leading party is never a lumped row.
`party_order` sets the order of the blocks in a column, from the bottom
(or the left): `"data"` follows the levels of `fill`, and `"left_right"`
follows the left-right score of the party table (use `country` to say
which country's parties these are). A lumped party comes last.

## Labels

A block whose seats are at least `min_label` of all the seats gets a
label if the label fits in the block (measured with grid when the chart
is drawn): the party and its seats (`labels = "count"`) or its share of
the region (`"share"`). A block too narrow for that has the text running
up, then the name alone; a block with no room for its name has no label.
The names make the chart readable in black and white. Above each column
(or to the left of each row, with `orientation = "y"`) sits the name of
the region and its seat total, written on the side or cut down to the
total when the column is narrow. A column too narrow for even the total
is not labeled: use `orientation = "y"` on a narrow page, or read the
totals from the data. The hidden aesthetic `lumped` draws a pooled row
in gray, as in
[`geom_seat_vote()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_vote.md).

## Axes

The region is a position on a discrete axis, but the columns are placed
by their seats, so the discrete labels would not line up with them. The
layer names each region itself: hide the labels of the axis (for example
`theme(axis.text.x = element_blank(), axis.ticks.x = element_blank(), panel.grid.major.x = element_blank())`),
and set
`scale_y_continuous(expand = c(0, 0), breaks = seq(0, 1, by = 0.25))`:
the share axis runs to 1.3 to make room above the columns for their
names, so set its breaks to keep it to 0 to 1, and `expand = c(0, 0)`
for blocks that fill the panel. With `orientation = "y"` the share axis
reaches below 0 to make room for the labels, so set its breaks.

What this does not show: how many voters live in a region, or how the
seats were won. Width is seats, not voters. The chart has no uncertainty
and no time; compare two elections with two charts.

## See also

[`geom_seat_vote()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_vote.md),
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md),
[districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md)

## Examples

``` r
# the House of Commons of 2024 by region: constituencies won, by party
uk <- as.data.frame(table(region = districts_example$region,
                          party = districts_example$winner),
                    responseName = "seats")
uk <- uk[uk$seats > 0, ]
ggplot2::ggplot(uk, ggplot2::aes(x = region, weight = seats, fill = party)) +
  geom_seat_blocks() +
  ggplot2::scale_fill_manual(values = c(Lab = "#E4003B", Con = "#0087DC",
                                        LD = "#FAA61A", SNP = "#B8A700",
                                        Reform = "#12B6CF"),
                             na.value = "grey70") +
  ggplot2::scale_y_continuous(expand = c(0, 0), breaks = seq(0, 1, by = 0.25)) +
  ggplot2::labs(x = NULL, y = NULL, fill = "Party") +
  ggplot2::theme(axis.text.x = ggplot2::element_blank(),
                 axis.ticks.x = ggplot2::element_blank(),
                 panel.grid.major.x = ggplot2::element_blank())
```
