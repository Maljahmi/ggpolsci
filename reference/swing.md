# Swing between two parties

Gives the swing from one party to another between two elections, by the
formula of Butler or of Steed, from a
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md)
result.

## Usage

``` r
swing(data, party_a, party_b, type = c("butler", "steed"))
```

## Arguments

- data:

  The result of
  [`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md),
  or a data frame with the columns `party`, `share_now` and
  `share_before`.

- party_a, party_b:

  Two parties, as they are written in the `party` column of `data`. Each
  must be in both elections.

- type:

  `"butler"` (the default) or `"steed"`.

## Value

A one-row data frame with the columns `party_a`, `party_b`, `type`,
`swing` and `formula`.

## Formulas

With vote shares `a_now`, `a_before`, `b_now` and `b_before` (a is
`party_a`, b is `party_b`), in percent:

- `"butler"`: `((a_now - a_before) - (b_now - b_before)) / 2`, the
  average of the gain of `party_a` and the loss of `party_b`. The units
  are percentage points of the whole vote.

- `"steed"`:
  `a_now / (a_now + b_now) * 100 - a_before / (a_before + b_before) * 100`,
  the change in the share of `party_a` in the vote of the two parties
  together. The units are percentage points of the two-party vote.

A positive swing is a swing towards `party_a`. The formula is in the
column `formula` and in the attribute `formula` of the result. Swing is
a two-party measure: other parties are ignored, and it says nothing
about who the voters were.

## See also

Other election tools:
[`allocate_seats()`](https://maljahmi.github.io/ggpolsci/reference/allocate_seats.md),
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md),
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md),
[`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md)

## Examples

``` r
de <- elections_example[elections_example$country == "DEU", ]
before <- data.frame(party = de$party, partyfacts_id = de$partyfacts_id,
                     seats = de$seats_prev, votes = de$votes_prev)
before <- before[!is.na(before$votes), ]
now <- de[, c("party", "partyfacts_id", "seats", "votes")]
change <- party_change(now, before, party, seats, votes)
swing(change, "CDU", "SPD")
#>   party_a party_b   type    swing                                       formula
#> 1     CDU     SPD butler 6.445378 ((a_now - a_before) - (b_now - b_before)) / 2
swing(change, "CDU", "SPD", type = "steed")
#>   party_a party_b  type    swing
#> 1     CDU     SPD steed 15.43672
#>                                                                  formula
#> 1 100 * a_now / (a_now + b_now) - 100 * a_before / (a_before + b_before)
```
