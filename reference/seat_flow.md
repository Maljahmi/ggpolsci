# Which seats changed hands between two elections

Matches the seats of two elections by their id and counts, for every
pair of parties, the seats that went from the first to the second: the
seats the `before` winner held and the `now` winner took. The result is
the data of the seat flow chart (see
[`autoplot.ggpolsci_seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_seat_flow.md)),
and is useful on its own as a transition table.

## Usage

``` r
seat_flow(now, before, id, winner, country = NULL, redrawn = NULL)
```

## Arguments

- now, before:

  Data frames with one row per seat: the later and the earlier election.

- id, winner:

  Columns of both data frames (bare names or strings): the seat's id,
  and the party that won it.

- country:

  The country (or the countries, as for
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md))
  used to find the party colors when the chart is drawn. It is kept with
  the result. `NULL` (the default) keeps none.

- redrawn:

  Optional logical column of `now` (a bare name or a string): `TRUE` for
  a seat whose district was redrawn. `NULL` (the default) means none
  were. A missing value counts as `FALSE`.

## Value

A data frame of class `ggpolsci_seat_flow` with one row for each pair of
parties that has seats, ordered by `from` and then `to` (parties in the
order of their seats in `before`, largest first): `from` and `to`
(character), `seats` (integer), `held` (`from == to`) and `redrawn`
(integer: how many of the seats of the row are in redrawn districts; 0
when `redrawn = NULL`). Attributes: `country`; `flipped` (the ids whose
winner changed, new and abolished seats excluded); `n_new`;
`n_abolished`; `n_seats` (the seats of `now`); and `redrawn_given`
(whether `redrawn` was given).

## Details

This is about seats, not voters. A seat that changed hands says who won
the district, not that voters switched parties: the electorate may have
changed, turnout may have moved, and a new map moves voters between
districts.

## Redrawn districts

`seat_flow()` follows a district by its id, so it assumes that the same
id is the same seat in both elections. After a redistricting this is
only true by name: a "flip" is then the same district number under a new
map. Give `redrawn`, a logical column of `now`, to count the seats of
such districts in the `redrawn` column of the result. The chart then
outlines the seats that changed hands in redrawn districts (the seats
held in them are not outlined). With
[us_house_2022](https://maljahmi.github.io/ggpolsci/reference/us_house_2022.md)
and
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md)
these are the five states that used new maps in 2024: AL, GA, LA, NC and
NY. In Georgia, GA-06 and GA-07 were also renumbered, so those two ids
follow numbers and not places.

## New and abolished seats

A seat in `now` only has `from = "New seat"`, and a seat in `before`
only has `to = "Abolished"`. They are never dropped. If there are any,
one message of class `ggpolsci_message_seat_flow` gives the counts.

## Errors

These are errors of class `ggpolsci_error_seat_flow_args`: `now` or
`before` is not a data frame; a column is missing from one of them; an
id appears more than once in one data frame; there are no seats at all
(both data frames have no rows); or a winner is missing (`NA`). A
missing winner is an unreported result, such as an uncontested seat:
fill it in (with the party that won) before calling.

## See also

[`autoplot.ggpolsci_seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_seat_flow.md),
[us_house_2022](https://maljahmi.github.io/ggpolsci/reference/us_house_2022.md),
[us_house_2024](https://maljahmi.github.io/ggpolsci/reference/us_house_2024.md)

Other seat flow:
[`autoplot.ggpolsci_seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_seat_flow.md),
[`seat_flow_widget()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow_widget.md)

## Examples

``` r
flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
                  country = "USA", redrawn = redrawn)
flow
#> Seat flow: 435 seats, 20 changed hands (11 in redrawn districts)
#>   from  to seats  held redrawn
#> 1  Rep Rep   211  TRUE      31
#> 2  Rep Dem    11 FALSE       7
#> 3  Dem Rep     9 FALSE       4
#> 4  Dem Dem   204  TRUE      25
attr(flow, "flipped")
#>  [1] "AK-AL" "AL-02" "CA-13" "CA-27" "CA-45" "CO-08" "GA-06" "GA-07" "LA-06"
#> [10] "MI-07" "NC-06" "NC-13" "NC-14" "NY-03" "NY-04" "NY-19" "NY-22" "OR-05"
#> [19] "PA-07" "PA-08"
```
