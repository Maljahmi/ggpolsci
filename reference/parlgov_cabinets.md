# Cabinets of 37 parliamentary democracies, from ParlGov

One row per party in each cabinet of the 37 countries of
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md),
from ParlGov's 2024 Release. Use it with
[`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md)
and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
for a timeline of who governed.

## Usage

``` r
parlgov_cabinets
```

## Format

A data frame with one row per cabinet party and these columns:

- country:

  Country code, as in
  [parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md).

- cabinet_id:

  ParlGov's cabinet ID.

- cabinet_name:

  ParlGov's cabinet name, such as "Merkel V".

- start_date:

  The day the cabinet took office.

- end_date:

  The day the next cabinet took office, or the day the cabinet ended for
  the six above; 2024-08-12 for the last cabinet of each country.

- last_in_release:

  `TRUE` for the last cabinet of each country in the release, whose
  `end_date` is the end of the release.

- caretaker:

  `TRUE` for a caretaker cabinet.

- prime_minister:

  `TRUE` for the party of the prime minister.

- party_id_parlgov:

  ParlGov's party ID.

- partyfacts_id:

  Party Facts ID, or `NA` when ParlGov's party has none.

- party_name_short:

  ParlGov's short party name.

- seats:

  The party's seats in the election before the cabinet.

## Source

ParlGov 2024 Release, Harvard Dataverse,
[doi:10.7910/DVN/2VZ5ZC](https://doi.org/10.7910/DVN/2VZ5ZC) .

## Source and license

The table is the `view_cabinet` table of the ParlGov 2024 Release
(Doring and Manow 2024, Harvard Dataverse,
[doi:10.7910/DVN/2VZ5ZC](https://doi.org/10.7910/DVN/2VZ5ZC) ), which is
released under CC0 1.0. Only the rows of the parties that are in the
cabinet (`cabinet_party == 1`) are kept, for the countries of
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md).
Party Facts IDs are linked the same way as in
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md).
It is built by `data-raw/parlgov_cabinets.R`.

## The end of the data

The release ends in mid-2024: the last cabinet of each country has
`last_in_release = TRUE`, and its `end_date` is 2024-08-12, the end of
the release, not the day the cabinet really ended. Cabinets formed after
the release are not in the table.

## Dates and seats

`end_date` of a cabinet is the `start_date` of the next cabinet of the
country (ParlGov does not give an end date). Six cabinets came before
years of war, dictatorship or colonial rule that ParlGov leaves out, so
they have the date they really ended: Dollfuss (Austria), Hitler
(Germany), Stauning V (Denmark), Cajander III (Finland), Mintoff I
(Malta) and De Geer II (Netherlands). `seats` is the party's seats in
the election before the cabinet, not its seats on the day the cabinet
was formed. A cabinet has no prime minister's party when ParlGov marks
none (37 cabinets).

## References

Doring, H. and Manow, P. (2024). Parliaments and governments database
(ParlGov): Information on parties, elections and cabinets in established
democracies. 2024 Release. Harvard Dataverse.
[doi:10.7910/DVN/2VZ5ZC](https://doi.org/10.7910/DVN/2VZ5ZC)

## See also

[`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md)

Other cabinets:
[`autoplot.ggpolsci_cabinets()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_cabinets.md),
[`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md)

## Examples

``` r
head(parlgov_cabinets)
#>   country cabinet_id cabinet_name start_date   end_date last_in_release
#> 1     AUS        996       Barton 1901-03-30 1903-09-24           FALSE
#> 2     AUS        997     Deakin I 1903-09-24 1904-04-27           FALSE
#> 3     AUS        998       Watson 1904-04-27 1904-08-18           FALSE
#> 4     AUS        999         Reid 1904-08-18 1905-07-05           FALSE
#> 5     AUS        999         Reid 1904-08-18 1905-07-05           FALSE
#> 6     AUS       1000    Deakin II 1905-07-05 1908-11-13           FALSE
#>   caretaker prime_minister party_id_parlgov partyfacts_id party_name_short
#> 1      TRUE           TRUE             1898           454               PP
#> 2     FALSE           TRUE             1898           454               PP
#> 3     FALSE           TRUE             1253           424              ALP
#> 4     FALSE           TRUE             1938           663              FTP
#> 5     FALSE          FALSE             1898           454               PP
#> 6     FALSE           TRUE             1898           454               PP
#>   seats
#> 1    32
#> 2    32
#> 3    23
#> 4    25
#> 5    26
#> 6    26
```
