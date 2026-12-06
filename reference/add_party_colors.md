# Add a party color column to a data frame

Adds a `party_color` column with the hex color of each row's party. See
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
for the matching rules. Rows whose party is not found get gray
(`#999999`), and one message lists them (once per session).

## Usage

``` r
add_party_colors(data, party, country = NULL, by = "auto")

add_party_colours(data, party, country = NULL, by = "auto")
```

## Arguments

- data:

  A data frame.

- party:

  The column with party names or IDs, as a bare column name (no quotes).

- country:

  Optional ISO 3166 alpha-3 country codes: a column of `data` (a bare
  name, `.data$name` or `data$name`), or a value such as `"GBR"`. A
  single code applies to every row. A vector with one code per row
  limits each row to its own country (an `NA` there searches all
  countries), so a bare column and `data$col` give the same result. To
  search a set of countries, give a
  [`list()`](https://rdrr.io/r/base/list.html): one entry for every row,
  or one per row. Any other length is an error of class
  `ggpolsci_error_country_length`.

- by:

  What `x` holds: `"auto"`, `"partyfacts"`, `"parlgov"`, `"manifesto"`
  or `"name"`.

## Value

`data` with a `party_color` column. An existing `party_color` column is
replaced.

## See also

[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)

## Examples

``` r
votes <- data.frame(party = c("Lab", "CDU", "SPD"),
                    iso = c("GBR", "DEU", "DEU"))
add_party_colors(votes, party, country = iso)
#>   party iso party_color
#> 1   Lab GBR     #DC241F
#> 2   CDU DEU     #000000
#> 3   SPD DEU     #E3000F
```
