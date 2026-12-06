# Volatility of a party system

Gives the volatility numbers that
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md)
stored in its result: total electoral volatility (Pedersen 1979) and its
Type A and Type B parts (Powell and Tucker 2014), with the number of
new, gone and lumped rows.

## Usage

``` r
volatility(x)
```

## Arguments

- x:

  The result of
  [`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md).

## Value

A one-row data frame with the columns `total`, `type_a`, `type_b`,
`n_new`, `n_gone` and `n_lumped`. Volatility is in percentage points of
vote share. It leaves out lumped rows; see
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md).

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

Other election tools:
[`allocate_seats()`](https://maljahmi.github.io/ggpolsci/reference/allocate_seats.md),
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md),
[`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md),
[`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md)

## Examples

``` r
de <- elections_example[elections_example$country == "DEU", ]
before <- data.frame(party = de$party, partyfacts_id = de$partyfacts_id,
                     seats = de$seats_prev, votes = de$votes_prev)
before <- before[!is.na(before$votes), ]
now <- de[, c("party", "partyfacts_id", "seats", "votes", "lumped")]
volatility(party_change(now, before, party, seats, votes))
#>     total   type_a   type_b n_new n_gone n_lumped
#> 1 23.4662 2.567315 20.89889     2      0        1
```
