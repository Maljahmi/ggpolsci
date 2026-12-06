# The 2022 US House election by district

One row for each of the 435 districts of the 2022 election, with the
same columns as
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md).
It is the "before" data for comparing the two elections seat by seat
(the ids are the same 435).

## Usage

``` r
us_house_2022
```

## Format

A data frame with 435 rows and 12 columns, the same as
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md):

- state:

  Character. The postal code of the state.

- district:

  Integer. The district number; 0 for a state with one seat.

- id:

  Character. A key such as `"AL-01"`; `"AK-AL"` for a state with one
  seat. The same 435 ids as `us_house_2024`, in the same order.

- dem, rep:

  Integer. The votes of the best Democratic and the best Republican
  candidate (0 if none stood).

- other:

  Integer. The votes of all other candidates, write-ins and scattering
  included, but not blank, void, over- or under-votes.

- total:

  Integer. All candidates' votes, added up from the candidate rows.

- winner:

  Character. "Dem", "Rep" or "Other".

- runner_up:

  Character. The party of the candidate in second place; `NA` if there
  was none.

- margin:

  Integer. The winner's lead over the runner-up in votes (the winner's
  own votes if unopposed; `NA` if nothing was counted).

- uncontested:

  Logical. See above.

- redrawn:

  Logical. Always `FALSE` in 2022; see
  [us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md).

## Source

MIT Election Data and Science Lab (2017), "U.S. House of Representatives
elections 1976-2024", Harvard Dataverse,
[doi:10.7910/DVN/IG0UN2](https://doi.org/10.7910/DVN/IG0UN2) . Maine's
2nd district: Maine Secretary of State, via Ballotpedia.

## Details

The votes are from the MIT Election Data and Science Lab file "U.S.
House 1976-2024" (general election, not special, 2022), built by the
same rules as
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md):
fusion tickets are added up, blank, void, over- and under-vote rows and
exhausted ranked choice ballots are left out, and the winner is the
candidate with the most votes. The result is the certified one: 222
Republicans and 213 Democrats.

In Maine's second district the source mixes rounds of the ranked choice
count. The row here is the final round: Golden (Dem) 165,136, Poliquin
(Rep) 146,142, no other votes, total 311,278, margin 18,994. Source: the
Maine Secretary of State's tabulation, as reported by Ballotpedia,
"Maine's 2nd Congressional District election, 2022". The other candidate
(Bond, 21,655 votes) and 393 write-ins were eliminated in the first
round and are not in `other`.

`uncontested` is `TRUE` where the winner had no candidate of the other
major party against them (this includes California seats that two
members of one party contested) or where no votes were counted. For the
unopposed winners in Florida's 5th and Louisiana's 4th district the
source gives 1 vote and a state total of 1, because nothing was counted:
those two rows have `NA` for all the votes and the margin (in 2024 the
source codes this as -1). Other uncontested seats have real counts.

The district lines are those of 2022, which differ from 2024 in the
states marked in `redrawn` of
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md):
the ids do not mean the same place there, so do not follow a district
across a redistricting. `redrawn` is `FALSE` in every row here.

## License

CC0 1.0, as the source. Please cite the MIT Election Data and Science
Lab (2017), doi:10.7910/DVN/IG0UN2.

## See also

[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md)

## Examples

``` r
table(us_house_2022$winner)
#> 
#> Dem Rep 
#> 213 222 

# Seats that changed hands, same district number
m <- merge(us_house_2022, us_house_2024, by = "id", suffixes = c("_22", "_24"))
table(m$winner_22, m$winner_24)
#>      
#>       Dem Rep
#>   Dem 204   9
#>   Rep  11 211
```
