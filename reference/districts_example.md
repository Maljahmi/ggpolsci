# Winners and winning margins of the 650 UK seats, 2024

The winner, the runner-up and the winning margin of each of the 650
constituencies at the United Kingdom general election of 2024-07-04, one
row per constituency. It is meant for margin maps with
[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
and
[`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md),
and for examples and tests, not for research.

## Usage

``` r
districts_example
```

## Format

A data frame with 650 rows and 13 columns:

- country:

  Character. "GBR".

- election_date:

  Date. The day of the election, 2024-07-04.

- nation:

  Character. England, Scotland, Wales or Northern Ireland.

- region:

  Character. The English region for seats in England (for example
  "London"), and the nation for the other seats.

- constituency:

  Character. The name of the constituency.

- ons_code:

  Character. The ONS code of the constituency, such as "E14001063".
  Unique. It matches `PCON24CD` in the ONS "Westminster Parliamentary
  Constituencies (July 2024)" boundaries.

- winner:

  Character. The party of the candidate who came first.

- runner_up:

  Character. The party of the candidate who came second.

- winner_share, runner_up_share:

  Numeric. Percent of the valid votes of the constituency, rounded to
  two decimals.

- margin:

  Numeric. The winner's votes minus the runner-up's, as percentage
  points of the valid votes, rounded to two decimals, so that no seat
  changes bin at the default breaks of
  [`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
  (5 and 10) or at any whole number of points from 1 to 20; the build
  script checks this. It is computed from the votes, so it can differ by
  up to 0.01 from `winner_share - runner_up_share`. Hendon and Poole
  were won by 0.04 points and Basildon and Billericay by 0.05 (15 to 20
  votes).

- source_url:

  Character. The source link.

- license:

  Character. The license of the source (see below).

## Source

The House of Commons Library's election results
(<https://electionresults.parliament.uk/general-elections/6/candidacies.csv>,
read 2026-11-05).

## Details

The party codes are those of
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md):
a party that won a seat has the `party` code used there (for example
"Lab", "GP" for the Green Party and "Reform" for Reform UK). A runner-up
party that won no seat keeps the abbreviation of the source: "WPB"
(Workers Party of Britain), "INet" (Independent Network), "NIP" (Newham
Independents Party) and "PBPA" (People Before Profit Alliance).
Independent candidates are "Independent" and the Speaker is "Speaker".
Labour and Co-operative candidates are coded "Lab", by their main party,
as in the source. So the winners add up, party by party, to the seats in
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md).

`ons_code` is the ONS code of the constituency. It joins to the
`PCON24CD` column of the ONS "Westminster Parliamentary Constituencies
(July 2024)" boundaries for a real map. The package ships no boundaries.

## License

This dataset is not CC0. It keeps the license of its source, the Open
Parliament Licence v3.0. Credit the source when you reuse the data:

- Contains Parliamentary information licensed under the Open Parliament
  Licence v3.0
  (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).

- Changes: only the first two candidates of each seat are kept, and the
  vote shares and margins were computed from the votes and rounded.

## See also

[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
and
[`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md)
for margin maps,
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
for the seats.

## Examples

``` r
head(districts_example[, c("constituency", "winner", "runner_up", "margin")])
#>                         constituency winner runner_up margin
#> 1                   Aberafan Maesteg    Lab    Reform  28.96
#> 2                     Aberdeen North    SNP       Lab   4.18
#> 3                     Aberdeen South    SNP       Lab   8.11
#> 4 Aberdeenshire North and Moray East    SNP       Con   2.47
#> 5                 Airdrie and Shotts    Lab       SNP  20.58
#> 6                          Aldershot    Lab       Con  11.71

# The closest seats
head(districts_example[order(districts_example$margin),
                       c("constituency", "winner", "runner_up", "margin")])
#>                  constituency winner runner_up margin
#> 279                    Hendon    Lab       Con   0.04
#> 459                     Poole    Lab       Con   0.04
#> 27    Basildon and Billericay    Con       Lab   0.05
#> 426 North West Cambridgeshire    Lab       Con   0.09
#> 122             Central Devon    Con       Lab   0.11
#> 275                    Havant    Con       Lab   0.22
```
