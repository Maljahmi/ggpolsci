# ggpolsci 0.0.0.9000

* A checked table of colors for 801 parties in 51 countries, keyed by Party
  Facts IDs, with party families (coded by hand for the 14 countries outside
  ParlGov; rows without a ParlGov ID have "no family").
* Brazil, Indonesia, South Africa, Taiwan, Uruguay, Ghana, India and the
  Philippines are in (141 parties). Besides Party Facts' core parties with at
  least 1% of the vote, they include every Party Facts party that won a seat
  in the latest lower-house election. Seat winners with no Party Facts entry
  are listed in `inst/extdata/not_covered.csv`.
* Common names now find their party, for example "Republican", "GOP",
  "Likud", "Forza Italia", "UMP" and "Tories". When a name is not found, the
  message suggests close names.
* Some common names now match parties in several countries, so a lookup
  without `country` can stop where it found one party before (for example
  "Conservative" matches CAN and GBR). Pass `country`.
* The readability and "not found" messages are shown once per session. Turn the
  check off everywhere with `options(ggpolsci.check = FALSE)`.
* `check_colorblind()` shows a grayscale panel, and `save_figure()` names
  parties that turn into the same gray for journals that ask for grayscale
  figures (APSR, PSRM).
* `geom_parliament(majority = )` draws a real majority line with a label, and
  takes a seat count or a share (such as 2/3). Seat dots have a thin white
  outline.
* `cite_party_colors()` also names Party Facts and ParlGov. `citation("ggpolsci")`
  gives the package and its data sources.
* `save_figure("fig.pdf")` without a plot, a swapped `save_figure(file, plot)`
  and a missing `file` give clear errors.
* Families and left-right scores now come from the citable ParlGov 2024
  Release (Döring and Manow, doi:10.7910/DVN/2VZ5ZC). 47 Right-wing scores
  change from 8.8 to 8.7; no family changes. The citation no longer names a
  third author.
* `inst/extdata/not_covered.csv` lists the parties that are not in the table
  and why, including seat winners that have no Party Facts entry.
  `inst/extdata/family_evidence.csv` gives the evidence for the hand-coded
  families. `LICENSE.note` gives each dataset's license.
* Year fixes: `year_last` is empty for five parties that still exist (among
  them the Social Democratic Party of Japan and the Civic Coalition in
  Poland) and for ParlGov's "other centre" group in France. HDZ and IDS in
  Croatia start in 1989 and 1990.
* Colombia's MIRA is coded Conservative, by the first-listed-ideology rule.
* `add_party_colors()` reads `country` per row only when it names a column of
  `data`. `save_figure()` checks every plot of a patchwork figure for
  grayscale, together, and adds TIFF compression only to devices that take it.
  `geom_parliament()` refuses `coord_flip()` and keeps 1 or 2 seats inside
  the half circle. `party_lookup(NULL)` keeps the `input` column. The
  `ggpolsci.min_*` options must be one positive number.
