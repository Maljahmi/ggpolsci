# Getting started: an election-results chart

ggpolsci gives each party in your figure its own color from a checked
table, and tells you when the colors are hard to tell apart. This guide
makes one chart, from start to finish: the vote shares of the main
parties in the United Kingdom general election of 2024.

## The data

The package ships a small table of election results,
`elections_example`. Here are the six parties with the most votes in the
United Kingdom. The code picks them: it orders the rows by `votes` and
keeps the first six. The table is a small example for learning, not data
for research.

``` r

library(ggpolsci)
library(ggplot2)

uk <- subset(elections_example, country == "GBR")
uk <- uk[order(uk$votes, decreasing = TRUE), ][1:6, ]
uk[, c("party", "vote_share")]
#>    party vote_share
#> 1    Lab       33.7
#> 2    Con       23.7
#> 7 Reform       14.3
#> 3     LD       12.2
#> 9     GP        6.4
#> 4    SNP        2.5
```

The `party` column holds short names such as `Lab` and `Con`. We put the
parties in order of vote share, so the bars run from the largest to the
smallest.

``` r

uk$party <- reorder(uk$party, uk$vote_share)
```

## The chart

[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
colors each bar with its party’s color. `country = "GBR"` tells it to
look for the parties in the United Kingdom only, so a short name that
two countries share cannot be mixed up.
[`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
swaps the short names for the English names. The bars are horizontal
because the names are long.

``` r

p <- ggplot(uk, aes(vote_share, party, fill = party)) +
  geom_col(show.legend = FALSE) +
  scale_fill_party(country = "GBR") +
  scale_y_discrete(labels = label_party("english", country = "GBR")) +
  labs(x = "Share of the vote (percent)", y = NULL,
       title = "United Kingdom, general election 2024") +
  theme_polsci()
p
#> scale_fill_party(): some colors may be hard to tell apart: SNP is pale on white (contrast 1.10). Add direct labels, set colors by hand with a manual scale, or use `check = FALSE`.
#> ℹ This message is shown once per session.
```

![](ggpolsci_files/figure-html/chart-1.png)

[`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
is a plain theme with a light grid and the title on the left.

## The message about SNP

The scale printed a message.
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
checks, when the plot is drawn, that the colors on the plot can be told
apart. Here it found that the color of the Scottish National Party (SNP)
is pale on a white background (a contrast of 1.10; the check flags
anything below 1.5). That is a note to you, not an error: the chart is
drawn. The bar is a pale yellow and still visible, but it would be faint
in print. The [readable-figures
guide](https://maljahmi.github.io/ggpolsci/articles/readable-figures.md)
explains the check and what you can do about it, such as labeling the
bar directly. Each message is shown once per session, so drawing the
same plot again stays quiet. A message hidden with
[`suppressMessages()`](https://rdrr.io/r/base/message.html) or the chunk
option `message = FALSE` also counts as shown;
`options(rlib_message_verbosity = "verbose")` shows each message every
time.

## Matching parties

Here the values in `party` are short names. The scale also accepts
English and native names. IDs work too if you say what they are: make
the column a factor and pass `by = "partyfacts"`, `by = "parlgov"` or
`by = "manifesto"`, for example `fill = factor(id)` with
`scale_fill_party(by = "partyfacts")`.
([`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
and
[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
read plain numbers as Party Facts IDs.) The exact rules are in
[`?party_lookup`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md).
A value that matches no party is drawn in gray, and a message lists it.

## Save the figure

[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
saves at a standard size: `"single"` is 3.5 inches wide, `"double"` is 7
inches, and raster files such as PNG and TIFF get 300 dpi. The file type
comes from the extension.

``` r

f <- save_figure(p, tempfile(fileext = ".png"), width = "double")
file.exists(f)
#> [1] TRUE
unlink(f)
```

The SNP message did not come again.
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
draws the plot once more, and the scale checks the colors once more, but
the message is the same as above, and each message is shown once per
session.

## Cite the colors

[`cite_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
writes one sentence for a figure note: the package version, how many
parties the plot shows, where their colors come from and when they were
checked. A second sentence names Party Facts and ParlGov, the sources of
the party IDs, names, families and left-right scores.

``` r

cite_party_colors(p)
#> [1] "Party colors from ggpolsci 1.4.0: 6 parties; sources: Wikidata (6); checked 2026-11-05 to 2026-11-26. Party IDs, names, families and left-right scores: Party Facts (Döring and Regel 2019) and ParlGov (Döring and Manow 2024)."
```

Paste it into the note under the figure. It does not mention `tint`, so
if you lighten the colors, say so yourself.

## Next

- [Comparing countries with party
  families](https://maljahmi.github.io/ggpolsci/articles/party-families.md)
- [Seat
  charts](https://maljahmi.github.io/ggpolsci/articles/seat-charts.md)
- [Readable and citable
  figures](https://maljahmi.github.io/ggpolsci/articles/readable-figures.md)
