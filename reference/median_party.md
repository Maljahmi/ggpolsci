# The median party: the party that holds the middle seat

Puts the parties on the left-right line, counts seats from the left, and
returns the party that holds seat `ceiling((N + 1) / 2)`, where N is the
total of seats. Every simple majority made of neighbors on the line
includes this party, which is why it is central to one-dimensional
models of policy-seeking parties (Black 1948; Laver and Schofield 1990).

## Usage

``` r
median_party(data, party, seats, country = NULL, order = NULL)
```

## Arguments

- data:

  A data frame with one row per party.

- party, seats:

  Bare column names of `data`: the party names and their seats (whole
  numbers of 0 or more). Each party can appear once; parties with 0
  seats are ignored.

- country:

  Optional ISO 3166 alpha-3 country codes (for example `"DEU"`; a column
  of `data` or `data$col`), used to find the left-right scores in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md).
  Without it, names are matched in every country of the table: a short
  name such as "SPD" can then match parties of several countries (an
  error), and one message names the countries the scores come from. Not
  used with `order =`.

- order:

  Optional party names from left to right, to use instead of the scores
  in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md).

## Value

A data frame with one row for the median party, or two when the seats
split, and the columns `party`, `seats` (the party's seats),
`left_right` (its score, `NA` when `order` is used), `median_seat` (the
middle seat the party holds, counted from the left), `split` and
`imputed`.

## Details

With an even N, the two middle seats (`N / 2` and `N / 2 + 1`) can
belong to two parties. The result then has both, with `split = TRUE`.
When both seats are held by one party, the result has that party only.

The order comes from the `left_right` scores in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
for the country given in `country`, or from `order =`, which lists the
parties from left to right. A party's score may be its family's value,
not an expert score (see `left_right_source` in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)).
When the median party has such a score, or when moving any party that
has one to either end of the line would change the median party,
`imputed` is `TRUE` and a message names those parties, once per session
(class `ggpolsci_message_imputed_left_right`). In Germany, for example,
ParlGov gives the AfD only a family-level score (its family's value, not
an expert score): if the AfD stood left of the CDU, the SPD would be the
median party.

## What this does not do

The median party depends on one line only. It ignores other policy
dimensions, the size of the gap between parties, parties that refuse to
work together, and the incentives of the parties. Parties on the same
score are put in order by name, and a message says so when this decides
the result. A party with no score (or not in `order`) is left out of the
line, and a message names it and its seats; N is then the seats of the
parties that have a place, so the median can differ from the median of
the whole chamber.

## References

Black, D. (1948). On the rationale of group decision-making. *Journal of
Political Economy* 56(1), 23-34.

Laver, M. and Schofield, N. (1990). *Multiparty Government: The Politics
of Coalition in Europe*. Oxford University Press.

## See also

[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md),
[`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md)

Other coalitions:
[`autoplot.ggpolsci_coalitions()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_coalitions.md),
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md),
[`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md),
[`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md)

## Examples

``` r
# Germany, 2025: the party that holds the middle seat of the Bundestag
de <- subset(elections_example, country == "DEU" & seats > 0)
median_party(de, party, seats, country = "DEU")
#> median_party(): no left-right score, so left out of the line (1 of 630 seats): SSW. The median is of the seats of the other parties.
#>   party seats left_right median_seat split imputed
#> 1   CDU   164        6.3         315 FALSE    TRUE

# Made-up parties placed with `order =`
four <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
median_party(four, p, s, order = c("L", "C", "R", "X"))
#>   party seats left_right median_seat split imputed
#> 1     R    10         NA          51 FALSE   FALSE
```
