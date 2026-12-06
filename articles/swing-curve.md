# Swing curve: how safe is a majority?

A swing curve answers one question: if a party’s vote fell by a given
amount in every seat, how many seats would it keep? Where the curve
crosses the majority line is the party’s *cushion*. This article draws
the curve for Labour in the 2024 UK general election, with
[`seats_at_swing()`](https://maljahmi.github.io/ggpolsci/reference/seats_at_swing.md)
on `districts_votes` (the votes of every candidate in all 650
constituencies). Every number in the text is computed from the data.

## The curve

`type = "margin"` moves one party’s **lead** over its best rival by the
same number of points in every seat. A negative swing is a fall in the
lead. The result is the party’s seats at each swing, one row per swing,
and its attributes hold the total (650) and the majority line (326).

``` r

fall <- seq(0, 15, by = 0.01)            # points of lead lost in every seat
curve <- seats_at_swing(districts_votes, "Lab", swing = -fall, type = "margin")
curve$fall <- -curve$swing
need <- attr(curve, "need")              # 326 of 650
head(curve[, c("swing", "party", "seats", "type")], 3)
#>   swing party seats   type
#> 1  0.00   Lab   411 margin
#> 2 -0.01   Lab   411 margin
#> 3 -0.02   Lab   411 margin
```

A seat flips when the fall is bigger than its lead, so the curve drops
in steps. The cushion is the biggest fall that still leaves the
majority:

``` r

lab_now <- curve$seats[curve$fall == 0]
cushion <- max(curve$fall[curve$seats >= need])
lost_at_tip <- lab_now - need + 1        # losses that end the majority
cushion
#> [1] 8.62
```

Labour won 411 seats, 85 more than the 326 it needed. Its lead would
have to fall by more than 8.62 points, about 8.6, in every seat it won,
before it lost its majority. As a swing between two parties that is half
as much, about 4.3 points, because a swing of 1 point takes 1 point from
the winner and gives 1 to the runner-up.

``` r

lab_col <- party_colors("Lab", country = "GBR")
ggplot(curve, aes(fall, seats)) +
  annotate("rect", xmin = cushion, xmax = 15, ymin = 240, ymax = need,
           fill = "grey92") +
  geom_hline(yintercept = need, linetype = "22", linewidth = 0.4) +
  geom_step(colour = lab_col, linewidth = 1) +
  annotate("point", x = cushion, y = need, size = 2.8) +
  annotate("text", x = cushion + 0.3, y = need + 6, hjust = 0, size = 3,
           label = sprintf("Cushion: %.2f points", cushion)) +
  annotate("text", x = 15, y = need - 4, hjust = 1, vjust = 1, size = 3,
           colour = "grey35", label = "No majority") +
  annotate("text", x = 0.1, y = need + 6, hjust = 0, size = 3,
           label = sprintf("Nominal majority: %d of %d seats", need, attr(curve, "total"))) +
  scale_x_continuous(breaks = seq(0, 15, 5), expand = c(0, 0)) +
  coord_cartesian(ylim = c(240, 420)) +
  labs(title = sprintf("Labour's lead would have to fall by more than %.1f points", cushion),
       subtitle = "Labour seats left if its lead over the runner-up fell by the same amount in every seat",
       x = "Fall in Labour's lead over the runner-up, in percentage points",
       y = "Labour seats",
       caption = paste0("Source: House of Commons Library, 2024 general election (districts_votes).\n",
                        "A what-if: gains are not counted, and the nominal majority of 326 ignores ",
                        "Sinn Féin and the Speaker.")) +
  theme_polsci()
```

![A step curve of Labour's seats against the fall in its lead over the
runner-up, from 0 to 15 points. It starts at 411 seats and falls to the
dashed majority line of 326 seats at a fall of 8.62 points, marked with
a dot. Past that point the area below the line is shaded and labeled no
majority.](swing-curve_files/figure-html/plot-1.png)

The same number from the gallery’s hand-written cushion: the 86th
smallest Labour lead in `districts_example` is 8.62 points. The curve
agrees, because both read the same votes.

## What this does not show

- It is a what-if, not a forecast. A uniform fall in the lead is a
  mechanical assumption: real swings differ by region and by seat.
- Only the party’s own losses are counted. Where the votes go does not
  matter here, and seats it could gain are ignored for a fall.
- The majority line is nominal. Sinn Féin’s seven MPs do not take their
  seats and the Speaker does not vote, so a working majority is lower;
  [`swing_bands()`](https://maljahmi.github.io/ggpolsci/reference/swing_bands.md)
  takes `exclude =` for this.
- The cushion is a lead, not a swing between two parties. Halve it for
  the two-party swing.
