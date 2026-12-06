# A threshold ladder: how far a party is from each vote that matters

A majority is not the only number that counts in the US Congress.
Cloture needs three-fifths of the Senate, and a veto override, a
constitutional amendment, a conviction and an expulsion need two-thirds.
`chamber_thresholds` lists each rule with the clause of the Constitution
or the Senate rule that sets it, and
[`threshold_gaps()`](https://maljahmi.github.io/ggpolsci/reference/threshold_gaps.md)
gives each party’s distance to each number.

``` r

chamber_thresholds[, c("chamber", "rule", "seats_at_full_membership", "source")]
#>    chamber                                   rule seats_at_full_membership
#> 1   Senate            Majority of the full Senate                       51
#> 2   Senate                 Cloture on legislation                       60
#> 3   Senate                     Override of a veto                       67
#> 4   Senate           Conviction after impeachment                       67
#> 5   Senate Proposal of a constitutional amendment                       67
#> 6   Senate                  Expulsion of a member                       67
#> 7    House             Majority of the full House                      218
#> 8    House                     Override of a veto                      290
#> 9    House Proposal of a constitutional amendment                      290
#> 10   House                  Expulsion of a member                      290
#>                                                                                                                           source
#> 1  U.S. Constitution, Art. I, s. 5, cl. 1 (a majority is a quorum); Art. I, s. 3, cl. 4 (the Vice President's tie-breaking vote)
#> 2                                                                           Standing Rules of the Senate, Rule XXII, paragraph 2
#> 3                                                                                         U.S. Constitution, Art. I, s. 7, cl. 2
#> 4                                                                                         U.S. Constitution, Art. I, s. 3, cl. 6
#> 5                                                                                                      U.S. Constitution, Art. V
#> 6                                                                                         U.S. Constitution, Art. I, s. 5, cl. 2
#> 7                                                                U.S. Constitution, Art. I, s. 5, cl. 1 (a majority is a quorum)
#> 8                                                                                         U.S. Constitution, Art. I, s. 7, cl. 2
#> 9                                                                                                      U.S. Constitution, Art. V
#> 10                                                                                        U.S. Constitution, Art. I, s. 5, cl. 2
```

## The distance to each number

The seat counts below are an illustration, a 53-47 Senate and a 220-215
House. Replace them with the counts of the day. Put a caucus together
first, for example the independents who sit with a party.

``` r

seats <- list(
  Senate = c(Republican = 53, Democratic = 47),
  House = c(Republican = 220, Democratic = 215))
gaps <- do.call(rbind, lapply(names(seats), function(ch) threshold_gaps(seats[[ch]], ch)))
gaps[gaps$party == "Republican", c("chamber", "rule", "need", "gap", "has")]
#>    chamber                                   rule need gap   has
#> 1   Senate            Majority of the full Senate   51  -2  TRUE
#> 3   Senate                 Cloture on legislation   60   7 FALSE
#> 5   Senate                     Override of a veto   67  14 FALSE
#> 7   Senate           Conviction after impeachment   67  14 FALSE
#> 9   Senate Proposal of a constitutional amendment   67  14 FALSE
#> 11  Senate                  Expulsion of a member   67  14 FALSE
#> 13   House             Majority of the full House  218  -2  TRUE
#> 15   House                     Override of a veto  290  70 FALSE
#> 17   House Proposal of a constitutional amendment  290  70 FALSE
#> 19   House                  Expulsion of a member  290  70 FALSE
```

A positive `gap` is the number of seats still needed; 0 or less means
the party has the rule alone.

## The ladder

A seat bar with the largest party first and a line through the seat that
reaches each number. Rules that need the same number share one line. The
labels sit above the bar, each at its own height so that close lines
(51, 60 and 67 in the Senate) do not collide, and the text under each
bar says how far each party is from each number. The parties are named
on the bars, and the lines are dashed and labeled with their numbers, so
the chart needs no color to be read: the party names, the seat counts
and the numbers on the lines carry the meaning.

``` r

bars <- do.call(rbind, lapply(names(seats), function(ch) {
  data.frame(chamber = ch, party = names(seats[[ch]]), seats = unname(seats[[ch]]),
             total = sum(seats[[ch]]))
}))
bars$party <- factor(bars$party, levels = c("Republican", "Democratic"))
bars$chamber <- factor(bars$chamber, levels = c("Senate", "House"))
# the name and the seats on each bar, centered on the party's block
bars$start <- ave(bars$seats, bars$chamber, FUN = function(v) cumsum(v) - v)
bars$mid <- bars$start + bars$seats / 2
bars$label <- paste(bars$party, bars$seats)

ct <- chamber_thresholds
ct$kind <- ifelse(ct$fraction == 0.5, "majority",
                  ifelse(ct$fraction == 0.6, "cloture", "two-thirds"))
lines_ <- unique(ct[, c("chamber", "seats_at_full_membership", "kind")])
lines_$chamber <- factor(lines_$chamber, levels = levels(bars$chamber))
lines_ <- lines_[order(lines_$chamber, lines_$seats_at_full_membership), ]
lines_$x <- lines_$seats_at_full_membership - 0.5
# one line of text, "60 cloture", at its own height above the bar
lines_$label <- paste(lines_$seats_at_full_membership, lines_$kind)
lines_$y <- 1.55 + 0.32 * (ave(seq_len(nrow(lines_)), lines_$chamber, FUN = seq_along) - 1)

# what each party lacks: "7 short of 60" for each number it does not reach
gap_text <- function(ch, party) {
  g <- gaps[gaps$chamber == ch & gaps$party == party, ]
  g <- g[!duplicated(g$need), ]
  g <- g[order(g$need), ]
  has <- g$has
  parts <- ifelse(has, paste0("has ", g$need), paste0(g$gap, " short of ", g$need))
  paste0(party, ": ", paste(parts, collapse = "; "))
}
ends <- unique(bars[, c("chamber", "total")])
ends$label <- vapply(seq_len(nrow(ends)), function(i) {
  ch <- as.character(ends$chamber[i])
  paste(vapply(names(seats[[ch]]), gap_text, "", ch = ch), collapse = "\n")
}, "")

lead <- gaps[gaps$party == "Republican" & gaps$chamber == "Senate", ]
ggplot(bars, aes(seats = seats, fill = party, y = chamber, total = total)) +
  geom_seatbar(colour = "white", linewidth = 0.5) +
  # a white line under the dashes, so they show on the dark bars too
  geom_segment(data = lines_, aes(x = x, xend = x, y = 0.55, yend = y),
               colour = "white", linewidth = 1.2, inherit.aes = FALSE) +
  geom_segment(data = lines_, aes(x = x, xend = x, y = 0.55, yend = y),
               linetype = "dashed", linewidth = 0.4, inherit.aes = FALSE) +
  geom_text(data = lines_, aes(x = x, y = y, label = label),
            inherit.aes = FALSE, size = 3, vjust = -0.3) +
  geom_text(data = bars, aes(x = mid, y = chamber, label = label), colour = "white",
            fontface = "bold", size = 3, inherit.aes = FALSE) +
  geom_text(data = ends, aes(x = total, y = 0.5, label = label), hjust = 1, vjust = 1,
            size = 2.8, lineheight = 1.05, inherit.aes = FALSE) +
  facet_wrap(~ chamber, ncol = 1, scales = "free") +
  scale_fill_party(country = "USA", name = NULL, check = FALSE, guide = "none") +
  scale_y_discrete(expand = expansion(add = c(0.9, 1.5))) +
  coord_cartesian(clip = "off") +
  labs(title = "How far the largest party is from each threshold",
       subtitle = sprintf("Illustrative counts. In the Senate the Republican side has %d over a majority, is %d short of cloture and %d short of two-thirds.",
                          -lead$gap[1], lead$gap[2], lead$gap[3]),
       caption = paste0("Rules as of ", format(chamber_thresholds$as_of[1]),
                        "; thresholds of members present assume full attendance.\n",
                        "Cloture on nominations and reconciliation bills do not need 60.")) +
  theme_void(base_size = 10) +
  theme(strip.text = element_text(face = "bold", hjust = 0),
        plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(size = 8, margin = margin(b = 6)),
        plot.caption = element_text(hjust = 0, size = 7, margin = margin(t = 6)),
        plot.margin = margin(6, 10, 6, 10))
```

![Two seat bars, the Senate above and the House below, each with the
Republican seats in red on the left and the Democratic seats in blue on
the right, named on the bars. In the Senate, dashed vertical lines mark
51 (majority), 60 (cloture) and 67 (two-thirds), each labeled above the
bar at its own height; the red bar passes 51 and stops short of 60. In
the House, lines mark 218 (majority) and 290 (two-thirds); the red bar
passes 218 and stops short of 290. Text under each bar gives each
party's gap to each
number.](threshold-ladder_files/figure-html/ladder-1.png)

## Cautions

- The numbers are at full membership. A vacancy or an absence changes a
  majority, and two-thirds of those present is below 67 or 290 when
  members stay away; read the `caveat` column.
- 60 is not universal: cloture on nominations is a simple majority, and
  reconciliation avoids the filibuster. Precedents can change any of
  this, which is why the caption names the date.
- With a 50-50 Senate the Vice President’s vote decides, so 50 senators
  plus the Vice President also carry a vote. The table counts 51 and
  says so in its caveat; do not call 50 and 51 both “a majority” on one
  chart.
