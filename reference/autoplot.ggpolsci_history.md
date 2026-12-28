# Plot the result of party_history()

Draws a
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
result as party lifelines: one line for each party across the elections,
in the party's color, with a point at each election and the party's name
at the end of its line. The paper, the ink and the text follow the
theme. Set the look with the `theme` argument.

## Usage

``` r
# S3 method for class 'ggpolsci_history'
autoplot(
  object,
  labels = TRUE,
  points = TRUE,
  country = NULL,
  theme = theme_polsci(),
  ...
)
```

## Arguments

- object:

  A result of
  [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md).

- labels:

  Whether to name the lines at their ends (default `TRUE`).

- points:

  Whether to draw a point at each election (default `TRUE`).

- country:

  The country used to find the colors of parties that have no Party
  Facts ID. `NULL` (the default) uses the one that
  [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
  kept in the result.

- theme:

  A complete ggplot2 theme,
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  by default.

- ...:

  Not used.

## Value

A ggplot object.

## Lines and gaps

A line breaks where the party has no figure ("no figure in ParlGov", not
"did not stand") and where the country had no election for more than
`max_gap` years (see
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md));
the caption says so when a line breaks. A party with one figure only is
drawn as a point.

## Colors and shapes

The colors come from
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
matched by Party Facts ID. A bloc, and a party with no ID, take the
color of its name for the country (a bloc, the color of its first
member), and are gray when that finds no party; there is no not-found
message. A color that is pale on the paper is darkened until it is
readable as a line, and as a label. Each party has its own point shape,
for readers who cannot tell the colors apart. There are 6 shapes, so
with more than 6 parties the shapes are used again (one warning).

## End labels

Each party is named at its last figure, just right of the point, in its
color. Labels that would overlap are moved up or down, keeping their
order, and the axis is made longer to the right so that they fit. A
label is also kept clear of the other lines that run under its text: it
is moved to the nearest free height, and when there is none, it is put
just above its last point. The width of a label assumes a panel about
480 pt wide, so on a much narrower figure the labels can overlap. If
they still cannot fit (more than 10 parties, or too many at the same
height), the chart has a legend and no labels, so that a line never
loses its name. With `labels = FALSE` there is a legend too.

## See also

[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)

Other party history:
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md),
[`vote_spectrum()`](https://maljahmi.github.io/ggpolsci/reference/vote_spectrum.md)

## Examples

``` r
h <- party_history(country = "GBR", from = 1945)
ggplot2::autoplot(h)


# The CDU and the CSU as one line; the line breaks across 1933 to 1949
de <- party_history(country = "DEU", from = 1919, top = 5,
                    blocs = list("CDU/CSU" = c("CDU", "CSU")))
ggplot2::autoplot(de, points = FALSE)
```
