#' Party colors, checked one party at a time
#'
#' One row per party, keyed by its Party Facts ID. Every color has a source
#' link and a check date.
#'
#' This development version ships a draft table: only the rows checked so far
#' (the United Kingdom and Germany). `attr(party_table, "draft")` is `TRUE`
#' until every v1.0 country is checked.
#'
#' Which parties are in: for the countries in ParlGov, the parties that won a
#' seat in a national parliament election since 2000, minus the ones Party
#' Facts marks as technical. ParlGov's catch-all rows, such as "others" and
#' "one seat", are usually left out, so a party that ParlGov counts only
#' inside one of them is missing. For the
#' United States, Mexico, Chile, Colombia, Costa Rica and South Korea, which
#' ParlGov does not cover, the table holds Party Facts' core parties that were
#' active in 2000 or later and won at least 1% of the vote. Parties from
#' elections after ParlGov's last update come from a hand-entered list. The
#' countries of version 1.0 are `r paste(v1_countries(), collapse = ", ")`.
#'
#' The same table is in a CSV file, found with
#' `system.file("extdata", "party_colors.csv", package = "ggpolsci")`. The file
#' is UTF-8. Read it with
#' `read.csv(path, na.strings = "", encoding = "UTF-8")`: an empty field means
#' missing, while the text "NA" is a real party abbreviation (the National
#' Alliance in Latvia). In Excel, open it with Data > From Text/CSV and choose
#' UTF-8.
#'
#' What the build read: the IDs, names, families and left-right scores were
#' read on 2026-11-05 from the Party Facts website and from ParlGov's
#' development version. Their stable releases (the DOIs below) are CC0 1.0.
#' ParlGov is the source of the families, the left-right scores and the
#' ParlGov IDs. `manifesto_id` (the Manifesto Project's party ID) and
#' `wikidata_id` come through Party Facts' links. The parties of the six
#' countries ParlGov does not cover come from Party Facts alone and have no
#' ParlGov family or score.
#'
#' An empty value (`NA`) means missing. Names are in Latin letters, because
#' Party Facts romanizes names written in other scripts (Greek, Hebrew,
#' Japanese, Korean); type the romanized name when you look a party up.
#'
#' @format A data frame with one row per party and 21 columns:
#' \describe{
#'   \item{partyfacts_id}{Integer. The Party Facts ID. Unique.}
#'   \item{parlgov_id}{Integer. The ParlGov party ID.}
#'   \item{manifesto_id}{Integer. The Manifesto Project party ID.}
#'   \item{wikidata_id}{Character. The Wikidata item, such as "Q49766".}
#'   \item{country}{Character. Three-letter ISO country code, such as "GBR".}
#'   \item{name_short}{Character. The usual abbreviation, such as "Lab".}
#'   \item{name_english}{Character. The English name.}
#'   \item{name_native}{Character. The name in the party's own language, as
#'     Party Facts gives it: in Latin letters for languages written in other
#'     scripts.}
#'   \item{aliases}{Character. Other names the party goes by, separated by
#'     " | ".}
#'   \item{color}{Character. The party color as uppercase `#RRGGBB`.}
#'   \item{color_source}{Character. Where the color comes from: "wikidata",
#'     "wikipedia", "party" or "manual".}
#'   \item{source_url}{Character. A link that supports the color.}
#'   \item{checked_on}{Date. The day the row was checked.}
#'   \item{checked_by}{Character. Initials of the person who checked it.}
#'   \item{family}{Character. The party family in ParlGov's scheme, or
#'     "no family". "No family" means ParlGov gives the party no family, or the
#'     party is not coded. Parties in the six countries ParlGov does not cover
#'     are "no family" unless coded by hand (the notes then say so).}
#'   \item{left_right}{Numeric. ParlGov's left-right score, from 0 (left) to
#'     10 (right); missing where ParlGov has none, which includes every party
#'     in the six countries ParlGov does not cover. Used only to order parties
#'     within a country; parties without a score come last.}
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
#' CC0 1.0. The values are facts: IDs, names, families and scores that the CC0
#' releases of Party Facts and ParlGov also publish, and colors, each with a
#' source link (most from Wikidata, which is CC0).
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
