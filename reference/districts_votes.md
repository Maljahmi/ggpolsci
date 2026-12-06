# Votes of every candidate in the 650 UK seats, 2024

The votes of every candidate in each of the 650 constituencies at the
United Kingdom general election of 2024-07-04, one row per candidate
(4,515 rows). It is meant for examples and tests, for instance a
vote-share map of one party or a count of the parties that stood in a
seat, not for research.
[districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md)
has only the winner and the runner-up of each seat.

## Usage

``` r
districts_votes
```

## Format

A data frame with 4,515 rows and 7 columns:

- ons_code:

  Character. The ONS code of the constituency, such as "E14001063", as
  in
  [districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md).

- constituency:

  Character. The name of the constituency.

- region:

  Character. The English region for seats in England, and the nation for
  the other seats.

- nation:

  Character. England, Scotland, Wales or Northern Ireland.

- party:

  Character. The party code or name (see above).

- votes:

  Integer. Votes won by the candidate.

- share:

  Numeric. Percent of the valid votes of the constituency, rounded to
  one decimal.

## Source

The House of Commons Library's election results
(<https://electionresults.parliament.uk/general-elections/6/candidacies.csv>,
read 2026-11-05).

## Details

`party` uses the codes of
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
for the 16 parties that have a row there (for example "Lab", "GP" for
the Green Party of England and Wales, "SGP" for the Scottish Greens,
"Reform" for Reform UK, "WPB"), plus "Independent" and "Speaker". Every
other party keeps the full name that the source gives it (for example
"Green Party Northern Ireland" or "Alba Party"); this differs from
[districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md),
where a runner-up party that has no row in
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
has the source's abbreviation, and where every Green party is "GP".
Labour and Co-operative candidates are "Lab", by their main party, as in
the source. Rows are sorted by constituency name and then by place, so
the first row of a constituency is its winner. The winners of the 650
seats equal `districts_example$winner`, and the votes add up to the
28,809,340 valid votes of the election; the build script checks both.

## License

This dataset is not CC0. It keeps the license of its source, the Open
Parliament Licence v3.0. Credit the source when you reuse the data:

- Contains Parliamentary information licensed under the Open Parliament
  Licence v3.0
  (<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).

- Changes: party names were replaced by the codes of
  [elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
  for 16 parties, and the shares were computed from the votes and
  rounded.

## See also

[districts_example](https://maljahmi.github.io/ggpolsci/reference/districts_example.md)
for winners and margins,
[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
for the party totals.

## Examples

``` r
# The candidates of one seat
subset(districts_votes, constituency == "Hendon")[, c("party", "votes", "share")]
#>          party votes share
#> 1944       Lab 15855  38.4
#> 1945       Con 15840  38.4
#> 1946    Reform  3038   7.4
#> 1947        GP  2667   6.5
#> 1948        LD  1966   4.8
#> 1949       WPB  1518   3.7
#> 1950 Rejoin EU   233   0.6
#> 1951       SDP   139   0.3

# Seats won by Labour with under 40% of the vote
first <- districts_votes[!duplicated(districts_votes$ons_code), ]
sum(first$party == "Lab" & first$share < 40)
#> [1] 123
```
