# Winner and runner-up of each seat: UK 2019 (notional) and Canada 2019 and 2021

One row for each seat and election: the 650 UK constituencies of the
notional 2019 result, and the 338 Canadian ridings at the 2019 and 2021
general elections (1,326 rows). With
[districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md)
for the UK in 2024 it is the data of the "Outside the US" section of the
seat flow article (see
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)).

## Usage

``` r
constituency_winners
```

## Format

A data frame with 1,326 rows and 12 columns, ordered by country,
election date and id:

- country:

  Character. ISO3 code: `"GBR"` or `"CAN"`.

- election_date:

  Date. 2019-12-12 (GBR), 2019-10-21 or 2021-09-20 (CAN).

- id:

  Character. The seat's id, unique within a country and date: the ONS
  code of the constituency in the UK (the same as
  `districts_example$ons_code`), the electoral district number in Canada
  (for example `"10001"`, Avalon).

- name:

  Character. The name of the constituency or riding.

- region:

  Character. The English region, or the nation outside England
  (Scotland, Wales, Northern Ireland), as in
  [districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md);
  the province or territory in Canada.

- winner, runner_up:

  Character. The party codes of
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
  (`name_short`) of the candidates who came first and second. UK: the
  codes of
  [districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md),
  for example `"Con"`, `"Lab"`, `"LD"`, `"SNP"`, `"GP"`, `"Plaid"`,
  `"DUP"`, `"SF"`, `"SDLP"`, `"All"`, `"Speaker"` and `"Independent"`; a
  party not in
  [elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
  keeps the source's abbreviation (`"BRX"` for the Brexit Party, `"Ash"`
  for Ashfield Independents). Canada: `"LP"` (Liberal), `"CPC"`
  (Conservative), `"BQ"` (Bloc Quebecois), `"NDP"`, `"GPC"` (Green) and
  `"PPC"` (People's Party; a runner-up only), and `"Ind"` for an
  independent. `"Independent"`, `"Ind"`, `"Speaker"` and `"PPC"` are not
  in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
  so
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
  reports them as not found.

- winner_share, runner_up_share:

  Numeric. Percent of the valid votes of the seat, rounded to two
  decimals.

- margin:

  Numeric. `winner_share - runner_up_share`, in percentage points,
  rounded to two decimals.

- source_url:

  Character. The source link.

- license:

  Character. The license of the source (see below).

## Source

UK: the House of Commons Library's election results, "Notional results
for a UK general election on 12 December 2019"
(<https://electionresults.parliament.uk/general-elections/5>,
candidacies file read 2026-12-05); the estimates are those of Rallings &
Thrasher, Denver and Whyte named above. Canada: Elections Canada, "43rd
General Election: Official Voting Results" and "44th General Election:
Official Voting Results" (tables 11 and 12, read 2026-12-05;
<https://open.canada.ca/data/en/dataset/199e5070-2fd5-49d3-aa21-aece08964d18>
and
<https://open.canada.ca/data/en/dataset/065439a9-c194-4259-9c95-245a852be4a1>).

## Details

**The UK result is notional.** It is not what voters did in 2019 in the
seats of 2024. It is the estimate of what the 2019 general election
would have given if the constituencies recommended by the four Boundary
Commissions (the map of 2024) had existed. The estimates are by Rallings
& Thrasher, Professor David Denver (Scotland) and Nicholas Whyte
(Northern Ireland) for Sky News, the Press Association, BBC News and ITV
News (the method is in the explainer linked from the source page). The
date is that of the real election, 2019-12-12. There are no UK rows for
2024: use
[districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md),
whose ids are the same ONS codes.

**The Canadian results are official.** The 338 ridings of 2019 and of
2021 have the same boundaries (the map of 2013), so a riding number is
the same place in both elections. The seat totals are Liberal 157,
Conservative 121, Bloc Quebecois 32, NDP 24, Green 3 and one independent
in 2019, and Liberal 160, Conservative 119, Bloc 32, NDP 25 and Green 2
in 2021.

## License

This dataset is not CC0. The rows keep the license of their source, in
the `license` column. Credit the sources when you reuse the data:

- UK rows: Contains Parliamentary information licensed under the Open
  Parliament Licence v3.0
  (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>),
  and credit the notional estimates to Rallings & Thrasher, Denver and
  Whyte for BBC News, ITV News, Sky News and the Press Association.

- Canadian rows: Elections Canada, used under the Open Government
  Licence - Canada
  (<https://open.canada.ca/en/open-government-licence-canada>).

- Changes: only the first two candidates of each seat are kept, and the
  shares and margins were computed from the votes and rounded.

## See also

[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md),
[districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md)
for the UK in 2024,
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md)
for the US.

## Examples

``` r
table(constituency_winners$country, constituency_winners$election_date)
#>      
#>       2019-10-21 2019-12-12 2021-09-20
#>   CAN        338          0        338
#>   GBR          0        650          0

# Canada, 2019 to 2021: the same ridings
can <- constituency_winners[constituency_winners$country == "CAN", ]
flow <- seat_flow(can[can$election_date == as.Date("2021-09-20"), ],
                  can[can$election_date == as.Date("2019-10-21"), ],
                  id, winner, country = "CAN")
flow
#> Seat flow: 338 seats, 22 changed hands
#>    from  to seats  held redrawn
#> 1    LP  LP   149  TRUE       0
#> 2    LP CPC     7 FALSE       0
#> 3    LP GPC     1 FALSE       0
#> 4   CPC  LP     7 FALSE       0
#> 5   CPC CPC   112  TRUE       0
#> 6   CPC NDP     2 FALSE       0
#> 7    BQ  BQ    32  TRUE       0
#> 8   NDP  LP     2 FALSE       0
#> 9   NDP NDP    22  TRUE       0
#> 10  GPC  LP     1 FALSE       0
#> 11  GPC NDP     1 FALSE       0
#> 12  GPC GPC     1  TRUE       0
#> 13  Ind  LP     1 FALSE       0
```
