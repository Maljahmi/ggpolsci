# The bands of a swingometer: who has a majority, who is largest

For each swing, says which of two parties has a majority of the seats,
or, if none has, which is the larger. It is built on
[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
and feeds the swingometer recipe in the articles of the package website.

## Usage

``` r
swing_bands(
  data,
  party_a,
  party_b,
  swing = seq(-15, 15, 0.25),
  type = c("uniform", "proportional"),
  non_voting = 0,
  exclude = NULL
)
```

## Arguments

- data:

  Candidates of each district, as for
  [`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md).

- party_a, party_b:

  Two different party names. A positive swing is towards `party_a`.

- swing:

  The swings, in percentage points of the vote. The default runs from
  -15 to 15 in steps of 0.25.

- type:

  `"uniform"` or `"proportional"`, as in
  [`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md).

- non_voting:

  A number of seats whose holders do not vote, and are not in `exclude`.
  They come off the seats that count for a majority.

- exclude:

  Party names whose seats do not count for a majority.

## Value

A data frame with one row per swing: `swing`, `seats_a`, `seats_b`,
`seats_other`, `need`, `band` (a factor with the four levels, in the
order above) and `type`. The attributes `type`, `party_a`, `party_b`,
`total` and `needle` (0, the swing of the data) record the setting.

## Details

The four bands are "A majority", "A largest (hung)", "B largest (hung)"
and "B majority", with A and B replaced by the names of `party_a` and
`party_b`. A party has a majority if its seats are at least the `need`
of that swing: half of the voting seats, plus one. The voting seats are
all the seats minus `non_voting` minus the seats of the parties in
`exclude` (for example Sinn Fein, whose MPs do not take their seats, and
the Speaker). A party is "largest" if it has more seats than the other
of the two, and at least as many as every other party. `band` is `NA`
where the two are level or where a third party is the largest.

The needle is the swing of the data you give, which is 0 by definition:
the seats there are the seats the data already holds. To compare the
model with an earlier result, call the function at the observed swing
(see the swingometer article).

## What this does not show

Uniform two-party swing is a mechanical what-if, not a forecast. In 2024
Reform UK was runner-up in 98 seats, which the two-party models cannot
see, and no swing here moves votes to or from third parties, except
under `"proportional"`, which scales only the two parties.

## See also

[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)

## Examples

``` r
b <- swing_bands(districts_votes, "Lab", "Con", swing = seq(-10, 10, 2.5),
                 exclude = c("SF", "Speaker"))
b[, c("swing", "seats_a", "seats_b", "need", "band")]
#>   swing seats_a seats_b need               band
#> 1 -10.0     229     315  322 Con largest (hung)
#> 2  -7.5     273     270  322 Lab largest (hung)
#> 3  -5.0     318     219  322 Lab largest (hung)
#> 4  -2.5     365     169  322       Lab majority
#> 5   0.0     411     121  322       Lab majority
#> 6   2.5     449      87  322       Lab majority
#> 7   5.0     481      52  322       Lab majority
#> 8   7.5     505      26  322       Lab majority
#> 9  10.0     523      11  322       Lab majority
```
