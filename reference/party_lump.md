# Group small parties into "Other"

Turns a party column into a factor in which parties with few seats are
replaced by one label, so a chart or a table shows the large parties and
one "Other" group. The seats of a party are added up over all rows that
name it.

## Usage

``` r
party_lump(
  party,
  seats,
  min = 1,
  other = "Other",
  same_color = TRUE,
  country = NULL,
  same_colour = NULL
)
```

## Arguments

- party:

  Party names or IDs, one per row.

- seats:

  Seats of each row: numbers that are not missing or negative, one per
  row.

- min:

  A party with fewer seats than this (in total) is lumped. The default
  of 1 lumps only parties with no seats.

- other:

  The label of the lumped group.

- same_color:

  `TRUE` to lump a party whose color is the same as that of a party with
  more seats. See the details.

- country:

  Optional ISO 3166 alpha-3 country codes (for example `"GBR"`) that
  limit the search. One code applies to every value of `x`. A vector
  with one code per value applies each code to its own value (`NA`
  searches all countries), so a bare data frame column and `df$col`
  behave the same. To search a set of countries, give a
  [`list()`](https://rdrr.io/r/base/list.html): a list of length 1 holds
  one set for every value, and a list with one entry per value holds one
  set per value, such as `list("GBR", c("DEU", "AUT"))`. Any other
  length is an error of class `ggpolsci_error_country_length`. The party
  scales
  ([`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  and
  [`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md))
  and the labeller of
  [`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
  work differently: there a vector of codes is a set for the whole plot.

- same_colour:

  An alias of `same_color` (British spelling). If both are given and
  differ, the function stops with an error.

## Value

A factor with one value per row of `party`, with the attribute `lumped`:
a logical vector that is `TRUE` for the rows put in `other`.

## Details

A party is lumped when:

- its total seats are fewer than `min`; or

- `same_color = TRUE`, its total seats are `min` or more, and its color
  in the party table is the same hex code as that of a party with more
  seats in the same data. Two such parties would be indistinguishable in
  a chart, so the smaller one goes to `other`. Parties with the same
  seats and the same color are both kept. A party with no match in the
  table has no color to compare and is never lumped for its color. A
  message, once per session (class `ggpolsci_message_same_color`), names
  the parties lumped for their color.

Parties are matched as in
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md),
and only for the color rule. A value that matches parties of several
countries has no color to compare, so it is never lumped for its color;
pass `country` to give it one. The party column is compared as text, so
the same text in two countries is one party here; lump each country on
its own when that matters.

The levels are the kept parties in the order of their first appearance
in `party`, then `other`. `other` is a level only when some row is
lumped. `NA` stays `NA`. The factor carries the attribute `lumped`
(which rows were lumped); it is lost when you subset the rows (`x[i]`,
or a data frame subset), and the label in `other` then counts as an
ordinary party for
[`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md).

This function does not decide what counts as "small" for you, does not
merge parties that are the same party under two names (see
[`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md)),
and does not change the party table's colors.

## See also

[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
to order the parties,
[`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md)

Other party tools:
[`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md),
[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
[`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)

## Examples

``` r
uk <- elections_example[elections_example$country == "GBR", ]
grouped <- party_lump(uk$party, uk$seats, min = 10, country = "GBR")
table(grouped)
#> grouped
#>   Lab   Con    LD Other 
#>     1     1     1    16 
sum(attr(grouped, "lumped"))
#> [1] 16
```
