# Seat flow: which seats changed hands

[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
matches the seats of two elections by their id and counts, for every
pair of parties, the seats that went from one to the other. **It shows
seats, not voters.** A seat that changed hands says who won the
district. It does not say that voters switched parties: the electorate
changes, turnout moves, and a new map moves voters between districts.

The data here is the US House, `us_house_2022` and `us_house_2024` (MIT
Election Data and Science Lab, CC0), which have the same 435 district
ids.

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
n_flip <- sum(flow$seats[!flow$held])
n_redrawn_flip <- sum(flow$redrawn[!flow$held])
to_dem <- flow$seats[flow$from == "Rep" & flow$to == "Dem"]
to_rep <- flow$seats[flow$from == "Dem" & flow$to == "Rep"]
```

20 of the 435 seats changed hands: 11 went from the Republicans to the
Democrats and 9 from the Democrats to the Republicans.

## The flow chart

The seats of 2022 are on the left and those of 2024 on the right, in the
same order of parties on both sides (the order in which the ribbons
cross least). A pale ribbon is a seat a party held. A ribbon in full
color is a seat that changed hands, in the color of the party that took
it. Seats that changed hands in redrawn districts are outlined. Each
ribbon has its label: “Rep to Dem 11 (7 redrawn)” in bold for a change,
“Dem kept 204” for seats held. `periods` puts the years under the two
sides.

``` r

autoplot(flow, periods = c("2022", "2024")) +
  labs(title = paste0(n_flip, " of ", nrow(us_house_2024), " House seats changed hands between 2022 and 2024"),
       subtitle = "Seats, not voters. Outlined seats changed hands in districts that were redrawn for 2024.")
```

![](seat-flow_files/figure-html/flow-chart-1.png)

## Only the seats that changed hands

`view = "changed"` leaves out the seats a party kept, so the changes
fill the chart. The left side is the party that lost each seat and the
right side the party that won it; each side has its own order, so the
two swaps do not cross.

``` r

autoplot(flow, view = "changed", periods = c("2022", "2024")) +
  labs(title = paste0("Where the ", n_flip, " House seats that changed hands went"))
```

![](seat-flow_files/figure-html/flow-changed-1.png)

## Interactive, for HTML reports

[`seat_flow_widget()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow_widget.md)
draws the same flow as an interactive chart for R Markdown, Quarto or
the RStudio viewer (it needs the htmlwidgets package). Hover a party to
see what it kept, won and lost; hover a ribbon for its exact count; the
buttons switch between all the seats and only those that changed hands.

``` r

seat_flow_widget(flow, periods = c("2022", "2024"))
```

## The matrix view

The matrix is a table of the party before (rows) by the party now
(columns). Held seats are on the diagonal in a muted fill, and seats
that changed hands are in the color of the party that took them. It is
the better chart when there are many parties.

``` r

autoplot(flow, type = "matrix", periods = c("2022", "2024")) +
  labs(title = paste0(to_dem, " seats went from Republican to Democratic and ",
                      to_rep, " the other way"),
       subtitle = "Seats by the party that held them in 2022 (rows) and 2024 (columns)")
```

![](seat-flow_files/figure-html/flow-matrix-1.png)

## Redrawn maps

Alabama, Georgia, Louisiana, North Carolina and New York drew new maps
for 2024 (US Census Bureau, American Community Survey, “2024 Geography
Changes”).
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
follows a district by its id, so in these states a flip is the same
district number under a new map, and it may follow the map more than the
voters. The data has a `redrawn` column for this.

``` r

red_states <- sort(unique(us_house_2024$state[us_house_2024$redrawn]))
n_redrawn_seats <- sum(us_house_2024$redrawn)
flipped <- attr(flow, "flipped")
```

67 of the 435 districts are in the redrawn states (AL, GA, LA, NC, NY).
11 of the 20 flips are in redrawn districts, and 9 are in districts with
the same lines in both years.

Georgia’s 6th and 7th districts changed hands in a way that looks like a
swap:

``` r

ga <- c("GA-06", "GA-07")
data.frame(id = ga,
           winner_2022 = us_house_2022$winner[match(ga, us_house_2022$id)],
           winner_2024 = us_house_2024$winner[match(ga, us_house_2024$id)])
#>      id winner_2022 winner_2024
#> 1 GA-06         Rep         Dem
#> 2 GA-07         Dem         Rep
```

This is consistent with the two districts being renumbered in the new
Georgia map, so each id follows a number and not a place. Count them as
two flips only with that in mind.

## The flipped districts

The table lists every flipped district, with its id, the winner before
and now, and whether it was redrawn.

``` r

i22 <- match(flipped, us_house_2022$id)
i24 <- match(flipped, us_house_2024$id)
data.frame(id = flipped,
           before = us_house_2022$winner[i22],
           now = us_house_2024$winner[i24],
           redrawn = us_house_2024$redrawn[i24])
#>       id before now redrawn
#> 1  AK-AL    Dem Rep   FALSE
#> 2  AL-02    Rep Dem    TRUE
#> 3  CA-13    Rep Dem   FALSE
#> 4  CA-27    Rep Dem   FALSE
#> 5  CA-45    Rep Dem   FALSE
#> 6  CO-08    Dem Rep   FALSE
#> 7  GA-06    Rep Dem    TRUE
#> 8  GA-07    Dem Rep    TRUE
#> 9  LA-06    Rep Dem    TRUE
#> 10 MI-07    Dem Rep   FALSE
#> 11 NC-06    Dem Rep    TRUE
#> 12 NC-13    Dem Rep    TRUE
#> 13 NC-14    Dem Rep    TRUE
#> 14 NY-03    Rep Dem    TRUE
#> 15 NY-04    Rep Dem    TRUE
#> 16 NY-19    Rep Dem    TRUE
#> 17 NY-22    Rep Dem    TRUE
#> 18 OR-05    Rep Dem   FALSE
#> 19 PA-07    Dem Rep   FALSE
#> 20 PA-08    Dem Rep   FALSE
```

## Outside the US

`constituency_winners` has the winner of every seat in three more
elections: the 650 UK constituencies at the notional result of the 2019
election, and the 338 Canadian ridings in 2019 and 2021. Independents
and the Speaker get a neutral gray without a message; parties that
`party_table` does not have (the TUV and the PPC) are recoded to
`"Other"`, which the chart also draws in a neutral gray. `lump = 10`
draws the parties with fewer than 10 seats in both years as “Other” too,
so the small parties do not crowd the chart. Changes of fewer than 1.5%
of the seats are faint and have no label.

``` r

other <- c("TUV", "PPC")
uk19 <- constituency_winners[constituency_winners$country == "GBR", ]
uk24 <- transform(districts_example, id = ons_code)
uk19$winner[uk19$winner %in% other] <- "Other"
uk24$winner[uk24$winner %in% other] <- "Other"
uk <- seat_flow(uk24, uk19, id, winner, country = "GBR")
uk_flip <- sum(uk$seats[!uk$held])
uk_con_lab <- uk$seats[uk$from == "Con" & uk$to == "Lab"]
uk_con_before <- sum(uk$seats[uk$from == "Con"])
autoplot(uk, periods = c("2019", "2024"), lump = 10) +
  labs(title = paste0(uk_flip, " of ", nrow(uk24), " UK seats changed hands between 2019 and 2024"),
       subtitle = "2019 is the notional result on the 2024 boundaries. Seats, not voters.")
```

![](seat-flow_files/figure-html/uk-flow-1.png)

On the 2024 map the Conservatives held 372 seats in the notional 2019
result, and 182 of them went to Labour in 2024. The 2019 side is an
estimate (Rallings & Thrasher, Denver and Whyte, for BBC, ITV, Sky and
the Press Association), so the chart shows seats on a map that did not
exist in 2019.

``` r

can <- constituency_winners[constituency_winners$country == "CAN", ]
can19 <- can[can$election_date == as.Date("2019-10-21"), ]
can21 <- can[can$election_date == as.Date("2021-09-20"), ]
can19$winner[can19$winner %in% other] <- "Other"
can21$winner[can21$winner %in% other] <- "Other"
ca <- seat_flow(can21, can19, id, winner, country = "CAN")
ca_flip <- sum(ca$seats[!ca$held])
ca_lp_before <- sum(ca$seats[ca$from == "LP"])
ca_lp_now <- sum(ca$seats[ca$to == "LP"])
autoplot(ca) +
  labs(title = paste0(ca_flip, " of ", nrow(can21), " Canadian seats changed hands between 2019 and 2021"),
       subtitle = "The same 338 ridings in both elections. Seats, not voters.")
```

![](seat-flow_files/figure-html/can-flow-1.png)

The Liberals won 157 seats in 2019 and 160 in 2021, and only 22 of the
338 ridings changed hands. The ridings are the same in both elections,
so each flip is the same place.

## Your own data

Any two data frames with an id and a winner will do. Seats that are in
only one of them are not dropped: a seat only in `now` is a “New seat”,
and a seat only in `before` is “Abolished”. In the chart, “New seat” is
a block on the left (it was not there before) and “Abolished” a block on
the right. One message gives the counts. Here is a made-up chamber of
six seats before and six now, with one seat abolished and one new.

``` r

before <- data.frame(seat = paste0("S", 1:6),
                     party = c("Lab", "Lab", "Lab", "Con", "Con", "LD"))
now <- data.frame(seat = paste0("S", c(1:4, 6, 7)),
                  party = c("Lab", "Lab", "Con", "Con", "LD", "LD"))

own <- seat_flow(now, before, seat, party, country = "GBR")
own
#> Seat flow: 6 seats, 1 changed hands
#>       from        to seats  held redrawn
#> 1      Lab       Lab     2  TRUE       0
#> 2      Lab       Con     1 FALSE       0
#> 3      Con       Con     1  TRUE       0
#> 4      Con Abolished     1 FALSE       0
#> 5       LD        LD     1  TRUE       0
#> 6 New seat        LD     1 FALSE       0
```

``` r

autoplot(own) +
  labs(title = "S3 went from Labour to the Conservatives; S5 was abolished and S7 is new",
       subtitle = "Made-up data. Seats, not voters.")
```

![](seat-flow_files/figure-html/own-chart-1.png)

`"New seat"` and `"Abolished"` get fixed neutral colors, so they are
never mistaken for parties.
