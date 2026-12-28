# Seat charts: one mark per seat on a half circle or a grid

A ggplot2 layer that draws one dot for each seat of a parliament, on
rows of a half circle, or one square per seat in a grid
(`type = "grid"`). Map `seats` to the number of seats and `fill` to the
party; both are required. Map `status` to fade the parties out of the
cabinet (see the section "Government status"), and `side` to place the
parties on Westminster benches (`type = "benches"`; see the section
"Benches"). Rows with a missing party or missing seats are dropped with
ggplot2's "Removed n rows" warning. `stat_parliament()` computes the
seat positions (`x`, `y`, `seat`, `row` and the dot `radius`) for
another geom, such as `geom = "point"` or `geom = "text"`.

## Usage

``` r
geom_parliament(
  mapping = NULL,
  data = NULL,
  ...,
  rows = NULL,
  majority = FALSE,
  majority_label = NULL,
  majority_style = c("ticks", "line"),
  non_voting = 0,
  type = c("arc", "grid", "benches"),
  flip = FALSE,
  ghost = c("none", "ring", "ticks"),
  labels = FALSE,
  shapes = FALSE,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE,
  key_glyph = NULL
)

stat_parliament(
  mapping = NULL,
  data = NULL,
  geom = "parliament",
  position = "identity",
  ...,
  rows = NULL,
  type = c("arc", "grid", "benches"),
  flip = FALSE,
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

  Other arguments passed on to the layer, such as `colour` (the dot
  outline, the theme's paper by default; `NA` for none), `linewidth`
  (the outline width, 0.2 by default), `alpha`, `size` (the text size of
  the majority label, in mm as in
  [`ggplot2::geom_text()`](https://ggplot2.tidyverse.org/reference/geom_text.html)),
  `family` (its font), `ink` (the color of the label and of the dashes
  of the line) or `paper` (the color of the band under the dashes).

- rows:

  The number of rows of dots or squares: one whole number of 1 or more,
  and no more than the seats. The default depends on the total number of
  seats; see
  [`parliament_layout()`](https://maljahmi.github.io/ggpolsci/reference/parliament_layout.md).

- majority:

  `TRUE` marks where a majority (more than half of the seats) is
  reached, with a label such as "Majority: 326 of 650". A number of
  seats, or a share between 0 and 1 (not 1) such as `2/3`, sets another
  threshold, labeled "Threshold". `FALSE` (the default) draws no line.
  See the section "Majority line".

- majority_label:

  The label of the majority line. `NULL` (the default) gives "Majority:
  N of M", or "Threshold: N of M" for a number. A text with `{need}` and
  `{total}`, a function of `need` and `total` that returns one string,
  or `FALSE` for no label.

- majority_style:

  How the half circle marks the majority: `"ticks"` (the default), two
  short ticks outside the seats, or `"line"`, a dashed line through the
  gaps between seats. The grid always draws its stepped line and the
  benches a label.

- non_voting:

  The number of seats that do not vote (0 by default). They are taken
  out of the total before the majority is worked out, and the default
  label reads "Majority: N of M voting seats".

- type:

  `"arc"` (the default) draws dots on a half circle; `"grid"` draws
  squares in a grid; `"benches"` draws the Westminster benches and needs
  `side` mapped. See the sections "Grid" and "Benches".

- flip:

  Only for `type = "benches"`: `TRUE` puts the government above the
  aisle. `FALSE` (the default) puts it below, on the Speaker's right.

- ghost:

  `"none"` (the default) draws no ring; `"ring"` draws the previous
  election from `aes(seats_prev = )` as a ring of faded wedges outside
  the half circle; `"ticks"` marks only its boundaries. See the section
  "Ghost parliament".

- labels:

  `TRUE` (or `"outside"`) writes each party's name and seats beside its
  seats, `"inside"` writes them inside the half circle, and `FALSE` (the
  default) writes none. See the section "Party names, shapes and black
  and white".

- shapes:

  `TRUE` draws the seats of each party with a mark of its own. `FALSE`
  (the default) draws dots, or squares in a grid.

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

- geom:

  The geom that draws the seats: `"parliament"` (the default) or another
  geom, such as `"point"`.

- position:

  A position adjustment to use on the data for this layer. This can be
  used in various ways, including to prevent overplotting and improving
  the display. The `position` argument accepts the following:

  - The result of calling a position function, such as
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html).
    This method allows for passing extra arguments to the position.

  - A string naming the position adjustment. To give the position as a
    string, strip the function name of the `position_` prefix. For
    example, to use
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html),
    give the position as `"jitter"`.

  - For more information and other ways to specify the position, see the
    [layer
    position](https://ggplot2.tidyverse.org/reference/layer_positions.html)
    documentation.

## Value

A list of a ggplot2 layer and a coord, which `+` adds to a plot.

## Seat order

Parties are seated from left to right in the order of the levels of the
`fill` column. A text column keeps the order in which the parties first
appear in the data, and the legend follows the same order as the seats.
To seat parties by ideology, make the party column with
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
as in the example below. `scale_fill_party(order = "left_right")` sorts
only the legend, not the seats. The colors and the legend come from the
usual fill scale, for example
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).

## Size and coord

The dots are sized in data units, so they grow and shrink with the
figure, and every dot sits whole inside its panel. The layer sets a
fixed aspect ratio (as
[`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html)
does). To use another coord, add it after `geom_parliament()`; one added
before it is replaced, with ggplot2's message about a coord already
present. A coord without `ratio = 1` stretches the half circle; the dots
stay round and do not overlap. The coord must be Cartesian, such as
[`ggplot2::coord_cartesian()`](https://ggplot2.tidyverse.org/reference/coord_cartesian.html)
or
[`ggplot2::coord_fixed()`](https://ggplot2.tidyverse.org/reference/coord_fixed.html);
[`coord_polar()`](https://ggplot2.tidyverse.org/reference/coord_radial.html)
and
[`coord_flip()`](https://ggplot2.tidyverse.org/reference/coord_flip.html)
are errors. With facets, keep the scales fixed: free scales need a coord
without a fixed ratio, which stretches the half circle.

## One dot per seat

Map `id` and each row is one seat (`seats` is 1, or left out). `id` is a
key that never changes, such as a constituency code, and it becomes the
`group` of the seat, so a seat keeps its identity from one panel or one
state of an animation to the next (the key is the position of the id
among all the ids of the layer, so a seat absent from one state does not
shift the others). Other mapped aesthetics come from the seat's own row,
not from the party's first row. A repeated `id` in a panel or state,
`seats` other than 1, `type = "benches"`, a `ghost` ring (not supported
with `id` yet: use per-party rows with `seats` and `seats_prev` for a
ghost ring), and states with different numbers of seats are errors of
class `ggpolsci_error_ids`; a seat that is vacant in one state needs a
row of its own, with a level such as "Vacant".

Seats go to parties in the order of the levels of `fill`. Inside a
party, `rank` (numbers, lowest first; by default the order of the rows)
orders the seats, and seat k of the chamber takes slot k of
[`parliament_layout()`](https://maljahmi.github.io/ggpolsci/reference/parliament_layout.md).
A useful rank puts the closest seats of each party at the edge toward
the party they would lose to, so seats that flip move a short way: for
example `ifelse(party_on_the_left, -margin, margin)`.

`marginal` (numbers from 0 to 1, or `TRUE` and `FALSE`) draws a seat as
a ring: 0 is solid, 1 a ring with the fill mixed to the paper and the
outline in the seat's color (the ink, where that color is too pale to
show against the paper). The shape carries the information, so the chart
reads in grayscale. It is a number so that it tweens in an animation.
You choose the cut, for example `marginal = margin < 5`; label the unit
of the margin (points of the valid votes, not votes). Seats are laid out
by party block, not by place, and a swing is a what-if, not a forecast:
say so on the chart. See
[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
with `by = "district"` for the winner of each seat at a swing, and the
article "A living parliament".

## Facets, repeated rows and checks

Each panel of a faceted chart is laid out on its own, with its own
number of rows. Panels with no seat rows are drawn empty. Seats of rows
with the same party in one panel are added up, and one message names
those parties. To show separate elections or chambers, use
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html).
Use
[`parliament_layout()`](https://maljahmi.github.io/ggpolsci/reference/parliament_layout.md)
to get the positions without a plot.

Seats must be whole numbers of 0 or more, and a panel with seat rows
needs at least one seat. `NA` seats are dropped with a warning, and
parties with 0 seats are dropped without one (they keep their wedge in a
ghost ring; see the section "Ghost parliament"). Vote shares given by
mistake (fractions) are an error, and so are more `rows` than a panel
has seats.

Other mapped aesthetics, such as `colour`, `alpha` or `linewidth`, are
taken from each party's first row in the panel.

## Majority line

`majority = TRUE` marks where a majority is reached. A majority is more
than half of the seats: `floor(seats / 2) + 1`, so 326 of 650. Count
that many seats in seat order, from the left end of the arc. On the half
circle, `majority_style = "ticks"` (the default) draws two short ticks
at the gap after the last of them, one outside the outer row and one
inside the inner row, with a label such as "Majority: 326 of 650" under
the inner tick; nothing is drawn over the seats.
`majority_style = "line"` draws a dashed line that runs through the gaps
between seats across all the rows, with the label at the bottom of the
half circle. Seats are ordered by angle, so the mark is at the middle
when a middle seat reaches the majority, and just right of it otherwise.
Seats at the same angle count from the inner row out, so the label tells
you how far to count: parties seated together from the left edge have a
majority when they hold at least that many seats.

A number sets another threshold: a number of seats (`majority = 434`) or
a share between 0 and 1 (not 1), rounded up to whole seats
(`majority = 2/3` gives 434 of 650). Its label says "Threshold", for
example "Threshold: 434 of 650", so that a two-thirds line is not read
as a simple majority; only `majority = TRUE` is labeled "Majority".
`majority = 1` is an error, because it would mean one seat, not all
seats. With facets, each panel gets its own line and label. A threshold
above a panel's seats is an error. The label is 0.8 times the theme's
text size; set `size` to change it.

`non_voting` takes seats that do not vote, such as a Speaker or members
who do not take their seats, out of the count before the majority is
worked out. In the House of Commons, 650 seats less the Speaker, the
three deputy speakers and Sinn Fein's 7 members who do not take their
seats is `non_voting = 11`: a majority is more than half of the 639
voting seats, and the label reads "Majority: 320 of 639 voting seats" (a
threshold reads "Threshold: ... voting seats"). The line still counts
seats from the left end, so seat the non-voting members at the right
end, for example as the last level of `fill`. The deputy speakers belong
to a party's row, so they cannot sit at the right end: the line can then
be off by up to their number of seats.

`majority_label` changes the label. A text with `{need}` and `{total}`
has them replaced by the numbers (`total` is the voting seats), for
example `majority_label = "{need} seats for a majority"`. A function
gets the two numbers and returns one string. `FALSE` draws the line with
no label.

## Grid

`type = "grid"` draws the seats as squares in a grid instead of dots on
a half circle. The grid has `ceiling(sqrt(seats / 2))` rows by default,
and seats fill it column by column from the left, each column from the
top down. The legend keys are squares too. With `majority`, a dashed
line steps between the seat that reaches the majority and the next one,
and the label sits centered under the grid, on two lines when one is too
wide. Each panel of a faceted chart gets its own grid.

## Government status

Map `status` to show who governs: `TRUE` for parties in the cabinet and
`FALSE` for the rest, or a factor (or text) with the values `"cabinet"`,
`"support"` (such as confidence-and-supply partners) and `"opposition"`.
Cabinet seats keep the party color. Support seats are mixed 0.35 of the
way toward the theme's paper, and opposition seats 0.65 of the way, so
they still show their party but step back. Mixing (not transparency)
prints the same on screen, in a PDF and on paper. Every party needs a
status: `NA` or another value is an error of class
`ggpolsci_error_status`. The legend keys are not faded, so the legend
still names the parties in their own colors.

The readability check of
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
looks at the party colors, not at the faded ones: faded seats are meant
to be paler, and the check does not flag them.

## Benches

`type = "benches"` draws the chamber in the Westminster style: the
Speaker at the left end, the government and the opposition on two long
benches facing each other across an aisle, and the cross benches at the
far end, facing the Speaker. Map `side` to `"government"`,
`"opposition"`, `"cross"` or `"speaker"` for every party. Nothing is
guessed: without `side`, or with a missing or other value, or with two
sides for one party, the layer stops with an error of class
`ggpolsci_error_side`.

- The two long benches have the same length. Their depth is set by their
  seats: `rows` is the depth of the larger side (by default about the
  square root of a quarter of its seats), and the smaller side is only
  as deep as its seats need.

- The government sits on the Speaker's right. The Speaker faces down the
  chamber, toward the right of the chart, so the government is below the
  aisle; `flip = TRUE` puts it above.

- The parties of a side sit together, in the order of the levels of
  `fill`, and fill their bench column by column from the Speaker's end,
  each column from the aisle out.

- The seats are squares, as in the grid, and so are the legend keys.

- With `majority`, there is no line: a label under the benches says, for
  example, "Government 411, majority of 183". The majority is the
  government's seats less all the other voting seats (`non_voting` seats
  do not count): twice its seats minus the voting seats, so it is not
  its seats minus the whole opposition when some members do not vote;
  when the government is short, the label reads, for example,
  "Government 300, 20 short of a majority". A threshold reads
  "Government 420, threshold 434: 14 short". A `majority_label` template
  may also hold `{government}` (the government's seats) and `{over}`
  (its seats over the need, below 0 when short).

- Seats with `side = "speaker"` are counted like any other seat. To take
  them out of the majority, count them in `non_voting`.

What this does not show: how members vote. The benches show where the
parties sit, as given in `side`; they say nothing about rebels, free
votes or parties that vote with the other side.

## Ghost parliament

`ghost = "ring"` adds the previous election as a thin ring outside the
half circle. Map `seats_prev` to each party's seats at the previous
election. The ring has one wedge per party, in the same party order as
the seats, and each wedge's angle is the party's share of the previous
total: the ring compares the sizes of blocks, so it stays right when the
chamber changed size (the Bundestag had 736 seats after 2021 and 630
after 2025). The wedges are the party colors mixed 0.65 of the way
toward the theme's paper, outlined like the seats.

- No wedge belongs to a seat: the seat in a given place now is not the
  seat that was in that place before, so do not read a dot against the
  ring beside it.

- A party with seats before and none now keeps its wedge: keep its row
  in the data with `seats = 0`. `seats_prev` of `NA` counts as no seats
  before (a new party). Seats of repeated rows are added up.

- `ghost = "ticks"` draws only short ink ticks at the boundaries between
  the previous parties, with no colors: for small print and grayscale.

- The ring works on the half circle only (`type = "arc"`). Without
  `seats_prev`, or with a panel with no previous seats, the layer stops
  with an error of class `ggpolsci_error_ghost`.

- [`ggplot2::layer_data()`](https://ggplot2.tidyverse.org/reference/ggplot_build.html)
  has one more row per party for the ring, with `ghost = TRUE`.

Say what the ring is in the caption: the previous total and the basis of
the previous seats (the `basis_prev` column of
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)),
as in the example below. UK seats of 2019 are on the old boundaries, so
they are not the "notional" change the press reports.

What this does not show: where seats moved. The ring and the dots
compare each party's share then and now; they say nothing about which
seats changed hands, or about voters moving between parties.

## Party names, shapes and black and white

Many party colors print as nearly the same gray. `labels = TRUE` writes
each party's name and seats next to its seats: around the half circle,
above the grid (below it for a party with seats only in the bottom row),
or on the outer side of the benches. The chart then needs no legend: add
`guide = "none"` to the fill scale. The name is the level of `fill`; map
`label` to write another text, for example when `fill` is an ID.

Names are measured when the chart is drawn. They keep their distance,
with a thin line to the seats when a name has to move; when they do not
all fit, they go without the seat counts, and then without the smallest
parties. A party with no seat in the row beside the names gets none,
because its name would point at another party's seats. With many small
parties, lump them first with
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md),
or keep the legend.

`labels = "inside"` puts the names inside the half circle, which leaves
the outside free for
[`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md).
With a ghost ring, the names of the seats are always inside and those of
the ring outside, with the seats of the previous election. The majority
tick is then outside and its label under the half circle; with names
outside, only the inner tick is drawn.

`shapes = TRUE` gives each party a mark of its own, so the edge between
two parties shows without color: circle, triangle, square, triangle
pointing down and diamond, then the same five hollow (the marks come
back with the eleventh party). A party keeps its mark in every facet.
With `status`, the parties out of the cabinet are hollow instead of
faded, so who governs shows in black and white too. The legend keys are
plain squares of the color, so use `labels = TRUE` with it.

## Same name in ggpol

The ggpol package also has a function called `geom_parliament()`. If you
load both packages, the one attached last hides the other. Call
`ggpolsci::geom_parliament()` to be sure you get this one.

## Theme, outline and majority line

The chart takes its look from the theme, through the `paper`, `ink` and
`family` of
[`ggplot2::theme()`](https://ggplot2.tidyverse.org/reference/theme.html)'s
`geom` element (ggplot2 4.0). Each dot has a thin outline
(`linewidth = 0.2`) in the paper color, and so has the legend key, so on
any background the outline reads as a small gap. It keeps neighboring
dots apart where two parties meet, also when their colors look alike or
print as the same gray, and it stays thin enough for a 650-seat chart
3.5 inches wide. When the paper is `NA` or transparent, as in
[`ggplot2::theme_void()`](https://ggplot2.tidyverse.org/reference/ggtheme.html),
the outline is white. A party color that hardly stands out from the
paper (a WCAG contrast below 1.5, such as the black of the CDU on a dark
paper, or a pale yellow on white) gets a hairline outline in the ink
instead, on its seats and its legend key, so its seats keep their shape.
The majority line is ink dashes over a wider band of the paper, so it
shows on dark and light colors alike, and the label is in the ink color
and the theme's font. For a dark chart, use for example
`theme_polsci(ink = "grey90", paper = "grey10")`.

To set them for one layer, give `colour` (the outline; `NA` for none, or
`"grey25"` for a dark one around pale colors), `ink`, `paper` (the band)
or `family` to the layer.

## See also

[`parliament_layout()`](https://maljahmi.github.io/ggpolsci/reference/parliament_layout.md),
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)

## Examples

``` r
# five parties typed in: the seats are drawn in the order of the rows
uk <- data.frame(party = c("Lab", "Con", "LD", "SNP", "GP"),
                 seats = c(411, 121, 72, 9, 4))
ggplot2::ggplot(uk, ggplot2::aes(seats = seats, fill = party)) +
  geom_parliament(majority = TRUE) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()


# party_factor() puts the parties in left-to-right order, so the seats run left to right
ggplot2::ggplot(uk, ggplot2::aes(seats = seats,
                                 fill = party_factor(party, country = "GBR"))) +
  geom_parliament(majority = TRUE) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()


seats <- data.frame(party = c("A", "B", "C"), n = c(40, 20, 40))

# the same seats on a grid, on a dark theme
ggplot2::ggplot(seats, ggplot2::aes(seats = n, fill = party)) +
  geom_parliament(type = "grid", majority = TRUE) +
  theme_polsci(ink = "grey90", paper = "grey10")


# the seats as points, from stat_parliament()
ggplot2::ggplot(seats, ggplot2::aes(seats = n, fill = party)) +
  stat_parliament(geom = "point", shape = 21, size = 3) +
  theme_seats()


# Germany, 2025: the cabinet (CDU, CSU and SPD) in full color, the other
# parties faded toward the paper
de <- subset(elections_example, country == "DEU" & seats > 0)
de$cabinet <- de$party %in% c("CDU", "CSU", "SPD")
ggplot2::ggplot(de, ggplot2::aes(seats = seats, status = cabinet,
                                 fill = party_factor(party, country = "DEU"))) +
  geom_parliament(majority = TRUE) +
  scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
  theme_seats()


# United Kingdom, 2024, on Westminster benches: Labour governs, the
# Speaker sits at the head, and 11 seats do not vote (the Speaker, the
# three deputy speakers and the 7 members of Sinn Fein)
uk <- subset(elections_example, country == "GBR" & seats > 0)
uk$side <- ifelse(uk$party == "Lab", "government",
                  ifelse(uk$party == "Speaker", "speaker", "opposition"))
ggplot2::ggplot(uk, ggplot2::aes(seats = seats, side = side,
                                 fill = party_factor(party, country = "GBR"))) +
  geom_parliament(type = "benches", majority = TRUE, non_voting = 11) +
  scale_fill_party(country = "GBR", name = "Party", check = FALSE) +
  theme_seats()
#> party_factor(): 3 parties not found: Independent, TUV, Speaker. Check the spelling; ?party_table says which parties are included.
#> 4 parties (All, DUP, Reform, SF) have family-level left-right scores, not expert scores; their order may not be meaningful.
#> scale_fill_party(): 1 party not found: TUV. Check the spelling; ?party_table says which parties are included.


# Germany, 2025, with the seats of 2021 as a ring: the FDP (92 seats in
# 2021, none in 2025) keeps its row with seats = 0, so its wedge shows
de <- subset(elections_example, country == "DEU" & !lumped &
               (seats > 0 | seats_prev %in% 1:1000))
prev_total <- sum(de$seats_prev, na.rm = TRUE)
ggplot2::ggplot(de, ggplot2::aes(seats = seats, seats_prev = seats_prev,
                                 fill = party_factor(party, country = "DEU"))) +
  geom_parliament(ghost = "ring", majority = TRUE) +
  scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
  ggplot2::labs(caption = paste0("Ring: seats after the 2021 election\n(",
                                 prev_total, " seats; ",
                                 unique(de$basis_prev), " results)")) +
  theme_seats()


# For black and white: names beside the seats, and a shape for each party
de <- subset(de, seats > 0)
ggplot2::ggplot(de, ggplot2::aes(seats = seats,
                                 fill = party_factor(party, country = "DEU"))) +
  geom_parliament(majority = TRUE, labels = TRUE, shapes = TRUE) +
  scale_fill_party(country = "DEU", check = FALSE, guide = "none") +
  theme_seats()


# The majority as a dashed line through the gaps between seats
ggplot2::ggplot(de, ggplot2::aes(seats = seats,
                                 fill = party_factor(party, country = "DEU"))) +
  geom_parliament(majority = TRUE, majority_style = "line") +
  scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
  theme_seats()
```
