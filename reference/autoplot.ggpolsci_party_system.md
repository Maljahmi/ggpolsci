# Plot the result of party_system()

Draws a
[`party_system()`](https://maljahmi.github.io/ggpolsci/reference/party_system.md)
result as the effective number of parties over time: a line with a point
at each election for the votes, the seats or both. The axis starts at 1,
the value of a one-party system. The paper, the ink and the text follow
the theme. Set the look with the `theme` argument.

## Usage

``` r
# S3 method for class 'ggpolsci_party_system'
autoplot(object, value = c("both", "votes", "seats"), theme = NULL, ...)
```

## Arguments

- object:

  A result of
  [`party_system()`](https://maljahmi.github.io/ggpolsci/reference/party_system.md).

- value:

  What to draw: `"both"` (the default), `"votes"` or `"seats"`.

- theme:

  A complete ggplot2 theme, or `NULL` (the default) for
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md).

- ...:

  Not used.

## Value

A ggplot object.

## Details

A line breaks where an election has no figure (ParlGov has some
elections with seats and no vote shares). The caption says that the
small parties ParlGov lumps together are left out, so the numbers are a
slight undercount of the effective number of parties.

## See also

[`party_system()`](https://maljahmi.github.io/ggpolsci/reference/party_system.md)

Other party system:
[`party_system()`](https://maljahmi.github.io/ggpolsci/reference/party_system.md)

## Examples

``` r
ggplot2::autoplot(party_system(country = "GBR", from = 1945))


# Seats of the Bundestag, with the CDU and the CSU as one party; split
# rows would raise the number of parties
de <- party_system(country = "DEU", from = 1949,
                   blocs = list("CDU/CSU" = c("CDU", "CSU")))
ggplot2::autoplot(de, value = "seats")
```
