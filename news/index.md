# Changelog

## ggpolsci 1.5.0

- New
  [`seat_safety()`](https://maljahmi.github.io/ggpolsci/reference/seat_safety.md):
  every seat is one dot, placed by its winning margin in the row of the
  party that won it, so close and safe seats are seen at once.
- New
  [`vote_spectrum()`](https://maljahmi.github.io/ggpolsci/reference/vote_spectrum.md):
  the votes of the latest election in one or more countries, stacked by
  the left-right position of the parties. Votes for parties with no
  score are shown apart; a column `left_right` in your data places them.
- Seat charts that read in black and white.
  `geom_parliament(labels = TRUE)` writes each party’s name and seats
  beside its seats (`"inside"` puts them inside the half circle, which
  leaves room for coalition brackets), and `shapes = TRUE` gives each
  party a mark of its own (five shapes, then the same five hollow; with
  `status`, hollow marks are the parties out of the cabinet).
  `geom_seatbar(labels = TRUE)` writes the names in the bars. Names are
  measured when the chart is drawn, so they never overlap and are left
  out where they have no room.
- The coalition bars (`type = "bars"`) name each party in its segment,
  the cabinet chart names every party that has room and not only the
  prime minister’s, and
  [`geom_seat_blocks()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_blocks.md)
  labels smaller blocks (`min_label` is now 0.01) and writes names
  upward in narrow ones.
- The majority line on seat bars and coalition bars no longer has a
  white gap beside it, which made one party look like two. The pale
  wedges of a ghost ring and the faded seats of parties out of the
  cabinet have an outline, pale parties get a darker arrow in
  [`geom_seat_vote()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_vote.md),
  and the numbers in the seat-flow table are white on dark cells.
- `parlgov_cabinets` has the real end of six cabinets that came before
  years ParlGov leaves out: Dollfuss (1934), Hitler (1945), Stauning V
  (1940), Cajander III (1939), Mintoff I (1958) and De Geer II (1940).
  They ended on the day the next cabinet in ParlGov took office, up to
  11 years too late. The cabinet chart leaves such a time blank.
- The cabinet chart has a legend for long periods too. Before, it was
  left out with more than 14 parties, which left most parties without a
  name.
- Party names at the line ends of the party history chart, and the
  captions of the charts, are no longer cut off in small figures.

## ggpolsci 1.4.0

- The seat-flow chart is easier to read. The parties are put in the
  order in which the ribbons cross least. Each ribbon has a label on it
  (“Con to Lab 182” in bold for a change, “Lab kept 193” for held
  seats), every block is labeled, and changes of fewer than 1.5% of the
  seats are faint and unlabeled, so the large moves stand out. New
  arguments of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html):
  `periods = c("2019", "2024")` names the two elections,
  `view = "changed"` draws only the seats that changed hands (the party
  that lost each seat on the left, the party that won it on the right),
  and `lump = 10` draws parties with fewer than 10 seats in both
  elections as “Other”. The ribbon labels now read “Rep to Dem 11 (7
  redrawn)” instead of “11 Rep to Dem, 7 redrawn”.
- New
  [`seat_flow_widget()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow_widget.md):
  the seat flow as an interactive chart for R Markdown, Quarto and the
  RStudio viewer. Hover a party for the seats it kept, won and lost;
  hover a ribbon for its exact count; buttons switch between all seats
  and the seats that changed hands. It needs the htmlwidgets package
  (suggested, not required).
- The majority mark of
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  no longer runs over the seats. By default (`majority_style = "ticks"`)
  it is two short ticks at the gap after the seat that reaches the
  majority, one outside the outer row and one inside the inner row, with
  the label under the inner tick. `majority_style = "line"` draws a
  dashed line that steps through the gaps between seats.
- New
  [`theme_seats()`](https://maljahmi.github.io/ggpolsci/reference/theme_seats.md):
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  with no axes and no grid and the legend at the bottom, for seat
  charts.
- [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md),
  [`party_system()`](https://maljahmi.github.io/ggpolsci/reference/party_system.md)
  and
  [`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md)
  take the country as the first argument: `party_history("GBR")`. The
  long form with `country =` still works.
- [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  writes LZW-compressed TIFFs on macOS too: with ragg installed the TIFF
  is written by ragg, and a `device = grDevices::tiff` is treated the
  same way.
- [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  no longer stops when Cairo does not work (for example on macOS without
  XQuartz): PDF and EPS files then use ggplot2’s default device, with a
  message. Whether Cairo works is checked once by writing a small test
  file.
- [`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  and
  [`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  give “Independent”, “Ind”, “Speaker”, “Other” and “Others” a neutral
  gray with no “not found” message, as in the seat-flow chart.
- The readability message lists at most two pairs of colors, then “and N
  more; run check_colorblind() for the list”.
- The cabinet chart’s y-axis has a title, “Share of the cabinet’s
  seats”.
- Lithuania 2024 is removed from the newer elections of
  `parlgov_elections`, because its source asks for permission to
  reproduce its results. There are now 37 newer elections in 31
  countries.
- British spellings work too:
  [`party_colours()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
  [`add_party_colours()`](https://maljahmi.github.io/ggpolsci/reference/add_party_colors.md),
  [`cite_party_colours()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md),
  [`check_colourblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md),
  `party_lump(same_colour =)`, and `"greyscale"` wherever the color
  checks take `"grayscale"`.
- `parlgov_elections` now runs to 2026. 37 elections after ParlGov’s
  last one were entered from official results for 31 of its 37 countries
  (the other six, Estonia, Finland, Greece, Italy, Lithuania and Turkey,
  had none to add), so all 37 countries now run to their latest
  election, 2022 to 2026, and the party lifelines and every other
  function that uses the data reach it. A new `source` column says
  whether a row is from “ParlGov 2024 Release” or from which official
  body, and `inst/extdata/election_sources.csv` lists each source with
  its link, license (or “no licence stated; facts only”) and
  attribution. Joint lists follow ParlGov’s coding (under the leading
  party), and a merger starts a new line, so join it to the old one with
  `blocs =`; the help page of `parlgov_elections` lists the coding notes
  and the figures that could not be checked. The Romanian “etnice” rows
  (the minority seats) are now `lumped`.
  [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
  reads the source of its chart from the `source` column (“Source:
  ParlGov; 2023-2026 from official results.”) and warns, with class
  `ggpolsci_warning_history_sources`, when a party has two rows at one
  date from different sources. If you bound `elections_example` GBR 2024
  onto `parlgov_elections` for
  [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md),
  stop: that election is in the data now and would be counted twice.
- In
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  of
  [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md),
  “Independent”, “Ind” and “Speaker” get a fixed neutral gray with no
  “not found” message, like “New seat”, “Abolished” and “Other”.
- In the party lifelines, an end label that had to move away from the
  last point of its line has a thin leader line from the point to the
  label.
- [`party_system()`](https://maljahmi.github.io/ggpolsci/reference/party_system.md)
  and its
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  show the effective number of parties of votes and of seats at each
  election of a country (Laakso and Taagepera 1979), from
  [`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md).
  Lumped rows are left out, so it is a slight undercount, and `blocs =`
  joins parties such as the CDU and CSU. Rows are matched to parties as
  in
  [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
  (Party Facts ID, then ParlGov ID, then name); a party with seats and
  no votes counts as 0 votes, and the other way round, so `NA` appears
  only when an election has no vote shares (or no seats) at all.
- `parlgov_cabinets` is a new dataset: the cabinet parties of ParlGov’s
  2024 Release for the 37 countries of `parlgov_elections`, with Party
  Facts IDs.
  [`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md)
  and its
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  draw who governed, split by seats with the prime minister’s party
  first. The data ends in mid-2024.
- New data `constituency_winners`: the winner of every seat in the UK
  2019 general election (notional results on the 2024 boundaries) and in
  Canada’s 2019 and 2021 elections, for
  [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
  outside the US. The seat-flow article has a new section, “Outside the
  US”.
- A new article, “Poll trend”, shows how to draw a poll tracker with
  [`geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html),
  [`geom_smooth()`](https://ggplot2.tidyverse.org/reference/geom_smooth.html)
  and
  [`scale_colour_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).
- The color table adds 15 countries (Argentina, Peru, Bolivia, Ecuador,
  Kenya, Senegal, Zambia, Nigeria, Malaysia, Thailand, Sri Lanka,
  Pakistan, Armenia, Bosnia and Herzegovina and Kosovo) and now has
  1,360 parties in 79 countries. In some new countries the largest
  recent parties have no Party Facts entry yet, so they plot gray; the
  help page lists them.

## ggpolsci 1.3.0

- [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
  and its
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  show which seats moved between parties from one election to the next,
  as a flow chart or a matrix. It shows seats, not voters, keeps new and
  abolished seats (in a neutral shade, not as changes of hands), counts
  the changes on the ribbons, and outlines the seats that changed hands
  in redrawn districts.
- [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
  and its
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  draw party lifelines: each party’s vote share (or seat share) across
  the elections of one country. Rows are summed by Party Facts ID (so
  the British Conservatives of 1950 to 1966 are one line), lines break
  where a party has no figure or the country had no election for more
  than `max_gap` years, `blocs =` joins parties such as the CDU and CSU,
  and the lines are named at their ends (a legend when the names cannot
  fit, and kept clear of the other lines). Lumped rows (“none”, “etc”)
  are not parties and are dropped before the top parties are chosen; the
  chart’s source says which years are not from ParlGov.
- New data `us_house_2022` (the 2022 US House result, same 435 districts
  as `us_house_2024`), and a `redrawn` column in both US House datasets.

## ggpolsci 1.2.0

This release includes the 1.1.0 work (seat bars, grid seat charts,
coalition options, margin maps, party-system indices, party change, seat
allocation, power indices, the `extra =` and `role =` arguments,
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md),
[`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md)
and `districts_example`), which was never released on its own.
Everything below is new since 1.0.0.

### New charts

- [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  and
  [`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
  take `aes(status = )`: `TRUE` or `"cabinet"` keeps the party color,
  `"support"` mixes it 0.35 of the way toward the theme’s paper and
  `FALSE` or `"opposition"` 0.65. Legend keys are not faded, and the
  readability check does not look at faded colors.
- `geom_parliament(type = "benches")` draws Westminster benches from
  `aes(side = )` (“government”, “opposition”, “cross” or “speaker”): the
  government on the Speaker’s right (`flip = TRUE` for the other side),
  two benches of equal length, and the label “Government N, majority of
  M”.
- `geom_seatbar(layout = "tug")` pulls the government from the left and
  the opposition from the right, with majority ticks from both ends and
  the label “Majority +n” or “n short”.
- `geom_parliament(ghost = "ring")` draws the previous election from
  `aes(seats_prev = )` as a ring of wedges outside the half circle, each
  the party’s share of the previous total (so a chamber that changed
  size, 736 to 630 seats, is still compared fairly), in the seat order
  and mixed 0.65 toward the paper. A party with seats before and none
  now keeps its wedge. `ghost = "ticks"` marks only the boundaries, for
  small print.
- [`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md)
  draws coalitions from
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  as ink brackets outside a seat chart, stacked outward (at most
  `max_brackets`, 3 by default), labeled “328 of 630, +12 over”. The
  brackets are laid out from `parliament` with the same `rows` (a
  mismatch is an error of class `ggpolsci_error_layout_mismatch`), and
  coalitions not seated together are split into runs joined by a dotted
  arc (or an error of class `ggpolsci_error_bracket_split`).
- [`geom_seat_vote()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_vote.md)
  draws the gap between votes and seats as arrows, a scatter plot or
  ribbons between two bars, with optional index text (`indices =`, from
  [`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)).
- [`geom_seat_blocks()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_blocks.md)
  draws one column (or row) per region with each party’s area equal to
  its seats.
- [`stat_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  is the stat of
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md),
  for drawing the seats as points or other geoms.
- The seat charts animate with
  [`gganimate::transition_states()`](https://gganimate.com/reference/transition_states.html)
  (gganimate is suggested, not imported): each state is laid out on its
  own, each party keeps its key, and the majority numbers are rounded
  when the label is drawn, so in-between frames show whole seats.
- `geom_parliament(type = "grid")` and
  `parliament_layout(type = "grid")` seat a small body in a grid of
  squares instead of a half circle, with a stepped majority line.
- [`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
  draws seats as one stacked bar per parliament or coalition, with an
  optional majority tick, and with `share = TRUE` compares chambers of
  different sizes.
- [`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
  and
  [`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md)
  shade each district winner’s party color by margin bin, for margin
  maps: the closer the race, the lighter the shade.
- [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  and
  [`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
  take `majority_label =` (a text with `{need}` and `{total}`, a
  function, or `FALSE`) and `non_voting =` (seats that do not vote, such
  as a Speaker). Their colors, labels and majority line follow the
  theme’s paper, ink and font.
- [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  takes `header_family`, `base_line_size`, `base_rect_size`, `ink`,
  `paper` and `accent`, so a chart can be drawn on any paper (a dark
  theme, a warm paper) without manual theme changes.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  of a
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  result draws a matrix of coalitions by party (filled dots for members,
  a seat bar with the majority line and “+n over”) or horizontal bars.
- [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  has a per-seat mode: map `aes(id = )` to a key that never changes and
  each row is one seat, whose `group` is the id, so a seat keeps its
  identity across panels and across the states of a gganimate animation
  (a living parliament). `aes(rank = )` orders the seats inside a party
  block, and `aes(marginal = )` (0 to 1, or `TRUE`/`FALSE`) draws close
  seats as rings, for a fragility chart that reads in grayscale. A
  repeated id, `seats` other than 1 and states with different seat
  totals are errors of class `ggpolsci_error_ids`; a bad `marginal` is
  `ggpolsci_error_marginal`.
- `seats_at_swing(by = "district")` returns the winner, runner-up and
  margin of every district at each swing, and whether the winner changed
  from swing 0; `id =` names the district column. Its counts equal those
  of `by = "party"`. `hold =` keeps chosen districts (a logical column,
  or district ids) at their result of swing 0, with no margin, for
  example the uncontested seats of `us_house_2024`, where a uniform
  swing would give a party votes it never had.
- A `ghost` ring with `aes(id = )` is an error of class
  `ggpolsci_error_ids` (use per-party rows for a ghost ring). A marginal
  ring in a party color too pale for the paper is edged in the ink.
- New articles: a chart gallery, party-colored tables, animation
  recipes, a swing curve, a tipping-point strip, a swingometer, party
  stripes and a living parliament (small multiples, animation, a
  fragility style, a median-seat recipe).

### New analysis tools

- [`threshold_gaps()`](https://maljahmi.github.io/ggpolsci/reference/threshold_gaps.md)
  gives each party’s distance, in seats, to each threshold of
  `chamber_thresholds`.
  [`closest_flip()`](https://maljahmi.github.io/ggpolsci/reference/closest_flip.md)
  finds, exactly, the states of the winner that would have to change
  hands at the fewest switched voters to give the loser 270 electoral
  votes (a covering knapsack, not a greedy sort). New articles:
  threshold ladder, closest path and median line. Electors that stay as
  cast (Maine and Nebraska districts) go in `fixed_ev =`.

- [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  lists the coalitions that reach a majority: minimal winning, minimal
  connected winning, or all winning coalitions. It takes blocs (such as
  the CDU/CSU) and excluded parties, caps the search at `max_coalitions`
  (error `ggpolsci_error_too_many_coalitions`), and its result has a
  class with a print method and plots with
  [`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md).

- [`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md)
  gives the Banzhaf or Shapley-Shubik power of each party in a weighted
  voting game of seats, computed exactly by dynamic programming over
  seat counts. It takes `blocs` and `exclude` (a restricted game).

- [`vote_use()`](https://maljahmi.github.io/ggpolsci/reference/vote_use.md)
  sorts each party’s votes into needed (the winner’s votes up to the
  runner-up’s plus 1), surplus (the winner’s votes above that) and lost
  (every vote for a candidate who did not win), checks that they add up
  to the party’s votes, and stores the rule in the attribute `rule` for
  a caption. Two candidates level at the top are an error of class
  `ggpolsci_error_tie`.

- [`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)
  gives the party that holds the middle seat on the left-right line
  (both parties on an even split), and flags a family-level score.

- [`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)
  gives, for each election, the effective number of parties of votes and
  seats, the Golosov index, the Gallagher and Loosemore-Hanby indices,
  and the seat bonus and advantage ratio of the largest party. A lumped
  “Others” row is an error (class `ggpolsci_error_lumped_party`) unless
  `others = "bounds"` (Taagepera’s lower and upper bounds of the
  effective number of parties) or `others = "drop"`.

- [`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md)
  lines up two elections by Party Facts ID or exact party text and gives
  the change in seats, vote share and rank, flags new and gone parties
  (names are never matched fuzzily), and carries Pedersen volatility
  with Powell and Tucker’s Types A and B
  ([`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md)).
  `swing(data, party_a, party_b)` gives the Butler or Steed swing
  between two parties.

- [`allocate_seats()`](https://maljahmi.github.io/ggpolsci/reference/allocate_seats.md)
  shares out seats in one national district by D’Hondt, Sainte-Lague,
  modified Sainte-Lague, Hare or Droop, with a threshold and exempt
  parties. It is a mechanical counterfactual, not any country’s real
  procedure.

- [`largest_party()`](https://maljahmi.github.io/ggpolsci/reference/largest_party.md)
  finds the largest party of each election (and its runner-up and
  margin), flagging ties.

- [`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
  and
  [`swing_bands()`](https://maljahmi.github.io/ggpolsci/reference/swing_bands.md)
  give the seats of a party, and who would have a majority, at a margin,
  uniform or proportional swing, for swing curves and swingometers.

- [`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md)
  puts parties with fewer than `min` seats, and parties whose color is
  that of a larger party, into one “Other” level of a factor.

- [`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md)
  tells, for each value, whether it matches one party, several, none, or
  only through an alias of an older party, without stopping.

- [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
  the party scales and
  [`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md)
  take `extra =`, a named vector of colors for parties that are not in
  the table (errors `ggpolsci_error_extra_color`,
  `ggpolsci_error_extra_names` and `ggpolsci_error_extra_conflict`). The
  readability check covers them, and
  [`cite_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
  adds “N user-supplied colors”.

- [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
  and
  [`scale_colour_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  take `role = "line"` or `"text"` and `bg`: a color that is too pale
  against `bg` is darkened in OKLCH at the same hue until its contrast
  is 3 (lines) or 4.5 (text) to 1. Yellows turn olive.

- `label_party(style = "common")` shows the everyday name and falls back
  to the short name.

- [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
  the party scales with `order = "left_right"` and
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  give a message, once per session (class
  `ggpolsci_message_imputed_left_right`), when a family-level score
  takes part in the order.

### New data

- `chamber_thresholds` lists ten vote thresholds of the US House and
  Senate (majority, cloture, veto override, amendment, conviction,
  expulsion), each with its constitutional clause or Senate rule and an
  `as_of` date of 2026-12-04. `us_president_2024` has the 2024
  presidential result by state and DC (CC0, MIT Election Data and
  Science Lab) with the electoral votes; Maine and Nebraska district
  electors are fixed as cast. `us_house_2024` has the 2024 House result
  in each of the 435 districts (CC0, same source): votes, winner (220
  Republicans, 215 Democrats), margin and an `uncontested` flag. Blank,
  void, over- and under-votes and exhausted ranked choice ballots are
  left out of `other` and `total`; write-ins and scattering stay. It is
  the data for the Living House article.

- `party_table` has five new columns (26 in all): `left_right_source`
  (“parlgov_expert”, “parlgov_family” or missing) and
  `left_right_n_surveys` say whether a `left_right` score is an expert
  score (186 rows carry their family’s value); `ches_id` and `vparty_id`
  are the Chapel Hill Expert Survey and V-Party IDs from Party Facts’
  links (IDs only; a second link is noted in `notes`); `name_common`
  holds everyday names for 12 UK and 8 German parties. Colors are
  unchanged.

- `elections_example` has new columns `vote_share_prev` (ParlGov’s share
  at the previous election), `valid_votes`, `seats_prev`, `votes_prev`,
  `basis_prev` and `lumped`. It is rebuilt from the pinned sources by
  `data-raw/elections_example.R` and now has a row for every party with
  at least 0.1% of the valid votes (36 rows, was 22), including parties
  that won no seat, and one “Others” row per election with
  `lumped = TRUE`. The seats of an election still add up to 650 and 630.
  The previous seats are from ParlGov (CC0).

- `districts_example`: the winner, the runner-up and the winning margin
  of each of the 650 UK constituencies in 2024, from the House of
  Commons Library (Open Parliament Licence v3.0).

- `districts_votes` (new): the votes of every candidate in the 650 UK
  seats of 2024 (4,515 rows).

- `parlgov_elections` (new): the parliamentary elections of 37 countries
  from the ParlGov 2024 Release (last election 2023-06-25), with Party
  Facts IDs and ParlGov’s “others”, “one seat”, “no seat” and Croatia’s
  “ethnic” (minority seats) rows marked `lumped = TRUE` (447 rows; CC0).
  `partyfacts_shared` is `TRUE` where two ParlGov parties of one
  election share a Party Facts ID (28 rows; sum by `partyfacts_id`
  before joining).

### Breaking changes

- The `country =` rule of
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
  [`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md),
  [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
  [`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md),
  [`add_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/add_party_colors.md)
  and
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md):
  a single code applies to every value, a vector as long as the values
  gives one country per value, and a
  [`list()`](https://rdrr.io/r/base/list.html) is a set of countries for
  every value. Any other length is an error of class
  `ggpolsci_error_country_length`. A vector that used to mean “any of
  these countries” must now be written
  `country = list(c("GBR", "DEU"))`.
- The hint that asked for `show.legend = TRUE` on margin maps is gone,
  and so is its message class:
  [`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md)
  draws every key of its legend without it.
- Seats are drawn in the order of the data, not alphabetically, when the
  fill is not a factor.
- `elections_example` has more rows: code that used every row as a party
  must drop the “Others” row (`lumped`), and seat charts need
  `seats > 0`.
- A party color whose contrast with the paper is below 1.5 (such as the
  black of the CDU on a dark theme) is outlined in the ink, not the
  paper, in every seat chart and in
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  of coalitions. Snapshots of dark charts with a black party change.
- The majority label says “Majority” only for `majority = TRUE`. Any
  other threshold, such as `majority = 2/3`, is labeled “Threshold” (for
  example “Threshold: 434 of 650”, where 1.0.0 said “Majority: 434 of
  650”), on the half circle, the grid and the seat bar.
- `options(ggpolsci.min_contrast = )` above 21, the contrast of black on
  white, is an error. In 1.0.0 such a value marked every color as pale.
- A seat chart with `rows` greater than its seats, and a seat bar with
  an unknown `orientation`, are errors.

### Fixes

- In `elections_example`, Labour’s 2019 seats are 202 and the Speaker
  has his own row (ParlGov counts him with Labour).
- Readability and
  [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  messages are shown once per session for the same problem, and the note
  is shown only with the first message.
- The fill scales of the seat charts and the legend keys follow the
  theme’s paper and ink, so charts on dark or tinted paper are drawn
  with the right outlines, labels and majority line.
- The party-name lookup is cached for the session.
- The help pages say what
  [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  applies (size, resolution and file type) and what it does not (fonts
  and color advice), and name the sources of the minimal-range
  coalitions.

## ggpolsci 1.0.0

First release.

### Data

- `party_table`: a checked table of colors for 1083 parties in 64
  countries, keyed by Party Facts IDs. Every color has a source link and
  a check date. The countries are the 37 in ParlGov plus the USA,
  Mexico, Chile, Colombia, Costa Rica, South Korea, Brazil, Indonesia,
  South Africa, Taiwan, Uruguay, Ghana, India, the Philippines, Tunisia,
  Lebanon, Iraq, Morocco, Jordan, Egypt, Ukraine, Serbia, North
  Macedonia, Montenegro, Albania, Moldova and Georgia.
- Families and left-right scores come from the ParlGov 2024 Release
  (Döring and Manow, <doi:10.7910/DVN/2VZ5ZC>). Families for the 27
  countries outside ParlGov are coded by hand from stated rules; the
  evidence ships as `inst/extdata/family_evidence.csv`.
- `inst/extdata/not_covered.csv` lists 356 parties that are not in the
  table and why, among them seat winners that have no Party Facts entry.
  56 of them are electoral alliances or joint lists; alliances are
  planned for version 2.
- `party_family_colors`, `ep_group_colors`, `journal_specs` and
  `elections_example` round out the data. `LICENSE.note` gives each
  source’s license.

### Functions

- Colors:
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
  [`add_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/add_party_colors.md)
  and
  [`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
  find parties by name, abbreviation, common name (“GOP”, “Tories”) or
  Party Facts ID, and suggest close names when a party is not found.
- Scales:
  [`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md),
  [`scale_color_family()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
  and
  [`scale_color_epgroup()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md),
  with `fill` and British-spelling versions.
  [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
  orders parties left to right for stacking and seating.
- Seat charts:
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  and
  [`parliament_layout()`](https://maljahmi.github.io/ggpolsci/reference/parliament_layout.md),
  with an optional majority line.
- Figures:
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md),
  [`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
  and
  [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md),
  which uses journal sizes and warns about parties that turn into the
  same gray.
- Checks:
  [`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
  shows how a palette looks to color-blind readers and in grayscale.
- Citing:
  [`cite_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
  writes a sentence for a figure note, and `citation("ggpolsci")` gives
  the package and its data sources.
