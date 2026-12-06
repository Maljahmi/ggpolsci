# The 2024 US House election by district

One row for each of the 435 districts: the votes for the Democratic and
the Republican candidate, the other votes, the winner, the runner-up and
the margin. It is the data for the Living House chart (see the Living
House article on the package website), made with
[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
and
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md).

## Usage

``` r
us_house_2024
```

## Format

A data frame with 435 rows and 12 columns:

- state:

  Character. The postal code of the state.

- district:

  Integer. The district number; 0 for a state with one seat.

- id:

  Character. A stable key such as `"AL-01"`; `"AK-AL"` for a state with
  one seat.

- dem, rep:

  Integer. The votes of the best Democratic and the best Republican
  candidate (0 if none stood).

- other:

  Integer. The votes of all other candidates, write-ins and scattering
  included, but not blank, void, over- or under-votes.

- total:

  Integer. All candidates' votes, added up from the candidate rows (not
  the file's `totalvotes`).

- winner:

  Character. "Dem", "Rep" or "Other".

- runner_up:

  Character. The party of the candidate in second place; `NA` if there
  was none.

- margin:

  Integer. The winner's lead over the runner-up in votes (the winner's
  own votes if unopposed).

- uncontested:

  Logical. See above.

- redrawn:

  Logical. `TRUE` in the five states that drew new congressional
  districts for the 2024 election (AL, GA, LA, NC and NY; 67 seats).
  There the same id may be a different place than in 2022. US Census
  Bureau, ACS technical documentation, "2024 Geography Changes".

## Source

MIT Election Data and Science Lab (2017), "U.S. House of Representatives
elections 1976-2024", Harvard Dataverse,
[doi:10.7910/DVN/IG0UN2](https://doi.org/10.7910/DVN/IG0UN2) . Compiled
from the Clerk of the House's "Statistics of the Congressional Election"
and the states.

## Details

The votes are from the MIT Election Data and Science Lab file "U.S.
House 1976-2024" (general election, not special, 2024). A candidate who
runs on several party lines (fusion tickets, as in New York and Vermont)
is added up before anyone is called the winner. The winner is the
candidate with the most votes: 220 Republicans and 215 Democrats, the
certified result, which the script `data-raw/us_house_2024.R` checks.
`winner` and `runner_up` use the party codes of
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
("Dem" and "Rep"); "Other" is any other candidate. Blank, void, over-
and under-vote rows of the source are not candidates and are left out of
`other` and `total`: those ballots went to nobody (45 districts,
1,155,283 ballots, in HI, ID, ME, MA, NH, NY, VT and WY). That includes
the 11,340 exhausted ballots of the ranked choice count in Maine's
second district, where the votes are those of the final round. Write-ins
and scattering are votes for someone and stay in `other`. In Alaska the
votes are the first choices of the ranked choice count.

`district` is 0 for a state with one seat (Alaska, Delaware, North
Dakota, South Dakota, Vermont and Wyoming), as in the source; the id
then ends in "-AL" (`"AK-AL"`). The delegate of the District of Columbia
is not one of the 435 and is left out.

`uncontested` is `TRUE` where the winner had no candidate of the other
major party against them (this includes California and Washington seats
that two members of one party contested, and Louisiana's fourth
district) or where no votes are reported. In Florida's 20th and
Oklahoma's 3rd district the source gives the unopposed winner 1 vote and
a state total of -1 because nothing was counted: those two rows have
`NA` for all the votes and the margin. Under a uniform swing between the
two parties an uncontested seat does not move, because there is no
opponent to gain votes from; a real race of this kind could. Pass these
districts to the `hold` argument of
[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
to keep them fixed.

Louisiana can have several candidates of one party in a district. `dem`
and `rep` are the votes of the best Democrat and the best Republican;
all other candidates, including a second Democrat or Republican, are in
`other`. The district lines are those of 2024: the ids do not mean the
same place in other years, so do not follow a district across a
redistricting. `redrawn` marks the states that drew new districts for
2024.

## License

CC0 1.0, as the source. Please cite the MIT Election Data and Science
Lab (2017), doi:10.7910/DVN/IG0UN2.

## See also

[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md),
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)

## Examples

``` r
table(us_house_2024$winner)
#> 
#> Dem Rep 
#> 215 220 

# The five closest districts
h <- us_house_2024[!us_house_2024$uncontested, ]
head(h[order(h$margin), c("id", "winner", "margin")], 5)
#>        id winner margin
#> 26  CA-13    Dem    187
#> 61  CA-45    Dem    653
#> 132 IA-01    Rep    799
#> 313 OH-09    Dem   2382
#> 81  CO-08    Rep   2449
```
