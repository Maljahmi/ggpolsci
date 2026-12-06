# Factor of parties ordered from left to right

Turns party names or IDs into a factor whose levels run from the lowest
`left_right` score to the highest. Parties with no score, or with no
match, come last in alphabetical order. `NA` stays `NA`.

## Usage

``` r
party_factor(x, country = NULL, by = "auto")
```

## Arguments

- x:

  Party names or IDs. A vector of text, a factor or numbers.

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

- by:

  What `x` holds: `"auto"`, `"partyfacts"`, `"parlgov"`, `"manifesto"`
  or `"name"`.

## Value

A factor with the same length as `x`. The levels are the values of `x`
as text.

## Details

When a party's score is its family's value, not an expert score (see
`left_right_source` in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)),
the order of that party may not be meaningful, and a message says so
once per session for each set of parties (class
`ggpolsci_message_imputed_left_right`). The party scales with
`order = "left_right"` and
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
give the same message.

The order follows the scores of
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
which are ParlGov's expert scores for the parties it covers; parties
within about 0.5 points of each other are not meaningfully ordered (for
example, the Liberal Democrats sit just left of Labour in the UK).

## See also

[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)

## Examples

``` r
party_factor(c("Con", "Lab", "LD"), country = "GBR")
#> [1] Con Lab LD 
#> Levels: LD Lab Con
```
