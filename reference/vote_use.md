# Where every vote went: needed, surplus and lost votes by party

Sorts the votes of a first-past-the-post election into three kinds for
each party, using one rule in every district:

- `needed`: the winner's votes up to one more than the runner-up's. It
  is the least the winner needed to win;

- `surplus`: the winner's votes above that;

- `lost`: every vote for a candidate who did not win.

## Usage

``` r
vote_use(data, seat, party, votes, shape = c("party", "long"))
```

## Arguments

- data:

  A data frame with one row per candidate, such as
  [districts_votes](https://maljahmi.github.io/ggpolsci/reference/districts_votes.md).

- seat:

  The column with the district (a bare name or a string). A district is
  one seat.

- party:

  The column with the party names. Candidates of one party are added up
  in the result, so "Independent" is the total of all the independents,
  who are separate contests: leave them out or say so in a footnote.

- votes:

  The column with the votes of each candidate (numbers that are not
  missing or negative).

- shape:

  `"party"` (the default) gives one row per party; `"long"` gives one
  row per party and kind, ready for `geom_col(position = "fill")`.

## Value

With `shape = "party"`, a data frame with one row per party, biggest
first: `party`, `seats` (districts won), `votes`, `needed`, `surplus`
and `lost`. With `shape = "long"`: `party`, `kind` (a factor: `needed`,
`surplus`, `lost`), `votes`, `share` (of the party's votes) and `seats`.
The attribute `rule` holds the rule as a sentence. A district where
nobody has a vote is given to its first row and needs 0 votes; check
such a district before you trust the result.

## Details

The three kinds add up to the party's votes. A district with one
candidate needs 1 vote, and the rest is surplus. The names are counts by
this rule, not a judgement that votes were wasted: the rule is not the
efficiency gap (which counts the winner's votes above 50% plus one), the
two should not be shown on one chart, and lost votes are not votes that
would have changed under another electoral system. The rule is stored in
the attribute `rule`, to print as the caption of the chart.

## Errors

Two candidates level at the top of a district are an error of class
`ggpolsci_error_tie`, since no winner can be named by votes alone.

## Examples

``` r
u <- vote_use(districts_votes, ons_code, party, votes)
head(u, 4)
#>    party seats   votes  needed surplus    lost
#> 1    Lab   411 9708716 4387297 3210671 2110748
#> 2    Con   121 6828925 1625718  494390 4708817
#> 3 Reform     5 4117610   62928   17442 4037240
#> 4     LD    72 3519143 1022490  594372 1902281

# the share of each party's votes: Reform kept 2 in 100
l <- vote_use(districts_votes, ons_code, party, votes, shape = "long")
l[l$party == "Reform", ]
#>    party    kind   votes       share seats
#> 7 Reform  needed   62928 0.015282652     5
#> 8 Reform surplus   17442 0.004235952     5
#> 9 Reform    lost 4037240 0.980481396     5
```
