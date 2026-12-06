# The closest path to flipping the Electoral College

Finds the states of the winner that would have to change hands, at the
least cost in votes, to give the loser the `target` of electoral votes
(270). It is a covering knapsack solved exactly by dynamic programming
over the electoral votes, not a greedy sort: the states with the fewest
voters per electoral vote are not always the best set.

## Usage

``` r
closest_flip(
  data,
  state,
  ev,
  margin_votes,
  winner,
  target = 270,
  fixed_ev = NULL
)
```

## Arguments

- data:

  A data frame with one row per state (or other unit).

- state, ev, margin_votes, winner:

  Columns of `data` (bare names or strings): the unit's name, its
  electoral votes that follow the vote (whole numbers above 0), the
  winner's lead in votes (0 or more, not missing) and the winner's name
  (one of two values).

- target:

  Electoral votes the loser needs: one whole number, 270 by default.

- fixed_ev:

  Electoral votes that each side holds outside the rows of `data` (the
  district electors of Maine and Nebraska): a numeric vector named by
  party, or `NULL` (none).

## Value

A data frame with one row for each state that the overall winner won,
fewest voters first: `state`, `ev`, `margin_votes`, `cost` (voters who
would have to switch), `chosen` (in the closest path), `cum_ev` (the
loser's electors plus those of the states down to this row, in this
order) and `cum_ev_chosen` (the same, counting only the chosen states,
`NA` for the others). Attributes: `winner`, `loser`, `target`,
`needed_ev` (the electors the path must add), `total_cost` (voters),
`total_ev` (the loser's electors after the flips) and `start_ev` (the
electors of each side before).

## Details

The cost of a state is the number of voters who would have to switch
from the winner to the loser for the loser to lead:
`floor(margin / 2) + 1`. The result is a lower bound and a way to
describe how close a result was. It is not a campaign plan: states do
not swing one by one with perfect knowledge, swings are correlated, the
popular vote is ignored, and a faithless elector is not modelled. It is
not the tipping-point state, which is a different idea.

Maine and Nebraska give two electors to the statewide winner and one to
the winner of each congressional district. Give a state row only the
electors that follow the statewide vote and pass the district electors
that stay as cast in `fixed_ev`.
[us_president_2024](https://maljahmi.github.io/ggpolsci/reference/us_president_2024.md)
does this with its columns `ev_flip`, `ev_fixed_dem` and `ev_fixed_rep`.

## Ties

If the two sides hold the same number of electors (269 each), the input
is rejected. A path that ends at exactly 269 does not reach the `target`
of 270, because the House decides a tie, so it is not counted as a flip.

## Errors

A missing margin, a tie in electors and a target that cannot be reached
are errors of class `ggpolsci_error_args`.

## See also

[us_president_2024](https://maljahmi.github.io/ggpolsci/reference/us_president_2024.md),
[`threshold_gaps()`](https://maljahmi.github.io/ggpolsci/reference/threshold_gaps.md)

## Examples

``` r
d <- us_president_2024
fixed_ev <- c(Democratic = sum(d$ev_fixed_dem), Republican = sum(d$ev_fixed_rep))
p <- closest_flip(d, state, ev_flip, margin, winner, fixed_ev = fixed_ev)
attr(p, "total_cost")
#> [1] 114885
p[p$chosen, c("state", "ev", "cost")]
#>   state ev  cost
#> 1    WI 10 14699
#> 4    MI 15 40052
#> 7    PA 19 60134
```
