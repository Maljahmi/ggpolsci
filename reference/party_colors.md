# Party colors as a named vector of hex codes

Looks up parties (see
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
for the matching rules) and returns their colors as uppercase `#RRGGBB`
codes, named by the values of `x`. Values that match no party get gray
(`#999999`), and one message lists them (once per session).

## Usage

``` r
party_colors(
  x,
  country = NULL,
  by = "auto",
  tint = 0,
  extra = NULL,
  role = c("fill", "line", "text"),
  bg = "white"
)

party_colours(
  x,
  country = NULL,
  by = "auto",
  tint = 0,
  extra = NULL,
  role = c("fill", "line", "text"),
  bg = "white"
)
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

- tint:

  A number from 0 to 1 that mixes the colors with white: 0 leaves them
  unchanged and 1 gives white. Gray for unmatched values is not tinted.

- extra:

  Colors for parties that are not in the party table: a named character
  vector such as `c("My party" = "#336699")`. The names are matched like
  the values of `x` (exactly, then after folding case, accents and
  punctuation; IDs with `by`). They are used only for values with no
  match in the table, and they count as found, so they are not in the
  not-found message. A name that matches a party of the table is an
  error of class `ggpolsci_error_extra_conflict`; a color that R cannot
  read is an error of class `ggpolsci_error_extra_color`. `tint` and
  `role` apply to them too.

- role:

  What the colors are for: `"fill"` (the default) leaves them as they
  are. `"line"` and `"text"` darken a color that is too pale against
  `bg`, until its contrast reaches 3 to 1 (lines, WCAG 2 for graphics)
  or 4.5 to 1 (text). The darkening is done in OKLCH: the hue stays the
  same, lightness goes down in steps of 0.01, and chroma is cut back to
  what sRGB can show. A color that already passes is not changed.
  Yellows turn olive, because a yellow cannot be dark without changing
  how it looks. The gray of unmatched values is darkened too. A `tint`
  is applied first, so a tint that makes a color too pale for its role
  is undone by `role`.

- bg:

  The background color for `role`, such as `"white"` (the default). On a
  dark background the colors are lightened instead.

## Value

A named character vector, the same length as `x`.

## See also

[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md),
[`add_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/add_party_colors.md)

Other party tools:
[`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md),
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md),
[`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)

## Examples

``` r
party_colors(c("Lab", "Con"), country = "GBR")
#>       Lab       Con 
#> "#DC241F" "#0087DC" 
party_colors(c("CDU", "SPD"), country = "DEU", tint = 0.3)
#>       CDU       SPD 
#> "#4D4D4D" "#EB4D57" 

# A party the table does not have
party_colors(c("Lab", "My party"), country = "GBR",
             extra = c("My party" = "#336699"))
#>       Lab  My party 
#> "#DC241F" "#336699" 

# The SNP's yellow is faint as text on white; "text" darkens it
party_colors("SNP", country = "GBR")
#>       SNP 
#> "#FFF95D" 
party_colors("SNP", country = "GBR", role = "text")
#>       SNP 
#> "#7D7800" 
```
