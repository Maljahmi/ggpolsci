# Draw where the votes sit from left to right

One row for each country: the parties of an election are stacked by
their left-right position, and the height of a block is the party's
share of the vote. It shows at a glance whether the votes of a country
are in the center, in two camps or at the ends, and compares countries
on the same scale.

## Usage

``` r
vote_spectrum(
  country,
  data = ggpolsci::parlgov_elections,
  before = NULL,
  min_label = 5,
  theme = theme_polsci()
)
```

## Arguments

- country:

  Country codes, such as `c("DEU", "GBR")`, drawn from top to bottom.

- data:

  A data frame like
  [parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md).

- before:

  Use the last election on or before this day or year. `NULL` (the
  default) is the latest election in `data`.

- min_label:

  Parties with at least this share of the vote are named (default 5, in
  percent).

- theme:

  A complete ggplot2 theme,
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  by default.

## Value

A ggplot object.

## Details

The positions are the `left_right` scores of
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
from 0 (left) to 10 (right), rounded to half a point. They are long-run
averages of expert surveys, not the position of a party in one election.
Votes for parties with no score, such as a new alliance, are in the
dashed blocks on the right, so that a side does not look smaller than it
is without a sign of it. To place them, or to use the scores of one
election, add a column `left_right` to `data`: where it has a number, it
is used in place of the average.

Where a block is only a part of its stack, its name has its share of the
vote. For a figure 3.5 inches wide, use
`theme = theme_polsci(base_size = 7)`.

## See also

[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md),
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)

Other party history:
[`autoplot.ggpolsci_history()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_history.md),
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)

## Examples

``` r
vote_spectrum(c("DEU", "GBR", "SWE"))


# a position of your own for an alliance that has no score
nl <- subset(parlgov_elections, country == "NLD")
nl$left_right <- ifelse(nl$party_name_short == "GL-PvdA", 3, NA)
vote_spectrum("NLD", data = nl)
```
