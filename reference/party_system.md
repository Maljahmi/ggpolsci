# The size of the party system over time

Prepares the data of the party-system chart (see
[`autoplot.ggpolsci_party_system()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_party_system.md)):
for one country, the effective number of parties of votes and of seats
at every election, and the number of parties that won votes. It loops
over the elections of the window and calls
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)
for each, so the effective number of parties is the one of Laakso and
Taagepera (1979) and nothing is computed twice.

## Usage

``` r
party_system(
  data = ggpolsci::parlgov_elections,
  country,
  from = NULL,
  to = NULL,
  blocs = NULL
)
```

## Arguments

- data:

  A data frame like
  [parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md):
  one row per party and election with the columns `country`,
  `election_date`, `party_name_short`, `vote_share` and `seats`. It may
  have `lumped`, `partyfacts_id` and `party_id_parlgov`.

- country:

  One country code, such as `"DEU"`. A single string given as `data`
  (with `country` missing) is the country.

- from, to:

  The start and the end of the window: a year (a number) or a Date, or
  `NULL` for no limit.

- blocs:

  Optional named list of parties that run as one, with the party names
  as in `party_name_short`, for example
  `list("CDU/CSU" = c("CDU", "CSU"))`. Their votes and seats are added
  within each election, as in
  [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md).

## Value

A data frame of class `ggpolsci_party_system` with one row per election:
`country`, `election_date`, `enp_votes`, `enp_seats` and `n_parties`.
The attributes `country` and `blocs` describe how it was made.

## What is counted

- Lumped rows (`lumped = TRUE`, the small parties that ParlGov puts into
  "none", "no-seat", "one-seat" and "etc") are dropped, as in
  `election_indices(others = "drop")`. The shares are shares of the
  votes and the seats that remain, so the effective number is a slight
  undercount: the lumped parties would add a little to it.

- `n_parties` is the number of parties with a vote share above 0 (a bloc
  is one party).

- Seat rows that ParlGov splits for one parliamentary group, such as the
  CDU and the CSU or Fidesz and the KDNP, are two parties here, and they
  raise the effective number of parties of seats (and of votes) unless
  you join them with `blocs =`.

## Missing figures

ParlGov codes some elections with seats and no vote shares (Hungary and
Denmark have such rows), and splits some parties over several rows (the
British Conservatives and their allies, for example). The rows of one
party are found as in
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
(the Party Facts ID, then the ParlGov ID, then the name) and added; a
bloc is one party. A party with seats and no vote share counts as 0
votes, and a party with votes and no seats counts as 0 seats.
`enp_votes` and `n_parties` are `NA` only when the election has no vote
share at all, and `enp_seats` only when it has no seat count at all.
Neither is an error, and the chart breaks the line there.

## References

Laakso, M. and Taagepera, R. (1979). "Effective" number of parties: A
measure with application to West Europe. *Comparative Political Studies*
12(1), 3-27.
[doi:10.1177/001041407901200101](https://doi.org/10.1177/001041407901200101)

## See also

[`autoplot.ggpolsci_party_system()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_party_system.md),
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md),
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)

Other party system:
[`autoplot.ggpolsci_party_system()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_party_system.md)

## Examples

``` r
party_system(country = "GBR", from = 1945)
#> Party system: GBR, 1945-2024, 22 elections
#>    country election_date enp_votes enp_seats n_parties
#> 1      GBR    1945-07-05  2.550561  1.986153         8
#> 2      GBR    1950-02-23  2.400173  2.174192         5
#> 3      GBR    1951-10-25  2.122635  2.179791         5
#> 4      GBR    1955-05-26  2.142241  2.178543         5
#> 5      GBR    1959-10-08  2.248756  2.126816         4
#> 6      GBR    1964-10-15  2.473844  2.095454         4
#> 7      GBR    1966-03-31  2.375717  2.033820         5
#> 8      GBR    1970-06-18  2.423529  2.055304         7
#> 9      GBR    1974-02-28  3.054896  2.236999         8
#> 10     GBR    1974-10-10  3.103618  2.247624         8
#> 11     GBR    1979-05-03  2.793911  2.130875         9
#> 12     GBR    1983-06-09  3.071260  2.094114        11
#> 13     GBR    1987-06-11  3.052560  2.175032        11
#> 14     GBR    1992-04-09  2.986030  2.267904        10
#> 15     GBR    1997-05-01  3.094735  2.104876        10
#> 16     GBR    2001-06-07  3.164288  2.156832        10
#> 17     GBR    2005-05-05  3.429844  2.443047        12
#> 18     GBR    2010-05-06  3.568191  2.557178        11
#> 19     GBR    2015-05-07  3.847337  2.526867        12
#> 20     GBR    2017-06-08  2.785383  2.458807         9
#> 21     GBR    2019-12-12  3.132599  2.387087        11
#> 22     GBR    2024-07-04  4.409215  2.185259        13

# Germany, with the CDU and the CSU as one party
party_system(country = "DEU", from = 1949,
             blocs = list("CDU/CSU" = c("CDU", "CSU")))
#> Party system: DEU, 1949-2025, 21 elections
#>    country election_date enp_votes enp_seats n_parties
#> 1      DEU    1949-08-14  4.334792  3.954420        10
#> 2      DEU    1953-09-06  3.292020  2.786388        10
#> 3      DEU    1957-09-15  2.687889  2.388152         6
#> 4      DEU    1961-09-17  2.768851  2.511281         5
#> 5      DEU    1965-09-19  2.542503  2.383183         5
#> 6      DEU    1969-09-28  2.444917  2.243853         4
#> 7      DEU    1972-11-19  2.375415  2.338422         4
#> 8      DEU    1976-10-03  2.330046  2.312920         4
#> 9      DEU    1980-10-05  2.515774  2.435770         4
#> 10     DEU    1983-03-06  2.540127  2.513469         5
#> 11     DEU    1987-01-25  2.829945  2.800397         5
#> 12     DEU    1990-12-02  3.004564  2.648384         7
#> 13     DEU    1994-10-16  3.053395  2.905011         6
#> 14     DEU    1998-09-27  3.116760  2.902791         7
#> 15     DEU    2002-09-22  3.063359  2.802533         6
#> 16     DEU    2005-09-18  3.596554  3.439807         6
#> 17     DEU    2009-09-27  4.427793  3.968611         7
#> 18     DEU    2013-09-22  3.663487  2.803260         8
#> 19     DEU    2017-09-24  4.819262  4.636808         8
#> 20     DEU    2021-09-26  5.498319  4.834672        11
#> 21     DEU    2025-02-23  5.319970  4.309914         9
```
