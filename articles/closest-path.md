# The closest path to flipping the Electoral College

How close was the 2024 presidential election? One answer asks for the
fewest voters who would have had to switch for the loser to reach 270
electoral votes.
[`closest_flip()`](https://maljahmi.github.io/ggpolsci/reference/closest_flip.md)
finds that set of states exactly. It is a covering knapsack (the least
total cost for at least 44 more electoral votes), not a list of the
closest states: the states with the fewest voters to switch per elector
are not always the best set.

The name is “closest path”, and it is not a price: no campaign moves
votes state by state with perfect knowledge, swings are correlated, and
the popular vote and faithless electors are ignored. It is also not the
tipping-point state, which is a different idea.

## The data and the call

`us_president_2024` has one row per state and DC. Maine and Nebraska
give their district electors to the district winners, and those stay as
cast (Maine 1 Democratic and 1 Republican, Nebraska 1 Democratic and 2
Republican), so `ev_flip` counts only the electors that follow the
statewide vote and `fixed_ev` carries the fixed ones.

``` r

d <- us_president_2024
held <- c(Democratic = sum(d$ev_fixed_dem), Republican = sum(d$ev_fixed_rep))
p <- closest_flip(d, state, ev_flip, margin, winner, fixed_ev = held)
attr(p, "start_ev")
#> Republican Democratic 
#>        312        226
p[p$chosen, c("state", "ev", "margin_votes", "cost")]
#>   state ev margin_votes  cost
#> 1    WI 10        29397 14699
#> 4    MI 15        80103 40052
#> 7    PA 19       120266 60134
```

The cost of a state is `floor(margin / 2) + 1`: the voters who would
have to switch sides for the loser to lead. The closest path moves
114,885 voters, which is 0.07 percent of the 155,410,204 votes cast, and
gives the Democratic side 270 electoral votes.

## The chart

States by cost, closest first, with the closest path filled. The label
of a chosen state is the Democratic side’s electoral votes once that
state has flipped, in the order of the chart.

``` r

top <- head(p, 16)
top$state <- factor(top$state, levels = rev(top$state))
top$lab <- ifelse(top$chosen, paste0(top$state, ": ", top$ev, " EV, total ", top$cum_ev_chosen), NA)
red <- suppressMessages(party_colors("Republican", country = "USA"))
ggplot(top, aes(cost, state, fill = chosen)) +
  geom_col(width = 0.75) +
  geom_text(aes(label = lab), hjust = -0.05, size = 3, na.rm = TRUE) +
  scale_fill_manual(values = c(`TRUE` = unname(red), `FALSE` = "#E9C9CA"), guide = "none") +
  scale_x_continuous(breaks = seq(0, 150000, by = 50000), labels = function(x) format(x, big.mark = ",", scientific = FALSE), expand = expansion(mult = c(0, 0.45))) +
  labs(title = "The closest path to 270 for the 2024 loser",
       subtitle = sprintf("%d states, %s voters switching sides; Democratic electors %d to %d",
                          sum(p$chosen), format(attr(p, "total_cost"), big.mark = ","),
                          attr(p, "start_ev")[["Democratic"]], attr(p, "total_ev")),
       x = "Voters who would have to switch (half the margin, plus one)", y = NULL,
       caption = paste0("A lower bound, not a campaign plan: states do not swing one by one.\n",
                        "Maine and Nebraska district electors fixed as cast. Votes: MIT Election Data and Science Lab (CC0).")) +
  theme_polsci() +
  theme(plot.caption = element_text(hjust = 0, size = 7),
        plot.margin = margin(6, 16, 6, 6))
```

![A horizontal bar chart of the 16 Republican-won states that cost the
fewest voters to flip, closest at the top. The bars of the states in the
closest path (Pennsylvania, Wisconsin and Michigan) are filled in
Republican red; the others are pale. A label on each filled bar gives
the Democratic electoral votes after that flip, ending at
270.](closest-path_files/figure-html/chart-1.png)

Besides color, the closest path is the set of dark bars, and each of
them is labeled with its state, its electors and the running total; the
pale bars are the states left out, so the chart reads in grayscale.

A path that ends at exactly 269 electors does not reach 270, because a
tie goes to the House, so it is not counted as a flip. If the two sides
held 269 each,
[`closest_flip()`](https://maljahmi.github.io/ggpolsci/reference/closest_flip.md)
would refuse the input.

## Notes

- A missing margin is an error, since no state can be priced without it.
- Cost can instead count new voters (the margin plus one); the function
  prices switchers, and the chart says so.
- The same call works on any two-party, winner-take-all contest with
  units that carry weights: give `ev` the weight and `fixed_ev` the
  weight each side has outside the rows.
