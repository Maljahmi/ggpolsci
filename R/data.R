#' Party colors, checked one party at a time
#'
#' One row per party, keyed by its Party Facts ID. Every color has a source
#' link and a check date.
#'
#' The table has 1083 parties in 64 countries.
#'
#' Which parties are in: for the countries in ParlGov, the parties that won a
#' seat in a national parliament election since 2000, minus the ones Party
#' Facts marks as technical. ParlGov's catch-all rows, such as "others" and
#' "one seat", are usually left out, so a party that ParlGov counts only
#' inside one of them is missing. Only parties that have a Party Facts entry
#' are included.
#'
#' For the 27 countries ParlGov does not cover, the table holds Party Facts'
#' core parties that were active in 2000 or later and won at least 1% of the
#' vote. These are the United States, Mexico, Chile, Colombia, Costa Rica and
#' South Korea; Brazil, Indonesia, South Africa, Taiwan, Uruguay, Ghana,
#' India and the Philippines; and Tunisia, Lebanon, Iraq, Morocco, Jordan,
#' Egypt, Ukraine, Serbia, North Macedonia, Montenegro, Albania, Moldova and
#' Georgia. For the last 21 it also holds every Party Facts core party that
#' won a seat in the latest lower-house election, whatever its share of the
#' vote (this adds, for example, the Indian Union Muslim League and the Jammu
#' and Kashmir National Conference). Tunisia's 2022-23 assembly was elected
#' without party lists, so it adds no party there. For the first six there is
#' no recent-elections step. Kuwait, which has no legal parties, is not
#' covered. Large parties with no Party Facts entry are
#' missing: the Republican Party of Chile, the Historic Pact (Colombia), the
#' Social Democratic Progress Party and the New Republic Party (Costa Rica),
#' the Rebuilding Korea Party, Brazil Union, uMkhonto weSizwe (South Africa),
#' the Taiwan People's Party, the Federal Party of the Philippines,
#' Lakas-CMD as re-founded in 2009 (its Party Facts entry is the 1991-2008
#' party), Egypt's Homeland Defenders Party and National Front Party, Iraq's
#' Reconstruction and Development Coalition (the largest list in 2025) and
#' Taqaddum, Jordan's National Charter Party and Eradah, Europe Now!
#' (Montenegro) and ZNAM (North Macedonia). Alliances that are not on the ballot (Taiwan's Pan-Green
#' Coalition, India's Left Front) are left out. So are lists whose results
#' give seats only per list, such as Serbia's Student List and the SNS-led
#' United Serbia list (2026) and Georgia's opposition lists (2024). Some seats
#' have no row at all: Egypt's independents (105 seats in 2025), Jordan's
#' local-list seats (34 in 2024) and Iraq's nine minority quota seats (2025)
#' were not entered, and Lebanon's 2022 seats count each party's own members,
#' not the independents allied with it (for example 14 for the Lebanese
#' Forces, whose bloc is often given as 19). A chart of these elections shows
#' only part of the chamber. The rule leaves out three more kinds of
#' rows: parties for which no published color was found, rows that are the
#' same party as another row, and old parties that pass the activity test
#' only because Party Facts leaves `year_last` empty (for example 19th- and
#' early-20th-century Costa Rican parties).
#'
#' A list of parties that are not covered ships with the package, in
#' `inst/extdata/not_covered.csv`. Read it with
#' `read.csv(system.file("extdata", "not_covered.csv", package = "ggpolsci"))`.
#' Its columns are `country`, `name_short`, `name_english`, `partyfacts_id`
#' and `reason`. It holds the rows set aside during the build, ParlGov seat
#' winners that Party Facts lists only as technical entries, and the
#' seat-winning parties that have no Party Facts entry. For the first six
#' countries outside ParlGov, no full search for such parties was made, so
#' the list can miss some; for the other 21 it lists every party with a
#' seat in the latest election that has no Party Facts entry.
#'
#' The countries of version 1.0 are `r paste(v1_countries(), collapse = ", ")`.
#'
#' The same table is in a CSV file, found with
#' `system.file("extdata", "party_colors.csv", package = "ggpolsci")`. The file
#' is UTF-8. Read it with
#' `read.csv(path, na.strings = "", encoding = "UTF-8")`: an empty field means
#' missing, while the text "NA" is a real party abbreviation (the National
#' Alliance in Latvia). In Excel, open it with Data > From Text/CSV and choose
#' UTF-8.
#'
#' What the build read: the families, the left-right scores and the ParlGov
#' IDs come from the ParlGov 2024 Release (CC0 1.0; its last election is
#' 2023-06-25). The Party Facts IDs, names and years were read from the Party
#' Facts website on 2026-11-05, and checked against the CC0 Party Facts 2023
#' release. 1071 of the 1083 parties are in that release, with the same links
#' to ParlGov. Two short names (BGR V, CZE STAN) and the years of seven
#' parties differ (for example, CDU and CSU start in 1945 on the website and
#' in 1949 in the release); the table keeps the website's values. The package
#' changed four short names itself (BRA PL1985, PHL NPC, TWN DPP, ZAF EFF),
#' gave 22 parties their current or a distinct short name (for example CZE
#' SOCDEM, FRA LÉ, NOR Ap, CHL PCCh; a renamed party keeps its old name as
#' an alias) and left `year_last` empty for eight parties that still exist though Party
#' Facts ends them (IND SAD(M), IRQ Yekgirtû, LBN AK, MAR PPS, PHL
#' ACT-Teachers, NUP and Sen-Cit, ZAF UDM). The other 12 parties entered
#' Party Facts later (BGR MECh and Velichie, COL CJL, HRV Fokus, JOR JCP, NLD
#' NSC, SRB MI–GIN, NPS, SRCE and Z, URY PERI and PG). 41 of the 532 links to ParlGov are the package's own,
#' made by hand in `data-raw/manual_links.csv`. `manifesto_id` (the Manifesto Project's party ID) and
#' `wikidata_id` come through Party Facts' links. The parties of the 27
#' countries ParlGov does not cover come from Party Facts alone and have no
#' ParlGov score; their families were coded by hand (see `family`).
#'
#' Two family schemes. For the countries in ParlGov, `family` is ParlGov's
#' code. Some of these codes are provisional, and they can disagree with a
#' party's memberships. Examples: GERB in Bulgaria is coded Right-wing though
#' it belongs to the EPP, the IDU and the CDI; Momentum in Hungary is coded
#' Conservative though it belongs to ALDE; Katter's Australian Party is coded
#' Social democracy. The 27 hand-coded countries use stated rules instead
#' (see the `family` item). A chart of families across countries therefore
#' mixes two schemes. Also, 208 of the 532 ParlGov-linked rows have no
#' expert-survey input, so 186 of them sit at the family value and 22 have
#' no score.
#'
#' An empty value (`NA`) means missing. Names are in Latin letters, because
#' Party Facts romanizes names written in other scripts (Greek, Hebrew,
#' Japanese, Korean, Arabic, Cyrillic, Georgian); type the romanized name
#' when you look a party up. Two native names keep a few letters of the
#' original script, as Party Facts gives them (MAR USFP, UKR UDAR-VK).
#'
#' @format A data frame with one row per party and 21 columns:
#' \describe{
#'   \item{partyfacts_id}{Integer. The Party Facts ID. Unique.}
#'   \item{parlgov_id}{Integer. The ParlGov party ID.}
#'   \item{manifesto_id}{Integer. The Manifesto Project party ID, through Party
#'     Facts' links. Seven rows linked by hand to a ParlGov party carry the
#'     Manifesto ID of the predecessor that Party Facts links (BEL CD&V, CHE
#'     FDP, CZE US-DEU, FRA LÉ, FRA LR, FRA MoDem, ITA FI).}
#'   \item{wikidata_id}{Character. The Wikidata item, such as "Q49766".}
#'   \item{country}{Character. Three-letter ISO country code, such as "GBR".}
#'   \item{name_short}{Character. The usual abbreviation, such as "Lab".}
#'   \item{name_english}{Character. The English name.}
#'   \item{name_native}{Character. The name in the party's own language, as
#'     Party Facts gives it: in Latin letters for languages written in other
#'     scripts.}
#'   \item{aliases}{Character. Other names the party goes by, separated by
#'     " | ". Common English words such as "Democrats" or "Republicans"
#'     match the US parties unless `country` is given, so pass `country`.
#'     Some aliases name an older party that ParlGov counts as the same
#'     party (for example UMP for The Republicans, PdL for Forza Italia);
#'     the lookup then returns the newer party's row and Party Facts ID, and
#'     the notes on those rows give the older party's Party Facts ID.}
#'   \item{color}{Character. The party color as uppercase `#RRGGBB`.}
#'   \item{color_source}{Character. Where the color comes from: "wikidata",
#'     "wikipedia", "party" or "manual".}
#'   \item{source_url}{Character. A link that supports the color.}
#'   \item{checked_on}{Date. The day the row was checked.}
#'   \item{checked_by}{Character. Initials of the person who checked it.}
#'   \item{family}{Character. The party family in ParlGov's scheme, or
#'     "no family". "No family" means ParlGov gives the party no family, or the
#'     party is not coded. In ParlGov countries, 24 rows have no ParlGov ID
#'     (mostly parties and lists from elections after ParlGov's last update,
#'     such as Fidesz-KDNP, KO and HLAS-SD), so they have "no family" too. For
#'     the 27 countries ParlGov does not cover, the family was coded by hand
#'     from each party's Wikidata ideology, political alignment and
#'     international memberships (read 2026-11-19 for the first six, 2026-11-21
#'     for the next eight, 2026-11-26 for the last 13); an alliance led by one party takes that party's
#'     family. The evidence for each party
#'     is in `inst/extdata/family_evidence.csv`, which has the same columns as
#'     `data-raw/family_by_hand.csv`. Read it with
#'     `read.csv(system.file("extdata", "family_evidence.csv", package = "ggpolsci"))`.}
#'   \item{left_right}{Numeric. ParlGov's left-right score, from 0 (left) to
#'     10 (right); missing where ParlGov has none, which includes every party
#'     in the 27 countries ParlGov does not cover. One long-run average per
#'     party, not a score for an election year, and comparable only within a
#'     country. Used to order parties within a country (parties without a
#'     score come last), and by [coalition_options()] for neighbors and
#'     `range`. ParlGov gives parties without expert-survey data their
#'     family's value: 186 parties carry such a value (for example 47 at
#'     6.0, the Liberal value, and 41 at 8.7, the Right-wing value, among
#'     them both Reform UK and the AfD); 22 more have no expert data and no
#'     score. Treat the scores as rough: for such
#'     parties, an order or a distance says more about the family than the
#'     party.}
#'   \item{year_first, year_last}{Integer. The years the party was active:
#'     from Party Facts' core table, corrected by hand where another source
#'     shows otherwise (see `notes`). `year_last` is missing for a party that
#'     still exists.}
#'   \item{valid_from, valid_to}{Date. Empty in version 1.0; kept for colors
#'     that change over time in a later version.}
#'   \item{notes}{Character. Free-text notes about the row.}
#' }
#' @source Party Facts (\doi{10.7910/DVN/TJINLQ}) for the IDs and names;
#'   ParlGov (\doi{10.7910/DVN/2VZ5ZC}) for the families, the left-right
#'   scores and the ParlGov IDs; the Manifesto Project for `manifesto_id`;
#'   Wikidata (property P465, sRGB color) and Wikipedia for the colors, and
#'   for a few rows a party's own website or an official results site. Each
#'   row's `source_url` supports its color.
#' @section License:
#' CC0 1.0. The values are facts: families and scores from the CC0 ParlGov
#' 2024 Release; IDs and years that the CC0 Party Facts 2023 release also
#' publishes (except the 12 newer parties and the seven years named above,
#' which come from the Party Facts website, and the eight end years the
#' package left empty); names that start from Party
#' Facts, some edited by hand; and colors, each with a source
#' link (most from Wikidata, which is CC0).
#' @seealso [party_colors()] for the colors as a vector.
#' @examples
#' head(party_table[, c("country", "name_short", "color", "family")])
"party_table"

#' Colors for the ten ParlGov party families
#'
#' One color for each of ParlGov's nine families and for "no family", with a
#' short reason for each choice. [scale_fill_family()] and
#' [scale_color_family()] use them.
#'
#' The families and their membership are ParlGov's choices; for example,
#' ParlGov puts the SNP in social democracy and Plaid Cymru in special issue.
#' "Liberal" is the European sense (the FDP, the Liberal Democrats). The colors
#' follow European conventions (conservative blue, social democratic red), the
#' reverse of US party colors, so US figures should use [scale_fill_party()].
#'
#' The ten colors pass the package's similarity check together, in normal
#' vision and in simulated deuteranopia and protanopia. Tritanopia is not
#' checked. Its weakest pair is Special issue and Liberal.
#'
#' @format A data frame with 10 rows and 6 columns:
#' \describe{
#'   \item{family}{Character. The family name, as in `party_table$family`.}
#'   \item{family_short}{Character. A short name for the family.}
#'   \item{color}{Character. The color as uppercase `#RRGGBB`.}
#'   \item{rationale}{Character. A one-line reason for the color.}
#'   \item{checked_on}{Date. The day the row was checked.}
#'   \item{checked_by}{Character. Initials of the person who checked it.}
#' }
#' @source ParlGov's family scheme (\doi{10.7910/DVN/2VZ5ZC}). The
#'   colors are the package's own choices.
#' @section License:
#' CC0 1.0. The colors are public facts and the family names come from ParlGov
#' (CC0).
#' @examples
#' party_family_colors[, c("family", "color")]
"party_family_colors"

#' Colors for the groups of the European Parliament
#'
#' The groups of the 2024-2029 Parliament, with the colors from the
#' Parliament's results site. Groups that have ended are not included.
#'
#' The aliases include older and French names of the same groups, so plots of
#' past terms match: EPP-ED, PPE and PPE-DE (EPP); PES and PSE (S&D); ELDR and
#' ALDE (Renew); Verts/ALE, the French abbreviation of Greens/EFA; and GUE/NGL
#' (The Left). ALDE and ELDR take Renew Europe's color, their successor's.
#' Groups that ended, such as ID, EFDD and ENF, are not matched; recode them
#' first.
#'
#' The official colors of EPP and ECR (distance 6.0) and of S&D and The Left
#' (6.7) look alike in normal vision.
#'
#' `source_url` can hold several links. Several links are separated by "; ",
#' each optionally followed by a label in parentheses.
#'
#' @format A data frame with 9 rows and 7 columns:
#' \describe{
#'   \item{group}{Character. The short name of the group, such as "EPP".}
#'   \item{name}{Character. The full official name.}
#'   \item{aliases}{Character. Other names, separated by " | ".}
#'   \item{color}{Character. The color as uppercase `#RRGGBB`.}
#'   \item{source_url}{Character. A link that supports the color.}
#'   \item{checked_on}{Date. The day the row was checked.}
#'   \item{checked_by}{Character. Initials of the person who checked it.}
#' }
#' @source The European Parliament's results site,
#'   <https://results.elections.europa.eu/en/>.
#' @section License:
#' CC0 1.0. The colors are public facts, and each row has a source link.
#' @examples
#' ep_group_colors[, c("group", "color")]
"ep_group_colors"

#' Figure rules of political science journals
#'
#' Some figure rules from journals' author guidelines: minimum resolution,
#' preferred file types, and short notes on fonts and color. Other rules are
#' not recorded. AJPS, for example, asks for no background gridlines and for
#' legends below or inside the figure with no box. Read the guidelines at each
#' row's `source_url` before you submit.
#'
#' JOP, EJPR and CPS are not listed yet, because their pages could not be read
#' automatically.
#'
#' For APSR, PA, IO and PSRM, `min_dpi` is Cambridge's artwork guide's 1000
#' dpi for line drawings, which include charts. BJPolS's own page says 300.
#'
#' One row is one rule. The rule names are `single_width_in`,
#' `double_width_in`, `min_dpi`, `file_types`, `font` and `color_note`.
#' `file_types` lists the publisher's preferred formats, and [save_figure()]
#' saves only in those.
#'
#' `source_url` can hold several links. Several links are separated by "; ",
#' each optionally followed by a label in parentheses.
#'
#' @format A data frame with one row per rule and 7 columns:
#' \describe{
#'   \item{journal}{Character. The full journal name.}
#'   \item{abbreviation}{Character. The usual abbreviation, such as "APSR".}
#'   \item{rule}{Character. The rule name (see Details).}
#'   \item{value}{Character. The rule: a number for widths and `min_dpi`,
#'     a comma-separated list for `file_types`, and text for `font` and
#'     `color_note`.}
#'   \item{source_url}{Character. The guidelines page the rule comes from.}
#'   \item{checked_on}{Date. The day the rule was checked.}
#'   \item{checked_by}{Character. Initials of the person who checked it.}
#' }
#' @source The author guidelines of APSR, AJPS, BJPolS, PA, IO and PSRM, and
#'   Cambridge's artwork guide, which they point to. Each row's `source_url`
#'   links the page.
#' @section License:
#' CC0 1.0. The rules are public facts, and each row has a source link.
#' @examples
#' journal_specs[journal_specs$abbreviation == "APSR", c("rule", "value")]
"journal_specs"

#' A small example of election results
#'
#' Votes, vote share and seats for the United Kingdom general election of
#' 2024-07-04 and the German federal election of 2025-02-23. It is meant for
#' examples and tests, not for research.
#'
#' The "Independent" and "Speaker" rows have no Party Facts ID. TUV has none
#' either: Party Facts has no entry of its own for TUV.
#'
#' One row per party and election. Only parties that won seats are included,
#' so shares do not add up to 100. German votes are second votes (party
#' lists). Shares are computed from the votes and rounded to one decimal.
#'
#' `source_url` can hold several links. Several links are separated by "; ",
#' each optionally followed by a label in parentheses, for example "(votes)"
#' and "(seats)".
#'
#' @format A data frame with 11 columns and one row per party and election:
#' \describe{
#'   \item{country}{Character. Three-letter ISO country code.}
#'   \item{election_date}{Date. The day of the election.}
#'   \item{party}{Character. The party abbreviation, as in
#'     `party_table$name_short`.}
#'   \item{partyfacts_id}{Integer. The Party Facts ID, or missing.}
#'   \item{votes}{Integer. Votes won.}
#'   \item{vote_share}{Numeric. Percent of valid votes.}
#'   \item{seats}{Integer. Seats won.}
#'   \item{source_url}{Character. The source link or links. Several links are
#'     separated by "; ", each optionally followed by a label in parentheses.}
#'   \item{license}{Character. The license of the source (see below).}
#'   \item{checked_on}{Date. The day the row was checked.}
#'   \item{checked_by}{Character. Initials of the person who checked it.}
#' }
#' @source UK: the House of Commons Library's election results
#'   (<https://electionresults.parliament.uk/>). Germany: the Federal Returning
#'   Officer (Bundeswahlleiterin, <https://www.bundeswahlleiterin.de/>).
#' @section License:
#' This dataset is not CC0. Each row keeps the license of its source, given in
#' the `license` column: the Open Parliament Licence v3.0 for the United
#' Kingdom and the Data licence Germany - attribution - version 2.0
#' (dl-de/by-2-0) for Germany. Credit the sources when you reuse the data:
#'
#' - United Kingdom rows: Contains Parliamentary information licensed under the
#'   Open Parliament Licence v3.0
#'   (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).
#' - German rows: (c) Die Bundeswahlleiterin, Wiesbaden 2025; Data licence
#'   Germany - attribution - version 2.0 (dl-de/by-2-0,
#'   <https://www.govdata.de/dl-de/by-2-0>); the dataset links are in
#'   `source_url`.
#' - Changes: only parties that won seats are kept (plus the UK's Independent
#'   and Speaker rows), and vote shares were computed from the votes and
#'   rounded.
#' @examples
#' subset(elections_example, country == "GBR")[, c("party", "vote_share", "seats")]
"elections_example"

#' Winners and winning margins of the 650 UK seats, 2024
#'
#' The winner, the runner-up and the winning margin of each of the 650
#' constituencies at the United Kingdom general election of 2024-07-04, one
#' row per constituency. It is meant for margin maps with [party_margin()]
#' and [scale_fill_party_margin()], and for examples and tests, not for
#' research.
#'
#' The party codes are those of [elections_example]: a party that won a seat
#' has the `party` code used there (for example "Lab", "GP" for the Green
#' Party and "Reform" for Reform UK). A runner-up party that won no seat keeps
#' the abbreviation of the source: "WPB" (Workers Party of Britain), "INet"
#' (Independent Network), "NIP" (Newham Independents Party) and "PBPA"
#' (People Before Profit Alliance). Independent candidates are "Independent"
#' and the Speaker is "Speaker". Labour and Co-operative candidates are coded
#' "Lab", by their main party, as in the source. So the winners add up, party
#' by party, to the seats in [elections_example].
#'
#' `ons_code` is the ONS code of the constituency. It joins to the `PCON24CD`
#' column of the ONS "Westminster Parliamentary Constituencies (July 2024)"
#' boundaries for a real map. The package ships no boundaries.
#'
#' @format A data frame with 650 rows and 13 columns:
#' \describe{
#'   \item{country}{Character. "GBR".}
#'   \item{election_date}{Date. The day of the election, 2024-07-04.}
#'   \item{nation}{Character. England, Scotland, Wales or Northern Ireland.}
#'   \item{region}{Character. The English region for seats in England (for
#'     example "London"), and the nation for the other seats.}
#'   \item{constituency}{Character. The name of the constituency.}
#'   \item{ons_code}{Character. The ONS code of the constituency, such as
#'     "E14001063". Unique. It matches `PCON24CD` in the ONS "Westminster
#'     Parliamentary Constituencies (July 2024)" boundaries.}
#'   \item{winner}{Character. The party of the candidate who came first.}
#'   \item{runner_up}{Character. The party of the candidate who came second.}
#'   \item{winner_share, runner_up_share}{Numeric. Percent of the valid votes
#'     of the constituency, rounded to two decimals.}
#'   \item{margin}{Numeric. The winner's votes minus the runner-up's, as
#'     percentage points of the valid votes, rounded to two decimals, so that
#'     no seat changes bin at the default breaks of [party_margin()] (5 and
#'     10) or at any whole number of points from 1 to 20; the build script
#'     checks this. It is computed from the votes, so it can differ by up to
#'     0.01 from `winner_share - runner_up_share`. Hendon and Poole were won
#'     by 0.04 points and Basildon and Billericay by 0.05 (15 to 20 votes).}
#'   \item{source_url}{Character. The source link.}
#'   \item{license}{Character. The license of the source (see below).}
#' }
#' @source The House of Commons Library's election results
#'   (<https://electionresults.parliament.uk/general-elections/6/candidacies.csv>,
#'   read 2026-11-05).
#' @section License:
#' This dataset is not CC0. It keeps the license of its source, the Open
#' Parliament Licence v3.0. Credit the source when you reuse the data:
#'
#' - Contains Parliamentary information licensed under the Open Parliament
#'   Licence v3.0
#'   (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).
#' - Changes: only the first two candidates of each seat are kept, and the
#'   vote shares and margins were computed from the votes and rounded.
#' @seealso [party_margin()] and [scale_fill_party_margin()] for margin maps,
#'   [elections_example] for the seats.
#' @examples
#' head(districts_example[, c("constituency", "winner", "runner_up", "margin")])
#'
#' # The closest seats
#' head(districts_example[order(districts_example$margin),
#'                        c("constituency", "winner", "runner_up", "margin")])
"districts_example"
