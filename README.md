# ggpolsci

ggpolsci gives political scientists a checked table of party colors, ggplot2 color scales, seat charts and a figure theme. Every color is keyed to a Party Facts ID and has a source link and a check date.

This is a development version. The color table is a draft: it has only the parties checked so far, those of the United Kingdom and Germany. `attr(party_table, "draft")` is `TRUE` until every v1.0 country is checked. Parties of other countries are not in the draft yet; they plot in gray with a "not found" message.

## Installation

```r
# install.packages("remotes")
remotes::install_github("Maljahmi/ggpolsci")
```

The repository is private for now, so installing from GitHub needs access to it.

## Example

A bar chart of the vote share in the 2024 general election in the United Kingdom, with each bar in its party's color:

```r
library(ggpolsci)
library(ggplot2)
uk <- subset(elections_example, country == "GBR" & party %in% c("Lab", "Con", "LD", "GP", "SNP", "Reform"))
ggplot(uk, aes(party, vote_share, fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR")
```

The scale also checks that the colors can be told apart and prints a message when two look alike or one is pale on white. Here it says that the SNP yellow is pale. Pass `check = FALSE` to turn the check off.

## Citing the colors

`cite_party_colors()` writes one sentence for a figure note. For the plot above it prints:

> Party colors from ggpolsci 0.0.0.9000: 6 parties; sources: Wikidata (6); checked 2026-11-05.

## A wrong color

If a color looks wrong or a party is missing, please fill in the form at <https://github.com/Maljahmi/ggpolsci/issues/new?template=wrong-color.yml>. It asks for the country (ISO3 code), the party name, a Party Facts ID if you have one, the color you propose as a hex code, and a link to a page that shows the party using it. Please file one party per report.

## Data and licenses

The package has five datasets: `party_table`, `party_family_colors`, `ep_group_colors`, `journal_specs` and `elections_example`. Each is described in its help page, for example `?party_table`.

The party table is also a CSV file, at `system.file("extdata", "party_colors.csv", package = "ggpolsci")`. The file is UTF-8. Read it with `read.csv(path, na.strings = "", encoding = "UTF-8")`. In Excel, open it with Data > From Text/CSV and choose UTF-8.

What the build read: the IDs, names, families and left-right scores in `party_table` were read on 2026-11-05 from the Party Facts website and ParlGov's development version. Their stable releases are CC0 1.0. ParlGov is the source of the families, the left-right scores and the ParlGov IDs. The Manifesto Project and Wikidata IDs come through Party Facts' links. The colors come from Wikidata (property P465) and Wikipedia, and for a few rows from a party's own site or an official results site. Each row's `source_url` supports its color.

- `party_table`, `party_family_colors`, `ep_group_colors` and `journal_specs` are released under CC0 1.0. Their values are facts: IDs, names, families and scores that the CC0 releases of Party Facts and ParlGov also publish, colors (most from Wikidata, which is CC0), group colors from the European Parliament's results site, and figure rules from journal guidelines. Each row has a source link.
- `elections_example` is not CC0. Its rows keep the licenses of their sources, and the `license` column says which applies.
  - United Kingdom rows: Contains Parliamentary information licensed under the Open Parliament Licence v3.0 (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).
  - German rows: (c) Die Bundeswahlleiterin, Wiesbaden 2025; Data licence Germany - attribution - version 2.0 (dl-de/by-2-0, <https://www.govdata.de/dl-de/by-2-0>); the dataset links are in `source_url`.
  - Changes: only parties that won seats are kept (plus the UK's Independent and Speaker rows), and vote shares were computed from the votes and rounded.
- The package code is under the MIT license.
