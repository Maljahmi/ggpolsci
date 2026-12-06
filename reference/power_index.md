# Voting power of each party: Banzhaf and Shapley-Shubik indices

Treats the chamber as a weighted voting game: each party is a player
with its seats as weight, and a coalition wins when it holds at least
`quota` seats. The index of a party is how often it is pivotal: how
often adding it turns a losing coalition into a winning one. A party
with a small seat share can have a large index (a kingmaker), and a
party with many seats can have none (a dummy).

## Usage

``` r
power_index(
  data,
  party,
  seats,
  quota = NULL,
  index = c("banzhaf", "shapley"),
  blocs = NULL,
  exclude = NULL
)
```

## Arguments

- data:

  A data frame with one row per party.

- party, seats:

  Bare column names of `data`: the party names and the seats of each
  party (whole numbers of 0 or more). Each party can appear once.

- quota:

  The seats a winning coalition needs: a whole number from 1 to the
  seats of all parties. The default is `floor(total / 2) + 1`, more than
  half of all seats, excluded parties included.

- index:

  `"banzhaf"` (the default) or `"shapley"`.

- blocs:

  A named list of party names: the parties of each bloc, joined into one
  player named after the list. A party can be in one bloc only.

- exclude:

  Party names that no coalition can include (a restricted game). A bloc
  is excluded as a whole, so give all of its members or none.

## Value

A data frame with one row per player (a party, or a bloc) in the order
of `data`, with columns `party`, `seats`, `value` and `normalized`. The
attributes `index`, `quota` and `total` say which index and quota were
used and the seats of all parties.

## Indices

- `"banzhaf"` (the default; Banzhaf 1965): the share of all coalitions
  of the other players that the party turns from losing to winning (a
  swing). Every coalition counts equally, whatever its size. `value` is
  this share (the absolute Banzhaf index, from 0 to 1) and `normalized`
  divides each count of swings by the sum of all counts, so that the
  column adds up to 1 (the normalized Banzhaf index).

- `"shapley"` (Shapley and Shubik 1954): the share of all orders in
  which the players could join in which the party is the one that takes
  the coalition over the quota. `value` and `normalized` are the same,
  and add up to 1.

The index is computed exactly, by dynamic programming over seat counts:
the number of coalitions with each total of seats is built up one player
at a time, so the 2^n coalitions are never listed and the cost grows
with the number of parties and the size of the quota, not with 2^n. It
is meant for seats; with vote counts the quota is large and the table
with it, so divide them first (for example into thousands).

## Blocs and excluded parties

`blocs` joins parties into one player that votes as one, as in
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md):
`blocs = list("CDU/CSU" = c("CDU", "CSU"))` gives one row for the bloc,
with the seats of its members added up. `exclude` names parties that no
coalition includes (parties that others rule out as partners, as
`exclude = "AfD"` for the German parties that refuse to work with it).
They stay in the total, so the default quota is unchanged, but they can
never join: this is a restricted game, and the index measures power
among the parties left. Excluded parties show an index of 0, as dummies.
A party with 0 seats is not a player and gets no row. If the parties
left cannot reach the quota together, no party has any power: the values
are 0, `normalized` is `NA` and a message says so.

## What this does not do

The index uses seats only. It does not know the left-right line, which
parties will talk to each other (except what you give in `exclude`), or
that parties have policy goals, so it says who could be pivotal, not who
is likely to be in government. It treats every coalition of the parties
left as equally possible (Banzhaf) or every order of joining as equally
likely (Shapley and Shubik). It is not a prediction.

## References

Banzhaf, J. F. (1965). Weighted voting doesn't work: a mathematical
analysis. *Rutgers Law Review* 19(2), 317-343.

Shapley, L. S. and Shubik, M. (1954). A method for evaluating the
distribution of power in a committee system. *American Political Science
Review* 48(3), 787-792.

## See also

[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
for the coalitions themselves,
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)
for the party in the middle of the left-right line.

Other coalitions:
[`autoplot.ggpolsci_coalitions()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_coalitions.md),
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md),
[`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md),
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)

## Examples

``` r
# Germany, 2025 federal election: the CDU and the CSU as one bloc, and the
# AfD left out by the other parties
de <- subset(elections_example, country == "DEU" & seats > 0)
bl <- list("CDU/CSU" = c("CDU", "CSU"))
power_index(de, party, seats, blocs = bl, exclude = "AfD")
#>     party seats value normalized
#> 1 CDU/CSU   208 0.625        0.5
#> 2     AfD   152 0.000        0.0
#> 3     SPD   120 0.375        0.3
#> 4  B90/Gr    85 0.125        0.1
#> 5   Linke    64 0.125        0.1
#> 6     SSW     1 0.000        0.0

# The same game with Shapley-Shubik power
power_index(de, party, seats, blocs = bl, exclude = "AfD", index = "shapley")
#>     party seats      value normalized
#> 1 CDU/CSU   208 0.58333333 0.58333333
#> 2     AfD   152 0.00000000 0.00000000
#> 3     SPD   120 0.25000000 0.25000000
#> 4  B90/Gr    85 0.08333333 0.08333333
#> 5   Linke    64 0.08333333 0.08333333
#> 6     SSW     1 0.00000000 0.00000000

# Seats and power differ: with weights 4, 3, 2 and 1 and a quota of 6, the
# parties with 3 and with 2 seats have the same power (3/12 each)
game <- data.frame(p = c("A", "B", "C", "D"), s = c(4, 3, 2, 1))
power_index(game, p, s, quota = 6)
#>   party seats value normalized
#> 1     A     4 0.625 0.41666667
#> 2     B     3 0.375 0.25000000
#> 3     C     2 0.375 0.25000000
#> 4     D     1 0.125 0.08333333
```
