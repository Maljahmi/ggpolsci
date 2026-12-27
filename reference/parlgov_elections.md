# Parliamentary elections in ParlGov, with Party Facts IDs

The parliamentary elections of 37 countries, one row per party and
election, with the Party Facts ID of the party where there is one. Up to
2018 to 2023 (depending on the country) the rows are from the ParlGov
2024 Release (Döring and Manow 2024); for 31 of the countries, 37 later
elections up to 2026-11-07 were entered from the official results (see
below). It covers the countries of
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
that ParlGov covers. It is meant to put a party's color next to its
history (join on `partyfacts_id`), for example a seat chart of any past
election, and for examples and tests.

## Usage

``` r
parlgov_elections
```

## Format

A data frame with 7,755 rows and 13 columns:

- country:

  Character. Three-letter ISO country code.

- election_date:

  Date. The day of the election.

- election_type:

  Character. "parliament".

- party_id_parlgov:

  Integer. The ParlGov party ID.

- party_name_short, party_name_english:

  Character. ParlGov's short name and English name of the party.

- partyfacts_id:

  Integer. The Party Facts ID, or missing.

- vote_share:

  Numeric. Percent of the valid votes, as ParlGov gives it, or missing.

- seats:

  Integer. Seats won, or missing.

- seats_total:

  Integer. The size of the parliament.

- lumped:

  Logical. `TRUE` for ParlGov's "others", "one seat", "no seat" and "no
  party affiliation" rows, for the "ethnic" groups of Croatia and
  Romania, and for the "etc" and "none" rows of the newer elections (503
  rows).

- source:

  Character. "ParlGov 2024 Release" for the ParlGov rows, else the name
  of the official body that published the result.

- partyfacts_shared:

  Logical. `TRUE` where two or more ParlGov parties of the same election
  have this row's Party Facts ID.

## Source

ParlGov 2024 Release, Döring, Holger and Manow, Philip (2024),
Parliaments and Governments Database (ParlGov),
[doi:10.7910/DVN/2VZ5ZC](https://doi.org/10.7910/DVN/2VZ5ZC) . The links
to Party Facts are from Party Facts
(<https://partyfacts.herokuapp.com/>). The newer elections are from the
official bodies named in the `source` column; their links are in
`inst/extdata/election_sources.csv`.

## Details

**The newer elections.** The `source` column says where a row comes
from: "ParlGov 2024 Release", or the name of the official body that
published the result. The sources, their links and licenses are in
`inst/extdata/election_sources.csv` (read it with
`read.csv(system.file("extdata", "election_sources.csv", package = "ggpolsci"))`).
The 37 elections are: Australia 2025; Austria 2024; Belgium 2024;
Bulgaria 2024 (June and October) and 2026; Canada 2025; Switzerland
2023; Cyprus 2026; Czechia 2025; Germany 2025; Denmark 2026; Spain 2023;
France 2024; United Kingdom 2024; Croatia 2024; Hungary 2026; Ireland
2024; Iceland 2024; Israel 2026; Japan 2024 and 2026; Luxembourg 2023;
Latvia 2026; Malta 2026; the Netherlands 2023 and 2025; Norway 2025; New
Zealand 2023 and 2026; Poland 2023; Portugal 2024 and 2025; Romania
2024; Slovakia 2023; Slovenia 2026; Sweden 2026. Estonia, Finland,
Greece, Italy, Lithuania and Turkey have no later election than
ParlGov's. Only parliamentary elections are kept (ParlGov's European
Parliament rows are not). A few vote shares and seat counts are missing
in ParlGov; they are missing here too.

The newer rows follow ParlGov's counting: the vote is the one ParlGov
uses (the list vote in mixed systems, first preferences in Ireland,
Malta and Australia, the first round in France, the National Council in
Switzerland), a party with a seat or at least 1 percent of the vote has
its own row, and the rest are lumped into "etc" (or "none" for
independents). The coding follows ParlGov's last election of the
country, which has these effects:

- A joint list is coded under its leading party, as ParlGov does: the
  French left alliance under La France insoumise and the presidential
  camp under Renaissance, the Czech SPOLU under the ODS, Bulgaria's
  GERB-SDS and PP-DB, Poland's Third Way under the PSL (with Poland 2050
  on its own row for its seats). In Portugal the Democratic Alliance
  (AD) is coded as the PSD from 2024, with the CDS-PP's seats on their
  own row; ParlGov coded the AD parties apart in 2022 and the PSD's
  share steps up in 2024 partly for that reason. Hungary's 2026
  Fidesz-KDNP is coded as in 2022 (the vote on the list row, the seats
  split between Fidesz and the KDNP).

- Japan is coded on the proportional tier, for votes and seats.

- A merger starts a new line, and the data does not join it to the old
  ones: the Dutch GroenLinks-PvdA and Japan's Centrist Reform Alliance
  have no Party Facts ID, and Switzerland's The Centre (the CVP after
  its merger with the BDP) has its own Party Facts ID. Join them with
  the `blocs` argument of
  [`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
  if you want one line. The parties with 5 percent or more in a
  country's last ParlGov election that have no row in its latest
  election are in `data-raw/ended_or_merged.csv` of the source
  repository, with the reason.

- Luxembourg's ParlGov shares to 2018 add up to about 93 percent; the
  2023 shares are the official shares of all votes, so the step from
  2018 to 2023 is partly a change of base. Latvia's shares, as
  ParlGov's, are percent of the valid envelopes and add up to about
  98.7.

- The Speaker is counted with the former party, as ParlGov does (Labour
  has 412 seats in the United Kingdom in 2024, not 411).

- Bulgaria's October 2024 result is the one amended after the
  Constitutional Court ruling of 2025.

Figures that could not be checked: Hungary's DK share in 2026 (1.10) and
Slovakia's Smer share in 2023 (22.94, which one source gives as 22.95)
were not confirmed at the second decimal against the final official
table. In ParlGov's own 2022 Hungarian rows the DK share is 35.74, which
no official base reproduces (the official share is 34.44); the row is
left as ParlGov has it. The Maltese 2026 seats (Labour 42, Nationalist
Party 37) and the Cypriot 2026 seats are from press and secondary
reports, as no official seat table was found. Slovakia's 2023 shares are
from a snapshot of 6,013 of the 6,014 districts.

ParlGov's lumped pseudo-parties are kept, with `lumped = TRUE`: the
"ethnic" groups of Croatia and Romania (the seats for ethnic-minority
representatives; Romania's is called "etnice" in the ParlGov rows),
"others" (short name "etc"), "one seat", "no seat" (parties that won no
seat) and "no party affiliation". They are groups of parties, not
parties: they have no Party Facts ID, and a count of parties or a color
join should leave them out. Where no seat count is missing, the seats of
an election, lumped rows included, add up to `seats_total`. ParlGov also
has a few groupings that it names like parties, such as the French
"other left"; they are not lumped.

Two ParlGov parties of one election can have the same Party Facts ID
(the Conservatives and the National Liberals in 1950-66, for example; 28
rows in all). `partyfacts_shared` is `TRUE` on those rows: sum by
`partyfacts_id` within the election before you join on it, or the party
is counted twice.

The Party Facts IDs are the ones in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
where the party is there. For the other parties they come from the Party
Facts external-parties table (dataset "parlgov") and from the package's
hand links, so a party can have no ID.

## License

CC0 1.0 for the ParlGov rows, as ParlGov; see `election_sources.csv` (in
`inst/extdata`) for the others: it gives, for each newer election, the
license of the source where it states one (otherwise "no licence stated;
facts only") and the attribution some sources ask for. Please cite
ParlGov: Döring and Manow (2024), doi:10.7910/DVN/2VZ5ZC.

## See also

[elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
for the 2024 and 2025 national results,
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
for the colors,
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
for the lifelines.

## Examples

``` r
# Germany's Bundestag elections since 1990: the biggest party's vote share
de <- subset(parlgov_elections, country == "DEU" & !lumped &
               election_date >= as.Date("1990-01-01"))
tapply(de$vote_share, de$election_date, max)
#> 1990-12-02 1994-10-16 1998-09-27 2002-09-22 2005-09-18 2009-09-27 2013-09-22 
#>      36.70      36.40      40.90      38.50      34.20      27.30      34.10 
#> 2017-09-24 2021-09-26 2025-02-23 
#>      26.80      25.74      22.55 

# The pseudo-parties are not parties
table(parlgov_elections$lumped)
#> 
#> FALSE  TRUE 
#>  7237   502 

# The elections that are not ParlGov's, and who published them
newer <- subset(parlgov_elections, source != "ParlGov 2024 Release")
head(unique(newer[, c("country", "election_date", "source")]), 5)
#>     country election_date                                    source
#> 296     AUS    2025-05-03           Australian Electoral Commission
#> 466     AUT    2024-09-29 Austrian Federal Ministry of the Interior
#> 805     BEL    2024-06-09 Federal Public Service Interior (Belgium)
#> 951     BGR    2024-06-09   Central Election Commission of Bulgaria
#> 963     BGR    2024-10-27   Central Election Commission of Bulgaria
```
