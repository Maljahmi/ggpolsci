# Plot the result of cabinet_timeline()

Draws a
[`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md)
result as a cabinet timeline: one block for each cabinet, from the day
it took office to the day the next one did, cut into the parties of its
coalition in proportion to their seats after the last election. The
prime minister's party is first, at the bottom of the block. The paper,
the ink and the text follow the theme. Set the look with the `theme`
argument.

## Usage

``` r
# S3 method for class 'ggpolsci_cabinets'
autoplot(object, labels = TRUE, theme = NULL, ...)
```

## Arguments

- object:

  A result of
  [`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md).

- labels:

  Whether to name each party where its name fits (default `TRUE`).

- theme:

  A complete ggplot2 theme, or `NULL` (the default) for
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md).

- ...:

  Not used.

## Value

A ggplot object.

## Colors and caretaker cabinets

The colors come from
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
matched by Party Facts ID with
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md);
a party with no ID, or one that is not in the table (many parties before
2000), is gray, with no "not found" message. A caretaker cabinet is
drawn lighter, and the legend says so. The legend names the parties that
have a color, up to the 14 that filled the most of the chart. A blank
stretch is a time for which ParlGov has no cabinet, such as 1945 to 1949
in Germany.

## Labels

Each party is named inside its part of the block when the part is big
enough for the name (the width of a label assumes a panel about 480 pt
wide), so the chart reads in black and white. Short cabinets are left
without labels rather than with labels that spill over. The caption says
the data ends in mid-2024 (the ParlGov 2024 Release).

## See also

[`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md),
[parlgov_cabinets](https://maljahmi.github.io/ggpolsci/reference/parlgov_cabinets.md)

Other cabinets:
[`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md),
[`parlgov_cabinets`](https://maljahmi.github.io/ggpolsci/reference/parlgov_cabinets.md)

## Examples

``` r
ggplot2::autoplot(cabinet_timeline(country = "DEU", from = 1990, to = 2024))


ggplot2::autoplot(cabinet_timeline(country = "NLD", from = 2000, to = 2024),
                  labels = FALSE)
```
