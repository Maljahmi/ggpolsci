# Plot the result of seat_flow()

Draws a
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
result as one ggplot. The chart shows seats, not voters: it says who won
each seat before and now, not that voters changed their vote. The
colors, the paper and the ink follow the theme. Set the look with the
`theme` argument; the plot applies it and then hides the grid lines.
Adding a complete theme afterwards brings the grid back.

## Usage

``` r
# S3 method for class 'ggpolsci_seat_flow'
autoplot(
  object,
  type = c("flow", "matrix"),
  country = NULL,
  labels = TRUE,
  theme = theme_polsci(),
  view = c("all", "changed"),
  periods = c("Before", "Now"),
  lump = 0,
  ...
)
```

## Arguments

- object:

  A result of
  [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md).

- type:

  `"flow"` (the default) or `"matrix"`.

- country:

  The country used to find the party colors. `NULL` (the default) uses
  the one that
  [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
  kept in the result.

- labels:

  Whether the flow labels its blocks with the party and its seats, and
  its ribbons with their counts (default `TRUE`). Not used by the
  matrix.

- theme:

  A complete ggplot2 theme,
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  by default. The paper and ink of the theme are those of the plot.

- view:

  `"all"` (the default) for all the seats, or `"changed"` for only the
  seats that changed hands. See the Views section. Not used by the
  matrix.

- periods:

  The labels of the two elections, before and now, such as
  `c("2019", "2024")`. The default is `c("Before", "Now")`.

- lump:

  Parties with fewer seats than this, both before and now, are drawn
  together as "Other" (default 0: none). It keeps a flow with many small
  parties readable. A seat that went from one of them to another still
  counts as a change of hands.

- ...:

  Not used.

## Value

A ggplot object.

## Types

- `"flow"` (the default): two columns of party blocks, the seats before
  on the left and now on the right. The parties are in the same order on
  both sides, the order in which the ribbons cross least (with up to 6
  parties every order is tried; ties keep the party with most seats at
  the bottom). "Other", the independents, the Speaker, "New seat" and
  "Abolished" stay at the top. A ribbon joins the blocks for each pair
  of parties. Ribbons of seats a party held are pale, in the party's
  color; ribbons of seats that changed hands are drawn in the color of
  the party that took the seat. Changes of fewer than 1.5% of the seats
  are fainter and have no label, so that the large moves stand out; the
  caption says so. Among those, the seats in redrawn districts are
  outlined in the ink, so a reader can see how many of the changes may
  be due to new maps. Ribbons of new seats and of abolished seats are
  not changes of hands: they are drawn in the neutral shade of "New
  seat" or "Abolished", fainter, with no outline. Each block is labeled
  with the party and its seats (when the labels of a side cannot all
  fit, only its blocks of 2% of the seats or more). The ribbons carry
  labels on their middle: "Rep to Dem 11 (7 redrawn)" in bold for seats
  that changed hands, and "Dem kept 204" in plain text for held seats of
  1.5% of the seats or more. When they cannot all fit, the held labels
  go first, then all of them.

- `"matrix"`: a table of the party before (rows) by the party now
  (columns), with the seats in each cell. Seats that changed hands are
  filled in the color of the party that took them; seats that were held
  (the diagonal) are in a muted fill. Better than the flow when there
  are many parties.

## Views

`view = "changed"` draws only the seats that changed hands: the left
side is the party that lost each seat and the right side the party that
won it, so the two sides may have different orders (each is sorted to
make the ribbons cross less). It shows where the changes went without
the large ribbons of seats that stayed put. With no seat that changed
hands, the full flow is drawn, with a message.
[`seat_flow_widget()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow_widget.md)
draws both views in one interactive chart, with buttons to switch.

## Colors

The party colors come from
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
looked up with
[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md).
The country is the one given to
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md),
kept with the result (it is lost when a row subset or a dplyr verb makes
a new data frame, and then `country` here gives it again). Parties that
are not found are gray, with the usual message. "New seat", "Abolished",
"Other", "Independent", "Ind" and "Speaker" are not parties: they get
fixed shades of the theme's ink, and no message.

## Redrawn districts

With `redrawn` in
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md),
the flow outlines the seats that changed hands in redrawn districts (the
seats held in them are not outlined) and the caption counts them.
Without `redrawn`, the caption says nothing about redrawn districts. A
flip in a redrawn district is the same district number under a new map,
and may follow the map more than the voters. In
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md)
these are AL, GA, LA, NC and NY; in Georgia GA-06 and GA-07 were
renumbered.

## See also

[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)

Other seat flow:
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md),
[`seat_flow_widget()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow_widget.md)

## Examples

``` r
flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
                  country = "USA", redrawn = redrawn)
ggplot2::autoplot(flow)

ggplot2::autoplot(flow, periods = c("2022", "2024"))

ggplot2::autoplot(flow, view = "changed", periods = c("2022", "2024"))

ggplot2::autoplot(flow, type = "matrix")
```
