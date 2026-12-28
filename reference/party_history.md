# How each party did over many elections

Prepares the data of the party lifelines chart (see
[`autoplot.ggpolsci_history()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_history.md)):
for one country, each party's vote share (or seat share) at every
election, with the rows put in order so that a line breaks where the
party has no figure. The result is tidy data that you can also plot
yourself.

## Usage

``` r
party_history(
  data = ggpolsci::parlgov_elections,
  country,
  from = NULL,
  to = NULL,
  top = 6,
  value = c("vote_share", "seat_share"),
  max_gap = 7,
  blocs = NULL
)
```

## Arguments

- data:

  A data frame with one row per party and election. It needs `country`,
  `election_date` (a `Date`), `partyfacts_id`, `party_name_short` and
  `vote_share`; `value = "seat_share"` also needs `seats` and
  `seats_total`. `party_id_parlgov` is used for parties with no Party
  Facts ID when it is there. The default is
  [parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md).
  An error names every missing column.

- country:

  One country, as an ISO 3166 alpha-3 code such as `"GBR"`. A single
  string given as `data` (with `country` missing) is the country.

- from, to:

  The first and the last election to include, as years (numbers) or
  `Date`s; both are inclusive. `NULL` (the default) leaves the window
  open at that end.

- top:

  The number of parties to keep, by their highest value in the window
  (default 6). If it is more than the number of parties, all are kept.

- value:

  `"vote_share"` (the default) or `"seat_share"`.

- max_gap:

  The longest time, in years, between two elections of the country that
  a line may cross (default 7).

- blocs:

  Optional named list of parties that run as one, with the party names
  as they are written in `party_name_short`, as in
  [`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md):
  `list("CDU/CSU" = c("CDU", "CSU"))`. A bloc is one line, with the bloc
  name as its name.

## Value

A data frame of class `ggpolsci_history` with one row for each party and
election, sorted by the party's highest value (largest first) and then
by date: `country`, `election_date`, `party` (the name), `partyfacts_id`
(`NA` for a bloc and for a party with no ID), `group` (the key of the
party: it is different for every line), `value` (percent; `NA` where the
line breaks) and `segment` (the stretch of the line). Attributes:
`country`, `value` (`"vote_share"` or `"seat_share"`), `source`
(`"ParlGov"` when an election of the window is from ParlGov, else
`NULL`), `added_years` (the years of the elections of the window that
are not from ParlGov; empty when all are), `added_source` (`"official"`
when all of those rows have a `source` that is one of the official
sources in
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md),
else `"other"`), `max_gap` and `blocs`.

## Details

The steps are these.

1.  The rows of `country` in the window `from` to `to` are kept. Rows
    that ParlGov marks as lumped (`lumped = TRUE`, when the column is
    there: "none", "no-seat", "one-seat", "etc") are dropped, because
    they stand for many small parties and not for one; without this they
    could rank among the top parties.

2.  A party is its Party Facts ID. A row with no Party Facts ID is a
    party by its `party_id_parlgov` (when the column is there), and
    otherwise by its short name, so parties with no ID never merge into
    one line. Rows that share a Party Facts ID are one party even when
    they are separate lists: Bulgaria's VMRO and BNO\|BN in 2021, and
    Germany's BWB and LBT from 1920 to 1932, each become one line, and
    their values are added.

3.  The rows are summed by election and party, and a value is `NA` only
    if every row of it is `NA`. ParlGov sometimes puts the votes and the
    seats of one party on two rows (the British Conservatives in 1950 to
    1966); summing puts them back on one line. The size of the chamber
    (`seats_total`) is the same for every row of an election, so it is
    taken once. The same happens to the British Conservatives' allies:
    from 1950 to 1966 ParlGov puts the joint vote of the Conservatives
    and the National Liberals (NLP) on one row ("CNL", which has the
    Conservatives' Party Facts ID) but splits the seats between "Con"
    and "NLP". The vote line of the Conservatives then includes the
    National Liberals and the seat line does not. To count them in both,
    join the three with `blocs = list(Con = c("Con", "CNL", "NLP"))`.

4.  The parties in `blocs` are joined into one party for each election,
    before the parties are ranked.

5.  The value is `vote_share` as it is (in percent), or
    `100 * seats / seats_total` for `value = "seat_share"`.

6.  The `top` parties with the highest peak value in the window are
    kept. The others are dropped, not lumped into "Other": a line for
    "all the rest" would mix different parties over time.

7.  Inside each kept party's own first-to-last stretch, every election
    of the country in the window at which the party has no figure gets a
    row with `value = NA`, so that the line breaks. The `segment` column
    counts the stretches of a line: it goes up after a row with no
    figure, and when the country had no election for more than `max_gap`
    years, so a line does not run across a dictatorship or a war.

## What a gap means

A gap is "no figure in ParlGov", not "did not stand". ParlGov may leave
a party's vote share out, may lump a small party into "no seat" or
"etc", and may know a party only from some of its elections. A gap can
also be a stretch with no election for more than `max_gap` years:
Germany from 1933 to 1949, Austria from 1930 to 1945 and the United
Kingdom from 1935 to 1945. For most countries the line then breaks
because of the war or the dictatorship, and not because of the party.

## Names and ParlGov coverage

The name of a party (the column `party`) is its short name in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
when the Party Facts ID is in the table, and otherwise its latest
ParlGov short name. ParlGov joins the names of a party that was renamed
with `|` (for example "PDS\|Li"); only the last part is used then.

ParlGov codes a joint list under its leading party, so the label shows
that party: the Hungarian opposition list of 2022 appears as "DK", the
Democratic Coalition, and not under the name of the list.

[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md)
has ParlGov's elections up to 2018 to 2023, depending on the country,
and for 31 countries the later elections up to 2026 from official
results (its `source` column says which). The source is read from that
column when `data` has it: it is "ParlGov" when at least one election of
the window is from ParlGov. The years of the other elections are kept in
the `added_years` attribute, and the chart says, for example, "Source:
ParlGov; 2023-2026 from official results." ("from other data" when a row
has no source, or one that is not in
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md)).
When no election of the window is from ParlGov there is no `source`
attribute, and the chart says "Source: official results." if the rows
name their source. A `data` with no `source` column is read as before:
an election counts as ParlGov's when its date is in
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md),
and the others are "from other data". To draw a newer election of your
own, add its rows to the data with the same columns, including `source`,
and give the result as `data`, as in the example below.

If a party has two rows at one date from different `source` values (for
example when the same election was bound onto
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md)
a second time), their values would be added, so `party_history()` warns
with the class `ggpolsci_warning_history_sources`.

## See also

[`autoplot.ggpolsci_history()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_history.md),
[parlgov_elections](https://maljahmi.github.io/ggpolsci/reference/parlgov_elections.md)

Other party history:
[`autoplot.ggpolsci_history()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_history.md),
[`vote_spectrum()`](https://maljahmi.github.io/ggpolsci/reference/vote_spectrum.md)

## Examples

``` r
party_history(country = "GBR", from = 1945)
#> Party history: GBR, 1945-2024, 6 parties, vote share
#>    country election_date  party partyfacts_id   group value segment
#> 1      GBR    1945-07-05    Con          1567 pf:1567 36.20       1
#> 2      GBR    1950-02-23    Con          1567 pf:1567 43.40       1
#> 3      GBR    1951-10-25    Con          1567 pf:1567 48.00       1
#> 4      GBR    1955-05-26    Con          1567 pf:1567 49.70       1
#> 5      GBR    1959-10-08    Con          1567 pf:1567 49.40       1
#> 6      GBR    1964-10-15    Con          1567 pf:1567 43.40       1
#> 7      GBR    1966-03-31    Con          1567 pf:1567 41.90       1
#> 8      GBR    1970-06-18    Con          1567 pf:1567 46.40       1
#> 9      GBR    1974-02-28    Con          1567 pf:1567 38.00       1
#> 10     GBR    1974-10-10    Con          1567 pf:1567 35.80       1
#> 11     GBR    1979-05-03    Con          1567 pf:1567 43.90       1
#> 12     GBR    1983-06-09    Con          1567 pf:1567 42.40       1
#> 13     GBR    1987-06-11    Con          1567 pf:1567 42.30       1
#> 14     GBR    1992-04-09    Con          1567 pf:1567 41.90       1
#> 15     GBR    1997-05-01    Con          1567 pf:1567 30.70       1
#> 16     GBR    2001-06-07    Con          1567 pf:1567 31.70       1
#> 17     GBR    2005-05-05    Con          1567 pf:1567 32.40       1
#> 18     GBR    2010-05-06    Con          1567 pf:1567 36.10       1
#> 19     GBR    2015-05-07    Con          1567 pf:1567 36.93       1
#> 20     GBR    2017-06-08    Con          1567 pf:1567 42.45       1
#> 21     GBR    2019-12-12    Con          1567 pf:1567 43.63       1
#> 22     GBR    2024-07-04    Con          1567 pf:1567 23.70       1
#> 23     GBR    1945-07-05    Lab          1516 pf:1516 48.00       1
#> 24     GBR    1950-02-23    Lab          1516 pf:1516 46.10       1
#> 25     GBR    1951-10-25    Lab          1516 pf:1516 48.80       1
#> 26     GBR    1955-05-26    Lab          1516 pf:1516 46.40       1
#> 27     GBR    1959-10-08    Lab          1516 pf:1516 43.80       1
#> 28     GBR    1964-10-15    Lab          1516 pf:1516 44.10       1
#> 29     GBR    1966-03-31    Lab          1516 pf:1516 48.00       1
#> 30     GBR    1970-06-18    Lab          1516 pf:1516 43.10       1
#> 31     GBR    1974-02-28    Lab          1516 pf:1516 37.20       1
#> 32     GBR    1974-10-10    Lab          1516 pf:1516 39.20       1
#> 33     GBR    1979-05-03    Lab          1516 pf:1516 36.90       1
#> 34     GBR    1983-06-09    Lab          1516 pf:1516 27.60       1
#> 35     GBR    1987-06-11    Lab          1516 pf:1516 30.80       1
#> 36     GBR    1992-04-09    Lab          1516 pf:1516 34.90       1
#> 37     GBR    1997-05-01    Lab          1516 pf:1516 43.20       1
#> 38     GBR    2001-06-07    Lab          1516 pf:1516 40.70       1
#> 39     GBR    2005-05-05    Lab          1516 pf:1516 35.20       1
#> 40     GBR    2010-05-06    Lab          1516 pf:1516 29.00       1
#> 41     GBR    2015-05-07    Lab          1516 pf:1516 30.46       1
#> 42     GBR    2017-06-08    Lab          1516 pf:1516 39.99       1
#> 43     GBR    2019-12-12    Lab          1516 pf:1516 32.16       1
#> 44     GBR    2024-07-04    Lab          1516 pf:1516 33.79       1
#> 45     GBR    1945-07-05     LD          1388 pf:1388  9.00       1
#> 46     GBR    1950-02-23     LD          1388 pf:1388  9.10       1
#> 47     GBR    1951-10-25     LD          1388 pf:1388  2.60       1
#> 48     GBR    1955-05-26     LD          1388 pf:1388  2.70       1
#> 49     GBR    1959-10-08     LD          1388 pf:1388  5.90       1
#> 50     GBR    1964-10-15     LD          1388 pf:1388 11.20       1
#> 51     GBR    1966-03-31     LD          1388 pf:1388  8.60       1
#> 52     GBR    1970-06-18     LD          1388 pf:1388  7.50       1
#> 53     GBR    1974-02-28     LD          1388 pf:1388 19.30       1
#> 54     GBR    1974-10-10     LD          1388 pf:1388 18.30       1
#> 55     GBR    1979-05-03     LD          1388 pf:1388 13.80       1
#> 56     GBR    1983-06-09     LD          1388 pf:1388 25.40       1
#> 57     GBR    1987-06-11     LD          1388 pf:1388 22.60       1
#> 58     GBR    1992-04-09     LD          1388 pf:1388 17.80       1
#> 59     GBR    1997-05-01     LD          1388 pf:1388 16.80       1
#> 60     GBR    2001-06-07     LD          1388 pf:1388 18.30       1
#> 61     GBR    2005-05-05     LD          1388 pf:1388 22.00       1
#> 62     GBR    2010-05-06     LD          1388 pf:1388 23.00       1
#> 63     GBR    2015-05-07     LD          1388 pf:1388  7.87       1
#> 64     GBR    2017-06-08     LD          1388 pf:1388  7.37       1
#> 65     GBR    2019-12-12     LD          1388 pf:1388 11.55       1
#> 66     GBR    2024-07-04     LD          1388 pf:1388 12.22       1
#> 67     GBR    2019-12-12 Reform          7364 pf:7364  2.01       1
#> 68     GBR    2024-07-04 Reform          7364 pf:7364 14.29       1
#> 69     GBR    2001-06-07   UKIP           601  pf:601  1.50       1
#> 70     GBR    2005-05-05   UKIP           601  pf:601  2.20       1
#> 71     GBR    2010-05-06   UKIP           601  pf:601  3.10       1
#> 72     GBR    2015-05-07   UKIP           601  pf:601 12.65       1
#> 73     GBR    2017-06-08   UKIP           601  pf:601  1.80       1
#> 74     GBR    1983-06-09     GP          1794 pf:1794  0.20       1
#> 75     GBR    1987-06-11     GP          1794 pf:1794  0.30       1
#> 76     GBR    1992-04-09     GP          1794 pf:1794  0.50       1
#> 77     GBR    1997-05-01     GP          1794 pf:1794    NA       1
#> 78     GBR    2001-06-07     GP          1794 pf:1794    NA       2
#> 79     GBR    2005-05-05     GP          1794 pf:1794  1.00       3
#> 80     GBR    2010-05-06     GP          1794 pf:1794  1.00       3
#> 81     GBR    2015-05-07     GP          1794 pf:1794  3.77       3
#> 82     GBR    2017-06-08     GP          1794 pf:1794  1.63       3
#> 83     GBR    2019-12-12     GP          1794 pf:1794  2.70       3
#> 84     GBR    2024-07-04     GP          1794 pf:1794  6.72       3

# Germany, with the CDU and the CSU as one line
party_history(country = "DEU", from = 1949,
              blocs = list("CDU/CSU" = c("CDU", "CSU")))
#> Party history: DEU, 1949-2025, 6 parties, vote share
#>    country election_date   party partyfacts_id        group value segment
#> 1      DEU    1949-08-14 CDU/CSU            NA bloc:CDU/CSU 31.00       1
#> 2      DEU    1953-09-06 CDU/CSU            NA bloc:CDU/CSU 45.20       1
#> 3      DEU    1957-09-15 CDU/CSU            NA bloc:CDU/CSU 50.20       1
#> 4      DEU    1961-09-17 CDU/CSU            NA bloc:CDU/CSU 45.40       1
#> 5      DEU    1965-09-19 CDU/CSU            NA bloc:CDU/CSU 47.80       1
#> 6      DEU    1969-09-28 CDU/CSU            NA bloc:CDU/CSU 46.10       1
#> 7      DEU    1972-11-19 CDU/CSU            NA bloc:CDU/CSU 44.90       1
#> 8      DEU    1976-10-03 CDU/CSU            NA bloc:CDU/CSU 48.70       1
#> 9      DEU    1980-10-05 CDU/CSU            NA bloc:CDU/CSU 44.50       1
#> 10     DEU    1983-03-06 CDU/CSU            NA bloc:CDU/CSU 48.80       1
#> 11     DEU    1987-01-25 CDU/CSU            NA bloc:CDU/CSU 44.30       1
#> 12     DEU    1990-12-02 CDU/CSU            NA bloc:CDU/CSU 43.80       1
#> 13     DEU    1994-10-16 CDU/CSU            NA bloc:CDU/CSU 41.50       1
#> 14     DEU    1998-09-27 CDU/CSU            NA bloc:CDU/CSU 35.10       1
#> 15     DEU    2002-09-22 CDU/CSU            NA bloc:CDU/CSU 38.50       1
#> 16     DEU    2005-09-18 CDU/CSU            NA bloc:CDU/CSU 35.20       1
#> 17     DEU    2009-09-27 CDU/CSU            NA bloc:CDU/CSU 33.80       1
#> 18     DEU    2013-09-22 CDU/CSU            NA bloc:CDU/CSU 41.50       1
#> 19     DEU    2017-09-24 CDU/CSU            NA bloc:CDU/CSU 33.00       1
#> 20     DEU    2021-09-26 CDU/CSU            NA bloc:CDU/CSU 24.07       1
#> 21     DEU    2025-02-23 CDU/CSU            NA bloc:CDU/CSU 28.52       1
#> 22     DEU    1949-08-14     SPD           383       pf:383 29.20       1
#> 23     DEU    1953-09-06     SPD           383       pf:383 28.80       1
#> 24     DEU    1957-09-15     SPD           383       pf:383 31.80       1
#> 25     DEU    1961-09-17     SPD           383       pf:383 36.20       1
#> 26     DEU    1965-09-19     SPD           383       pf:383 39.30       1
#> 27     DEU    1969-09-28     SPD           383       pf:383 42.70       1
#> 28     DEU    1972-11-19     SPD           383       pf:383 45.80       1
#> 29     DEU    1976-10-03     SPD           383       pf:383 42.60       1
#> 30     DEU    1980-10-05     SPD           383       pf:383 42.90       1
#> 31     DEU    1983-03-06     SPD           383       pf:383 38.20       1
#> 32     DEU    1987-01-25     SPD           383       pf:383 37.20       1
#> 33     DEU    1990-12-02     SPD           383       pf:383 33.50       1
#> 34     DEU    1994-10-16     SPD           383       pf:383 36.40       1
#> 35     DEU    1998-09-27     SPD           383       pf:383 40.90       1
#> 36     DEU    2002-09-22     SPD           383       pf:383 38.50       1
#> 37     DEU    2005-09-18     SPD           383       pf:383 34.20       1
#> 38     DEU    2009-09-27     SPD           383       pf:383 23.00       1
#> 39     DEU    2013-09-22     SPD           383       pf:383 25.70       1
#> 40     DEU    2017-09-24     SPD           383       pf:383 20.50       1
#> 41     DEU    2021-09-26     SPD           383       pf:383 25.74       1
#> 42     DEU    2025-02-23     SPD           383       pf:383 16.41       1
#> 43     DEU    2013-09-22     AfD          1976      pf:1976  4.70       1
#> 44     DEU    2017-09-24     AfD          1976      pf:1976 12.60       1
#> 45     DEU    2021-09-26     AfD          1976      pf:1976 10.34       1
#> 46     DEU    2025-02-23     AfD          1976      pf:1976 20.80       1
#> 47     DEU    1980-10-05  B90/Gr          1816      pf:1816  1.50       1
#> 48     DEU    1983-03-06  B90/Gr          1816      pf:1816  5.60       1
#> 49     DEU    1987-01-25  B90/Gr          1816      pf:1816  8.30       1
#> 50     DEU    1990-12-02  B90/Gr          1816      pf:1816  3.80       1
#> 51     DEU    1994-10-16  B90/Gr          1816      pf:1816  7.30       1
#> 52     DEU    1998-09-27  B90/Gr          1816      pf:1816  6.70       1
#> 53     DEU    2002-09-22  B90/Gr          1816      pf:1816  8.60       1
#> 54     DEU    2005-09-18  B90/Gr          1816      pf:1816  8.10       1
#> 55     DEU    2009-09-27  B90/Gr          1816      pf:1816 10.70       1
#> 56     DEU    2013-09-22  B90/Gr          1816      pf:1816  8.40       1
#> 57     DEU    2017-09-24  B90/Gr          1816      pf:1816  8.90       1
#> 58     DEU    2021-09-26  B90/Gr          1816      pf:1816 14.75       1
#> 59     DEU    2025-02-23  B90/Gr          1816      pf:1816 11.61       1
#> 60     DEU    1949-08-14     FDP           573       pf:573 11.90       1
#> 61     DEU    1953-09-06     FDP           573       pf:573  9.50       1
#> 62     DEU    1957-09-15     FDP           573       pf:573  7.70       1
#> 63     DEU    1961-09-17     FDP           573       pf:573 12.80       1
#> 64     DEU    1965-09-19     FDP           573       pf:573  9.50       1
#> 65     DEU    1969-09-28     FDP           573       pf:573  5.80       1
#> 66     DEU    1972-11-19     FDP           573       pf:573  8.40       1
#> 67     DEU    1976-10-03     FDP           573       pf:573  7.90       1
#> 68     DEU    1980-10-05     FDP           573       pf:573 10.60       1
#> 69     DEU    1983-03-06     FDP           573       pf:573  7.00       1
#> 70     DEU    1987-01-25     FDP           573       pf:573  9.10       1
#> 71     DEU    1990-12-02     FDP           573       pf:573 11.10       1
#> 72     DEU    1994-10-16     FDP           573       pf:573  6.90       1
#> 73     DEU    1998-09-27     FDP           573       pf:573  6.20       1
#> 74     DEU    2002-09-22     FDP           573       pf:573  7.40       1
#> 75     DEU    2005-09-18     FDP           573       pf:573  9.80       1
#> 76     DEU    2009-09-27     FDP           573       pf:573 14.60       1
#> 77     DEU    2013-09-22     FDP           573       pf:573  4.80       1
#> 78     DEU    2017-09-24     FDP           573       pf:573 10.70       1
#> 79     DEU    2021-09-26     FDP           573       pf:573 11.46       1
#> 80     DEU    2025-02-23     FDP           573       pf:573  4.33       1
#> 81     DEU    1990-12-02   Linke          1545      pf:1545  2.40       1
#> 82     DEU    1994-10-16   Linke          1545      pf:1545  4.40       1
#> 83     DEU    1998-09-27   Linke          1545      pf:1545  5.10       1
#> 84     DEU    2002-09-22   Linke          1545      pf:1545  4.00       1
#> 85     DEU    2005-09-18   Linke          1545      pf:1545  8.70       1
#> 86     DEU    2009-09-27   Linke          1545      pf:1545 11.90       1
#> 87     DEU    2013-09-22   Linke          1545      pf:1545  8.60       1
#> 88     DEU    2017-09-24   Linke          1545      pf:1545  9.20       1
#> 89     DEU    2021-09-26   Linke          1545      pf:1545  4.89       1
#> 90     DEU    2025-02-23   Linke          1545      pf:1545  8.77       1

# An election of your own: bind its rows to the data (here an invented
# UK election in 2029, made from the 2024 rows with Labour and the
# Conservatives swapped)
uk <- subset(parlgov_elections, country == "GBR" & election_date == as.Date("2024-07-04"))
uk$election_date <- as.Date("2029-05-03")
uk$source <- "invented for the example"
lab <- uk$party_name_short == "Lab"; con <- uk$party_name_short == "Con"
uk[c(which(lab), which(con)), "vote_share"] <- uk[c(which(con), which(lab)), "vote_share"]
newer <- rbind(parlgov_elections, uk)
h <- party_history(newer, "GBR", from = 2010, top = 3)
h[h$election_date > as.Date("2020-01-01"), ]
#> Party history: GBR, 2024-2029, 3 parties, vote share
#>    country election_date party partyfacts_id   group value segment
#> 5      GBR    2024-07-04   Con          1567 pf:1567 23.70       1
#> 6      GBR    2029-05-03   Con          1567 pf:1567 33.79       1
#> 11     GBR    2024-07-04   Lab          1516 pf:1516 33.79       1
#> 12     GBR    2029-05-03   Lab          1516 pf:1516 23.70       1
#> 17     GBR    2024-07-04    LD          1388 pf:1388 12.22       1
#> 18     GBR    2029-05-03    LD          1388 pf:1388 12.22       1
```
