# ggpolsci 1.1.0

## New functions

* `party_margin()` joins each district's winner and winning margin into one
  value, such as "Lab|under 5", for margin maps. The default bins are under
  5, 5 to 10 and 10 or more percentage points.
* `scale_fill_party_margin()` shades each winner's party color by margin bin:
  the closer the race, the lighter the shade. Neighboring shades are far
  enough apart for the readability check, and the legend has one row per
  party.
* `geom_seatbar()` draws seats as one stacked bar per parliament or
  coalition, with an optional majority tick, and with `share = TRUE` compares
  chambers of different sizes.
* `coalition_options()` lists the coalitions that reach a majority: minimal
  winning, minimal connected winning, or all winning coalitions. It takes
  blocs (such as the CDU/CSU) and excluded parties, and its result plots with
  `geom_seatbar()`.

## Seat charts

* `geom_parliament(type = "grid")` and `parliament_layout(type = "grid")` seat
  a small body in a grid of squares instead of a half circle, with a stepped
  majority line.
* Changed from 1.0.0: the majority label says "Majority" only for
  `majority = TRUE`. Any other threshold, such as `majority = 2/3`, is now
  labeled "Threshold" (for example "Threshold: 434 of 650", where 1.0.0 said
  "Majority: 434 of 650"), on the half circle, the grid and the seat bar.
  Captions or tests that match the old label need updating.

## Options

* Changed from 1.0.0: `options(ggpolsci.min_contrast = )` above 21, the
  contrast of black on white, is now an error. In 1.0.0 such a value marked
  every color as pale.

## Data and guides

* `districts_example`: the winner, the runner-up and the winning margin of
  each of the 650 UK constituencies in 2024, from the House of Commons
  Library (Open Parliament Licence v3.0).
* The seat charts guide has new sections on the grid, seat bars and coalition
  options, and a new article shows margin maps.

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
