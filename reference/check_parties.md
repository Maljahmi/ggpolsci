# Check how party names or IDs match the party table

Looks up each value as
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
does, but never stops on a value that does not match or matches several
parties and never gives the not-found message. Use it on a column before
you plot it, to see which values the package will find.

## Usage

``` r
check_parties(x, country = NULL, by = "auto")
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

A data frame with one row per element of `x` and the columns `value` (as
text), `status`, `partyfacts_id` (`NA` unless matched) and `suggestion`
(text or `NA`).

## Details

The `status` of each value is one of:

- `"matched"`: one party of the table;

- `"ambiguous"`: two or more parties (pass `country`, or use IDs). The
  `suggestion` lists them;

- `"unmatched"`: none. The `suggestion` is the closest name in the
  table, as in the "Did you mean" of the not-found message, or `NA`;

- `"alias-of-predecessor"`: one party, found through an alias that names
  an older party which ParlGov counts as the same party as the current
  one, such as UMP for The Republicans (France). The row and Party Facts
  ID are the current party's, and the `suggestion` is its short name.
  Only the aliases that the `notes` of the table name as older parties
  are recognized, so a longer form of the old name can show as
  `"matched"`.

One row comes back for every element of `x`, in order, so a value that
repeats repeats in the result. A missing or blank value is
`"unmatched"`. Wrong country codes still stop the function, as in
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md).

This function does not check colors (see
[`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)),
and does not change anything.

## See also

[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md),
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md)

Other party tools:
[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md),
[`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)

## Examples

``` r
check_parties(c("Lab", "UMP", "Zzz"), country = c("GBR", "FRA", NA))
#>   value               status partyfacts_id suggestion
#> 1   Lab              matched          1516       <NA>
#> 2   UMP alias-of-predecessor          8168         LR
#> 3   Zzz            unmatched            NA       <NA>
check_parties(c("Con", "Labour"), country = "GBR")
#>    value  status partyfacts_id suggestion
#> 1    Con matched          1567       <NA>
#> 2 Labour matched          1516       <NA>
```
