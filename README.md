
<!-- README.md is knit from README.Rmd. Edit README.Rmd, then run rmarkdown::render("README.Rmd") -->

# ggpolsci

ggpolsci gives political scientists a checked table of party colors,
ggplot2 color scales, seat charts and a figure theme. Every color is
keyed to a Party Facts ID and has a source link and a check date.

<img src="man/figures/README-hero-1.png" alt="A half-circle seat chart of the German Bundestag elected in 2025, one dot per seat in each party's color, inside a faded outer ring that shows the seats of the 2021 election as shares of its total. The CDU, CSU, SPD and the other parties are in left-right order, with a dashed majority line and the label Majority: 316 of 630." width="100%" />

- New in 1.3: party lifelines (`party_history()` and its `autoplot()`:
  each party’s vote or seat share across the elections of a country,
  with lines that break where there is no figure), seat flow
  (`seat_flow()` and its `autoplot()`: which seats changed hands, as a
  flow chart or a matrix) and the 2022 House result (`us_house_2022`,
  with a `redrawn` flag for districts drawn on new maps in 2024).
- New in 1.2: swing tools (`seats_at_swing()`, `swing_bands()`,
  `swing()`), a living parliament (and the Living House) that keeps each
  seat’s identity across panels and animation, where every vote went
  (`vote_use()`), a threshold ladder (`threshold_gaps()`), the closest
  path to 270 (`closest_flip()`), US data (`us_president_2024`,
  `us_house_2024`, `chamber_thresholds`), status fades, Westminster
  benches, tug-of-war seat bars, a ghost ring for the previous election,
  coalition brackets, votes-to-seats ribbons, region blocks, animation
  with gganimate, and party-system and coalition tools
  (`election_indices()`, `party_change()`, `power_index()`, `autoplot()`
  of coalitions). See `NEWS.md`.
- `districts_example` holds the real winner, runner-up and winning
  margin of every UK seat in 2024, ready for a margin map.

This is version 1.3.0. The color table has 1083 parties in 64 countries,
and every row has been checked. Parties that are not in the table plot
in gray with a “not found” message.

## Installation

``` r
# install.packages("remotes")
remotes::install_github("Maljahmi/ggpolsci")
```

The repository is private for now, so installing from GitHub needs
access to it.

## Example

A bar chart of the vote share in the 2024 general election in the United
Kingdom, with each bar in its party’s color:

``` r
library(ggpolsci)
library(ggplot2)
uk <- subset(elections_example, country == "GBR" & party %in% c("Lab", "Con", "LD", "GP", "SNP", "Reform"))
ggplot(uk, aes(party, vote_share, fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR")
```

![](man/figures/README-example-1.png)<!-- -->

The scale also checks that the colors can be told apart and prints a
message when two look alike or one is pale on white. Here it says that
the SNP yellow is pale. Pass `check = FALSE` to turn the check off.

## What the table covers

Only parties that have a Party Facts entry are included. The table is
not a full list of the parties that won seats.

- For the countries in ParlGov, the parties that won a seat in a
  national parliament election since 2000 are in, minus the ones Party
  Facts marks as technical.
- For the 27 countries outside ParlGov, the table holds Party Facts’
  core parties that were active in 2000 or later and won at least 1% of
  the vote. For USA, MEX, CHL, COL, CRI and KOR the table stops there;
  there is no recent-elections step. Large parties that have no Party
  Facts entry are missing: the Republican Party of Chile, the Historic
  Pact (Colombia), the Social Democratic Progress Party and the New
  Republic Party (Costa Rica), and the Rebuilding Korea Party.
- For BRA, IDN, ZAF, TWN, URY, GHA, IND and PHL, every Party Facts core
  party that won a seat in the latest lower-house election is also in,
  whatever its share. Seat winners with no Party Facts entry are
  missing, among them Brazil Union, uMkhonto weSizwe (South Africa), the
  Taiwan People’s Party and the Federal Party of the Philippines.
  Alliances that are not on the ballot (Taiwan’s Pan-Green Coalition,
  India’s Left Front) are left out.
- The same holds for TUN, LBN, IRQ, MAR, JOR, EGY, UKR, SRB, MKD, MNE,
  ALB, MDA and GEO. Tunisia’s 2022-23 assembly was elected without party
  lists, so it adds no party there. Seat winners with no Party Facts
  entry are missing, among them Egypt’s Homeland Defenders Party and
  National Front Party, Iraq’s Reconstruction and Development Coalition
  (the largest list in 2025) and Taqaddum, Jordan’s National Charter
  Party and Eradah, Europe Now! (Montenegro) and ZNAM (North Macedonia).
  Lists whose results give seats only per list are left out, such as
  Serbia’s Student List and the SNS-led United Serbia list (2026) and
  Georgia’s opposition lists (2024). Egypt’s independents (105 seats in
  2025), Jordan’s local-list seats (34 in 2024) and Iraq’s nine minority
  quota seats (2025) were not entered, and Lebanon’s 2022 seats count
  each party’s own members, not allied independents (14 for the Lebanese
  Forces, whose bloc is often given as 19). So a chart of these
  elections shows only part of the chamber. Kuwait, which has no legal
  parties, is not covered.
- The rule for the 27 countries also leaves out parties for which no
  published color was found, rows that are the same party as another
  row, and old parties that pass only because Party Facts leaves
  `year_last` empty (for example 19th- and early-20th-century Costa
  Rican parties).

A list of parties that are not covered ships with the package. Read it
with
`read.csv(system.file("extdata", "not_covered.csv", package = "ggpolsci"))`.
Its columns are `country`, `name_short`, `name_english`, `partyfacts_id`
and `reason`. It holds the rows set aside during the build, ParlGov seat
winners that Party Facts lists only as technical entries, and seat
winners with no Party Facts entry. For USA, MEX, CHL, COL, CRI and KOR
no full search for such parties was made, so the list can miss some; for
the other 21 countries outside ParlGov it lists every seat winner in the
latest election that has no Party Facts entry.

Families for the countries in ParlGov are ParlGov’s codes; the 24 rows
there without a ParlGov ID (mostly lists from elections after ParlGov’s
last update, such as Fidesz-KDNP and KO) have “no family”. Some are
provisional and can disagree with a party’s memberships (GERB in
Bulgaria is coded Right-wing though it belongs to the EPP, the IDU and
the CDI; Momentum in Hungary is coded Conservative though it belongs to
ALDE; Katter’s Australian Party in Australia is coded Social democracy).
The 27 hand-coded countries use stated rules instead, so a chart of
families across countries mixes two schemes. Also, 208 of the 532
ParlGov-linked rows have no expert-survey input, so 186 of them sit at
the family value and 22 have neither, and 2 more (HSU in Croatia, PvdD
in the Netherlands) have a survey but no ParlGov score, so 24 have no
score. The evidence for the hand-coded families ships as
`inst/extdata/family_evidence.csv`; read it with
`read.csv(system.file("extdata", "family_evidence.csv", package = "ggpolsci"))`.

## Citing the colors

`cite_party_colors()` writes one sentence for a figure note. For the
plot above it prints:

> Party colors from ggpolsci 1.3.0: 6 parties; sources: Wikidata (6);
> checked 2026-11-05 to 2026-11-26. Party IDs, names, families and
> left-right scores: Party Facts (Döring and Regel 2019) and ParlGov
> (Döring and Manow 2024).

## A wrong color

If a color looks wrong or a party is missing, please fill in the form at
<https://github.com/Maljahmi/ggpolsci/issues/new?template=wrong-color.yml>.
It asks for the country (ISO3 code), the party name, a Party Facts ID if
you have one, the color you propose as a hex code, and a link to a page
that shows the party using it. Please file one party per report.

## Data and licenses

The package has twelve datasets: `party_table`, `party_family_colors`,
`ep_group_colors`, `journal_specs`, `elections_example`,
`districts_example`, `districts_votes`, `parlgov_elections`,
`chamber_thresholds`, `us_president_2024`, `us_house_2024` and
`us_house_2022`. Each is described in its help page, for example
`?party_table`.

The party table is also a CSV file, at
`system.file("extdata", "party_colors.csv", package = "ggpolsci")`. The
file is UTF-8. Read it with
`read.csv(path, na.strings = "", encoding = "UTF-8")`. In Excel, open it
with Data \> From Text/CSV and choose UTF-8.

What the build read: the families, left-right scores and ParlGov IDs in
`party_table` come from the ParlGov 2024 Release (CC0 1.0; its last
election is 2023-06-25). The Party Facts IDs, names and years were read
from the Party Facts website on 2026-11-05 and checked against the CC0
Party Facts 2023 release: 1071 of the 1083 parties are in it, with the
same links to ParlGov; two short names and the years of seven parties
differ, and the table keeps the website’s values. The package changed
four short names, gave 22 renamed or same-named parties their current or
a distinct short name (the old name stays as an alias for a renamed
party), and left the end year empty for eight parties that still exist.
The other 12 parties entered Party Facts later (see `?party_table`). The
Manifesto Project and Wikidata IDs come through Party Facts’ links. The
colors come from Wikidata (property P465) and Wikipedia, and for a few
rows from a party’s own site or an official results site. Each row’s
`source_url` supports its color.

- `party_table`, `party_family_colors`, `ep_group_colors`,
  `journal_specs` and `parlgov_elections` are released under CC0 1.0.
  Their values are facts: families and scores from the CC0 ParlGov 2024
  Release, IDs and years that the CC0 Party Facts 2023 release also
  publishes (except the 12 newer parties, seven years taken from the
  website and eight end years the package left empty), names that start
  from Party Facts (some edited by hand), colors (most from Wikidata,
  which is CC0), group colors from the European Parliament’s results
  site, and figure rules from journal guidelines. Each row has a source
  link.
- `elections_example` is not CC0. Its rows keep the licenses of their
  sources, and the `license` column says which applies.
  - United Kingdom rows: Contains Parliamentary information licensed
    under the Open Parliament Licence v3.0
    (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).
  - German rows: (c) Die Bundeswahlleiterin, Wiesbaden 2025; Data
    licence Germany - attribution - version 2.0 (dl-de/by-2-0,
    <https://www.govdata.de/dl-de/by-2-0>); the dataset links are in
    `source_url`.
  - Changes: parties with at least 0.1% of the valid votes (and every
    party that won a seat) are kept, the rest is one Others row, and
    vote shares were computed from the votes and rounded. The previous
    seats (`seats_prev`) are from the ParlGov 2024 Release (CC0 1.0).
- `districts_votes` is not CC0. It keeps the license of its source, the
  House of Commons Library’s election results: Contains Parliamentary
  information licensed under the Open Parliament Licence v3.0. Changes:
  party names were replaced by the codes of `elections_example` for 16
  parties, and the shares were computed from the votes and rounded.
- `parlgov_elections` is CC0 1.0, as the ParlGov 2024 Release it comes
  from (Döring and Manow 2024, <doi:10.7910/DVN/2VZ5ZC>). Its coverage
  ends in mid-2023 (the last election is 2023-06-25). Please cite
  ParlGov.
- `us_president_2024`, `us_house_2024` and `us_house_2022` are CC0 1.0,
  as their source, the MIT Election Data and Science Lab (2017;
  <doi:10.7910/DVN/42MVDX> and <doi:10.7910/DVN/IG0UN2>). Please cite
  it.
- `chamber_thresholds` quotes the Constitution and the Senate rules
  (public-domain text); the table is released with the package under the
  MIT license.
- `districts_example` is not CC0. It keeps the license of its source,
  the House of Commons Library’s election results: Contains
  Parliamentary information licensed under the Open Parliament Licence
  v3.0. Changes: only the first two candidates of each seat are kept,
  and the vote shares and margins were computed from the votes and
  rounded.
- The package code is under the MIT license. The file `LICENSE.note` in
  the package root lists each dataset’s license and the attribution it
  needs.
