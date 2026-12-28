# Plot the result of coalition_options()

Draws the coalitions of a
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
result as one ggplot, the smallest coalition first (at the top). Both
types mark the majority with the two-tone line of the seat charts (ink
dashes on a band of the theme's paper) and write how many seats each
coalition holds over it, such as `+12 over`. The colors, the paper and
the ink follow the theme. Set the look with the `theme` argument, for
example `theme = theme_polsci(paper = "grey10", ink = "grey90")`: the
plot applies it and then hides the grid lines that would run through the
dots and labels. Adding a complete theme to the plot afterwards brings
the grid back.

## Usage

``` r
# S3 method for class 'ggpolsci_coalitions'
autoplot(
  object,
  type = c("matrix", "bars"),
  n = 15,
  country = NULL,
  theme = theme_polsci(),
  ...
)
```

## Arguments

- object:

  A result of
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md).

- type:

  `"matrix"` (the default) or `"bars"`.

- n:

  The most coalitions to show, a whole number of 1 or more. The default
  is 15.

- country:

  The country (or the countries, as for
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md))
  used to find the party colors. `NULL` (the default) uses the one that
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  kept in the result.

- theme:

  A complete ggplot2 theme,
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  by default. The paper and ink of the theme are those of the plot.

- ...:

  Not used.

## Value

A ggplot object.

## Types

- `"matrix"` (the default): one row for each coalition and one column
  for each party, from left to right. A member is a filled dot in the
  party's color; a party that is not a member is a hollow ring of the
  paper's color with a thin outline. An ink line joins the members of a
  row, so a gap in the line shows a party that is skipped. On the right,
  a seat bar of the members' seats, in party colors, has the majority
  line.

- `"bars"`: horizontal bars of the seats of each coalition, one segment
  for each member in party colors, with the majority line and the
  coalition labels on the axis. The name of the party and its seats are
  written in each segment that has room for them, so the bars read in
  black and white.

## Colors

The party colors come from
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
looked up with
[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md).
The country is the one given to
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md),
kept with the result; it is lost when a row subset or a dplyr verb makes
a new data frame, and then `country` here gives it again. Parties that
are not found are gray, with the usual message. In the seat bars, a
party color that hardly stands out from the paper (a WCAG contrast below
1.5, such as the black of the CDU on a dark paper) is outlined in the
ink, as in
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md).

## What this does not do

It shows the coalitions that
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
found, nothing else: not which are likely. With more than `n`
coalitions, it shows the `n` smallest (ties by label) and says so in the
caption. A result with no coalitions has nothing to plot, and the
function stops.

## See also

[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md),
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)

Other coalitions:
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md),
[`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md),
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md),
[`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md)

## Examples

``` r
de <- subset(elections_example, country == "DEU" & seats > 0)
co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                        blocs = list("CDU/CSU" = c("CDU", "CSU")))
#> 1 party (AfD) has a family-level left-right score, not an expert score; its order may not be meaningful.
#> ℹ This message is shown once per session.
ggplot2::autoplot(co)

ggplot2::autoplot(co, type = "bars")
```
