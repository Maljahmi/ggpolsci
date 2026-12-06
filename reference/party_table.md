# Party colors, checked one party at a time

One row per party, keyed by its Party Facts ID. Every color has a source
link and a check date.

## Usage

``` r
party_table
```

## Format

A data frame with one row per party and 26 columns:

- partyfacts_id:

  Integer. The Party Facts ID. Unique.

- parlgov_id:

  Integer. The ParlGov party ID.

- manifesto_id:

  Integer. The Manifesto Project party ID, through Party Facts' links.
  Seven rows linked by hand to a ParlGov party carry the Manifesto ID of
  the predecessor that Party Facts links (BEL CD&V, CHE FDP, CZE US-DEU,
  FRA LÉ, FRA LR, FRA MoDem, ITA FI).

- ches_id:

  Integer. The party's ID in the Chapel Hill Expert Survey (CHES),
  through Party Facts' links; missing where Party Facts has no CHES
  link. Only the ID is given, no CHES scores. When Party Facts links
  several CHES parties to one row, the lowest ID is kept and the others
  are listed in `notes` ("also ches_id: a, b").

- vparty_id:

  Integer. The party's ID in V-Party (Varieties of Party Identity and
  Organization), through Party Facts' links; the same rules as `ches_id`
  ("also vparty_id: a, b" in `notes`). No V-Party scores are given.

- wikidata_id:

  Character. The Wikidata item, such as "Q49766".

- country:

  Character. Three-letter ISO country code, such as "GBR".

- name_short:

  Character. The usual abbreviation, such as "Lab".

- name_common:

  Character. The everyday name that the English-language press uses,
  such as "Labour", "Lib Dems" or "The Left". Set by hand for 12 parties
  of the United Kingdom and 8 of Germany, and missing everywhere else
  (also for the other UK and German parties, such as UKIP);
  [`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
  with `style = "common"` uses it and falls back to `name_short`.

- name_english:

  Character. The English name.

- name_native:

  Character. The name in the party's own language, as Party Facts gives
  it: in Latin letters for languages written in other scripts.

- aliases:

  Character. Other names the party goes by, separated by " \| ". Common
  English words such as "Democrats" or "Republicans" match the US
  parties unless `country` is given, so pass `country`. Some aliases
  name an older party that ParlGov counts as the same party (for example
  UMP for The Republicans, PdL for Forza Italia); the lookup then
  returns the newer party's row and Party Facts ID, and the notes on
  those rows give the older party's Party Facts ID.

- color:

  Character. The party color as uppercase `#RRGGBB`.

- color_source:

  Character. Where the color comes from: "wikidata", "wikipedia",
  "party" or "manual".

- source_url:

  Character. A link that supports the color.

- checked_on:

  Date. The day the row was checked.

- checked_by:

  Character. Initials of the person who checked it.

- family:

  Character. The party family in ParlGov's scheme, or "no family". "No
  family" means ParlGov gives the party no family, or the party is not
  coded. In ParlGov countries, 24 rows have no ParlGov ID (mostly
  parties and lists from elections after ParlGov's last update, such as
  Fidesz-KDNP, KO and HLAS-SD), so they have "no family" too. For the 42
  countries ParlGov does not cover, the family was coded by hand from
  each party's Wikidata ideology, political alignment and international
  memberships (read 2026-11-19 for the first six, 2026-11-21 for the
  next eight, 2026-11-26 for the next 13, 2026-12-05 for the last 15);
  an alliance led by one party takes that party's family. The evidence
  for each party is in `inst/extdata/family_evidence.csv`, which has the
  same columns as `data-raw/family_by_hand.csv`. Read it with
  `read.csv(system.file("extdata", "family_evidence.csv", package = "ggpolsci"))`.

- left_right:

  Numeric. ParlGov's left-right score, from 0 (left) to 10 (right);
  missing where ParlGov has none, which includes every party in the 42
  countries ParlGov does not cover. One long-run average per party, not
  a score for an election year, and comparable only within a country.
  Used to order parties within a country (parties without a score come
  last), and by
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  for neighbors and `range`. ParlGov gives parties without expert-survey
  data their family's value: 186 parties carry such a value (for example
  47 at 6.0, the Liberal value, and 41 at 8.7, the Right-wing value,
  among them both Reform UK and the AfD); 22 more have no expert data
  and no score. Among the parties with a family value are the DUP, Sinn
  Fein, the Alliance Party, Reform UK and the AfD. Treat the scores as
  rough: for such parties, an order or a distance says more about the
  family than the party.

- left_right_source:

  Character. Where `left_right` comes from: "parlgov_expert" when at
  least one of the five expert surveys in ParlGov (Castles and Mair,
  Huber and Inglehart, Ray, Benoit and Laver, and the Chapel Hill
  survey) placed the party, and "parlgov_family" when none did and
  ParlGov gave the party its family's value (186 rows). Missing where
  the party has no `left_right` score.
  [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  and the party scales with `order = "left_right"` give a message, once
  per session for each set of parties, when a score that is not an
  expert score takes part in the order.

- left_right_n_surveys:

  Integer. How many of those five expert surveys placed the party (0 to
  5); missing for a party with no ParlGov row. A party with 0 has the
  family value. Two parties (HRV HSU and NLD PvdD) have one survey but
  no ParlGov score, so their `left_right` and `left_right_source` are
  missing.

- year_first, year_last:

  Integer. The years the party was active: from Party Facts' core table,
  corrected by hand where another source shows otherwise (see `notes`).
  `year_last` is missing for a party that still exists.

- valid_from, valid_to:

  Date. Not yet filled; kept for colors that change over time.

- notes:

  Character. Free-text notes about the row.

## Source

Party Facts
([doi:10.7910/DVN/TJINLQ](https://doi.org/10.7910/DVN/TJINLQ) ) for the
IDs and names; ParlGov
([doi:10.7910/DVN/2VZ5ZC](https://doi.org/10.7910/DVN/2VZ5ZC) ) for the
families, the left-right scores, the number of expert surveys and the
ParlGov IDs; the Manifesto Project for `manifesto_id`; Party Facts'
links to the Chapel Hill Expert Survey and V-Party for `ches_id` and
`vparty_id` (IDs only); Wikidata (property P465, sRGB color) and
Wikipedia for the colors, and for a few rows a party's own website or an
official results site. Each row's `source_url` supports its color.

## Details

The table has 1360 parties in 79 countries.

Which parties are in: for the countries in ParlGov, the parties that won
a seat in a national parliament election since 2000, minus the ones
Party Facts marks as technical. ParlGov's catch-all rows, such as
"others" and "one seat", are usually left out, so a party that ParlGov
counts only inside one of them is missing. Only parties that have a
Party Facts entry are included.

For the 42 countries ParlGov does not cover, the table holds Party
Facts' core parties that were active in 2000 or later and won at least
1% of the vote. These are the United States, Mexico, Chile, Colombia,
Costa Rica and South Korea; Brazil, Indonesia, South Africa, Taiwan,
Uruguay, Ghana, India and the Philippines; and Tunisia, Lebanon, Iraq,
Morocco, Jordan, Egypt, Ukraine, Serbia, North Macedonia, Montenegro,
Albania, Moldova and Georgia; and Argentina, Peru, Bolivia, Ecuador,
Kenya, Senegal, Zambia, Nigeria, Malaysia, Thailand, Sri Lanka,
Pakistan, Armenia, Bosnia and Herzegovina and Kosovo. For the last 36 it
also holds every Party Facts core party that won a seat in the latest
lower-house election, whatever its share of the vote (this adds, for
example, the Indian Union Muslim League and the Jammu and Kashmir
National Conference). Tunisia's 2022-23 assembly was elected without
party lists, so it adds no party there. For the first six there is no
recent-elections step. Kuwait, which has no legal parties, is not
covered. Large parties with no Party Facts entry are missing: the
Republican Party of Chile, the Historic Pact (Colombia), the Social
Democratic Progress Party and the New Republic Party (Costa Rica), the
Rebuilding Korea Party, Brazil Union, uMkhonto weSizwe (South Africa),
the Taiwan People's Party, the Federal Party of the Philippines,
Lakas-CMD as re-founded in 2009 (its Party Facts entry is the 1991-2008
party), Egypt's Homeland Defenders Party and National Front Party,
Iraq's Reconstruction and Development Coalition (the largest list in
2025) and Taqaddum, Jordan's National Charter Party and Eradah, Europe
Now! (Montenegro) and ZNAM (North Macedonia). Alliances that are not on
the ballot (Taiwan's Pan-Green Coalition, India's Left Front) are left
out. So are lists whose results give seats only per list, such as
Serbia's Student List and the SNS-led United Serbia list (2026) and
Georgia's opposition lists (2024). Some seats have no row at all:
Egypt's independents (105 seats in 2025), Jordan's local-list seats (34
in 2024) and Iraq's nine minority quota seats (2025) were not entered,
and Lebanon's 2022 seats count each party's own members, not the
independents allied with it (for example 14 for the Lebanese Forces,
whose bloc is often given as 19). A chart of these elections shows only
part of the chamber. The rule leaves out three more kinds of rows:
parties for which no published color was found, rows that are the same
party as another row, and old parties that pass the activity test only
because Party Facts leaves `year_last` empty (for example 19th- and
early-20th-century Costa Rican parties).

In the 15 countries added in version 1.4.0, many large parties and lists
of the latest election have no Party Facts entry, so a chart of that
election shows them gray (no table row). By country (seats in the latest
lower-house election; the gray share of all seats is in brackets):
Argentina 2025, La Libertad Avanza (64) and Fuerza Patria (45), also
Provincias Unidas (8) (94%); Bolivia 2025, Libre (39) and Unidad (26),
also Alianza Popular (8) and APB Sumate (5) (61%); Ecuador 2025,
National Democratic Action (66) (46%); Kenya 2022, the United Democratic
Alliance (143) (50%); Sri Lanka 2024, National People's Power (159) and
Samagi Jana Balawegaya (40) (93%); Peru 2026, Together for Peru (32),
the Party of Good Government (18), Civic Party OBRAS (14) and Ahora
Nacion (10) (57%); Senegal 2024, PASTEF (130) and every other list
(100%); Thailand 2026, the People's Party (120) and Kla Tham (58) (42%);
Armenia 2026, Strong Armenia (29) and the Armenia Alliance (12) (39%);
Zambia 2026, the National Reconciliation Party for Unity and Prosperity
(67), also the Resolute Party (5) (31%). The Zambian seats are
provisional (99.29% of the results counted on 19 August 2026). Older
elections in these countries are covered by the older parties in the
table.

A list of parties that are not covered ships with the package, in
`inst/extdata/not_covered.csv`. Read it with
`read.csv(system.file("extdata", "not_covered.csv", package = "ggpolsci"))`.
Its columns are `country`, `name_short`, `name_english`, `partyfacts_id`
and `reason`. It holds the rows set aside during the build, ParlGov seat
winners that Party Facts lists only as technical entries, and the
seat-winning parties that have no Party Facts entry. For the first six
countries outside ParlGov, no full search for such parties was made, so
the list can miss some; for the other 36 it lists every party with a
seat in the latest election that has no Party Facts entry.

Functions take both spellings
([`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
or
[`party_colours()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md));
data columns use `color`.

The countries of version 1.0 are AUS, AUT, BEL, BGR, CAN, CHE, CYP, CZE,
DEU, DNK, ESP, EST, FIN, FRA, GBR, GRC, HRV, HUN, IRL, ISL, ISR, ITA,
JPN, LTU, LUX, LVA, MLT, NLD, NOR, NZL, POL, PRT, ROU, SVK, SVN, SWE,
TUR, USA, MEX, CHL, COL, CRI, KOR, BRA, IDN, ZAF, TWN, URY, GHA, IND,
PHL, TUN, LBN, IRQ, MAR, JOR, EGY, UKR, SRB, MKD, MNE, ALB, MDA, GEO,
ARG, PER, BOL, ECU, KEN, SEN, ZMB, NGA, MYS, THA, LKA, PAK, ARM, BIH,
XKX.

The same table is in a CSV file, found with
`system.file("extdata", "party_colors.csv", package = "ggpolsci")`. The
file is UTF-8. Read it with
`read.csv(path, na.strings = "", encoding = "UTF-8")`: an empty field
means missing, while the text "NA" is a real party abbreviation (the
National Alliance in Latvia). In Excel, open it with Data \> From
Text/CSV and choose UTF-8.

What the build read: the families, the left-right scores and the ParlGov
IDs come from the ParlGov 2024 Release (CC0 1.0; its last election is
2023-06-25). The Party Facts IDs, names and years were read from the
Party Facts website on 2026-11-05, and checked against the CC0 Party
Facts 2023 release. 1343 of the 1360 parties are in that release, with
the same links to ParlGov. Two short names (BGR V, CZE STAN) and the
years of eight parties differ (for example, CDU and CSU start in 1945 on
the website and in 1949 in the release); the table keeps the website's
values. The package changed four short names itself (BRA PL1985, PHL
NPC, TWN DPP, ZAF EFF), gave 22 parties their current or a distinct
short name (for example CZE SOCDEM, FRA LÉ, NOR Ap, CHL PCCh; a renamed
party keeps its old name as an alias) and left `year_last` empty for
eight parties that still exist though Party Facts ends them (IND SAD(M),
IRQ Yekgirtû, LBN AK, MAR PPS, PHL ACT-Teachers, NUP and Sen-Cit, ZAF
UDM). The other 17 parties entered Party Facts later (BGR MECh and
Velichie, BIH ASDA and PDA, COL CJL, ECU RC, HRV Fokus, JOR JCP, NLD
NSC, PER PL and RP, SRB MI–GIN, NPS, SRCE and Z, URY PERI and PG). 41 of
the 532 links to ParlGov are the package's own, made by hand in
`data-raw/manual_links.csv`. `manifesto_id` (the Manifesto Project's
party ID) and `wikidata_id` come through Party Facts' links. The parties
of the 42 countries ParlGov does not cover come from Party Facts alone
and have no ParlGov score; their families were coded by hand (see
`family`).

Two family schemes. For the countries in ParlGov, `family` is ParlGov's
code. Some of these codes are provisional, and they can disagree with a
party's memberships. Examples: GERB in Bulgaria is coded Right-wing
though it belongs to the EPP, the IDU and the CDI; Momentum in Hungary
is coded Conservative though it belongs to ALDE; Katter's Australian
Party is coded Social democracy. The 42 hand-coded countries use stated
rules instead (see the `family` item). A chart of families across
countries therefore mixes two schemes. Also, 208 of the 532
ParlGov-linked rows have no expert-survey input, so 186 of them sit at
the family value and 22 have neither; 2 more (HSU in Croatia, PvdD in
the Netherlands) have a survey but no ParlGov score, so 24 have no
score.

An empty value (`NA`) means missing. Names are in Latin letters, because
Party Facts romanizes names written in other scripts (Greek, Hebrew,
Japanese, Korean, Arabic, Cyrillic, Georgian); type the romanized name
when you look a party up. Two native names keep a few letters of the
original script, as Party Facts gives them (MAR USFP, UKR UDAR-VK).

## License

CC0 1.0. The values are facts: families and scores from the CC0 ParlGov
2024 Release; IDs and years that the CC0 Party Facts 2023 release also
publishes (except the 17 newer parties and the eight years named above,
which come from the Party Facts website, and the eight end years the
package left empty); names that start from Party Facts, some edited by
hand; `name_common`, the package's own short list of everyday names; and
colors, each with a source link (most from Wikidata, which is CC0).

## See also

[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
for the colors as a vector.

## Examples

``` r
head(party_table[, c("country", "name_short", "color", "family")])
#>   country name_short   color           family
#> 1     ALB        BKS #ED1C24        no family
#> 2     ALB        BLD #2EA5E9          Liberal
#> 3     ALB        FRD #003296     Conservative
#> 4     ALB      LIBRA #F3C720          Liberal
#> 5     ALB        LSI #E2403B Social democracy
#> 6     ALB         PA #21B330         Agrarian
table(party_table$left_right_source, useNA = "ifany")
#> 
#> parlgov_expert parlgov_family           <NA> 
#>            322            186            852 
```
