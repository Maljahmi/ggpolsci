# A small example of election results

Votes, vote share and seats for the United Kingdom general election of
2024-07-04 and the German federal election of 2025-02-23, with the seats
(and, for Germany, the votes) of the election before. It is meant for
examples and tests, not for research.

## Usage

``` r
elections_example
```

## Format

A data frame with 17 columns and one row per party and election (36
rows: 19 for the United Kingdom, 17 for Germany):

- country:

  Character. Three-letter ISO country code.

- election_date:

  Date. The day of the election.

- party:

  Character. The party abbreviation, as in `party_table$name_short`.

- partyfacts_id:

  Integer. The Party Facts ID, or missing.

- votes:

  Integer. Votes won.

- vote_share:

  Numeric. Percent of valid votes.

- seats:

  Integer. Seats won.

- valid_votes:

  Integer. The valid votes of the whole election (the same in every row
  of an election): 28,809,340 and 49,649,512.

- seats_prev:

  Integer. Seats won at the election before, or missing (see above).

- votes_prev:

  Integer. Votes won at the election before, or missing (see above). The
  "Others" row of Germany has the 2021 votes of all parties that are not
  listed. The German figures are the prior-period counts in the Federal
  Returning Officer's 2025 results file, which include the February 2024
  repeat election in Berlin; they can differ slightly from the certified
  2021 totals (SPD 11.90 million, not 11.96 million).

- vote_share_prev:

  Numeric. Percent of the votes at the election before, from ParlGov, or
  missing (see above).

- basis_prev:

  Character. What the previous figures are: "actual" for Germany, and
  "actual (2019 boundaries)" for the United Kingdom, where the 2019
  seats were won on the old constituency boundaries, not on the
  boundaries of 2024.

- lumped:

  Logical. `TRUE` for the "Others" row, which adds up parties and is not
  a party.

- source_url:

  Character. The source link or links. Several links are separated by ";
  ", each optionally followed by a label in parentheses.

- license:

  Character. The license of the source (see below).

- checked_on:

  Date. The day the row was checked.

- checked_by:

  Character. Initials of the person who checked the row, or "build" for
  a row that the build script added from the sources and that nobody has
  checked by hand yet.

## Source

UK: the House of Commons Library's election results
(<https://electionresults.parliament.uk/>). Germany: the Federal
Returning Officer (Bundeswahlleiterin,
<https://www.bundeswahlleiterin.de/>). Previous seats: the ParlGov 2024
Release (Döring and Manow 2024,
[doi:10.7910/DVN/2VZ5ZC](https://doi.org/10.7910/DVN/2VZ5ZC) ).

## Details

One row per party and election. A party has a row if it won at least
0.1% of the valid votes (it may have won no seat) or if it won a seat;
the United Kingdom also has rows for the Speaker (0.09% of the votes)
and for Independent candidates taken together. Every other party is in
one row per election called "Others", with `lumped = TRUE`: its votes
are the valid votes minus the listed parties' votes, so within an
election the votes add up to `valid_votes` and the seats to the size of
the parliament (650 and 630). Do not treat the "Others" row as a party:
filter it out with `lumped` (a seat chart, for instance, needs
`seats > 0` and `!lumped`). German votes are second votes (party lists).
Shares are computed from the votes and rounded to one decimal, so the
shares of an election may not add up to 100 (Germany adds to 100.2, the
United Kingdom to 99.9).

The "Independent", "Speaker" and "Others" rows have no Party Facts ID.
Nor do the parties that are not in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
(TUV, WPB, SGP, SDP in the United Kingdom and BSW, FW, Tier, Volt,
PARTEI, dieBasis, BD and ODP in Germany; ODP is the
Oekologisch-Demokratische Partei).

The United Kingdom's "GP" row is the Green Party of England and Wales
(GPEW) only, the party that won the four Green seats. The Scottish
Greens ("SGP") and the Green Party Northern Ireland (in "Others") are
separate parties and are not part of it.

The previous election is the 2019 general election for the United
Kingdom and the 2021 federal election for Germany. `seats_prev` and
`vote_share_prev` come from the ParlGov 2024 Release. For the United
Kingdom, ParlGov counts the Speaker with Labour, lists only the parties
it knows, and has vote shares but no vote counts, so `votes_prev` is
missing for every UK row, and `seats_prev` is missing for the
Independent, Others, UUP, TUV, WPB, SGP and SDP rows. For the Speaker
(1) and Labour (202), the figures are the 2019 results, with the Speaker
as his own row as in 2024, not ParlGov's 203 for Labour. For Germany,
`votes_prev` is the 2021 second votes from the Federal Returning
Officer's file and `seats_prev` agrees with the 2025 results page (seats
minus the change since 2021); a party that did not stand in 2021 (BSW,
BD) has both missing.

`source_url` can hold several links. Several links are separated by ";
", each optionally followed by a label in parentheses, for example
"(votes)" and "(seats)".

`vote_share_prev` is ParlGov's vote share (percent, two decimals as
ParlGov gives it) at the election before, for the parties ParlGov lists.
It is missing for a party that did not stand and for a party ParlGov
does not list (for example Volt and ODP in Germany, UUP, TUV and SGP in
the United Kingdom), and for the Independent, Speaker and Others rows.
It is the only previous-vote figure for the United Kingdom, where
`votes_prev` stays missing because ParlGov has no vote counts.

## License

This dataset is not CC0. Each row keeps the license of its source, given
in the `license` column: the Open Parliament Licence v3.0 for the United
Kingdom and the Data licence Germany - attribution - version 2.0
(dl-de/by-2-0) for Germany; `seats_prev` and `vote_share_prev` come from
ParlGov, which is CC0 1.0. Credit the sources when you reuse the data:

- United Kingdom rows: Contains Parliamentary information licensed under
  the Open Parliament Licence v3.0
  (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).

- German rows: (c) Die Bundeswahlleiterin, Wiesbaden 2025; Data licence
  Germany - attribution - version 2.0 (dl-de/by-2-0,
  <https://www.govdata.de/dl-de/by-2-0>); the dataset links are in
  `source_url`.

- Changes: parties with at least 0.1% of the valid votes (and every
  party that won a seat) are kept, the rest is one "Others" row, and
  vote shares were computed from the votes and rounded. The previous
  seats come from ParlGov (CC0 1.0).

## Examples

``` r
subset(elections_example, country == "GBR")[, c("party", "vote_share", "seats")]
#>          party vote_share seats
#> 1          Lab       33.7   411
#> 2          Con       23.7   121
#> 3           LD       12.2    72
#> 4          SNP        2.5     9
#> 5           SF        0.7     7
#> 6  Independent        2.0     6
#> 7       Reform       14.3     5
#> 8          DUP        0.6     5
#> 9           GP        6.4     4
#> 10       Plaid        0.7     4
#> 11        SDLP        0.3     2
#> 12         All        0.4     1
#> 13         UUP        0.3     1
#> 14         TUV        0.2     1
#> 15     Speaker        0.1     1
#> 16         WPB        0.7     0
#> 17         SGP        0.3     0
#> 18         SDP        0.1     0
#> 19      Others        0.7     0
```
