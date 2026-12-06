# Party-system indices from votes and seats

Computes the usual summary numbers of an election from a table with one
row per party: the effective number of parties of votes and of seats,
the Golosov index, the Gallagher and Loosemore-Hanby disproportionality
indices, and the seat bonus of the largest party. One row of results
comes back for each group of `by`.

## Usage

``` r
election_indices(
  data,
  party,
  votes,
  seats,
  valid_votes = NULL,
  others = c("error", "bounds", "drop"),
  by = NULL
)
```

## Arguments

- data:

  A data frame with one row per party and election.

- party, votes, seats:

  Columns of `data` (bare names): the party, its votes and its seats.
  Votes and seats must be numbers, not missing and not negative.

- valid_votes:

  A column of `data`: the valid votes of the election, or `NULL` to use
  the sum of `votes`.

- others:

  What to do with lumped rows: `"error"`, `"bounds"` or `"drop"`. See
  the section on lumped rows.

- by:

  Columns that name the elections in `data`, such as
  `c(country, election_date)` (bare names or strings), or `NULL` when
  `data` holds one election.

## Value

A data frame with one row per group, with the `by` columns first, then
the indices above. The attributes `formulas` (the formulas, as text),
`others` (the setting used) and `shares_of` (`"valid_votes"` or
`"sum of votes"`) describe how it was made.

## Shares

Vote shares are shares of `valid_votes` when you give it, otherwise of
the sum of `votes` in the group. Seat shares are shares of the sum of
`seats` in the group. With `valid_votes`, the shares of the listed
parties add up to less than 1 when some votes are not listed, and the
indices use them as they are. `valid_votes` must be the same in every
row of a group.

## Indices

With vote shares \\v_i\\ and seat shares \\s_i\\ (both in percent where
a percent sign is noted):

- `enp_votes`, `enp_seats`: the effective number of parties of Laakso
  and Taagepera (1979), \\1 / \sum p_i^2\\, for vote shares and for seat
  shares.

- `golosov`: the index of Golosov (2010) on vote shares, \\\sum_i p_i /
  (p_i + p_1^2 - p_i^2)\\, where \\p_1\\ is the share of the largest
  party.

- `gallagher`: the least-squares index of Gallagher (1991),
  \\\sqrt{\tfrac{1}{2} \sum (v_i - s_i)^2}\\, in percentage points.

- `lh`: the index of Loosemore and Hanby (1971), \\\tfrac{1}{2} \sum
  \|v_i - s_i\|\\, in percentage points.

- `largest_party`: the party with the most votes (a tie goes to the
  party with more seats, then to the first row), and for it:
  `largest_seat_bonus`, its seat share minus its vote share in
  percentage points, and `advantage_ratio`, its seat share divided by
  its vote share.

The formulas are also stored in the attribute `formulas` of the result.

## Lumped rows

Many data sets give small parties as one row ("Others"). That row is not
a party, so any index that counts parties would be wrong. A row is
lumped when the column `lumped` of `data` is `TRUE`; if `data` has no
`lumped` column, when its party is named "Others" or "Other" (any case);
and also when it is flagged in the `lumped` attribute of a `party`
column made by
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md).
`others` says what to do:

- `"error"` (the default): stop, with class
  `ggpolsci_error_lumped_party`.

- `"bounds"`: give the effective number of parties as a range, after the
  idea of Taagepera (1997) for incomplete data. The lower bound treats
  the lumped rows of a group as one party. The upper bound splits them
  into parties so small that they add nothing to \\\sum p_i^2\\, so it
  is the number of the named parties alone. This upper bound is a
  simple, loose one, not the bound of Taagepera's paper. The result has
  the columns `enp_votes_lower`, `enp_votes_upper`, `enp_seats_lower`
  and `enp_seats_upper` in place of `enp_votes` and `enp_seats`.
  `golosov`, `gallagher` and `lh` have no bounds here: they treat each
  lumped row as one party (and `golosov` takes the largest share over
  all rows, a lumped row included). The largest party is never a lumped
  row.

- `"drop"`: remove the lumped rows and compute everything on the rest,
  with shares of the votes and seats that remain (`valid_votes` is not
  used). A message (class `ggpolsci_message_lumped_dropped`, once per
  session) says so.

When `valid_votes` is more than the votes listed for an election, the
difference (votes of parties that are not in `data`) counts as one more
lumped row: `others = "error"` stops with class
`ggpolsci_error_lumped_party`, `"bounds"` treats it as one party for the
lower bound and as negligible parties for the upper bound, and `"drop"`
does not use `valid_votes`.

This function does not decide which small parties to lump (see
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md)),
does not merge parties that are one party under two names (the UK row
"Independent", for example, counts as one party; the CDU and the CSU are
two parties here unless you add up their rows first, as in the example),
and does not correct for votes that are not listed beyond the rule
above.

## References

Gallagher, M. (1991). Proportionality, disproportionality and electoral
systems. *Electoral Studies* 10(1), 33-51.
[doi:10.1016/0261-3794(91)90004-C](https://doi.org/10.1016/0261-3794%2891%2990004-C)

Golosov, G. V. (2010). The effective number of parties: A new approach.
*Party Politics* 16(2), 171-192.
[doi:10.1177/1354068809339538](https://doi.org/10.1177/1354068809339538)

Laakso, M. and Taagepera, R. (1979). "Effective" number of parties: A
measure with application to West Europe. *Comparative Political Studies*
12(1), 3-27.
[doi:10.1177/001041407901200101](https://doi.org/10.1177/001041407901200101)

Loosemore, J. and Hanby, V. J. (1971). The theoretical limits of maximum
distortion: Some analytic expressions for electoral systems. *British
Journal of Political Science* 1(4), 467-477.
[doi:10.1017/S000712340000925X](https://doi.org/10.1017/S000712340000925X)

Taagepera, R. (1997). Effective number of parties for incomplete data.
*Electoral Studies* 16(2), 145-151.
[doi:10.1016/S0261-3794(97)00003-6](https://doi.org/10.1016/S0261-3794%2897%2900003-6)

## See also

[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md)
to group small parties,
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md)
for change between two elections.

Other election tools:
[`allocate_seats()`](https://maljahmi.github.io/ggpolsci/reference/allocate_seats.md),
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md),
[`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md),
[`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md)

## Examples

``` r
de <- elections_example[elections_example$country == "DEU", ]
# the CDU and the CSU run as one party in the Bundestag, and the effective
# number of parties conventionally counts them as one: add up their rows
union <- de$party %in% c("CDU", "CSU")
one <- de[union, ][1, ]
one$party <- "CDU/CSU"
one$votes <- sum(de$votes[union])
one$seats <- sum(de$seats[union])
de <- rbind(de[!union, ], one)
# DE 2025 lists small parties as "Others", so give the range
election_indices(de, party, votes, seats, valid_votes, others = "bounds")
#>   enp_votes_lower enp_votes_upper enp_seats_lower enp_seats_upper  golosov
#> 1        5.633495        5.633724        4.309914        4.309914 5.017453
#>   gallagher       lh largest_party largest_seat_bonus advantage_ratio
#> 1  6.761444 13.72855       CDU/CSU           4.495146         1.15761
# or leave the lumped row out
election_indices(de, party, votes, seats, others = "drop")
#> election_indices(): 1 lumped row was left out (`others = "drop"`); shares are of the votes and seats that remain.
#>   enp_votes enp_seats  golosov gallagher       lh largest_party
#> 1  5.603477  4.309914 4.980912  6.713853 13.49602       CDU/CSU
#>   largest_seat_bonus advantage_ratio
#> 1           4.418274        1.154498
# several elections at once
election_indices(elections_example, party, votes, seats, valid_votes,
                 others = "bounds", by = c(country, election_date))
#>   country election_date enp_votes_lower enp_votes_upper enp_seats_lower
#> 1     GBR    2024-07-04        4.750366        4.751632        2.235426
#> 2     DEU    2025-02-23        6.640792        6.641110        5.110871
#>   enp_seats_upper  golosov gallagher       lh largest_party largest_seat_bonus
#> 1        2.235426 4.100044 23.657879 30.12021           Lab          29.530879
#> 2        5.110871 6.565850  6.495128 13.72855           CDU           3.480922
#>   advantage_ratio
#> 1        1.876290
#> 2        1.154359
```
