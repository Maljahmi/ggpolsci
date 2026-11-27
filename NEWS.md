# ggpolsci 1.0.0

First release.

## Data

* `party_table`: a checked table of colors for 1083 parties in 64 countries,
  keyed by Party Facts IDs. Every color has a source link and a check date.
  The countries are the 37 in ParlGov plus the USA, Mexico, Chile, Colombia,
  Costa Rica, South Korea, Brazil, Indonesia, South Africa, Taiwan, Uruguay,
  Ghana, India, the Philippines, Tunisia, Lebanon, Iraq, Morocco, Jordan,
  Egypt, Ukraine, Serbia, North Macedonia, Montenegro, Albania, Moldova and
  Georgia.
* Families and left-right scores come from the ParlGov 2024 Release (Döring
  and Manow, doi:10.7910/DVN/2VZ5ZC). Families for the 27 countries outside
  ParlGov are coded by hand from stated rules; the evidence ships as
  `inst/extdata/family_evidence.csv`.
* `inst/extdata/not_covered.csv` lists 356 parties that are not in the table
  and why, among them seat winners that have no Party Facts entry.
  56 of them are electoral alliances or joint lists; alliances are planned
  for version 2.
* `party_family_colors`, `ep_group_colors`, `journal_specs` and
  `elections_example` round out the data. `LICENSE.note` gives each source's
  license.

## Functions

* Colors: `party_colors()`, `add_party_colors()` and `party_lookup()` find
  parties by name, abbreviation, common name ("GOP", "Tories") or Party
  Facts ID, and suggest close names when a party is not found.
* Scales: `scale_color_party()`, `scale_color_family()` and
  `scale_color_epgroup()`, with `fill` and British-spelling versions.
  `party_factor()` orders parties left to right for stacking and seating.
* Seat charts: `geom_parliament()` and `parliament_layout()`, with an
  optional majority line.
* Figures: `theme_polsci()`, `label_party()` and `save_figure()`, which uses
  journal sizes and warns about parties that turn into the same gray.
* Checks: `check_colorblind()` shows how a palette looks to color-blind
  readers and in grayscale.
* Citing: `cite_party_colors()` writes a sentence for a figure note, and
  `citation("ggpolsci")` gives the package and its data sources.
