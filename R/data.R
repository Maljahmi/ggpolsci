#' Party colors, checked one party at a time
#'
#' One row per party, keyed by its Party Facts ID. Every color has a source
#' link and a check date.
#'
#' The table has 1360 parties in 79 countries.
#'
#' Which parties are in: for the countries in ParlGov, the parties that won a
#' seat in a national parliament election since 2000, minus the ones Party
#' Facts marks as technical. ParlGov's catch-all rows, such as "others" and
#' "one seat", are usually left out, so a party that ParlGov counts only
#' inside one of them is missing. Only parties that have a Party Facts entry
#' are included.
#'
#' For the 42 countries ParlGov does not cover, the table holds Party Facts'
#' core parties that were active in 2000 or later and won at least 1% of the
#' vote. These are the United States, Mexico, Chile, Colombia, Costa Rica and
#' South Korea; Brazil, Indonesia, South Africa, Taiwan, Uruguay, Ghana,
#' India and the Philippines; and Tunisia, Lebanon, Iraq, Morocco, Jordan,
#' Egypt, Ukraine, Serbia, North Macedonia, Montenegro, Albania, Moldova and
#' Georgia; and Argentina, Peru, Bolivia, Ecuador, Kenya, Senegal, Zambia,
#' Nigeria, Malaysia, Thailand, Sri Lanka, Pakistan, Armenia, Bosnia and
#' Herzegovina and Kosovo. For the last 36 it also holds every Party Facts core party that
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
#' In the 15 countries added in version 1.4.0, many large parties and lists of
#' the latest election have no Party Facts entry, so a chart of that election
#' shows them gray (no table row). By country (seats in the latest lower-house
#' election; the gray share of all seats is in brackets): Argentina 2025,
#' La Libertad Avanza (64) and Fuerza Patria (45), also Provincias Unidas (8)
#' (94%); Bolivia 2025, Libre (39) and Unidad (26), also Alianza Popular (8)
#' and APB Sumate (5) (61%); Ecuador 2025, National Democratic Action (66)
#' (46%); Kenya 2022, the United Democratic Alliance (143) (50%); Sri Lanka
#' 2024, National People's Power (159) and Samagi Jana Balawegaya (40) (93%);
#' Peru 2026, Together for Peru (32), the Party of Good Government (18), Civic
#' Party OBRAS (14) and Ahora Nacion (10) (57%); Senegal 2024, PASTEF (130)
#' and every other list (100%); Thailand 2026, the People's Party (120) and
#' Kla Tham (58) (42%); Armenia 2026, Strong Armenia (29) and the Armenia
#' Alliance (12) (39%); Zambia 2026, the National Reconciliation Party for
#' Unity and Prosperity (67), also the Resolute Party (5) (31%). The Zambian
#' seats are provisional (99.29% of the results counted on 19 August 2026).
#' Older elections in these countries are covered by the older parties in the
#' table.
#'
#' A list of parties that are not covered ships with the package, in
#' `inst/extdata/not_covered.csv`. Read it with
#' `read.csv(system.file("extdata", "not_covered.csv", package = "ggpolsci"))`.
#' Its columns are `country`, `name_short`, `name_english`, `partyfacts_id`
#' and `reason`. It holds the rows set aside during the build, ParlGov seat
#' winners that Party Facts lists only as technical entries, and the
#' seat-winning parties that have no Party Facts entry. For the first six
#' countries outside ParlGov, no full search for such parties was made, so
#' the list can miss some; for the other 36 it lists every party with a
#' seat in the latest election that has no Party Facts entry.
#'
#' Functions take both spellings (`party_colors()` or `party_colours()`); data columns use `color`.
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
#' release. 1343 of the 1360 parties are in that release, with the same links
#' to ParlGov. Two short names (BGR V, CZE STAN) and the years of eight
#' parties differ (for example, CDU and CSU start in 1945 on the website and
#' in 1949 in the release); the table keeps the website's values. The package
#' changed four short names itself (BRA PL1985, PHL NPC, TWN DPP, ZAF EFF),
#' gave 22 parties their current or a distinct short name (for example CZE
#' SOCDEM, FRA LÉ, NOR Ap, CHL PCCh; a renamed party keeps its old name as
#' an alias) and left `year_last` empty for eight parties that still exist though Party
#' Facts ends them (IND SAD(M), IRQ Yekgirtû, LBN AK, MAR PPS, PHL
#' ACT-Teachers, NUP and Sen-Cit, ZAF UDM). The other 17 parties entered
#' Party Facts later (BGR MECh and Velichie, BIH ASDA and PDA, COL CJL, ECU RC,
#' HRV Fokus, JOR JCP, NLD NSC, PER PL and RP, SRB MI–GIN, NPS, SRCE and Z,
#' URY PERI and PG). 41 of the 532 links to ParlGov are the package's own,
#' made by hand in `data-raw/manual_links.csv`. `manifesto_id` (the Manifesto Project's party ID) and
#' `wikidata_id` come through Party Facts' links. The parties of the 42
#' countries ParlGov does not cover come from Party Facts alone and have no
#' ParlGov score; their families were coded by hand (see `family`).
#'
#' Two family schemes. For the countries in ParlGov, `family` is ParlGov's
#' code. Some of these codes are provisional, and they can disagree with a
#' party's memberships. Examples: GERB in Bulgaria is coded Right-wing though
#' it belongs to the EPP, the IDU and the CDI; Momentum in Hungary is coded
#' Conservative though it belongs to ALDE; Katter's Australian Party is coded
#' Social democracy. The 42 hand-coded countries use stated rules instead
#' (see the `family` item). A chart of families across countries therefore
#' mixes two schemes. Also, 208 of the 532 ParlGov-linked rows have no
#' expert-survey input, so 186 of them sit at the family value and 22 have
#' neither; 2 more (HSU in Croatia, PvdD in the Netherlands) have a survey but
#' no ParlGov score, so 24 have no score.
#'
#' An empty value (`NA`) means missing. Names are in Latin letters, because
#' Party Facts romanizes names written in other scripts (Greek, Hebrew,
#' Japanese, Korean, Arabic, Cyrillic, Georgian); type the romanized name
#' when you look a party up. Two native names keep a few letters of the
#' original script, as Party Facts gives them (MAR USFP, UKR UDAR-VK).
#'
#' @format A data frame with one row per party and 26 columns:
#' \describe{
#'   \item{partyfacts_id}{Integer. The Party Facts ID. Unique.}
#'   \item{parlgov_id}{Integer. The ParlGov party ID.}
#'   \item{manifesto_id}{Integer. The Manifesto Project party ID, through Party
#'     Facts' links. Seven rows linked by hand to a ParlGov party carry the
#'     Manifesto ID of the predecessor that Party Facts links (BEL CD&V, CHE
#'     FDP, CZE US-DEU, FRA LÉ, FRA LR, FRA MoDem, ITA FI).}
#'   \item{ches_id}{Integer. The party's ID in the Chapel Hill Expert Survey
#'     (CHES), through Party Facts' links; missing where Party Facts has no CHES
#'     link. Only the ID is given, no CHES scores. When Party Facts links
#'     several CHES parties to one row, the lowest ID is kept and the others
#'     are listed in `notes` ("also ches_id: a, b").}
#'   \item{vparty_id}{Integer. The party's ID in V-Party (Varieties of Party
#'     Identity and Organization), through Party Facts' links; the same rules
#'     as `ches_id` ("also vparty_id: a, b" in `notes`). No V-Party scores
#'     are given.}
#'   \item{wikidata_id}{Character. The Wikidata item, such as "Q49766".}
#'   \item{country}{Character. Three-letter ISO country code, such as "GBR".}
#'   \item{name_short}{Character. The usual abbreviation, such as "Lab".}
#'   \item{name_common}{Character. The everyday name that the English-language press uses, such
#'     as "Labour", "Lib Dems" or "The Left". Set by hand for 12 parties of the
#'     United Kingdom and 8 of Germany, and missing everywhere else (also for
#'     the other UK and German parties, such as UKIP); [label_party()] with
#'     `style = "common"` uses it and falls back to `name_short`.}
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
#'     the 42 countries ParlGov does not cover, the family was coded by hand
#'     from each party's Wikidata ideology, political alignment and
#'     international memberships (read 2026-11-19 for the first six, 2026-11-21
#'     for the next eight, 2026-11-26 for the next 13, 2026-12-05 for the last 15); an alliance led by one party takes that party's
#'     family. The evidence for each party
#'     is in `inst/extdata/family_evidence.csv`, which has the same columns as
#'     `data-raw/family_by_hand.csv`. Read it with
#'     `read.csv(system.file("extdata", "family_evidence.csv", package = "ggpolsci"))`.}
#'   \item{left_right}{Numeric. ParlGov's left-right score, from 0 (left) to
#'     10 (right); missing where ParlGov has none, which includes every party
#'     in the 42 countries ParlGov does not cover. One long-run average per
#'     party, not a score for an election year, and comparable only within a
#'     country. Used to order parties within a country (parties without a
#'     score come last), and by [coalition_options()] for neighbors and
#'     `range`. ParlGov gives parties without expert-survey data their
#'     family's value: 186 parties carry such a value (for example 47 at
#'     6.0, the Liberal value, and 41 at 8.7, the Right-wing value, among
#'     them both Reform UK and the AfD); 22 more have no expert data and no
#'     score. Among the parties with a family value are the DUP, Sinn Fein, the
#'     Alliance Party, Reform UK and the AfD. Treat the scores as rough: for
#'     such parties, an order or a distance says more about the family than
#'     the party.}
#'   \item{left_right_source}{Character. Where `left_right` comes from:
#'     "parlgov_expert" when at least one of the five expert surveys in
#'     ParlGov (Castles and Mair, Huber and Inglehart, Ray, Benoit and Laver,
#'     and the Chapel Hill survey) placed the party, and "parlgov_family" when
#'     none did and ParlGov gave the party its family's value (186 rows).
#'     Missing where the party has no `left_right` score.
#'     [party_factor()], [coalition_options()] and the party scales with
#'     `order = "left_right"` give a message, once per session for each set of
#'     parties, when a score that is not an expert score takes part in the
#'     order.}
#'   \item{left_right_n_surveys}{Integer. How many of those five expert
#'     surveys placed the party (0 to 5); missing for a party with no ParlGov
#'     row. A party with 0 has the family value. Two parties (HRV HSU and NLD
#'     PvdD) have one survey but no ParlGov score, so their `left_right` and
#'     `left_right_source` are missing.}
#'   \item{year_first, year_last}{Integer. The years the party was active:
#'     from Party Facts' core table, corrected by hand where another source
#'     shows otherwise (see `notes`). `year_last` is missing for a party that
#'     still exists.}
#'   \item{valid_from, valid_to}{Date. Not yet filled; kept for colors that
#'     change over time.}
#'   \item{notes}{Character. Free-text notes about the row.}
#' }
#' @source Party Facts (\doi{10.7910/DVN/TJINLQ}) for the IDs and names;
#'   ParlGov (\doi{10.7910/DVN/2VZ5ZC}) for the families, the left-right
#'   scores, the number of expert surveys and the ParlGov IDs; the Manifesto
#'   Project for `manifesto_id`; Party Facts' links to the Chapel Hill Expert
#'   Survey and V-Party for `ches_id` and `vparty_id` (IDs only);
#'   Wikidata (property P465, sRGB color) and Wikipedia for the colors, and
#'   for a few rows a party's own website or an official results site. Each
#'   row's `source_url` supports its color.
#' @section License:
#' CC0 1.0. The values are facts: families and scores from the CC0 ParlGov
#' 2024 Release; IDs and years that the CC0 Party Facts 2023 release also
#' publishes (except the 17 newer parties and the eight years named above,
#' which come from the Party Facts website, and the eight end years the
#' package left empty); names that start from Party
#' Facts, some edited by hand; `name_common`, the package's own short list of
#' everyday names; and colors, each with a source
#' link (most from Wikidata, which is CC0).
#' @seealso [party_colors()] for the colors as a vector.
#' @examples
#' head(party_table[, c("country", "name_short", "color", "family")])
#' table(party_table$left_right_source, useNA = "ifany")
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
#' preferred file types, and short notes on fonts and color. The table holds no
#' figure widths yet, and other rules are not recorded. AJPS, for example, asks for no background gridlines and for
#' legends below or inside the figure with no box. Read the guidelines at each
#' row's `source_url` before you submit.
#'
#' JOP, EJPR and CPS are not covered yet, because their pages could not be read
#' automatically.
#'
#' For APSR, PA, IO and PSRM, `min_dpi` is Cambridge's artwork guide's 1000
#' dpi for line drawings, which include charts. BJPolS's own page says 300.
#'
#' One row is one rule. The rules in the table are `min_dpi`, `file_types`,
#' `font` and `color_note`. [save_figure()] also reads the rule names
#' `single_width_in` and `double_width_in` if a row has them, but no row does
#' yet. `file_types` lists the publisher's preferred formats, and
#' [save_figure()] saves only in those. Of these rules, [save_figure()]
#' applies `min_dpi` and `file_types`; the `font` and `color_note` rows are
#' advice that it reports but does not apply.
#'
#' `source_url` can hold several links. Several links are separated by "; ",
#' each optionally followed by a label in parentheses.
#'
#' @format A data frame with one row per rule and 7 columns:
#' \describe{
#'   \item{journal}{Character. The full journal name.}
#'   \item{abbreviation}{Character. The usual abbreviation, such as "APSR".}
#'   \item{rule}{Character. The rule name (see Details).}
#'   \item{value}{Character. The rule: a number for `min_dpi`, a
#'     comma-separated list for `file_types`, and text for `font` and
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
#' 2024-07-04 and the German federal election of 2025-02-23, with the seats
#' (and, for Germany, the votes) of the election before. It is meant for
#' examples and tests, not for research.
#'
#' One row per party and election. A party has a row if it won at least 0.1%
#' of the valid votes (it may have won no seat) or if it won a seat; the
#' United Kingdom also has rows for the Speaker (0.09% of the votes) and for
#' Independent candidates taken together. Every other party is in one row per
#' election called "Others", with `lumped = TRUE`: its votes are the valid
#' votes minus the listed parties' votes, so within an election the votes add
#' up to `valid_votes` and the seats to the size of the parliament (650 and
#' 630). Do not treat the "Others" row as a party: filter it out with
#' `lumped` (a seat chart, for instance, needs `seats > 0` and `!lumped`).
#' German votes are second votes (party lists). Shares are computed from the
#' votes and rounded to one decimal, so the shares of an election may not add
#' up to 100 (Germany adds to 100.2, the United Kingdom to 99.9).
#'
#' The "Independent", "Speaker" and "Others" rows have no Party Facts ID. Nor
#' do the parties that are not in [party_table] (TUV, WPB, SGP, SDP in the
#' United Kingdom and BSW, FW, Tier, Volt, PARTEI, dieBasis, BD and ODP in
#' Germany; ODP is the Oekologisch-Demokratische Partei).
#'
#' The United Kingdom's "GP" row is the Green Party of England and Wales
#' (GPEW) only, the party that won the four Green seats. The Scottish Greens
#' ("SGP") and the Green Party Northern Ireland (in "Others") are separate
#' parties and are not part of it.
#'
#' The previous election is the 2019 general election for the United Kingdom
#' and the 2021 federal election for Germany. `seats_prev` and `vote_share_prev` come from the
#' ParlGov 2024 Release. For the United Kingdom, ParlGov counts the Speaker
#' with Labour, lists only the parties it knows, and has vote shares but no
#' vote counts, so `votes_prev` is missing for every UK row, and `seats_prev`
#' is missing for the Independent, Others, UUP, TUV, WPB, SGP and SDP
#' rows. For the Speaker (1) and Labour (202), the figures are the 2019
#' results, with the Speaker as his own row as in 2024, not ParlGov's 203
#' for Labour. For Germany, `votes_prev` is the 2021 second votes from the
#' Federal Returning Officer's file and `seats_prev` agrees with the 2025
#' results page (seats minus the change since 2021); a party that did not
#' stand in 2021 (BSW, BD) has both missing.
#'
#' `source_url` can hold several links. Several links are separated by "; ",
#' each optionally followed by a label in parentheses, for example "(votes)"
#' and "(seats)".
#'
#' `vote_share_prev` is ParlGov's vote share (percent, two decimals as ParlGov
#' gives it) at the election before, for the parties ParlGov lists. It is
#' missing for a party that did not stand and for a party ParlGov does not list
#' (for example Volt and ODP in Germany, UUP, TUV and SGP in the United
#' Kingdom), and for the Independent, Speaker and Others rows. It is the only
#' previous-vote figure for the United Kingdom, where `votes_prev` stays
#' missing because ParlGov has no vote counts.
#'
#' @format A data frame with 17 columns and one row per party and election
#'   (36 rows: 19 for the United Kingdom, 17 for Germany):
#' \describe{
#'   \item{country}{Character. Three-letter ISO country code.}
#'   \item{election_date}{Date. The day of the election.}
#'   \item{party}{Character. The party abbreviation, as in
#'     `party_table$name_short`.}
#'   \item{partyfacts_id}{Integer. The Party Facts ID, or missing.}
#'   \item{votes}{Integer. Votes won.}
#'   \item{vote_share}{Numeric. Percent of valid votes.}
#'   \item{seats}{Integer. Seats won.}
#'   \item{valid_votes}{Integer. The valid votes of the whole election (the
#'     same in every row of an election): 28,809,340 and 49,649,512.}
#'   \item{seats_prev}{Integer. Seats won at the election before, or missing
#'     (see above).}
#'   \item{votes_prev}{Integer. Votes won at the election before, or missing
#'     (see above). The "Others" row of Germany has the 2021 votes of all
#'     parties that are not listed. The German figures are the prior-period
#'     counts in the Federal Returning Officer's 2025 results file, which
#'     include the February 2024 repeat election in Berlin; they can differ
#'     slightly from the certified 2021 totals (SPD 11.90 million, not 11.96
#'     million).}
#'   \item{vote_share_prev}{Numeric. Percent of the votes at the election
#'     before, from ParlGov, or missing (see above).}
#'   \item{basis_prev}{Character. What the previous figures are: "actual" for
#'     Germany, and "actual (2019 boundaries)" for the United Kingdom, where
#'     the 2019 seats were won on the old constituency boundaries, not on the
#'     boundaries of 2024.}
#'   \item{lumped}{Logical. `TRUE` for the "Others" row, which adds up
#'     parties and is not a party.}
#'   \item{source_url}{Character. The source link or links. Several links are
#'     separated by "; ", each optionally followed by a label in parentheses.}
#'   \item{license}{Character. The license of the source (see below).}
#'   \item{checked_on}{Date. The day the row was checked.}
#'   \item{checked_by}{Character. Initials of the person who checked the row,
#'     or "build" for a row that the build script added from the sources and
#'     that nobody has checked by hand yet.}
#' }
#' @source UK: the House of Commons Library's election results
#'   (<https://electionresults.parliament.uk/>). Germany: the Federal Returning
#'   Officer (Bundeswahlleiterin, <https://www.bundeswahlleiterin.de/>).
#'   Previous seats: the ParlGov 2024 Release (Döring and Manow
#'   2024, <https://doi.org/10.7910/DVN/2VZ5ZC>).
#' @section License:
#' This dataset is not CC0. Each row keeps the license of its source, given in
#' the `license` column: the Open Parliament Licence v3.0 for the United
#' Kingdom and the Data licence Germany - attribution - version 2.0
#' (dl-de/by-2-0) for Germany; `seats_prev` and `vote_share_prev` come from ParlGov, which is
#' CC0 1.0. Credit the sources when you reuse the data:
#'
#' - United Kingdom rows: Contains Parliamentary information licensed under the
#'   Open Parliament Licence v3.0
#'   (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).
#' - German rows: (c) Die Bundeswahlleiterin, Wiesbaden 2025; Data licence
#'   Germany - attribution - version 2.0 (dl-de/by-2-0,
#'   <https://www.govdata.de/dl-de/by-2-0>); the dataset links are in
#'   `source_url`.
#' - Changes: parties with at least 0.1% of the valid votes (and every party that won a seat) are kept, the rest is one "Others" row, and vote shares were
#'   computed from the votes and rounded. The previous seats come from ParlGov (CC0 1.0).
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

#' Votes of every candidate in the 650 UK seats, 2024
#'
#' The votes of every candidate in each of the 650 constituencies at the
#' United Kingdom general election of 2024-07-04, one row per candidate (4,515
#' rows). It is meant for examples and tests, for instance a vote-share map
#' of one party or a count of the parties that stood in a seat, not for
#' research. [districts_example] has only the winner and the runner-up of each
#' seat.
#'
#' `party` uses the codes of [elections_example] for the 16 parties that have
#' a row there (for example "Lab", "GP" for the Green Party of England and
#' Wales, "SGP" for the Scottish Greens, "Reform" for Reform UK, "WPB"), plus
#' "Independent" and "Speaker". Every other party keeps the full name that the
#' source gives it (for example "Green Party Northern Ireland" or "Alba
#' Party"); this differs from [districts_example], where a runner-up party that
#' has no row in [elections_example] has the source's abbreviation, and where
#' every Green party is "GP". Labour and Co-operative candidates are "Lab", by
#' their main party, as in the source. Rows are sorted by constituency name and
#' then by place, so the first row of a constituency is its winner. The
#' winners of the 650 seats equal `districts_example$winner`, and the votes
#' add up to the 28,809,340 valid votes of the election; the build script
#' checks both.
#'
#' @format A data frame with 4,515 rows and 7 columns:
#' \describe{
#'   \item{ons_code}{Character. The ONS code of the constituency, such as
#'     "E14001063", as in [districts_example].}
#'   \item{constituency}{Character. The name of the constituency.}
#'   \item{region}{Character. The English region for seats in England, and the
#'     nation for the other seats.}
#'   \item{nation}{Character. England, Scotland, Wales or Northern Ireland.}
#'   \item{party}{Character. The party code or name (see above).}
#'   \item{votes}{Integer. Votes won by the candidate.}
#'   \item{share}{Numeric. Percent of the valid votes of the constituency,
#'     rounded to one decimal.}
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
#' - Changes: party names were replaced by the codes of [elections_example]
#'   for 16 parties, and the shares were computed from the votes and rounded.
#' @seealso [districts_example] for winners and margins, [elections_example]
#'   for the party totals.
#' @examples
#' # The candidates of one seat
#' subset(districts_votes, constituency == "Hendon")[, c("party", "votes", "share")]
#'
#' # Seats won by Labour with under 40% of the vote
#' first <- districts_votes[!duplicated(districts_votes$ons_code), ]
#' sum(first$party == "Lab" & first$share < 40)
"districts_votes"

#' Parliamentary elections in ParlGov, with Party Facts IDs
#'
#' The parliamentary elections of 37 countries, one row per party and election,
#' with the Party Facts ID of the party where there is one. Up to 2018 to 2023
#' (depending on the country) the rows are from the ParlGov 2024 Release
#' (Döring and Manow 2024); for 31 of the countries, 37 later elections up
#' to 2026-11-07 were entered from the official results (see below). It covers
#' the countries of [party_table] that ParlGov covers. It is meant to put a
#' party's color next to its history (join on `partyfacts_id`), for example a
#' seat chart of any past election, and for examples and tests.
#'
#' **The newer elections.** The `source` column says where a row comes from:
#' "ParlGov 2024 Release", or the name of the official body that published the
#' result. The sources, their links and licences are in
#' `inst/extdata/election_sources.csv` (read it with
#' `read.csv(system.file("extdata", "election_sources.csv", package = "ggpolsci"))`).
#' The 37 elections are: Australia 2025; Austria 2024; Belgium 2024; Bulgaria
#' 2024 (June and October) and 2026; Canada 2025; Switzerland 2023; Cyprus 2026;
#' Czechia 2025; Germany 2025; Denmark 2026; Spain 2023; France 2024; United
#' Kingdom 2024; Croatia 2024; Hungary 2026; Ireland 2024; Iceland 2024; Israel
#' 2026; Japan 2024 and 2026; Luxembourg 2023; Latvia 2026;
#' Malta 2026; the Netherlands 2023 and 2025; Norway 2025; New Zealand 2023 and
#' 2026; Poland 2023; Portugal 2024 and 2025; Romania 2024; Slovakia 2023;
#' Slovenia 2026; Sweden 2026. Estonia, Finland, Greece, Italy, Lithuania and Turkey have
#' no later election than ParlGov's. Only parliamentary elections are kept
#' (ParlGov's European Parliament rows are not). A few vote shares and seat
#' counts are missing in ParlGov; they are missing here too.
#'
#' The newer rows follow ParlGov's counting: the vote is the one ParlGov uses
#' (the list vote in mixed systems, first preferences in Ireland, Malta and
#' Australia, the first round in France, the National Council in Switzerland),
#' a party with a seat or at least 1 percent of the vote has its own row, and
#' the rest are lumped into "etc" (or "none" for independents). The coding
#' follows ParlGov's last election of the country, which has these effects:
#' * A joint list is coded under its leading party, as ParlGov does: the
#'   French left alliance under La France insoumise and the presidential camp
#'   under Renaissance, the Czech SPOLU under the ODS, Bulgaria's GERB-SDS and
#'   PP-DB, Poland's Third Way under the PSL (with Poland 2050 on its own row
#'   for its seats). In Portugal the Democratic Alliance (AD) is coded as the PSD
#'   from 2024, with the CDS-PP's seats on their own row; ParlGov coded the AD
#'   parties apart in 2022 and the PSD's share steps up in 2024 partly for that
#'   reason. Hungary's 2026 Fidesz-KDNP is coded as in 2022 (the vote on the
#'   list row, the seats split between Fidesz and the KDNP).
#' * Japan is coded on the proportional tier, for votes and seats.
#' * A merger starts a new line, and the data does not join it to the old
#'   ones: the Dutch GroenLinks-PvdA and Japan's Centrist Reform Alliance have
#'   no Party Facts ID, and Switzerland's The Centre (the CVP after its merger
#'   with the BDP) has its own Party Facts ID. Join them with the `blocs`
#'   argument of [party_history()] if you want one line. The parties with 5
#'   percent or more in a country's last ParlGov election that have no row in
#'   its latest election are in `data-raw/ended_or_merged.csv` of the source
#'   repository, with the reason.
#' * Luxembourg's ParlGov shares to 2018 add up to about 93 percent; the 2023
#'   shares are the official shares of all votes, so the step from 2018 to 2023
#'   is partly a change of base. Latvia's shares, as ParlGov's, are percent of
#'   the valid envelopes and add up to about 98.7.
#' * The Speaker is counted with the former party, as ParlGov does (Labour has
#'   412 seats in the United Kingdom in 2024, not 411).
#' * Bulgaria's October 2024 result is the one amended after the Constitutional
#'   Court ruling of 2025.
#'
#' Figures that could not be checked: Hungary's DK share in 2026 (1.10) and
#' Slovakia's Smer share in 2023 (22.94, which one source gives as 22.95) were
#' not confirmed at the second decimal against the final official table. In
#' ParlGov's own 2022 Hungarian rows the DK share is 35.74, which no official
#' base reproduces (the official share is 34.44); the row is left as ParlGov
#' has it. The Maltese 2026 seats (Labour 42, Nationalist Party 37) and the
#' Cypriot 2026 seats are from press and secondary reports, as no official seat
#' table was found. Slovakia's 2023 shares are from a snapshot of 6,013 of the
#' 6,014 districts.
#'
#' ParlGov's lumped pseudo-parties are kept, with `lumped = TRUE`: the
#' "ethnic" groups of Croatia and Romania (the seats for ethnic-minority
#' representatives; Romania's is called "etnice" in the ParlGov rows), "others"
#' (short name "etc"), "one seat", "no seat" (parties that won no seat) and
#' "no party affiliation". They are groups of parties, not parties: they have
#' no Party Facts ID, and a count of parties or a color join should leave them
#' out. Where no seat count is missing, the seats of an election, lumped rows
#' included, add up to `seats_total`. ParlGov also has a few groupings that it
#' names like parties, such as the French "other left"; they are not lumped.
#'
#' Two ParlGov parties of one election can have the same Party Facts ID (the
#' Conservatives and the National Liberals in 1950-66, for example; 28 rows in
#' all). `partyfacts_shared` is `TRUE` on those rows: sum by `partyfacts_id`
#' within the election before you join on it, or the party is counted twice.
#'
#' The Party Facts IDs are the ones in [party_table] where the party is there.
#' For the other parties they come from the Party Facts external-parties table
#' (dataset "parlgov") and from the package's hand links, so a party can have
#' no ID.
#'
#' @format A data frame with 7,755 rows and 13 columns:
#' \describe{
#'   \item{country}{Character. Three-letter ISO country code.}
#'   \item{election_date}{Date. The day of the election.}
#'   \item{election_type}{Character. "parliament".}
#'   \item{party_id_parlgov}{Integer. The ParlGov party ID.}
#'   \item{party_name_short, party_name_english}{Character. ParlGov's short
#'     name and English name of the party.}
#'   \item{partyfacts_id}{Integer. The Party Facts ID, or missing.}
#'   \item{vote_share}{Numeric. Percent of the valid votes, as ParlGov gives
#'     it, or missing.}
#'   \item{seats}{Integer. Seats won, or missing.}
#'   \item{seats_total}{Integer. The size of the parliament.}
#'   \item{lumped}{Logical. `TRUE` for ParlGov's "others", "one seat", "no
#'     seat" and "no party affiliation" rows, for the "ethnic" groups of
#'     Croatia and Romania, and for the "etc" and "none" rows of the newer
#'     elections (503 rows).}
#'   \item{source}{Character. "ParlGov 2024 Release" for the ParlGov rows, else
#'     the name of the official body that published the result.}
#'   \item{partyfacts_shared}{Logical. `TRUE` where two or more ParlGov parties
#'     of the same election have this row's Party Facts ID.}
#' }
#' @source ParlGov 2024 Release, Döring, Holger and
#'   Manow, Philip (2024), Parliaments and Governments Database (ParlGov),
#'   <https://doi.org/10.7910/DVN/2VZ5ZC>. The links to Party Facts are from
#'   Party Facts (<https://partyfacts.org/>). The newer elections are from the
#'   official bodies named in the `source` column; their links are in
#'   `inst/extdata/election_sources.csv`.
#' @section License:
#' CC0 1.0 for the ParlGov rows, as ParlGov; see `election_sources.csv`
#' (in `inst/extdata`) for the others: it gives, for each newer election, the
#' licence of the source where it states one (otherwise "no licence stated;
#' facts only") and the attribution some sources ask for. Please cite ParlGov:
#' Döring and Manow (2024), doi:10.7910/DVN/2VZ5ZC.
#' @seealso [elections_example] for the 2024 and 2025 national results, [party_table] for the colors, [party_history()] for the lifelines.
#' @examples
#' # Germany's Bundestag elections since 1990: the biggest party's vote share
#' de <- subset(parlgov_elections, country == "DEU" & !lumped &
#'                election_date >= as.Date("1990-01-01"))
#' tapply(de$vote_share, de$election_date, max)
#'
#' # The pseudo-parties are not parties
#' table(parlgov_elections$lumped)
#'
#' # The elections that are not ParlGov's, and who published them
#' newer <- subset(parlgov_elections, source != "ParlGov 2024 Release")
#' head(unique(newer[, c("country", "election_date", "source")]), 5)
"parlgov_elections"

#' Vote thresholds of the US House and Senate, with their sources
#'
#' One row for each rule that sets a number of seats in the House or the
#' Senate: a majority, cloture, the override of a veto, the proposal of a
#' constitutional amendment, conviction after impeachment and expulsion. Every
#' row cites the clause of the Constitution or the Senate rule that sets it.
#' [threshold_gaps()] gives each party's distance to them.
#'
#' `fraction` is the share the rule asks for. At `0.5` the rule needs more
#' than half, so 51 of 100 and 218 of 435; at any other fraction it needs at
#' least that share, so 60 of 100 for three-fifths and 67 and 290 for
#' two-thirds. `seats_at_full_membership` is the number at full membership with
#' every member present and voting. Two-thirds of those present, or present
#' and voting, is a smaller number when members are absent, and a vacancy
#' changes every number: the `caveat` column says what else to know. A vote to
#' change the Senate's own rules needs two-thirds of the senators present and
#' voting for cloture, which the table does not list. Rules and precedents
#' change, so the table is dated by `as_of`.
#'
#' @format A data frame with 10 rows and 8 columns:
#' \describe{
#'   \item{chamber}{Character. "House" (435 seats) or "Senate" (100).}
#'   \item{rule}{Character. The name of the rule.}
#'   \item{fraction}{Numeric. The share of the base the rule asks for.}
#'   \item{base}{Character. What the share is of: all members, members present,
#'     members present and voting, or senators duly chosen and sworn.}
#'   \item{seats_at_full_membership}{Integer. The seats the rule needs when the
#'     chamber is full and everyone votes.}
#'   \item{source}{Character. The Constitution (article, section, clause) or
#'     the Senate rule.}
#'   \item{as_of}{Date. The day the rules were checked, 2026-12-04.}
#'   \item{caveat}{Character. What the number leaves out.}
#' }
#' @source The Constitution of the United States, Art. I, ss. 3, 5 and 7 and
#'   Art. V, and the Standing Rules of the Senate, Rule XXII. Built by
#'   `data-raw/chamber_thresholds.R`.
#' @section License:
#' The text of the Constitution and the Senate rules is in the public domain;
#' the table is released with the package under the MIT license.
#' @seealso [threshold_gaps()]
#' @examples
#' chamber_thresholds[, c("chamber", "rule", "seats_at_full_membership", "source")]
"chamber_thresholds"

#' The 2024 US presidential election by state
#'
#' One row for each of the 50 states and the District of Columbia: the votes
#' for Harris and Trump, the votes cast, the margin and the electoral votes.
#' It is the data for [closest_flip()].
#'
#' The votes are from the MIT Election Data and Science Lab file "U.S.
#' President 1976-2020", version 10 (2025-11-20). `dem` and `rep` are the
#' Democratic and Republican candidates' votes; `total` is the file's
#' `totalvotes` for the state, which in the District of Columbia and in New
#' York does not equal the sum of the file's candidate rows (it counts
#' undervotes differently), so do not read `total - dem - rep` as the other
#' candidates' votes. The national sums are 75,017,613 for Harris and
#' 77,302,580 for Trump, and `data-raw/us_president_2024.R` checks them.
#'
#' The electoral votes are those of the 2020-census apportionment, which
#' applies to 2024 (National Archives, 538 in all). Maine and Nebraska give
#' two electors to the statewide winner and one to the winner of each
#' congressional district. The district electors are fixed as cast in 2024:
#' Maine 1 Democratic and 1 Republican, Nebraska 1 Democratic and 2
#' Republican. `ev_flip` is the electors that follow the statewide vote (for
#' Maine and Nebraska 2, for the others all of them) and `ev_fixed_dem` and
#' `ev_fixed_rep` are the fixed ones. As cast, Trump won 312 electoral votes
#' and Harris 226.
#'
#' @format A data frame with 51 rows and 11 columns:
#' \describe{
#'   \item{state}{Character. The postal code ("DC" for the District of Columbia).}
#'   \item{name}{Character. The name of the state.}
#'   \item{ev}{Integer. The state's electoral votes.}
#'   \item{ev_flip}{Integer. The electoral votes that follow the statewide
#'     vote.}
#'   \item{ev_fixed_dem, ev_fixed_rep}{Integer. District electors, as cast,
#'     for the Democratic and the Republican candidate (0 outside Maine and
#'     Nebraska).}
#'   \item{dem, rep}{Integer. Votes for the Democratic and the Republican
#'     candidate.}
#'   \item{total}{Integer. The votes cast in the state, as the source file gives
#'     them.}
#'   \item{margin}{Integer. The winner's lead in votes.}
#'   \item{winner}{Character. "Democratic" or "Republican".}
#' }
#' @source MIT Election Data and Science Lab (2017), "U.S. President
#'   1976-2020", Harvard Dataverse, <https://doi.org/10.7910/DVN/42MVDX>,
#'   version 10 (2025-11-20), with 2024 added. Electoral votes: National
#'   Archives, "Electoral College allocation",
#'   <https://www.archives.gov/electoral-college/allocation>.
#' @section License:
#' CC0 1.0, as the source. Please cite the MIT Election Data and Science Lab
#' (2017), doi:10.7910/DVN/42MVDX.
#' @seealso [closest_flip()]
#' @examples
#' # Trump's 312 electoral votes, with the district electors as cast
#' sum(us_president_2024$ev_flip[us_president_2024$winner == "Republican"]) +
#'   sum(us_president_2024$ev_fixed_rep)
#'
#' # The smallest margins
#' head(us_president_2024[order(us_president_2024$margin), c("state", "margin")], 4)
"us_president_2024"

#' The 2024 US House election by district
#'
#' One row for each of the 435 districts: the votes for the Democratic and
#' the Republican candidate, the other votes, the winner, the runner-up and
#' the margin. It is the data for the Living House chart (see the Living House
#' article on the package website), made with [seats_at_swing()] and
#' [geom_parliament()].
#'
#' The votes are from the MIT Election Data and Science Lab file "U.S. House
#' 1976-2024" (general election, not special, 2024). A candidate who runs on
#' several party lines (fusion tickets, as in New York and Vermont) is added
#' up before anyone is called the winner. The winner is the candidate with the
#' most votes: 220 Republicans and 215 Democrats, the certified result, which
#' the script `data-raw/us_house_2024.R` checks. `winner` and `runner_up`
#' use the party codes of [party_table] ("Dem" and "Rep"); "Other" is any
#' other candidate. Blank, void, over- and under-vote rows of the source are
#' not candidates and are left out of `other` and `total`: those ballots went
#' to nobody (45 districts, 1,155,283 ballots, in HI, ID, ME, MA, NH, NY, VT
#' and WY). That includes the 11,340 exhausted ballots of the ranked choice
#' count in Maine's second district, where the votes are those of the final
#' round. Write-ins and scattering are votes for someone and stay in
#' `other`. In Alaska the votes are the first choices of the ranked
#' choice count.
#'
#' `district` is 0 for a state with one seat (Alaska, Delaware, North Dakota,
#' South Dakota, Vermont and Wyoming), as in the source; the id then ends in
#' "-AL" (`"AK-AL"`). The delegate of the District of Columbia is not one of
#' the 435 and is left out.
#'
#' `uncontested` is `TRUE` where the winner had no candidate of the other
#' major party against them (this includes California and Washington seats
#' that two members of one party contested, and Louisiana's fourth district)
#' or where no votes are reported. In Florida's 20th and Oklahoma's 3rd
#' district the source gives the unopposed winner 1 vote and a state total of
#' -1 because nothing was counted: those two rows have `NA` for all the votes
#' and the margin. Under a uniform swing between the two parties an
#' uncontested seat does not move, because there is no opponent to gain
#' votes from; a real race of this kind could. Pass these districts to the
#' `hold` argument of [seats_at_swing()] to keep them fixed.
#'
#' Louisiana can have several candidates of one party in a district. `dem`
#' and `rep` are the votes of the best Democrat and the best Republican; all
#' other candidates, including a second Democrat or Republican, are in
#' `other`. The district lines are those of 2024: the ids do not mean the
#' same place in other years, so do not follow a district across a
#' redistricting. `redrawn` marks the states that drew new districts for 2024.
#'
#' @format A data frame with 435 rows and 12 columns:
#' \describe{
#'   \item{state}{Character. The postal code of the state.}
#'   \item{district}{Integer. The district number; 0 for a state with one
#'     seat.}
#'   \item{id}{Character. A stable key such as `"AL-01"`; `"AK-AL"` for a
#'     state with one seat.}
#'   \item{dem, rep}{Integer. The votes of the best Democratic and the best
#'     Republican candidate (0 if none stood).}
#'   \item{other}{Integer. The votes of all other candidates, write-ins and
#'     scattering included, but not blank, void, over- or under-votes.}
#'   \item{total}{Integer. All candidates' votes, added up from the candidate
#'     rows (not the file's `totalvotes`).}
#'   \item{winner}{Character. "Dem", "Rep" or "Other".}
#'   \item{runner_up}{Character. The party of the candidate in second place;
#'     `NA` if there was none.}
#'   \item{margin}{Integer. The winner's lead over the runner-up in votes
#'     (the winner's own votes if unopposed).}
#'   \item{uncontested}{Logical. See above.}
#'   \item{redrawn}{Logical. `TRUE` in the five states that drew new
#'     congressional districts for the 2024 election (AL, GA, LA, NC and NY;
#'     67 seats). There the same id may be a different place than in 2022. US
#'     Census Bureau, ACS technical documentation, "2024 Geography
#'     Changes".}
#' }
#' @source MIT Election Data and Science Lab (2017), "U.S. House of
#'   Representatives elections 1976-2024", Harvard Dataverse,
#'   <https://doi.org/10.7910/DVN/IG0UN2>. Compiled from the Clerk of the
#'   House's "Statistics of the Congressional Election" and the states.
#' @section License:
#' CC0 1.0, as the source. Please cite the MIT Election Data and Science Lab
#' (2017), doi:10.7910/DVN/IG0UN2.
#' @seealso [seats_at_swing()], [geom_parliament()]
#' @examples
#' table(us_house_2024$winner)
#'
#' # The five closest districts
#' h <- us_house_2024[!us_house_2024$uncontested, ]
#' head(h[order(h$margin), c("id", "winner", "margin")], 5)
"us_house_2024"

#' The 2022 US House election by district
#'
#' One row for each of the 435 districts of the 2022 election, with the same
#' columns as [us_house_2024]. It is the "before" data for comparing the two
#' elections seat by seat (the ids are the same 435).
#'
#' The votes are from the MIT Election Data and Science Lab file "U.S. House
#' 1976-2024" (general election, not special, 2022), built by the same
#' rules as [us_house_2024]: fusion tickets are added up, blank, void, over-
#' and under-vote rows and exhausted ranked choice ballots are left out, and
#' the winner is the candidate with the most votes. The result is the
#' certified one: 222 Republicans and 213 Democrats.
#'
#' In Maine's second district the source mixes rounds of the ranked choice
#' count. The row here is the final round: Golden (Dem) 165,136, Poliquin
#' (Rep) 146,142, no other votes, total 311,278, margin 18,994. Source: the
#' Maine Secretary of State's tabulation, as reported by Ballotpedia,
#' "Maine's 2nd Congressional District election, 2022". The other
#' candidate (Bond, 21,655 votes) and 393 write-ins were eliminated in the
#' first round and are not in `other`.
#'
#' `uncontested` is `TRUE` where the winner had no candidate of the other
#' major party against them (this includes California seats that two
#' members of one party contested) or where no votes were counted. For the
#' unopposed winners in Florida's 5th and Louisiana's 4th district the source
#' gives 1 vote and a state total of 1, because nothing was counted: those
#' two rows have `NA` for all the votes and the margin (in 2024 the source
#' codes this as -1). Other uncontested seats have real counts.
#'
#' The district lines are those of 2022, which differ from 2024 in the states
#' marked in `redrawn` of [us_house_2024]: the ids do not mean the same place
#' there, so do not follow a district across a redistricting. `redrawn` is
#' `FALSE` in every row here.
#'
#' @format A data frame with 435 rows and 12 columns, the same as
#'   [us_house_2024]:
#' \describe{
#'   \item{state}{Character. The postal code of the state.}
#'   \item{district}{Integer. The district number; 0 for a state with one
#'     seat.}
#'   \item{id}{Character. A key such as `"AL-01"`; `"AK-AL"` for a state with
#'     one seat. The same 435 ids as `us_house_2024`, in the same order.}
#'   \item{dem, rep}{Integer. The votes of the best Democratic and the best
#'     Republican candidate (0 if none stood).}
#'   \item{other}{Integer. The votes of all other candidates, write-ins and
#'     scattering included, but not blank, void, over- or under-votes.}
#'   \item{total}{Integer. All candidates' votes, added up from the candidate
#'     rows.}
#'   \item{winner}{Character. "Dem", "Rep" or "Other".}
#'   \item{runner_up}{Character. The party of the candidate in second place;
#'     `NA` if there was none.}
#'   \item{margin}{Integer. The winner's lead over the runner-up in votes
#'     (the winner's own votes if unopposed; `NA` if nothing was counted).}
#'   \item{uncontested}{Logical. See above.}
#'   \item{redrawn}{Logical. Always `FALSE` in 2022; see [us_house_2024].}
#' }
#' @source MIT Election Data and Science Lab (2017), "U.S. House of
#'   Representatives elections 1976-2024", Harvard Dataverse,
#'   <https://doi.org/10.7910/DVN/IG0UN2>. Maine's 2nd district: Maine
#'   Secretary of State, via Ballotpedia.
#' @section License:
#' CC0 1.0, as the source. Please cite the MIT Election Data and Science Lab
#' (2017), doi:10.7910/DVN/IG0UN2.
#' @seealso [us_house_2024]
#' @examples
#' table(us_house_2022$winner)
#'
#' # Seats that changed hands, same district number
#' m <- merge(us_house_2022, us_house_2024, by = "id", suffixes = c("_22", "_24"))
#' table(m$winner_22, m$winner_24)
"us_house_2022"

#' Winner and runner-up of each seat: UK 2019 (notional) and Canada 2019 and 2021
#'
#' One row for each seat and election: the 650 UK constituencies of the
#' notional 2019 result, and the 338 Canadian ridings at the 2019 and 2021
#' general elections (1,326 rows). With [districts_example] for the UK in 2024
#' it is the data of the "Outside the US" section of the seat flow article
#' (see [seat_flow()]).
#'
#' **The UK result is notional.** It is not what voters did in 2019 in the
#' seats of 2024. It is the estimate of what the 2019 general election would
#' have given if the constituencies recommended by the four Boundary
#' Commissions (the map of 2024) had existed. The estimates are by Rallings &
#' Thrasher, Professor David Denver (Scotland) and Nicholas Whyte (Northern
#' Ireland) for Sky News, the Press Association, BBC News and ITV News (the
#' method is in the explainer linked from the source page). The date is that
#' of the real election, 2019-12-12. There are no UK rows for 2024: use
#' [districts_example], whose ids are the same ONS codes.
#'
#' **The Canadian results are official.** The 338 ridings of 2019 and of 2021
#' have the same boundaries (the map of 2013), so a riding number is the same
#' place in both elections. The seat totals are Liberal 157, Conservative 121,
#' Bloc Quebecois 32, NDP 24, Green 3 and one independent in 2019, and
#' Liberal 160, Conservative 119, Bloc 32, NDP 25 and Green 2 in 2021.
#'
#' @format A data frame with 1,326 rows and 12 columns, ordered by country,
#'   election date and id:
#' \describe{
#'   \item{country}{Character. ISO3 code: `"GBR"` or `"CAN"`.}
#'   \item{election_date}{Date. 2019-12-12 (GBR), 2019-10-21 or 2021-09-20
#'     (CAN).}
#'   \item{id}{Character. The seat's id, unique within a country and date: the
#'     ONS code of the constituency in the UK (the same as
#'     `districts_example$ons_code`), the electoral district number in Canada
#'     (for example `"10001"`, Avalon).}
#'   \item{name}{Character. The name of the constituency or riding.}
#'   \item{region}{Character. The English region, or the nation outside
#'     England (Scotland, Wales, Northern Ireland), as in [districts_example];
#'     the province or territory in Canada.}
#'   \item{winner, runner_up}{Character. The party codes of [party_table]
#'     (`name_short`) of the candidates who came first and second. UK: the
#'     codes of [districts_example], for example `"Con"`, `"Lab"`, `"LD"`,
#'     `"SNP"`, `"GP"`, `"Plaid"`, `"DUP"`, `"SF"`, `"SDLP"`, `"All"`,
#'     `"Speaker"` and `"Independent"`; a party not in [elections_example]
#'     keeps the source's abbreviation (`"BRX"` for the Brexit Party, `"Ash"`
#'     for Ashfield Independents). Canada: `"LP"` (Liberal), `"CPC"`
#'     (Conservative), `"BQ"` (Bloc Quebecois), `"NDP"`, `"GPC"` (Green) and
#'     `"PPC"` (People's Party; a runner-up only), and `"Ind"` for an
#'     independent. `"Independent"`, `"Ind"`, `"Speaker"` and `"PPC"` are not
#'     in [party_table], so [party_colors()] reports them as not found.}
#'   \item{winner_share, runner_up_share}{Numeric. Percent of the valid votes
#'     of the seat, rounded to two decimals.}
#'   \item{margin}{Numeric. `winner_share - runner_up_share`, in percentage
#'     points, rounded to two decimals.}
#'   \item{source_url}{Character. The source link.}
#'   \item{license}{Character. The license of the source (see below).}
#' }
#' @source UK: the House of Commons Library's election results, "Notional
#'   results for a UK general election on 12 December 2019"
#'   (<https://electionresults.parliament.uk/general-elections/5>, candidacies
#'   file read 2026-12-05); the estimates are those of Rallings & Thrasher,
#'   Denver and Whyte named above. Canada: Elections Canada, "43rd General
#'   Election: Official Voting Results" and "44th General Election: Official
#'   Voting Results" (tables 11 and 12, read 2026-12-05;
#'   <https://open.canada.ca/data/en/dataset/199e5070-2fd5-49d3-aa21-aece08964d18>
#'   and
#'   <https://open.canada.ca/data/en/dataset/065439a9-c194-4259-9c95-245a852be4a1>).
#' @section License:
#' This dataset is not CC0. The rows keep the license of their source, in the
#' `license` column. Credit the sources when you reuse the data:
#'
#' - UK rows: Contains Parliamentary information licensed under the Open
#'   Parliament Licence v3.0
#'   (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>),
#'   and credit the notional estimates to Rallings & Thrasher, Denver and
#'   Whyte for BBC News, ITV News, Sky News and the Press Association.
#' - Canadian rows: Elections Canada, used under the Open Government Licence -
#'   Canada (<https://open.canada.ca/en/open-government-licence-canada>).
#' - Changes: only the first two candidates of each seat are kept, and the
#'   shares and margins were computed from the votes and rounded.
#' @seealso [seat_flow()], [districts_example] for the UK in 2024,
#'   [us_house_2024] for the US.
#' @examples
#' table(constituency_winners$country, constituency_winners$election_date)
#'
#' # Canada, 2019 to 2021: the same ridings
#' can <- constituency_winners[constituency_winners$country == "CAN", ]
#' flow <- seat_flow(can[can$election_date == as.Date("2021-09-20"), ],
#'                   can[can$election_date == as.Date("2019-10-21"), ],
#'                   id, winner, country = "CAN")
#' flow
"constituency_winners"
