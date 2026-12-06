# Change in seats, vote share and rank between two elections

Lines up the parties of two elections and gives, for each party, its
seats, vote share and rank in both, the change in each, and a `match`
column that says whether the party is in both elections, only in the new
one (`"new"`), or only in the old one (`"gone"`). The volatility of the
party system (Pedersen 1979) comes with the result.

## Usage

``` r
party_change(now, before, party, seats, votes, by = c("partyfacts", "party"))
```

## Arguments

- now, before:

  Data frames of the new and the old election, one row per party.

- party, seats, votes:

  Columns (bare names) that exist in both data frames: the party name,
  its seats and its votes.

- by:

  `"partyfacts"` (the default) or `"party"`. See the section on
  matching.

## Value

A data frame with one row per party, with the attributes `volatility`,
`formulas` and `by`.

## Matching

With `by = "partyfacts"`, a party in `now` and a party in `before` are
the same party when they have the same `partyfacts_id` (a column of both
data frames). A row with no `partyfacts_id` is matched only by its exact
`party` text (same characters, same case), and the column `matched_on`
says which key was used (`"partyfacts"` or `"party"`). With
`by = "party"`, only the exact text is used. Names are never compared in
any other way: no fuzzy matching, no case folding, no lookup in the
party table. A party with no partner is flagged `"new"` or `"gone"`, so
a party that changed its name (or an ID that is missing on one side)
shows up as one of each. A party must appear once in each data frame; a
repeated key is an error (class `ggpolsci_error_duplicate_party`).

## Columns

`party`, `party_before` (the name in `before`, which differs from
`party` when a party was matched by ID under another name),
`partyfacts_id`, `match`, `matched_on`, `seats_now`, `seats_before`,
`seats_change`, `share_now`, `share_before`, `share_change` (vote shares
in percent of the sum of `votes` in each data frame), `rank_now`,
`rank_before`, `rank_change` (by seats, rank 1 is the largest, ties
share the lowest rank; `rank_before - rank_now`, so a positive number is
a rise) and `basis`. `basis` is the column `basis_prev` of `now` when it
has one (as
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
does: it says what the old seat numbers are, for example seats on new
boundaries), and otherwise `"as given"`. Changes are `NA` for a new or
gone party. Rows come in the order: parties in both elections by seats
now, new parties, gone parties, lumped rows.

## Volatility

With vote shares in percent, the volatility of Pedersen (1979) is
\\\tfrac{1}{2} \sum \|p\_{i,t} - p\_{i,t-1}\|\\. Following Powell and
Tucker (2014) it splits into Type A, the part from parties that entered
or left (new and gone parties; half the sum of their shares), and Type
B, the part from parties in both elections. Total volatility is A + B.
The result has the one-row data frame `volatility` as an attribute, also
given by
[`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md),
with the columns `total`, `type_a`, `type_b`, `n_new`, `n_gone` and
`n_lumped`.

Lumped rows (the `lumped` column, or a party named "Others") are not
parties, so they have `match = "lumped"` and are left out of volatility,
which then understates it. They are not ranked. A party that is in
`before` only counts as "gone" if it has a row there; if `before` leaves
out the parties that stood down, Type A volatility is understated too. A
message (class `ggpolsci_message_zero_votes`) says when all votes of one
election are 0.

This function does not follow parties through mergers and splits, and it
does not adjust seats for changed boundaries or a changed size of the
chamber. Every party in `before` and `now` must have votes and seats
that are not missing; remove rows of parties that did not run.

## References

Pedersen, M. N. (1979). The dynamics of European party systems: Changing
patterns of electoral volatility. *European Journal of Political
Research* 7(1), 1-26.
[doi:10.1111/j.1475-6765.1979.tb01267.x](https://doi.org/10.1111/j.1475-6765.1979.tb01267.x)

Powell, E. N. and Tucker, J. A. (2014). Revisiting electoral volatility
in post-communist countries: New data, new results and new approaches.
*British Journal of Political Science* 44(1), 123-147.
[doi:10.1017/S0007123412000531](https://doi.org/10.1017/S0007123412000531)

## See also

[`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md) for
the swing between two parties,
[`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md),
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md).

Other election tools:
[`allocate_seats()`](https://maljahmi.github.io/ggpolsci/reference/allocate_seats.md),
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md),
[`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md),
[`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md)

## Examples

``` r
# `before` here holds the 2021 figures of the parties that are in the 2025
# rows only, so no party is "gone" and Type A volatility is understated
de <- elections_example[elections_example$country == "DEU", ]
before <- data.frame(party = de$party, partyfacts_id = de$partyfacts_id,
                     seats = de$seats_prev, votes = de$votes_prev)
before <- before[!is.na(before$votes), ]
now <- de[, c("party", "partyfacts_id", "seats", "votes", "lumped")]
change <- party_change(now, before, party, seats, votes)
change[, c("party", "match", "seats_change", "share_change", "rank_change")]
#>       party  match seats_change share_change rank_change
#> 1       CDU   both           12   3.59785256           1
#> 2       AfD   both           69  10.41591256           3
#> 3       SPD   both          -86  -9.29290311          -2
#> 4    B90/Gr   both          -33  -3.11234052          -1
#> 5     Linke   both           25   3.90212544           2
#> 6       CSU   both           -1   0.78003164           0
#> 7       SSW   both            0   0.03330789           1
#> 8       FDP   both          -92  -7.10022080          -4
#> 9        FW   both            0  -0.88191187           1
#> 10     Tier   both            0  -0.48384938           1
#> 11     Volt   both            0   0.36066779           1
#> 12   PARTEI   both            0  -0.50557691           1
#> 13 dieBasis   both            0  -1.18911768           1
#> 14      ODP   both            0  -0.14195711           1
#> 15      BSW    new           NA           NA          NA
#> 16       BD    new           NA           NA          NA
#> 17   Others lumped            0  -1.51665104          NA
volatility(change)
#>     total   type_a   type_b n_new n_gone n_lumped
#> 1 23.4662 2.567315 20.89889     2      0        1
```
