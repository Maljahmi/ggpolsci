# data-raw
Build scripts for the party data. Nothing in this folder ships in the package
(it is excluded from the build). All scripts run from the package root.
## Order
1. `Rscript data-raw/01_fetch.R` downloads Party Facts and ParlGov, decides
   which parties are in (spec 4.2) and fetches Wikidata and Wikipedia colors.
2. `Rscript data-raw/02_build_review.R` builds the review sheet, the swatch
   page and the prefill list (see "Review sheet" below).
3. `Rscript data-raw/03_freeze.R` checks the reviewed sheet against the rules in
   `validate_party_table()`, and the small tables (`family_colors.csv`,
   `ep_group_colors.csv`, `journal_specs.csv`, `elections_example.csv`) against
   their own rules. If any
   row fails it prints the problems, one per line, and writes nothing. Rows whose
   notes start with `defer:` are set aside in `review/deferred.csv`. When
   everything passes it writes `data/*.rda`, `inst/extdata/party_colors.csv` and,
   after a full freeze that has a previous CSV, `review/color_changes.md`. A full
   freeze needs every row checked and every country present. With `--draft` it
   keeps only the rows with `checked_on`, skips the every-country check and marks
   `party_table` as a draft (`attr(party_table, "draft")` is `TRUE`).
Set `refresh <- TRUE` at the top of `01_fetch.R` to download and fetch
everything again. With `refresh <- FALSE` a rerun only fetches colors for
Party Facts IDs missing from the newest color files. Rows whose Wikidata item
or Wikipedia color came back empty count as fetched and are not asked again,
so the yearly update uses `refresh <- TRUE`.
Pinned sources. Without a date, `01_fetch.R` downloads into
`sources/<today>` and `02_build_review.R` reads the newest folder that holds
every file. With a date, both use that folder only:
`Rscript data-raw/01_fetch.R 2026-11-05 --no-fetch` downloads no table and
fetches no color, so the folder is used as it is (it stops if the folder lacks a
table, and a date without `--no-fetch` stops too); `Rscript
data-raw/02_build_review.R 2026-11-05` reads that folder and ignores newer ones.
To fetch colors, run `01_fetch.R` without a date: that writes a new dated folder. `02_build_review.R` records the
folder it read in `sources/review_sources.txt`. The first pass on the 41
unchecked countries was made and checked against `sources/2026-11-05`, and its
apply step runs `Rscript data-raw/01_fetch.R 2026-11-05 --no-fetch` and
`Rscript data-raw/02_build_review.R 2026-11-05`, so the folder is used exactly
as the proposals were checked against it: the v1.0 rows of those countries are
built from that folder. The first-pass self-check runs the same commands.
The eight countries added on 2026-11-21 (BRA, IDN, ZAF, TWN, URY, GHA, IND,
PHL) were checked and applied the same way against `sources/2026-11-20`, which
holds the same Party Facts and ParlGov files as `2026-11-05` plus colors
fetched on 2026-11-20 for 194 parties (134 rows of the eight countries and 56
rows of the other 43 that the older folder lacked; 24 parties of the older
folder, none in the table, are not in it). Seven rows (IND IUML, JKNC and
TMC(M), PHL AL, Aambis-Owa, PBA and Sen-Cit) were entered by hand with their
source links. The 13 countries added on 2026-11-26 (TUN, LBN, IRQ, MAR, JOR,
EGY, UKR, SRB, MKD, MNE, ALB, MDA, GEO) were checked and applied the same way
against `sources/2026-11-26`, which holds the same Party Facts and ParlGov
files as `2026-11-20` plus colors fetched on 2026-11-26 for 318 more parties
(the 812 parties of the older folder have the same colors in both). Kuwait was
looked at and left out: it has no legal parties, and only two of its blocs had
a published color. The 15 countries added on 2026-12-05 (ARG, PER, BOL, ECU, KEN,
SEN, ZMB, NGA, MYS, THA, LKA, PAK, ARM, BIH, XKX) were checked and applied the
same way against `sources/2026-12-05` (apply order in `v3/apply/run_apply.sh` of
the build notes: `apply_inputs.R`, `01_fetch.R 2026-12-05 --no-fetch`,
`02_build_review.R`, `apply_rows.R`, families, `02_build_review.R`, `03_freeze.R`).
A three-reviewer panel settled the calls: 277 rows ship, 192 are deferred (no
published color, joint lists or the same party as another row). The latest
election of each is in `recent_elections.csv`; the seats of Zambia's 2026
election are provisional (99.29% counted on 19 August 2026; the Electoral
Commission's final count could not be reached); the Croatian 2024 seats of
HDZ (55) and the SDP-led list (37) are kept as ParlGov has them (the final
result is HDZ 61 and SDP 42, which was not applied). The
large latest-election parties with no Party Facts entry (shown gray in charts)
are listed in the help page of `party_table`. The pinned folder is now
`2026-12-05`; where two folders have a party, its colors are the same.
The count printouts compare with the first build (2026-11-05). They only
print; a count more than 10% away is flagged for a look at the rules.
## Packages the scripts need
httr2, jsonlite, readr, partycoloR, pkgload (for `01_fetch.R`). `02_build_review.R`
needs readr, pkgload and farver (the package also needs its own imports, which
`pkgload::load_all()` checks). Later steps add their own; they are listed in each script.
## Files
- `sources/<date>/`: raw downloads and fetched color files. Git-ignored; they
  stay on the laptop.
  - `partyfacts_core.csv`, `partyfacts_external.csv`
  - `parlgov_election.csv`, `parlgov_party.csv`: ParlGov's development
    version, read by the 2026-11-05 build only; no longer read
  - `wikidata_colors.csv`: partyfacts_id, wikipedia_url, wikidata_id, color
    (property P465), n_colors, fetched_on
  - `wikipedia_colors.csv`: partyfacts_id, wikipedia_url, color (infobox, via
    partycoloR), fetched_on. Only English-edition pages give a color, and a
    page whose request failed looks the same as one with no color; the script
    tries English pages without a color a second time.
- `sources/releases/`: the CC0 releases from Harvard Dataverse. The two
  ParlGov 2024 Release files (`parlgov2024_view_party.tab`,
  `parlgov2024_view_election.tab`) are read by every build and kept in git;
  the Party Facts 2023 release files are kept only for the check described
  under "License record" (git-ignored).
- `not_covered_extra.csv`: seat winners that have no row in the review sheet
  (technical Party Facts entries and parties with no Party Facts entry), for
  `inst/extdata/not_covered.csv`.
- `sources/MANIFEST.csv`: kept in git. One row per file: path relative to
  `sources/`, source URL, date, bytes, md5.
- `recent_elections.csv`: elections after ParlGov's last one, entered by hand.
  Header only until filled in. Save hand-edited CSVs from Excel as "CSV UTF-8
  (Comma delimited)". The scripts read it as text and accept the byte-order
  mark Excel adds.
- `manual_links.csv`: hand fixes to Party Facts links (see "Fixing a link").
- `R/universe.R`: `build_universe()`. `R/fetch_colors.R`: the API helpers.
  `R/review.R`: the review sheet code.
- `review/party_colors_review.csv`: the review sheet (kept in git as the record of
  the checks). `review/swatches.html` and `review/recent_elections_prefill.csv` are
  rebuilt on every run and git-ignored.
## Which parties are in
- ParlGov: parliament elections since 2000-01-01, parties with seats. Parties
  whose Party Facts entry has a `technical` value are dropped, as are unlinked
  ones named "independent(s)" or "other(s)", and ParlGov's non-party rows named
  "one seat" or "no party affiliation" (any capitalization). If several ParlGov parties share a
  Party Facts ID, the one with the latest seat-winning election is kept (then
  more seats, then the lower ParlGov ID), so each Party Facts ID and each
  ParlGov ID appears once.
- Every ParlGov party that was dropped is listed in
  `sources/<date>/universe_drops.csv` (reason, country, parlgov_id,
  partyfacts_id, name; reason is `technical`, `independent_or_other` or
  `shared_partyfacts_id`, or `manual` for a drop made in `manual_links.csv`).
- USA, MEX, CHL, COL, CRI, KOR, BRA, IDN, ZAF, TWN, URY, GHA, IND, PHL
  (`six_countries` in `R/universe.R`; the name is from when there were six):
  Party Facts core parties with no `technical` value, active in 2000 or later
  (`year_last` empty or at least 2000) and a vote share of at least 1%.
- For BRA, IDN, ZAF, TWN, URY, GHA, IND and PHL, the latest lower-house election
  is in `recent_elections.csv` (entered 2026-11-21), so every Party Facts core
  party with a seat in it is in too, whatever its share; seat winners with no
  Party Facts entry are deferred rows, so they appear in `not_covered.csv`.
- Every Party Facts ID in `recent_elections.csv`; rows without an ID become
  `unlinked`. A Party Facts ID reached by several routes keeps the first of
  `parlgov`, `partyfacts`, `recent`.
## Review sheet
`02_build_review.R` writes `review/party_colors_review.csv`: the 21 columns of the
party table (spec 4.1), then helper columns `flags`, `wikidata_color`,
`wikipedia_color`, `wikipedia_url`, `similar_to`, `guide_family` and
`guide_left_right`. The freeze drops the helper columns. The proposed color is
the Wikidata color, else the Wikipedia color. `aliases` start empty; add them in
review. `guide_*` stay empty until V-Party is wired in (not yet).
## Families for the 42 countries outside ParlGov
ParlGov does not cover the United States, Mexico, Chile, Colombia, Costa Rica
and South Korea, so their 104 parties were coded by hand (2026-11-19) into
ParlGov's families. The 282 parties of Tunisia, Lebanon, Iraq, Morocco,
Jordan, Egypt, Ukraine, Serbia, North Macedonia, Montenegro, Albania, Moldova
and Georgia were coded with the same rules (Wikidata read 2026-11-26; 115 of
the 282 are marked `judgment`); sectarian, ethnic and regional parties get no
route of their own, and a pro-EU or pro-Russian alignment is not a family. The 141 parties of Brazil, Indonesia, South Africa,
Taiwan, Uruguay, Ghana, India and the Philippines were coded the same way
(Wikidata read 2026-11-21), with three applications of the rules written
down: no rule maps Islamism or Islamic democracy, so a party whose listed
ideologies are only these is "no family" unless a membership decides
(Indonesia's PKB is Christian democracy through the CDI); Philippine party-list groups named for one sector or region
count as single-issue (Special issue); and a party whose Wikidata entry is
thin may take its family from the party it split from, overriding the listed
ideologies (India's AITMC, AIADMK and RJD from the INC, the DMK and the Janata
Dal). 67 of the 141 are marked `judgment`. The evidence is each party's Wikidata ideology (P1142),
political alignment (P1387) and memberships (P463), read with the project's
user agent (2026-11-19 for the first six countries, 2026-11-21 for the next
eight, 2026-11-26 for the next 13, 2026-12-05 for the last 15). Membership of the International Democracy Union means
Conservative; of the Socialist International or the Progressive Alliance,
Social democracy (unless the first-listed ideology is liberalism); of the Liberal
International, Liberal; of the Global Greens, Green/Ecologist; of the
Centrist Democrat International, Christian democracy (unless Wikidata also
lists right-wing populism; then Conservative). Otherwise the listed ideologies decide: communism or
Marxism means Communist/Socialist, even when social democracy is also listed;
socialism without social democracy means Communist/Socialist; regionalism or a
single issue means Special issue. When ideologies point two ways, the
first-listed one decides. A party named Communist is Communist/Socialist. An
alliance led by one party takes that party's family. A party with no usable
ideology on Wikidata takes the family of its clear predecessors and successors
when they all share one; otherwise it is "no family", unless its name states the
family. The rules give no route to Right-wing, so every Right-wing code is a
judgment call. `family_by_hand.csv` lists, for every party, the family, a one-line
reason, the Wikidata values and the source link. Its `judgment` column marks
the parties where the rules leave room for another reading (17 of the first six countries' 104; for example the
US Democrats as Liberal, Mexico's PRI as Social democracy, and Colombia's
Democratic Centre as Conservative while Citizen Option, with similar
ideologies, is Right-wing); check those first. Left-right scores stay empty for
these countries.
Open the sheet in Excel and save it as "CSV UTF-8 (Comma delimited)". Dates may
be typed as `2026-11-05` or `11/5/2026`; the next run writes ISO dates.
Flags (separated by `;`, always in this order):
- `missing`: neither source has a color.
- `disagree`: the Wikidata and Wikipedia colors are 10 or more apart (CIEDE2000).
- `similar`: within 10 of another party in the same country in normal vision,
  deuteranopia or protanopia. `similar_to` names the other party, the vision and
  the distance (cut off after the first decimal).
- `pale`: contrast against white below 1.5.
- `unlinked`: no Party Facts ID.
- `new`: added from `recent_elections.csv`.
- `changed`: a checked row whose source color is not the one seen at the last
  run (from the sheet's `wikidata_color`/`wikipedia_color`; when the baseline is
  `inst/extdata/party_colors.csv`, from the checked `color`).
- `duplicate`: the Party Facts ID is on more than one row.
- `same_name`: another row in the same country has one of this row's names (short,
  English or native name, or an alias, compared without case, accents and
  punctuation), so a lookup by that name stops as ambiguous. If the two rows are the
  same party, put `defer:` at the start of the extra row's notes and fill its
  `checked_on`, so the next run keeps the note; the freeze then leaves that row out
  (and the flag skips deferred rows). If they are different parties, write "same
  name" in the notes of both rows; the flag then goes away.
- `relink`: the Party Facts entry ended before the party's last ParlGov
  seat-winning election (probably the wrong link), or a checked row's Party Facts
  ID differs from the one the sources now give for its ParlGov ID.
A row with `checked_on` gets only `changed`, `similar`, `pale`, `duplicate`,
`same_name` and `relink`; the others apply to unchecked rows.
The merge never overwrites checked work. The baseline is the existing sheet, else
`inst/extdata/party_colors.csv`, else nothing. Only rows with a `checked_on` are
kept as they are (all 21 columns); their helper columns and flags are refreshed,
and they stay even if the party left the universe. Every other row is rebuilt from
the sources, so an edit to a row without `checked_on` is lost on the next run:
fill in `checked_on` once you have checked a row. Before each run the old sheet is copied to `review/party_colors_review_previous.csv` (git-ignored), and the run warns with the rows that lost edits. Each run replaces that copy, so copy it elsewhere before running again if you need the lost edits. Rows without `checked_on` whose Party Facts ID changed are listed apart: when `manual_links.csv` links their ParlGov ID, the run says so and nothing needs doing (the row now carries the linked party's names, years and Manifesto ID); otherwise it warns that the sources link them elsewhere now. Rows are matched by Party Facts
ID, then ParlGov ID, then country and name. Flagged rows come first, then rows by
country and `name_short`.
Besides the sheet: `review/swatches.html` shows each country's colors with
color-blind simulations and source links. Rows whose two source colors differ show both. Each country opens with a "Close pairs" block: the pairs `similar` names, normal-vision pairs first, each tagged `won seats together`, `never won seats together` or `no election data`. Pairs that never won seats together are the easiest to accept. The file `review/recent_elections_prefill.csv`
lists, per ParlGov country, parties active at its last ParlGov election with a
vote share of at least 1% in Party Facts, as a starting list for
`recent_elections.csv`.
## Fixing a link
`manual_links.csv` (columns `parlgov_id`, `action`, `partyfacts_id`, `note`) holds
hand fixes for ParlGov parties:
- `link` sets or replaces the Party Facts ID of that ParlGov party.
- `drop` removes the party from the universe (listed in the drops file as `manual`).
Each ParlGov ID may appear once. Save it from Excel as "CSV UTF-8". After a
change, rerun `01_fetch.R` (it fetches colors for newly linked IDs) and then
`02_build_review.R`. The first six rows (four links, and two drops of non-party
aggregates, HRV 2191 and ROU 425) are confirmed. The first-pass apply step adds
the link fixes of each country Mohamed OKs below them.
## Yearly update (spec 7)
Each January:
1. Add the past year's elections to `recent_elections.csv`.
2. Set `refresh <- TRUE` in `01_fetch.R` and run it. Check the printed counts
   and the new `MANIFEST.csv` rows.
3. Run `02_build_review.R`. The sheet shows new parties and colors that
   changed since the last release.
4. Review, run `03_freeze.R`, update NEWS.md (each changed color, with the old
   and new value and the reason), release.
## License record
Checked 2026-11-04; inputs changed 2026-11-20.
- Party Facts (2023 release, doi:10.7910/DVN/TJINLQ) and ParlGov (2024
  release, doi:10.7910/DVN/2VZ5ZC, Doring and Manow) are CC0 1.0 on
  Dataverse. Wikidata is CC0.
- ParlGov: every build reads the 2024 Release, kept in
  `sources/releases/` and checked by md5 (`read_parlgov()` in
  `R/universe.R`). The development CSVs in `sources/2026-11-05/` are no
  longer read. Switching to the release (2026-11-20) changed 47 left-right
  scores from 8.8 to 8.7 (the Right-wing family value), added one unlinked
  Hungarian minority list (deferred) and linked the New Welfare Party to the
  old Welfare Party's ID (dropped in `manual_links.csv`). No family changed.
- Party Facts: `01_fetch.R` downloads the live website, which states no
  licence. `sources/releases/` also keeps the CC0 2023 release, used only to
  check: 1343 of the 1360 parties are in it, with the same ParlGov links (491;
  the other 41 are our own in `manual_links.csv`). Two short names (BGR V,
  CZE STAN) and the years of eight parties differ (BGR V, BIH GDS, CZE STAN, DEU CDU
  and CSU, LVA 1296 and 7619, ITA 851); the table keeps the website's
  values. The package changed four short names (BRA PL1985, PHL NPC, TWN DPP,
  ZAF EFF), gave 22 parties their current or a distinct short name (Mohamed's
  check of 2026-11-26; for example CZE SOCDEM, FRA LÉ, NOR Ap, CHL PCCh; a
  renamed party keeps its old name as an alias) and left `year_last` empty for eight parties that still exist (IND
  SAD(M), IRQ Yekgirtû, LBN AK, MAR PPS, PHL ACT-Teachers, NUP and Sen-Cit,
  ZAF UDM). Seventeen parties (BGR MECh and Velichie, BIH ASDA and PDA, COL CJL, ECU RC, HRV Fokus, JOR
  JCP, NLD NSC, PER PL and RP, SRB MI–GIN, NPS, SRCE and Z, URY PERI and PG) are on the
  website only.
- Wikipedia colors are facts, recorded with their source links.
- V-Party is only a guide during review (family and left-right in the 42
  countries ParlGov does not cover). None of its values ship.
## Small tables
Drafts built 2026-11-05. Mohamed checks every row and fills in `checked_on` and `checked_by` (both left blank). Files are UTF-8 with a byte-order mark so Excel shows accents correctly.
- `family_colors.csv`: one color per ParlGov party family (family names as in ParlGov's `family_name`). The colors are chosen by a search that keeps each family's conventional hue and passes `color_problems()` at the default thresholds in normal, deuteranopia and protanopia vision. There is no source URL; the rationale column says which convention each color follows.
- `ep_group_colors.csv`: European Parliament group colors, copied from the hidden results table on the home page of the European Parliament's 2024 election results site (https://results.elections.europa.eu/en/, read 2026-11-05; a saved copy is in `sources/2026-11-05/ep_results_home_en.html`). Group names and aliases are typed by hand.
- `journal_specs.csv`: figure rules (widths, minimum dpi, file types, fonts, color notes) from journal author instructions, or from the publisher artwork guide the instructions link to. Cambridge journals were read 2026-11-05 at the URL in each row. Only rules a journal states are listed. AJPS (beyond a font note from its figure guide, https://ajps.org/guidelines-for-accepted-articles/), EJPR, CPS and JOP refused plain requests on 2026-11-05 and are not covered; WEP states no figure rules. AJPS's figure guide also asks for no background gridlines and for legends below or inside the figure, rules this table has no column for. `file_types` lists the publisher's preferred formats; others (for example JPEG) are accepted but not preferred. The Cambridge artwork guide asks for 1000 dpi for line art, 600 dpi for combination figures (lines, tone or color, and text) and 300 dpi for halftones; `min_dpi` for APSR, PA, IO and PSRM is 1000, because the guide counts graphs, charts and maps as line illustrations; its 600 dpi minimum is for combination figures such as a labeled photograph. BJPolS's own page says 300 dpi and links the same guide, so its row stays at 300.
- `elections_example.csv`: example election results for the examples and guides. Germany 2025-02-23: second votes from the Bundeswahlleiterin's final result (`btw25_kerg2.csv`, read 2026-11-05) and seats from her results page. License: Datenlizenz Deutschland - Namensnennung - Version 2.0 (dl-de/by-2-0, https://www.govdata.de/dl-de/by-2-0). Attribution: (c) Die Bundeswahlleiterin, Wiesbaden 2025. Vote shares are 100 x votes / valid second votes, rounded to 1 decimal. United Kingdom 2024-07-04: House of Commons Library general election results from the UK Parliament election results service (https://electionresults.parliament.uk/general-elections/6, `candidacies.csv` and `political-parties.csv`, read 2026-11-05), every party with at least 0.1% of the valid votes (seats may be 0) plus the Independent and Speaker rows, and one Others row (`lumped` TRUE; it holds the valid votes and seats left over, so votes add up to the valid total, 28,809,340 for the UK and 49,649,512 for Germany) (no Party Facts ID; TUV has none either, because Party Facts has no TUV entry that is not technical). Reform UK is matched to the Party Facts entry for its old name, the Brexit Party (7364); the party table's short name for it is Reform, as in the `party` column. The Green Party is matched to the Green Party of England and Wales (1794, `GP`). License: Open Parliament Licence v3.0. Attribution: Contains Parliamentary information licensed under the Open Parliament Licence v3.0.
- `elections_example.csv` is built by `Rscript data-raw/elections_example.R` (then `Rscript data-raw/03_freeze.R` writes the `.rda`) from the pinned files `sources/2026-11-05/gbr2024_candidacies.csv`, `btw25_kerg2.csv` (second votes at Bund level, 2021 counts in `VorpAnzahl`), `btw25_ergebnisse_en.html` (seats and the change since 2021) and the ParlGov 2024 Release (`read_parlgov()`, md5 checked) for the previous seats: the UK 2019 and German 2021 elections. `valid_votes` is the election's valid votes; `seats_prev`, `votes_prev` and `basis_prev` describe the previous election ("actual" for Germany, "actual (2019 boundaries)" for the UK). ParlGov has no UK vote counts, so UK `votes_prev` is NA, and UK `seats_prev` is NA for parties ParlGov does not list (Independent, Speaker, UUP, TUV, WPB, SGP, SDP, Others); ParlGov counts the 2019 Speaker with Labour. For Germany a party with 2021 votes that ParlGov does not list has 0 previous seats (ParlGov's seats add up to 736), and a party new in 2025 (BSW, BD) is NA. The script stops, writing nothing, unless the totals are 28,809,340 and 49,649,512, shares equal 100 x votes / valid votes rounded to one decimal, the old rows keep their votes, shares, seats and Party Facts IDs, and the German 2021 seats from ParlGov equal the results page's seats minus change. Rows already in the old file keep `checked_by` "MA"; new rows get "build" and the build date. The license column adds CC0 1.0 for `seats_prev`. New party codes: WPB (Workers Party of Britain), SGP (Scottish Green Party), SDP; BSW, FDP, FW, Tier, Volt, PARTEI, dieBasis, BD, ODP (ÖDP). Party Facts IDs come from `party_table` by code (NA when the party is not there).
- `districts_votes.csv`: the votes of every candidate in the 650 UK constituencies of 2024 (4,515 rows), built by `Rscript data-raw/districts_votes.R` from `sources/2026-11-05/gbr2024_candidacies.csv` (md5 checked); it also writes `data/districts_votes.rda` and, like `districts_example.R`, is not part of `03_freeze.R`. Run it after the freeze: the party codes come from `elections_example` (16 parties plus Independent and Speaker; every other party keeps its full name from the file). The script stops unless there are 650 seats, the votes add up to 28,809,340 and to each seat's valid votes, and the winners equal `districts_example$winner` and the seats in `elections_example`. License: Open Parliament Licence v3.0.
- `parlgov_elections.csv`: the parliamentary elections of the ParlGov 2024 Release for the 37 countries ParlGov covers (7,755 rows: 7,314 from ParlGov, last election 2023-06-25, and the 38 newer elections of `newer_elections.csv`, last 2026-11-07), built by `Rscript data-raw/parlgov_elections.R` from `sources/releases/parlgov2024_view_election.tab` (`read_parlgov()`, md5 checked); it also writes `data/parlgov_elections.rda` (xz) and is not part of `03_freeze.R`. ParlGov's "others", "one seat", "no seat" and "no party affiliation" rows are kept with `lumped` TRUE and no Party Facts ID. Party Facts IDs: `party_table` first, then `manual_links.csv`, then the Party Facts external-parties table of `sources/2026-11-26/` (dataset "parlgov"; a non-technical ID first, then the lowest). License: CC0 1.0; cite Döring, Huber and Manow (2024), doi:10.7910/DVN/2VZ5ZC.
- `districts_example.csv`: the winner, the runner-up and the winning margin of each of the 650 UK constituencies at the general election of 2024-07-04, built by `Rscript data-raw/districts_example.R` from the House of Commons Library's results (`sources/2026-11-05/gbr2024_candidacies.csv`, https://electionresults.parliament.uk/general-elections/6/candidacies.csv, read 2026-11-05; the script checks its md5 against `sources/MANIFEST.csv`). The script also writes `data/districts_example.rda`; it is not part of `03_freeze.R`. Only the first two candidates of each seat are kept. Shares are 100 x votes / the constituency's valid votes, and the margin is 100 x (winner's votes - runner-up's votes) / valid votes, computed from the votes, not from the rounded shares; all are rounded to 1 decimal. Parties in `elections_example` keep the `party` code used there (APNI is `All`, Green is `GP`, PC is `Plaid`, RUK is `Reform`); other runner-up parties keep the source's main-party abbreviation (INet, NIP, PBPA, WPB). Independents are `Independent` and the Speaker is `Speaker`. `region` is the English region for seats in England and the nation elsewhere. The script stops, writing nothing, unless there are 650 rows and 650 unique `ons_code`, every margin is 0 or more, `winner`, `runner_up` and `margin` have no NA, and the winners add up party by party to the GBR seats of `elections_example`. License: Open Parliament Licence v3.0. Attribution: Contains Parliamentary information licensed under the Open Parliament Licence v3.0.
- `name_common.csv` (country, partyfacts_id, name_common): everyday English press names for the UK (12 parties) and Germany (8), made by hand. `03_freeze.R` copies them into `party_table$name_common`; other parties are NA. TUV (UK) and BSW and the Free Voters (Germany) are not in the party table, so they have no row here.
- Fields made by `03_freeze.R`, not in the review sheet: `left_right_source` and `left_right_n_surveys` (from the ParlGov 2024 Release view_party: the five expert columns castles_mair, huber_inglehart, ray, benoit_laver and chess; "parlgov_expert" when at least one is present, "parlgov_family" when none is; the freeze stops unless exactly 186 rows are "parlgov_family" and every `left_right` equals ParlGov's), and `ches_id` and `vparty_id` (the lowest ID that Party Facts links in the folder named in `sources/review_sources.txt`, `partyfacts_external.csv`, dataset keys "ches" and "vparty"; further IDs go to `notes` as "also ches_id: a, b"). A rerun of the freeze compares with the current `inst/extdata/party_colors.csv`: when that file already holds the colors, `color_changes.md` reads "0 changed", so keep a copy of the earlier `color_changes.md` before a rerun.
- `elections_example.csv` also has `vote_share_prev`, ParlGov's vote share (percent) at the previous election; NA for a party ParlGov does not list, and for the Independent, Speaker and Others rows.
