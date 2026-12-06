# Allocate seats from votes in one national district

Shares out `seats` seats among parties by a divisor method (D'Hondt,
Sainte-Lague, modified Sainte-Lague) or a largest-remainder method
(Hare, Droop), after an optional threshold. It answers "how many seats
would these votes give under this rule?".

## Usage

``` r
allocate_seats(
  votes,
  seats,
  method = c("dhondt", "sainte_lague", "modified_sainte_lague", "hare", "droop"),
  threshold = 0,
  exempt = NULL,
  ties = c("error", "votes"),
  valid_votes = NULL
)
```

## Arguments

- votes:

  Votes of each party: a numeric vector with unique party names as its
  names, no missing values, not negative.

- seats:

  The number of seats to share out: one whole number, 1 or more.

- method:

  One of `"dhondt"`, `"sainte_lague"`, `"modified_sainte_lague"`,
  `"hare"` and `"droop"`.

- threshold:

  Threshold in percent of valid votes, 0 to 100. The default 0 means no
  threshold.

- exempt:

  Names of parties (as in `names(votes)`) that are exempt from the
  threshold.

- ties:

  `"error"` (the default) or `"votes"`.

- valid_votes:

  Valid votes, for the threshold and the vote shares. The default is the
  sum of `votes`; give it when `votes` leaves out parties.

## Value

A data frame with one row per party, in the order of `votes`: `party`,
`votes`, `vote_share` (percent of valid votes), `passed` (`TRUE` when it
took part), `exempt` and `seats`. The attributes `method`, `threshold`,
`ties` and `note` describe the rule.

## Details

This is a single national district and a mechanical counterfactual. It
is the upper apportionment only: it does not model districts, tiers,
overhang or leveling seats, direct mandates, party lists within a
district, or the real procedure of any country (the real Bundestag, for
example, is not allocated this way). Use it to ask what a rule would do
to a national vote, not to reproduce an official result.

## Methods

- `"dhondt"`: highest averages with divisors 1, 2, 3, ...

- `"sainte_lague"`: highest averages with divisors 1, 3, 5, ...

- `"modified_sainte_lague"`: as Sainte-Lague, with the first divisor 1.4
  (1.4, 3, 5, ...).

- `"hare"`: largest remainder with the Hare quota, votes / seats.

- `"droop"`: largest remainder with the Droop quota, \`floor(votes /
  (seats

  - 1)) + 1`when all votes are whole numbers and`votes / (seats +
    1)`is at least 1, and`votes / (seats + 1)\` otherwise (for example
    for shares in percent with many seats). The total of votes here is
    the votes of the parties that pass the threshold.

## Threshold and exemptions

A party passes when its share of valid votes is at least `threshold`
percent (5 percent passes with exactly 5). Valid votes are `valid_votes`
when you give it, otherwise the sum of `votes`. Parties in `exempt` take
part whatever their share, as the SSW does in German federal elections.
Parties that do not pass get 0 seats and their votes are not counted in
the allocation.

## Ties

When the last seat (or a seat by remainder) is tied between parties,
`ties = "error"` stops with class `ggpolsci_error_seat_tie`. With
`ties = "votes"` the party with more votes gets it; parties tied on
votes as well are still an error.

## See also

[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)
to measure the proportionality of the result.

Other election tools:
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md),
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md),
[`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md),
[`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md)

## Examples

``` r
de <- elections_example[elections_example$country == "DEU", ]
v <- stats::setNames(de$votes, de$party)
# 5 percent threshold, with the SSW exempt, 630 seats
res <- allocate_seats(v, 630, "sainte_lague", threshold = 5, exempt = "SSW",
                      valid_votes = de$valid_votes[1])
res[res$seats > 0, c("party", "seats")]
#>    party seats
#> 1    CDU   164
#> 2    AfD   152
#> 3    SPD   120
#> 4 B90/Gr    85
#> 5  Linke    64
#> 6    CSU    44
#> 7    SSW     1
# the same votes under D'Hondt
res2 <- allocate_seats(v, 630, "dhondt", threshold = 5, exempt = "SSW",
                       valid_votes = de$valid_votes[1])
res2[res2$seats > 0, c("party", "seats")]
#>    party seats
#> 1    CDU   165
#> 2    AfD   152
#> 3    SPD   120
#> 4 B90/Gr    85
#> 5  Linke    64
#> 6    CSU    43
#> 7    SSW     1
```
