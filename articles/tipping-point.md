# Tipping-point strip: the seat that decides the majority

The tipping-point strip lines up all 650 seats from the one a party wins
by the most to the one it loses by the most. The seat in the middle of
the majority, the 326th, is the **tipping seat**: the seat that puts the
party over the line. Its margin is the party’s cushion, as in the [swing
curve](https://maljahmi.github.io/ggpolsci/articles/swing-curve.md).

## A signed margin for every seat

The signed margin of a seat is the party’s share minus the best other
share: positive where it won, negative where it lost.

``` r

d <- districts_votes
d$share <- d$votes / ave(d$votes, d$ons_code, FUN = sum) * 100
signed <- function(df, party) {
  mine <- if (party %in% df$party) df$share[df$party == party][1] else 0
  mine - max(df$share[df$party != party])
}
seats <- do.call(rbind, lapply(split(d, d$ons_code), function(df) {
  data.frame(ons_code = df$ons_code[1], signed = signed(df, "Lab"),
             winner = df$party[which.max(df$votes)])
}))
seats <- seats[order(-seats$signed), ]
seats$rank <- seq_len(nrow(seats))
need <- attr(seats_at_swing(d, "Lab", 0, "margin"), "need")
tip <- seats[need, ]
```

The seat ranked 326 is the tipping seat. Labour led there by 8.62
points, and
[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
agrees: at a fall of that size Labour keeps exactly 326 seats, and at
any larger fall it keeps fewer.

``` r

at_tip <- seats_at_swing(d, "Lab", -tip$signed + c(0, -0.001), "margin")
at_tip$seats
#> [1] 326 325
```

## The strip

``` r

cols <- suppressMessages(party_colors(seats$winner, country = "GBR"))
seats$fill <- cols
ggplot(seats, aes(rank, 1, fill = fill)) +
  geom_tile(height = 1, width = 1) +
  annotate("segment", x = need + 0.5, xend = need + 0.5, y = 0.5, yend = 1.75,
           linewidth = 0.6) +
  annotate("segment", x = 0.5, xend = need + 0.5, y = 1.75, yend = 1.75) +
  annotate("text", x = need / 2, y = 2.05, size = 3.2,
           label = sprintf("Labour majority: %d seats", need)) +
  annotate("text", x = need + 8, y = 1.75, size = 3, hjust = 0,
           label = sprintf("Tipping seat: Labour led by %.2f points", tip$signed)) +
  scale_fill_identity() +
  scale_x_continuous(breaks = c(1, need, 411, 650), expand = c(0, 0.5)) +
  scale_y_continuous(limits = c(0.5, 2.3), breaks = NULL) +
  labs(title = "Seats ordered by Labour's margin, from safest to lost",
       subtitle = "Tile color: the party that won the seat",
       x = "Seat, in order of Labour's signed margin", y = NULL,
       caption = "Source: House of Commons Library, 2024 general election (districts_votes).") +
  theme_polsci() +
  theme(panel.grid = element_blank())
```

![A strip of 650 thin tiles, one per seat, from the seats Labour won by
most on the left to the seats it lost by most on the right. Labour red
fills the first 411 tiles. Then the Conservative blue, Liberal Democrat
orange, Scottish National Party yellow and other colors of the seats
Labour lost follow. A vertical line marks the 326th seat, the tipping
seat, with a bracket above the first 326 labeled Labour
majority.](tipping-point_files/figure-html/strip-1.png)

## What this does not show

- Order is by one party’s margin. A strip for the Conservatives orders
  the same seats differently.
- The strip does not say how many votes moved a seat, or where they
  went: it is a ranking, and a swing is a what-if (see the swing curve).
- A tile is a seat, not a voter. Seats differ in size, and the colors
  say who won, not by how much.
