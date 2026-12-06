# Party labels for ggplot2 scales

Returns a function for the `labels` argument of a scale. The function
replaces party names or IDs with the short, English or native name from
the party table. Values that match no party come back unchanged, with no
message, because the party scale already reports them. `NA` stays `NA`.

## Usage

``` r
label_party(
  style = c("short", "english", "native", "common"),
  country = NULL,
  by = "auto"
)
```

## Arguments

- style:

  The name to show: `"short"`, `"english"`, `"native"` or `"common"`. A
  party without that name keeps the value it was given, except for
  `"common"`. `"common"` is the everyday English-language press name,
  such as "Labour", "Lib Dems" or "The Left"; it is set only for the
  parties of the United Kingdom (GBR) and Germany (DEU) that are in the
  list of `name_common` in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
  and falls back to the short name, then to the English name, then to
  the value given.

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
  and the labeller of `label_party()` work differently: there a vector
  of codes is a set for the whole plot.

- by:

  What `x` holds: `"auto"`, `"partyfacts"`, `"parlgov"`, `"manifesto"`
  or `"name"`.

## Value

A function that takes party names or IDs and returns text.

## Details

A name that fits parties in two countries stops with an error when the
labels are made (when the plot is drawn); pass `country` to settle it.
The function gets the breaks of a scale, not rows of data, so here a
vector of codes is a set of countries, as in
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
(unlike in
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md),
where a vector with one code per value applies each code to its own
value). A [`list()`](https://rdrr.io/r/base/list.html) follows the rules
of
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md):
one set for every label, or one set per label. IDs stored as text, such
as `"9001"`, are read as names unless you say `by = "partyfacts"` (or
another ID type).

## See also

[`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md),
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)

## Examples

``` r
library(ggplot2)
uk <- data.frame(party = c("Lab", "Con", "LD"), share = c(33.7, 23.7, 12.2))
ggplot(uk, aes(party, share, fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR", check = FALSE,
                   labels = label_party("english", country = "GBR"))

label_party("common", country = "GBR")(c("LD", "All", "UKIP"))
#> [1] "Lib Dems" "Alliance" "UKIP"    
```
