# The 2024 US presidential election by state

One row for each of the 50 states and the District of Columbia: the
votes for Harris and Trump, the votes cast, the margin and the electoral
votes. It is the data for
[`closest_flip()`](https://maljahmi.github.io/ggpolsci/reference/closest_flip.md).

## Usage

``` r
us_president_2024
```

## Format

A data frame with 51 rows and 11 columns:

- state:

  Character. The postal code ("DC" for the District of Columbia).

- name:

  Character. The name of the state.

- ev:

  Integer. The state's electoral votes.

- ev_flip:

  Integer. The electoral votes that follow the statewide vote.

- ev_fixed_dem, ev_fixed_rep:

  Integer. District electors, as cast, for the Democratic and the
  Republican candidate (0 outside Maine and Nebraska).

- dem, rep:

  Integer. Votes for the Democratic and the Republican candidate.

- total:

  Integer. The votes cast in the state, as the source file gives them.

- margin:

  Integer. The winner's lead in votes.

- winner:

  Character. "Democratic" or "Republican".

## Source

MIT Election Data and Science Lab (2017), "U.S. President 1976-2020",
Harvard Dataverse,
[doi:10.7910/DVN/42MVDX](https://doi.org/10.7910/DVN/42MVDX) , version
10 (2025-11-20), with 2024 added. Electoral votes: National Archives,
"Electoral College allocation",
<https://www.archives.gov/electoral-college/allocation>.

## Details

The votes are from the MIT Election Data and Science Lab file "U.S.
President 1976-2020", version 10 (2025-11-20). `dem` and `rep` are the
Democratic and Republican candidates' votes; `total` is the file's
`totalvotes` for the state, which in the District of Columbia and in New
York does not equal the sum of the file's candidate rows (it counts
undervotes differently), so do not read `total - dem - rep` as the other
candidates' votes. The national sums are 75,017,613 for Harris and
77,302,580 for Trump, and `data-raw/us_president_2024.R` checks them.

The electoral votes are those of the 2020-census apportionment, which
applies to 2024 (National Archives, 538 in all). Maine and Nebraska give
two electors to the statewide winner and one to the winner of each
congressional district. The district electors are fixed as cast in 2024:
Maine 1 Democratic and 1 Republican, Nebraska 1 Democratic and 2
Republican. `ev_flip` is the electors that follow the statewide vote
(for Maine and Nebraska 2, for the others all of them) and
`ev_fixed_dem` and `ev_fixed_rep` are the fixed ones. As cast, Trump won
312 electoral votes and Harris 226.

## License

CC0 1.0, as the source. Please cite the MIT Election Data and Science
Lab (2017), doi:10.7910/DVN/42MVDX.

## See also

[`closest_flip()`](https://maljahmi.github.io/ggpolsci/reference/closest_flip.md)

## Examples

``` r
# Trump's 312 electoral votes, with the district electors as cast
sum(us_president_2024$ev_flip[us_president_2024$winner == "Republican"]) +
  sum(us_president_2024$ev_fixed_rep)
#> [1] 312

# The smallest margins
head(us_president_2024[order(us_president_2024$margin), c("state", "margin")], 4)
#>    state margin
#> 31    NH  22965
#> 49    WI  29397
#> 1     AK  44432
#> 34    NV  46008
```
