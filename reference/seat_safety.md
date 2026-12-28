# Draw every seat by how safe it is

Each seat is one dot, placed by its winning margin and stacked in the
row of the party that won it, so the close seats of a party (on the
left, in the shaded band) and its safe seats are seen at once. The rows
are named with the seats of the party and how many of them were close.

## Usage

``` r
seat_safety(
  data,
  winner,
  margin,
  country = NULL,
  marginal = 5,
  top = 6,
  size = 1.3,
  theme = theme_polsci()
)
```

## Arguments

- data:

  A data frame with one row per seat.

- winner, margin:

  Columns of `data`: the party that won the seat, and its winning margin
  in percentage points.

- country:

  The country of the parties, for their colors, as in
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md).

- marginal:

  A seat with a margin below this whole number of points is close
  (default 5).

- top:

  The number of parties with a row of their own (default 6, the parties
  with the most seats). The others share the row "Other".

- size:

  The size of the dots (default 1.3).

- theme:

  A complete ggplot2 theme,
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  by default.

## Value

A ggplot object.

## Details

The dots are stacked in steps of one point of margin. A row is as high
as its tallest stack, so the dots of all rows have the same scale and
can be compared. For a figure 3.5 inches wide, use `size = 0.6` and
`theme = theme_polsci(base_size = 7)`.

## See also

[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
for maps of the margin,
[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
for the seats that a swing would move.

## Examples

``` r
seat_safety(districts_example, winner, margin, country = "GBR")
```
