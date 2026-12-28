# Package index

## Party colors

Look up parties and their colors.

- [`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
  : Look up parties in the party table
- [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
  [`party_colours()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
  : Party colors as a named vector of hex codes
- [`add_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/add_party_colors.md)
  [`add_party_colours()`](https://maljahmi.github.io/ggpolsci/reference/add_party_colors.md)
  : Add a party color column to a data frame
- [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
  : Factor of parties ordered from left to right
- [`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md)
  : Group small parties into "Other"
- [`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md)
  : Check how party names or IDs match the party table
- [`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
  : Party labels for ggplot2 scales

## Scales

Color scales for ggplot2.

- [`scale_color_family()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
  [`scale_colour_family()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
  [`scale_fill_family()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
  [`scale_color_epgroup()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
  [`scale_colour_epgroup()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
  [`scale_fill_epgroup()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
  : Color scales for party families and European Parliament groups
- [`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  [`scale_colour_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  [`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  : Party color scales for ggplot2
- [`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md)
  : Party colors shaded by winning margin, for margin maps
- [`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
  : Winner and winning margin as one value, for margin maps

## Seat charts

- [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  [`stat_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
  : Seat charts: one mark per seat on a half circle or a grid
- [`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md)
  : Coalition brackets around a seat chart
- [`geom_seat_blocks()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_blocks.md)
  : Region blocks: seats by region and party, area equal to seats
- [`geom_seat_vote()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_vote.md)
  : Votes to seats: each party's share of the votes against its share of
  the seats
- [`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
  : Seat bars: one stacked bar of seats per parliament or coalition
- [`seat_safety()`](https://maljahmi.github.io/ggpolsci/reference/seat_safety.md)
  : Draw every seat by how safe it is
- [`parliament_layout()`](https://maljahmi.github.io/ggpolsci/reference/parliament_layout.md)
  : Seat positions for a half-circle or grid seat chart

## Coalitions

Coalitions that could form a majority, ready for seat bars.

- [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  [`print(`*`<ggpolsci_coalitions>`*`)`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
  : Coalitions that could form a majority
- [`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md)
  : Voting power of each party: Banzhaf and Shapley-Shubik indices
- [`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)
  : The median party: the party that holds the middle seat
- [`autoplot(`*`<ggpolsci_coalitions>`*`)`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_coalitions.md)
  : Plot the result of coalition_options()

## Seat flow

Which seats moved between parties from one election to the next.

- [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
  : Which seats changed hands between two elections
- [`autoplot(`*`<ggpolsci_seat_flow>`*`)`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_seat_flow.md)
  : Plot the result of seat_flow()
- [`seat_flow_widget()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow_widget.md)
  : Interactive seat flow for HTML reports

## Party history

How each party did over many elections: party lifelines.

- [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
  : How each party did over many elections
- [`autoplot(`*`<ggpolsci_history>`*`)`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_history.md)
  : Plot the result of party_history()
- [`vote_spectrum()`](https://maljahmi.github.io/ggpolsci/reference/vote_spectrum.md)
  : Draw where the votes sit from left to right

## Party system

How many parties there are, election by election.

- [`party_system()`](https://maljahmi.github.io/ggpolsci/reference/party_system.md)
  : The size of the party system over time
- [`autoplot(`*`<ggpolsci_party_system>`*`)`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_party_system.md)
  : Plot the result of party_system()

## Cabinets

Who governed: cabinets and their parties over time.

- [`cabinet_timeline()`](https://maljahmi.github.io/ggpolsci/reference/cabinet_timeline.md)
  : The cabinets of one country over time
- [`autoplot(`*`<ggpolsci_cabinets>`*`)`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_cabinets.md)
  : Plot the result of cabinet_timeline()

## Elections

Party-system indices, change between elections and counterfactual seat
allocation.

- [`election_indices()`](https://maljahmi.github.io/ggpolsci/reference/election_indices.md)
  : Party-system indices from votes and seats
- [`party_change()`](https://maljahmi.github.io/ggpolsci/reference/party_change.md)
  : Change in seats, vote share and rank between two elections
- [`volatility()`](https://maljahmi.github.io/ggpolsci/reference/volatility.md)
  : Volatility of a party system
- [`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md) :
  Swing between two parties
- [`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
  : Seats after a swing in the votes, district by district
- [`swing_bands()`](https://maljahmi.github.io/ggpolsci/reference/swing_bands.md)
  : The bands of a swingometer: who has a majority, who is largest
- [`largest_party()`](https://maljahmi.github.io/ggpolsci/reference/largest_party.md)
  : The largest party of each election
- [`allocate_seats()`](https://maljahmi.github.io/ggpolsci/reference/allocate_seats.md)
  : Allocate seats from votes in one national district
- [`vote_use()`](https://maljahmi.github.io/ggpolsci/reference/vote_use.md)
  : Where every vote went: needed, surplus and lost votes by party
- [`threshold_gaps()`](https://maljahmi.github.io/ggpolsci/reference/threshold_gaps.md)
  : How far each party is from the thresholds of the US House and Senate
- [`closest_flip()`](https://maljahmi.github.io/ggpolsci/reference/closest_flip.md)
  : The closest path to flipping the Electoral College

## Figures

Theme, saving, readability checks and citation text.

- [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  : A plain figure theme for political science
- [`theme_seats()`](https://maljahmi.github.io/ggpolsci/reference/theme_seats.md)
  : A theme for seat charts
- [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  : Save a figure at journal size
- [`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
  [`check_colourblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
  : Preview a plot as color-blind readers may see it
- [`cite_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
  [`cite_party_colours()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
  : Cite the party colors in a plot

## Data

- [`party_table`](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
  : Party colors, checked one party at a time
- [`party_family_colors`](https://maljahmi.github.io/ggpolsci/reference/party_family_colors.md)
  : Colors for the ten ParlGov party families
- [`ep_group_colors`](https://maljahmi.github.io/ggpolsci/reference/ep_group_colors.md)
  : Colors for the groups of the European Parliament
- [`journal_specs`](https://maljahmi.github.io/ggpolsci/reference/journal_specs.md)
  : Figure rules of political science journals
- [`elections_example`](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
  : A small example of election results
- [`districts_example`](https://maljahmi.github.io/ggpolsci/reference/districts_example.md)
  : Winners and winning margins of the 650 UK seats, 2024
- [`districts_votes`](https://maljahmi.github.io/ggpolsci/reference/districts_votes.md)
  : Votes of every candidate in the 650 UK seats, 2024
- [`parlgov_elections`](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md)
  : Parliamentary elections in ParlGov, with Party Facts IDs
- [`parlgov_cabinets`](https://maljahmi.github.io/ggpolsci/reference/parlgov_cabinets.md)
  : Cabinets of 37 parliamentary democracies, from ParlGov
- [`chamber_thresholds`](https://maljahmi.github.io/ggpolsci/reference/chamber_thresholds.md)
  : Vote thresholds of the US House and Senate, with their sources
- [`us_president_2024`](https://maljahmi.github.io/ggpolsci/reference/us_president_2024.md)
  : The 2024 US presidential election by state
- [`us_house_2024`](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md)
  : The 2024 US House election by district
- [`us_house_2022`](https://maljahmi.github.io/ggpolsci/reference/us_house_2022.md)
  : The 2022 US House election by district
- [`constituency_winners`](https://maljahmi.github.io/ggpolsci/reference/constituency_winners.md)
  : Winner and runner-up of each seat: UK 2019 (notional) and Canada
  2019 and 2021
