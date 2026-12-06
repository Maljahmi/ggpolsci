# Coalitions that could form a majority

Lists the coalitions of parties that reach a majority of seats, by one
of three rules from coalition theory. The result has one row per
coalition and member party, ready to plot with
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md).

## Usage

``` r
coalition_options(
  data,
  party,
  seats,
  country = NULL,
  majority = TRUE,
  type = c("minimal", "connected", "winning"),
  order = NULL,
  exclude = NULL,
  blocs = NULL,
  max_parties = 20,
  max_coalitions = 5000
)

# S3 method for class 'ggpolsci_coalitions'
print(x, ...)
```

## Arguments

- data:

  A data frame with one row per party. It must hold every party in the
  chamber, because the majority is counted from the sum of `seats`. Give
  each independent their own row; one "Independent" row is searched as
  one party. Members who do not vote, such as the Speaker or abstaining
  Sinn Fein MPs, can be put in `exclude` (their seats still count in the
  chamber) or left out of `data` (the majority is then counted without
  them).

- party:

  The column with party names (or Party Facts IDs), as a bare column
  name (no quotes). Each party must have one row; a factor is read as
  text.

- seats:

  The column with each party's seats, as a bare column name: whole
  numbers of 0 or more. Parties with 0 seats are left out of every
  coalition. Vote counts are whole numbers too, so they can be passed as
  `seats`, for example to see which sets of parties won most votes; the
  result then counts votes, not seats, and coalitions form in
  parliament. With large counts, see the note on `"connected"` in the
  section Types.

- country:

  Optional ISO 3166 alpha-3 country codes (for example `"DEU"`; a column
  of `data` or `data$col`), used to find the left-right scores in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md).
  Without it, names are matched in every country of the table: a short
  name such as "SPD" can then match parties of several countries (an
  error), and one message names the countries the scores come from. Not
  used with `order =`.

- majority:

  `TRUE` (the default) for more than half of the seats. A whole number
  of seats, or a share between 0 and 1 (not 1) such as `2/3`, sets
  another threshold, as in
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md).
  With a threshold of half the seats or fewer, two coalitions with no
  party in common can both win.

- type:

  `"minimal"` (the default), `"connected"` or `"winning"`. See the
  section Types.

- order:

  Optional party names from left to right, to use instead of the scores
  in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md).

- exclude:

  Optional party names that no coalition may include, as in a cordon
  sanitaire. Their seats still count in the chamber.

- blocs:

  Optional named list of parties that always act together, such as
  `list("CDU/CSU" = c("CDU", "CSU"))`. Each bloc counts as one member,
  under its name, in every search and label; the output keeps one row
  per member party, so each keeps its own color. To exclude a bloc, list
  all of its members in `exclude`. Use it for parties that sit as one
  group in parliament, such as the CDU and the CSU in the Bundestag
  (separate rows in
  [elections_example](https://maljahmi.github.io/ggpolsci/reference/elections_example.md)
  and
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)).
  Without it they are separate actors, searched as rivals, and the
  German data then gives "CDU + AfD" as a minimum winning coalition
  (tied with SPD + CSU + AfD).

- max_parties:

  The most parties `"minimal"` and `"winning"` search (20 by default, at
  most 25). The search holds one value for each of the 2^n sets of
  parties, so its memory doubles with each party searched. `"connected"`
  has no cap.

- max_coalitions:

  The most coalitions the function will build (5000 by default; `Inf`
  for no cap). The coalitions are counted before any row is built, and a
  search that finds more stops with an error that gives the count. Each
  coalition takes one row for each of its members, so the result can be
  much larger than the count: 20 parties of one seat each with
  `type = "winning"` give 431,910 coalitions and 5,242,880 rows. Raise
  the cap only when you need all of them; `type = "minimal"`, fewer
  parties or `blocs` make the result smaller.

- x:

  A result of `coalition_options()`, to print. It prints a one-line
  summary, such as "2 coalitions; minimum: SPD + CDU/CSU (328 seats)",
  above the table.
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html), `[`,
  [`nrow()`](https://rdrr.io/r/base/nrow.html) and dplyr verbs work on
  it as on any data frame.

- ...:

  Passed on to the data frame print method.

## Value

A data frame (class `ggpolsci_coalitions`, which adds a one-line summary
when printed) with one row per coalition and member party, and the
columns `coalition`, `label`, `party`, `seats`, `total_seats`,
`chamber_seats`, `need`, `seats_over_majority`, `oversized`,
`n_parties`, `range`, `is_minimal_winning`, `is_connected` and
`is_minimum` (see the section Columns). When no coalition can win, the
data frame has these columns and no rows, and one message says so.

## Types

Every coalition listed is winning: it holds at least the seats that
`majority` asks for. A party that wins a majority alone counts as a
coalition of one.

- `"minimal"` (the default): minimal winning coalitions (von Neumann and
  Morgenstern 1944; Riker 1962). Every member is needed: if any one
  party leaves, the coalition loses its majority.

- `"connected"`: minimal connected winning coalitions (Axelrod 1970).
  The members are neighbors on the left-right line, with no party
  skipped between them, and the coalition loses its majority if either
  end party leaves. Parties in the middle need not be needed, so these
  are not always minimal winning coalitions. With seats of 45, 2, 10 and
  43 for parties L, C, R and X (from left to right), L + C + R is
  connected but not minimal, because C could leave. This search goes
  over runs of neighbors, so it is fast and has no cap on the number of
  parties. Its `is_minimum` column needs a table as long as the seats of
  the chamber, which is small for seats; with vote counts, divide them
  first (for example into thousands). The `left_right` scores of the
  DUP, Sinn Fein, Alliance, Reform UK and the AfD are their party
  family's value, not expert-survey scores, so which coalitions count as
  connected for them comes from the family; see the section on the
  left-right order. `left_right_source` in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)
  says which parties these are, and a message names the ones in your
  data, once per session for each set of parties (class
  `ggpolsci_message_imputed_left_right`); `range` rests on the same
  scores.

- `"winning"`: every coalition that reaches the majority. With many
  parties this gives very many rows: 15 parties can give more than
  16,000 coalitions, each with one row per member. `max_coalitions`
  stops a search that would give too many.

`"minimal"` and `"winning"` try every set of parties (2^n sets for n
parties), so they stop with an error above `max_parties` parties. The
count is of the parties searched: a bloc counts as one, and excluded
parties and parties with 0 seats do not count. Every type also stops
with an error when it finds more than `max_coalitions` coalitions; the
count is made before any row is built.

## Columns

- `coalition`: the coalition, as a factor whose values are the labels.
  Its levels run from the smallest coalition to the largest (equal sizes
  in label order), so on a discrete `y` axis the largest is at the top.
  The rows come in the same order.

- `label`: the members from left to right, such as `"SPD + CDU/CSU"`.

- `party`: the member party of the row, as a factor in left-right order.
  The members of a bloc sit together, in the order given in `blocs`.
  Parties with no left-right place come last, by name.

- `seats`: the party's seats.

- `total_seats`: the coalition's seats; `chamber_seats`: the seats of
  all parties in `data`, excluded ones too.

- `need`: the seats needed; `seats_over_majority`: `total_seats - need`.

- `oversized`: `TRUE` when some member could leave and the coalition
  would still win.

- `n_parties`: the number of members, with a bloc counted as one.
  Leiserson's (1968) bargaining proposition expects the minimal winning
  coalition with the fewest members.

- `range`: the left-right distance between the end parties (minimal
  range theory, Leiserson 1966; closed minimal range theory, de Swaan
  1973), the highest minus the lowest score of the member parties, in
  ParlGov points (0 to 10). It uses the score of each party in a bloc,
  not the bloc's mean, so a bloc's own spread counts: SPD + CDU/CSU is
  7.3 (CSU) - 3.6 (SPD) = 3.7. To score a bloc as one party, give it one
  row in `data` instead of using `blocs`. `NA` when a member has no
  score, and always `NA` with `order =`, which gives places rather than
  scores.

- `is_minimal_winning`: every member is needed.

- `is_connected`: the members are neighbors on the left-right line.
  Excluded parties stay on the line, so they keep apart the parties on
  either side. Parties with no left-right place are not on the line, so
  they do not keep parties apart. `NA` when a member has no left-right
  place.

- `is_minimum`: the coalition has the fewest seats of all winning
  coalitions of the parties searched, whichever `type` is listed
  (Riker's size principle; Gamson 1961). Ties are all `TRUE`.

## Left-right order

By default, parties are placed by their `left_right` score in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
found with `country` (see
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
for the matching rules). `order =` gives the order instead, as party
names from left to right; the party table is then not used. A party
missing from `order`, or with no score in the table, has no place. A
name that matches no party in the table gets the usual not-found message
and also has no place. The labels and the `party` factor put such
parties last, by name. They can still be in `"minimal"` and `"winning"`
coalitions, but not in `"connected"` ones, because they cannot be put on
the line; one message names them (apart from names already in the
not-found message). They still count in `chamber_seats`.

A bloc's place is the seat-weighted mean of its members' places. A bloc
with a member that has no place has no place.

The scores are ParlGov's, from 0 (left) to 10 (right): one long-run
average per party, not a score for the election year, and comparable
only within a country. ParlGov gives parties without expert-survey data
their family's value; 186 parties of the table carry such a family value
(see
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)).
For those parties, the place on the line, `range` and whether a
coalition is connected come from the party family, not the party. Among
them are the DUP, Sinn Fein, the Alliance Party, Reform UK and the AfD.
For research, give your own order with `order =`, for example from the
Chapel Hill Expert Survey of the election year.

Parties with the same place (in
[party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md),
the Conservatives and the DUP of the United Kingdom both score 7.4) are
put in name order, with one message. Which of them sits next to a third
party then depends on their names, and so can whether a coalition counts
as connected.

## Theory, not a forecast

These are the sets that coalition theories pick out, not predictions of
the next government:

- minority governments and oversized coalitions are common;

- investiture and confidence rules differ from country to country;

- adjacency uses one left-right score (ParlGov's long-run average,
  filled with the family value for some parties), while parties compete
  on more than one dimension.

## References

Axelrod, R. (1970). *Conflict of Interest: A Theory of Divergent Goals
with Applications to Politics*. Markham.

de Swaan, A. (1973). *Coalition Theories and Cabinet Formations*.
Elsevier.

Gamson, W. A. (1961). A theory of coalition formation. *American
Sociological Review* 26(3), 373-382.

Leiserson, M. (1966). *Coalitions in Politics: A Theoretical and
Empirical Study*. PhD thesis, Yale University.

Leiserson, M. (1968). Factions and coalitions in one-party Japan: An
interpretation based on the theory of games. *American Political Science
Review* 62(3), 770-787.

Riker, W. H. (1962). *The Theory of Political Coalitions*. Yale
University Press.

von Neumann, J. and Morgenstern, O. (1944). *Theory of Games and
Economic Behavior*. Princeton University Press.

## See also

[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
to plot the result,
[`ggplot2::autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
for a matrix or bar chart of it
([`autoplot.ggpolsci_coalitions()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_coalitions.md)),
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md),
[`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md),
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)

Other coalitions:
[`autoplot.ggpolsci_coalitions()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_coalitions.md),
[`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md),
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md),
[`power_index()`](https://maljahmi.github.io/ggpolsci/reference/power_index.md)

## Examples

``` r
# Germany, 2025 federal election: the CDU and the CSU as one bloc, and the
# AfD left out by the other parties
de <- subset(elections_example, country == "DEU" & seats > 0)
co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                        blocs = list("CDU/CSU" = c("CDU", "CSU")))
co[, c("label", "party", "seats", "total_seats", "need", "is_minimum")]
#>                      label  party seats total_seats need is_minimum
#> 1            SPD + CDU/CSU    SPD   120         328  316       TRUE
#> 2            SPD + CDU/CSU    CDU   164         328  316       TRUE
#> 3            SPD + CDU/CSU    CSU    44         328  316       TRUE
#> 4 Linke + B90/Gr + CDU/CSU  Linke    64         357  316      FALSE
#> 5 Linke + B90/Gr + CDU/CSU B90/Gr    85         357  316      FALSE
#> 6 Linke + B90/Gr + CDU/CSU    CDU   164         357  316      FALSE
#> 7 Linke + B90/Gr + CDU/CSU    CSU    44         357  316      FALSE

ggplot2::ggplot(co, ggplot2::aes(seats = seats, fill = party, y = coalition,
                                 total = chamber_seats)) +
  geom_seatbar(majority = TRUE) +
  scale_fill_party(country = "DEU", check = FALSE)


# Without `blocs`, the CDU and the CSU are separate actors, and the
# smallest winning coalitions split the CDU/CSU group
sep <- coalition_options(de, party, seats, country = "DEU")
unique(sep$label[sep$is_minimum])
#> [1] "CDU + AfD"       "SPD + CSU + AfD"

# Minimal connected winning: the SSW has no left-right score, so a message
# says it is left out
cn <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                        blocs = list("CDU/CSU" = c("CDU", "CSU")),
                        type = "connected")
#> coalition_options(): no left-right score, so left out of connected coalitions: SSW. To place them, give the parties from left to right with `order =`.
unique(cn$label)
#> [1] "SPD + CDU/CSU"

# Made-up parties placed with `order =`
four <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
unique(coalition_options(four, p, s, type = "connected",
                         order = c("L", "C", "R", "X"))$label)
#> [1] "R + X"     "L + C + R"
```
