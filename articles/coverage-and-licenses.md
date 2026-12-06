# Coverage and licenses

This page holds the details that the README leaves out: which parties
the table covers, where its data come from, and the license of each
dataset.

## What the table covers

Only parties that have a Party Facts entry are included. The table is
not a full list of the parties that won seats.

- For the countries in ParlGov, the parties that won a seat in a
  national parliament election since 2000 are in, minus the ones Party
  Facts marks as technical.
- For the 42 countries outside ParlGov, the table holds Party Facts’
  core parties that were active in 2000 or later and won at least 1% of
  the vote. For USA, MEX, CHL, COL, CRI and KOR the table stops there;
  there is no recent-elections step. Large parties that have no Party
  Facts entry are missing: the Republican Party of Chile, the Historic
  Pact (Colombia), the Social Democratic Progress Party and the New
  Republic Party (Costa Rica), and the Rebuilding Korea Party. In 15
  more countries (ARG, PER, BOL, ECU, KEN, SEN, ZMB, NGA, MYS, THA, LKA,
  PAK, ARM, BIH, XKX) some of the largest parties of the latest election
  have no Party Facts entry and plot gray;
  [`?party_table`](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
  lists them.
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
- The rule for the 42 countries also leaves out parties for which no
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
the other 36 countries outside ParlGov it lists every seat winner in the
latest election that has no Party Facts entry.

Families for the countries in ParlGov are ParlGov’s codes; the 24 rows
there without a ParlGov ID (mostly lists from elections after ParlGov’s
last update, such as Fidesz-KDNP and KO) have “no family”. Some are
provisional and can disagree with a party’s memberships (GERB in
Bulgaria is coded Right-wing though it belongs to the EPP, the IDU and
the CDI; Momentum in Hungary is coded Conservative though it belongs to
ALDE; Katter’s Australian Party in Australia is coded Social democracy).
The 42 hand-coded countries use stated rules instead, so a chart of
families across countries mixes two schemes. Also, 208 of the 532
ParlGov-linked rows have no expert-survey input, so 186 of them sit at
the family value and 22 have neither, and 2 more (HSU in Croatia, PvdD
in the Netherlands) have a survey but no ParlGov score, so 24 have no
score. The evidence for the hand-coded families ships as
`inst/extdata/family_evidence.csv`; read it with
`read.csv(system.file("extdata", "family_evidence.csv", package = "ggpolsci"))`.

## Data and licenses

The package has fourteen datasets: `party_table`, `party_family_colors`,
`ep_group_colors`, `journal_specs`, `elections_example`,
`districts_example`, `districts_votes`, `parlgov_elections`,
`parlgov_cabinets`, `constituency_winners`, `chamber_thresholds`,
`us_president_2024`, `us_house_2024` and `us_house_2022`. Each is
described in its help page, for example
[`?party_table`](https://maljahmi.github.io/ggpolsci/reference/party_table.md).

The party table is also a CSV file, at
`system.file("extdata", "party_colors.csv", package = "ggpolsci")`. The
file is UTF-8. Read it with
`read.csv(path, na.strings = "", encoding = "UTF-8")`. In Excel, open it
with Data \> From Text/CSV and choose UTF-8.

What the build read: the families, left-right scores and ParlGov IDs in
`party_table` come from the ParlGov 2024 Release (CC0 1.0; its last
election is 2023-06-25). The Party Facts IDs, names and years were read
from the Party Facts website on 2026-11-05 and checked against the CC0
Party Facts 2023 release: 1343 of the 1360 parties are in it, with the
same links to ParlGov; two short names and the years of eight parties
differ, and the table keeps the website’s values. The package changed
four short names, gave 22 renamed or same-named parties their current or
a distinct short name (the old name stays as an alias for a renamed
party), and left the end year empty for eight parties that still exist.
The other 17 parties entered Party Facts later (see
[`?party_table`](https://maljahmi.github.io/ggpolsci/reference/party_table.md)).
The Manifesto Project and Wikidata IDs come through Party Facts’ links.
The colors come from Wikidata (property P465) and Wikipedia, and for a
few rows from a party’s own site or an official results site. Each row’s
`source_url` supports its color.

- `party_table`, `party_family_colors`, `ep_group_colors`,
  `journal_specs` and `parlgov_elections` (its ParlGov rows; see below
  for the newer ones) are released under CC0 1.0. Their values are
  facts: families and scores from the CC0 ParlGov 2024 Release, IDs and
  years that the CC0 Party Facts 2023 release also publishes (except the
  17 newer parties, eight years taken from the website and eight end
  years the package left empty), names that start from Party Facts (some
  edited by hand), colors (most from Wikidata, which is CC0), group
  colors from the European Parliament’s results site, and figure rules
  from journal guidelines. Each row has a source link.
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
- `parlgov_elections` is mixed. The ParlGov rows (the ParlGov 2024
  Release; Döring and Manow 2024, <doi:10.7910/DVN/2VZ5ZC>) are CC0 1.0.
  The 37 newer elections in 31 countries (2023 to 2026, last 2026-11-07)
  keep the terms of their sources, and the attribution that
  `election_sources.csv`
  (`system.file("extdata", "election_sources.csv", package = "ggpolsci")`)
  gives for each is required (for example Ireland CC BY-SA 4.0, Germany
  dl-de/by-2-0, Switzerland and France with attribution, the UK under
  the Open Parliament Licence); Lithuania 2024 is not included, because
  its source asks for permission to reproduce its results; the Maltese
  and Cypriot 2026 seat counts are from press reports. Please cite
  ParlGov.
- `parlgov_cabinets` is CC0 1.0, as its source, the cabinet parties of
  the ParlGov 2024 Release (Döring and Manow 2024); coverage ends in
  mid-2024. Please cite ParlGov.
- `constituency_winners` is not CC0. Its rows keep the licenses of their
  sources, and the `license` column says which applies. United Kingdom
  rows (the notional result of 2019 on the 2024 boundaries): Contains
  Parliamentary information licensed under the Open Parliament Licence
  v3.0, with estimates by Rallings and Thrasher, Professor David Denver
  and Nicholas Whyte for Sky News, the Press Association, BBC News and
  ITV News. Canadian rows (2019 and 2021): Elections Canada, Open
  Government Licence - Canada. Changes: only the first two candidates of
  each seat are kept, and the vote shares and margins were computed from
  the votes and rounded.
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
