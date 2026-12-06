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

- ...:

  Not used.

## Value

A ggplot object.

## Types

- `"flow"` (the default): two columns of party blocks, the seats before
  on the left and now on the right, with the same party order on both
  sides (the party with most seats at the bottom). A ribbon joins the
  blocks for each pair of parties. Ribbons of seats a party held are
  faint, in the party's color; ribbons of seats that changed hands are
  drawn in the color of the party that took the seat. Among those, the
  seats in redrawn districts are outlined in the ink, so a reader can
  see how many of the changes may be due to new maps. Ribbons of new
  seats and of abolished seats are not changes of hands: they are drawn
  in the neutral shade of "New seat" or "Abolished", fainter, with no
  outline. Blocks of 2% of the seats or more are labeled with the party
  and its seats, and each pair of parties with seats that changed hands
  has a count on its ribbon (such as "11 Rep to Dem, 7 redrawn"); the
  counts are left out when there are too many to fit.

- `"matrix"`: a table of the party before (rows) by the party now
  (columns), with the seats in each cell. Seats that changed hands are
  filled in the color of the party that took them; seats that were held
  (the diagonal) are in a muted fill. Better than the flow when there
  are many parties.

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
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)

## Examples

``` r
flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
                  country = "USA", redrawn = redrawn)
ggplot2::autoplot(flow)

ggplot2::autoplot(flow, type = "matrix")
```
