# The largest party of each election

Finds the party with the most seats (or votes) in each election, the
party in second place, and the gap between them. It is the data of a
party-stripes chart (see the articles on the package website).

## Usage

``` r
largest_party(
  data,
  party,
  size = c("seats", "votes"),
  by = c("country", "election_date"),
  ties = c("flag", "first", "error")
)
```

## Arguments

- data:

  A data frame with one row per party and election.

- party:

  The column with the party names (bare name or string); in
  [`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md),
  `party` is one party name instead.

- size:

  `"seats"` or `"votes"`: the column of that name gives the size.

- by:

  The columns that identify an election. By default `country` and
  `election_date`, those of them that `data` has.

- ties:

  What to do when two parties share the top size: `"flag"` keeps the
  first and sets `tie`, `"first"` keeps the first and drops the `tie`
  column, `"error"` stops with the class `ggpolsci_error_tie`.

## Value

A data frame with the `by` columns, `party`, `size`, `runner_up`,
`margin_to_second`, `tie` (unless `ties = "first"`) and `incomplete`,
one row per election.

## Details

Lumped rows (the `lumped` column, or the names "Other" and "Others") are
left out: a group of small parties is never the largest, and never the
runner-up. Each group of rows in `by` is one election. Rows with a
missing size are left out, and `incomplete` says so for the election.

If two parties share the top size, `tie` is `TRUE` and `party` is the
first of them in the data; `margin_to_second` is then 0.

## What this does not show

The largest party is not the government. A party can be largest and stay
in opposition, and a coalition of smaller parties can govern. Size
measured in seats and in votes can name different parties. Alliances
that stand as one list in some elections and as two parties in others
(CDU and CSU) change their size when they are split, so merge them first
if you want one actor.

## See also

[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)

## Examples

``` r
de <- elections_example[elections_example$country == "DEU", ]
largest_party(de, party, size = "seats")
#>   country election_date party size runner_up margin_to_second   tie incomplete
#> 1     DEU    2025-02-23   CDU  164       AfD               12 FALSE      FALSE
```
