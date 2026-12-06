# Cite the party colors in a plot

Writes one sentence for a figure note or a methods section: the package
version, its DOI, how many parties the plot shows, where their colors
come from and when they were checked.

## Usage

``` r
cite_party_colors(plot = ggplot2::last_plot())

cite_party_colours(plot = ggplot2::last_plot())
```

## Arguments

- plot:

  A ggplot with at least one party scale
  ([`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  or
  [`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)).
  The default is the last plot drawn.

## Value

One character string. The function builds the plot, so a message that
lists values that matched no party can appear, if it has not been shown
in this session; it explains a lower count. The readability message of
the party scales and the seat chart's message about repeated parties are
held back. The readability message still comes when the plot is drawn,
also if you cite the plot first.

## Details

The sentence counts the parties that the plot's party legends show, each
once, even when two scales (for example `fill` and `colour`) show the
same party. A party listed in `limits =` is counted even when it has no
data, because the legend shows it. Values that match no party, and `NA`,
are left out. The sources are listed in the order Wikidata, Wikipedia,
party websites and manual, and a source with no parties is left out. A
party whose source is not recorded is counted as "source not recorded",
so the source counts always add up to the number of parties. When all
the colors were checked on one day, the sentence gives that one date.
The DOI is left out until the package has one.

A second sentence names the sources of the party IDs, names, families
and left-right scores in the table: Party Facts (Döring and Regel 2019,
<doi:10.1177/1354068818820671>) and ParlGov (Döring and Manow 2024,
<doi:10.7910/DVN/2VZ5ZC>).

Colors that you gave with `extra =` are counted apart, as "N
user-supplied colors", and the parties of the table are counted without
them. A plot that has only such colors gets "0 parties" and the count of
user-supplied colors.

The sentence does not mention `tint`. If you lightened the colors, add
that yourself.

A patchwork figure is not supported yet: cite each plot on its own.

## See also

[`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)

## Examples

``` r
library(ggplot2)
uk <- data.frame(party = c("Lab", "Con", "LD"), share = c(33.7, 23.7, 12.2))
p <- ggplot(uk, aes(party, share, fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR", check = FALSE)
cite_party_colors(p)
#> [1] "Party colors from ggpolsci 1.4.0: 3 parties; sources: Wikidata (3); checked 2026-11-05 to 2026-11-26. Party IDs, names, families and left-right scores: Party Facts (Döring and Regel 2019) and ParlGov (Döring and Manow 2024)."
```
