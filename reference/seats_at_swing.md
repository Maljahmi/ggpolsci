# Seats after a swing in the votes, district by district

Moves the votes of one party (or of two parties against each other) by
the same amount in every district, and counts the seats each party wins
at each swing. It is a mechanical what-if on the district results you
give it, for example
[districts_votes](https://maljahmi.github.io/ggpolsci/reference/districts_votes.md)
for the United Kingdom in 2024. It is not a forecast.

## Usage

``` r
seats_at_swing(
  data,
  party,
  swing,
  type = c("margin", "uniform", "proportional"),
  by = c("party", "district"),
  id = NULL,
  by_region = NULL,
  hold = NULL
)
```

## Arguments

- data:

  A data frame of candidates, one row per district and party. See
  Details.

- party:

  One party name (not a column, unlike `party` in
  [`largest_party()`](https://maljahmi.github.io/ggpolsci/reference/largest_party.md)
  and
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)),
  or two for a swing between two parties (not with `type = "margin"`).
  The names are those of the `party` column.

- swing:

  A number, or a vector of numbers, in percentage points. Positive is
  towards `party` (towards the first of two parties).

- type:

  `"margin"`, `"uniform"` or `"proportional"`.

- by:

  `"party"` (the default) counts the seats of each party at each swing.
  `"district"` returns one row per district and swing instead: who wins,
  who is runner-up, the margin and whether the winner differs from the
  winner at a swing of 0. See the section "One row per district".

- id:

  The name of the column of `data` that holds the district id, for
  example `"district"` for a House file. By default `ons_code`, or
  `constituency` if there is no `ons_code`.

- by_region:

  `NULL`, or the name of a column of `data` (for example `"nation"` or
  `"region"`) that holds the same value for all candidates of a
  district. The seats are then counted for each value of the column,
  with the swing still applied to the whole country.

- hold:

  Districts that do not move: they keep the winner and the runner-up
  they have at a swing of 0. `NULL` (the default) holds none. Use it for
  a district where no candidate of one of the swung parties stood (an
  uncontested seat, or two Republicans against each other): a uniform
  swing would otherwise give that party a share it never had. Give
  either a logical vector with one value per row of `data` (the same for
  every row of a district, for example a column of `data`), or a
  character vector of district ids. In the result a held district has
  `margin = NA` and `changed = FALSE`, and under `by = "party"` it
  counts for its winner at every swing.

## Value

With `by = "district"`, see the section "One row per district".
Otherwise a data frame with one row per swing and party (and region):
`swing`, `party`, `seats` and, if `by_region` is set, the region column,
and `type`, which names the type of swing. With `type = "margin"` only
the seats of `party` are given. The attributes `type`, `party`, `total`
(the number of districts) and `need` (`total %/% 2 + 1`) record the
setting. Parties that win no seat at any swing are left out, unless you
named them.

## Details

`data` has one row per candidate, with a district id (`ons_code`, or
`constituency` if there is no `ons_code`), `party`, and the candidate's
`votes` (or, if there are no votes, the `share` in percent). A swing is
in percentage points of the valid votes of the district, and a positive
swing is towards `party`. The seats at a swing of 0 are the seats the
data already gives, because a district goes to its current winner when
two candidates tie.

The `type` says how the votes move:

- `"margin"`: the lead of `party` over its best rival in the district
  changes by `swing` points, in every district. It is the what-if of the
  gallery cushion: with `swing = -8.62`, every lead falls by 8.62
  points. Only the seats of `party` are counted, and the swing is the
  change in the *lead*, so it is twice the swing of the two-party types
  below.

- `"uniform"`: the share of `party` changes by `swing` points in every
  district (never below 0 or above 100). The other candidates share the
  opposite change in proportion to their own votes. With two parties,
  the first gains `swing` points and the second loses `swing` points in
  every district, and the other candidates stay where they are; this is
  the uniform two-party (Butler) swing.

- `"proportional"`: the share of `party` is multiplied by the same
  factor in every district, the factor that moves the party's national
  share by `swing` points. The other candidates share the rest in
  proportion. With two parties, each is multiplied by its own factor
  (the first gains `swing` points nationally, the second loses `swing`
  points).

## One row per district

With `by = "district"` the result has the columns `swing`, the district
id (named as in `data`, `ons_code` for
[districts_votes](https://maljahmi.github.io/ggpolsci/reference/districts_votes.md)),
`winner`, `runner_up`, `margin` (the winner's lead over the runner-up,
in points of the valid votes, after the swing) and `changed` (`TRUE`
where `winner` is not the winner at a swing of 0). The rows are in the
order of the districts in `data`, so the district id is a stable key for
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
(map it to `aes(id = )`). With `type = "margin"` only `party` is moved:
the winner is `party` or its best rival. Counting `winner` gives the
same seats as `by = "party"`. `by_region` is not used with
`by = "district"`.

Under `"uniform"` and `"proportional"` with one party, the other
candidates are rescaled to fill the votes `party` gives up or takes, so
a small party can win a seat at a large swing that it never won and
never was runner-up in. With two parties the others stay where they are,
and a third party that was within `swing` points of the losing party
wins the seat (in
[districts_votes](https://maljahmi.github.io/ggpolsci/reference/districts_votes.md),
Workers Party of Britain wins 3 seats at -5 for Labour against the
Conservatives, seats where it was runner-up to Labour by under 5
points). A seat count at a swing is a count of the data under that
assumption.

## What this does not show

A uniform swing is a mechanical what-if, not a forecast. Real swings
differ between districts and regions, tactical voting and incumbency
move them further, and candidates who did not stand are not replaced. A
seat count at a large swing is a count of the data under an extreme
assumption.

## See also

[`swing_bands()`](https://maljahmi.github.io/ggpolsci/reference/swing_bands.md),
which turns the result into the bands of a swingometer, and
[`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md) for
the swing between two elections.

## Examples

``` r
# Labour's seats if its lead fell by 5 or by 10 points in every seat
seats_at_swing(districts_votes, "Lab", c(-5, -10), type = "margin")
#>   swing party seats   type
#> 1    -5   Lab   360 margin
#> 2   -10   Lab   307 margin

# Labour against the Conservatives, a 3-point swing to the Conservatives
s <- seats_at_swing(districts_votes, c("Lab", "Con"), -3, type = "uniform")
s[s$party %in% c("Lab", "Con"), ]
#>   swing party seats    type
#> 1    -3   Lab   355 uniform
#> 2    -3   Con   179 uniform

# Who wins each district at a swing of 5 points from Labour to the
# Conservatives, and which seats change hands
d <- seats_at_swing(districts_votes, c("Lab", "Con"), -5, type = "uniform",
                    by = "district")
table(d$winner[d$changed])
#> 
#>         Con Independent      Reform         SNP         WPB 
#>          98           3           1           1           3 
```
