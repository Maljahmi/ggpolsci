# A living parliament: every seat, swing by swing

[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
has a per-seat mode. Give it one row per seat, map `id` to a key that
never changes (the constituency code) and every seat keeps its identity
from one swing to the next: the dot of Aberafan Maesteg is the same dot
in every panel and in every frame of an animation. Two more optional
aesthetics tune the chart: `rank` orders the seats inside a party block,
and `marginal` draws close seats as rings.

Three habits keep it honest. A swing is a mechanical what-if, not a
forecast, so say which swing it is. Seats are laid out by party block,
not by place, so a dot is not a constituency on a map. And the seat
total never changes: a seat that nobody holds is a row of its own with a
party called “Vacant”.

## The data: who wins each seat at a swing

`seats_at_swing(by = "district")` returns one row per seat and swing:
the winner, the runner-up, the margin in points of the valid votes, and
whether the winner differs from the result at a swing of 0.

``` r

swings <- c(-5, 0, 5)
d <- seats_at_swing(districts_votes, c("Lab", "Con"), swings,
                    type = "uniform", by = "district")
head(d, 3)
#>   swing  ons_code winner runner_up    margin changed
#> 1    -5 W07000081    Lab    Reform 23.958188   FALSE
#> 2    -5 S14000060    SNP       Lab  9.181019   FALSE
#> 3    -5 S14000061    SNP       Con  3.443198   FALSE
# how many seats change hands at each swing
tapply(d$changed, d$swing, sum)
#>  -5   0   5 
#> 106   0  77
```

The swing is “uniform”: at -5, Labour loses 5 points and the
Conservatives gain 5 in every seat (the Butler swing). The other
candidates stay where they are, so a third party that was within the
swing of the losing party wins the seat. A swing of 0 gives the actual
2024 result in all 650 seats, which the code checks:

``` r

base <- d[d$swing == 0, ]
stopifnot(all(base$winner == districts_example$winner[
  match(base$ons_code, districts_example$ons_code)]))
```

## Small multiples for print

Print gets three panels, not a film: -5, 0 and +5, side by side. The
seats that change hands stay in full color with a thin dark outline, and
the panel titles count them; the seats that do not change are faded. The
seat that changes keeps its place in its block, sorted by `rank`: the
rule below puts Labour’s closest seats at the edge facing the parties it
would lose to, and every other party’s closest seats at the edge facing
Labour, so a seat that flips moves a short way.

Besides color, three things carry the meaning: the label on each block
(party and seats, with the small parties together as “Others”), the dark
outline and full strength of a seat that changes hands (a faded dot is
unchanged), and the position of each block from left to right. In
grayscale the changed seats are the dark ones. Parties that are not in
`party_table` (the TUV, the Workers Party of Britain, the Speaker and
independents) are drawn in the fallback gray and sit in the “Others”
label.

This helper places the labels. It merges the parties with fewer than 2%
of the seats into one “Others” label, and leaves a group that is still
too small without a label.

``` r

arc_labels <- function(counts, display = names(counts), min_share = 0.02,
                       with_seats = TRUE, r = 1.1, lean = 0.5) {
  total <- sum(counts)
  small <- counts / total < min_share
  run <- cumsum(c(TRUE, !small[-1] | !small[-length(small)]))
  ang <- with(parliament_layout(counts), atan2(y, x))
  who <- parliament_layout(counts)$party
  rows <- lapply(split(seq_along(counts), run), function(k) {
    seats <- sum(counts[k])
    if (seats / total < min_share) return(NULL)
    mid <- mean(range(ang[who %in% names(counts)[k]]))
    name <- if (length(k) == 1L) display[k] else "Others"
    data.frame(label = if (with_seats) paste0(name, "\n", seats) else name,
               x = r * cos(mid), y = r * sin(mid),
               hjust = 0.5 - lean * cos(mid), vjust = 0.5 - 0.5 * sin(mid))
  })
  do.call(rbind, rows)
}
```

``` r

party_order <- c("Lab", "LD", "Con", "Reform", "SNP", "GP", "Plaid", "SF",
                 "DUP", "SDLP", "All", "TUV", "UUP", "WPB", "Speaker",
                 "Independent")
d$winner <- factor(d$winner, levels = party_order)
d$key <- ifelse(d$winner == "Lab", -d$margin, d$margin)
n_flip <- tapply(d$changed, d$swing, sum)
d$panel <- factor(d$swing, levels = swings, labels = c(
  paste0("-5: ", n_flip[["-5"]], " seats change"),
  "0: the 2024 result",
  paste0("+5: ", n_flip[["5"]], " seats change")))
lab <- do.call(rbind, lapply(seq_along(swings), function(i) {
  counts <- table(d$winner[d$swing == swings[i]])
  cbind(arc_labels(counts, lean = 0.3), panel = levels(d$panel)[i])
}))
lab$panel <- factor(lab$panel, levels = levels(d$panel))

ggplot(d, aes(fill = winner, id = ons_code, rank = key, alpha = changed,
              colour = changed, linewidth = changed)) +
  geom_parliament() +
  geom_text(data = lab, aes(x, y, label = label, hjust = hjust, vjust = vjust),
            inherit.aes = FALSE, size = 2.4, lineheight = 0.9) +
  facet_wrap(~ panel, nrow = 1) +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  scale_alpha_manual(values = c(`FALSE` = 0.5, `TRUE` = 1), guide = "none") +
  scale_colour_manual(values = c(`FALSE` = "white", `TRUE` = "grey25"),
                      guide = "none") +
  scale_linewidth_manual(values = c(`FALSE` = 0.2, `TRUE` = 0.12), guide = "none") +
  coord_fixed(clip = "off") +
  expand_limits(x = c(-1.35, 1.35), y = 1.4) +
  labs(title = "Labour and the Conservatives, uniform swing",
       subtitle = "Seats by party block, not by place. Seats that change hands are in full color, outlined.",
       caption = paste0("Swing: points moved from Labour to the Conservatives ",
                        "(+5: the other way) in every seat.\nA mechanical ",
                        "what-if on the 2024 constituency results, not a forecast.")) +
  theme_void(base_size = 9) +
  theme(plot.title = element_text(face = "bold"),
        plot.caption = element_text(hjust = 0, size = 7),
        strip.text = element_text(margin = margin(t = 6, b = 2)),
        plot.margin = margin(4, 4, 4, 4))
```

![](living-parliament_files/figure-html/small-multiples-1.png)

The same chart at the width of a single column (3.5 inches) needs the
caption dropped and two panels instead of three; keep the dots larger
than the outline, or the outline swallows them. The labels carry the
party names, so no legend is needed.

## The same data, animated

`transition_states(frame)` tweens each seat from its place at one swing
to its place at the next, because `id` makes the seat’s key the same in
every state. Use fine steps: the fill of a seat that changes party
passes through in-between colors, and a short step keeps that to a few
frames. The block labels move with the blocks.

``` r

steps <- seq(-5, 5, by = 2.5)
a <- seats_at_swing(districts_votes, c("Lab", "Con"), steps,
                    type = "uniform", by = "district")
a$winner <- factor(a$winner, levels = party_order)
a$key <- ifelse(a$winner == "Lab", -a$margin, a$margin)
a$frame <- ifelse(a$swing == 0, "The 2024 result",
                  sprintf("Swing of %.1f points to %s", abs(a$swing),
                          ifelse(a$swing < 0, "the Conservatives", "Labour")))
a$frame <- factor(a$frame, levels = unique(a$frame[order(a$swing)]))
alab <- do.call(rbind, lapply(seq_along(steps), function(i) {
  counts <- table(a$winner[a$swing == steps[i]])
  cbind(arc_labels(counts, with_seats = FALSE, lean = 0.3),
        frame = a$frame[a$swing == steps[i]][1])
}))
```

``` r

p <- ggplot(a, aes(fill = winner, id = ons_code, rank = key)) +
  geom_parliament() +
  geom_text(data = alab, aes(x, y, label = label, hjust = hjust, vjust = vjust),
            inherit.aes = FALSE, size = 3) +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  coord_fixed(clip = "off") +
  expand_limits(x = c(-1.3, 1.3), y = 1.22) +
  labs(title = "{closest_state}",
       subtitle = "Seats by party block, not by place. A what-if, not a forecast.") +
  theme_void(base_size = 10) +
  transition_states(frame, 2, 1) +
  ease_aes("cubic-in-out")
animate(p, nframes = 60, fps = 10, width = 700, height = 340, units = "px",
        res = 96, renderer = gifski_renderer())
```

![](living-parliament_files/figure-html/animation-1.gif)

## Fragility: how close is every seat?

The fragility style is not a new function: map `marginal` to a number
from 0 to 1 (or to `TRUE` and `FALSE`) and a close seat becomes a ring,
its fill mixed to the paper and its outline kept in the party’s color. A
ring whose party color is too pale to show against the paper gets an ink
edge instead. The shape carries the information, so the chart reads in
grayscale and in a PDF: the key in the middle of the arc says which dot
is which, and the blocks are labeled by name. You pick the cut: here a
majority under 5 points of the valid votes. The margin is in points of
the valid votes, not in votes, and says nothing about the chance that a
seat flips.

``` r

now <- d[d$swing == 0, ]
now$marginal <- now$margin < 5
c(under_5 = sum(now$marginal), under_2 = sum(now$margin < 2))
#> under_5 under_2 
#>     115      46
now_lab <- arc_labels(table(now$winner),
                      c(Lab = "Labour", LD = "Lib Dem", Con = "Conservative"),
                      lean = 0.4)

ggplot(now, aes(fill = winner, id = ons_code, rank = key, marginal = marginal)) +
  geom_parliament() +
  geom_text(data = now_lab, aes(x, y, label = label, hjust = hjust, vjust = vjust),
            inherit.aes = FALSE, size = 3, lineheight = 0.9) +
  # the key, inside the arc
  annotate("point", x = -0.27, y = c(0.28, 0.14), shape = 21, size = 3.2,
           fill = c("grey35", "white"), colour = "grey35", stroke = c(0.3, 1)) +
  annotate("text", x = -0.2, y = c(0.28, 0.14), hjust = 0, size = 2.8,
           label = c("5+ points", "under 5 points")) +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  coord_fixed(clip = "off") +
  expand_limits(x = c(-1.4, 1.4), y = 1.22) +
  labs(title = "Size of majority, 2024",
       subtitle = paste0("Rings: seats won by under 5 points of the valid votes (",
                         sum(now$marginal), " of 650). Seats by party block, not by place.")) +
  theme_void(base_size = 10) +
  theme(plot.title = element_text(face = "bold"))
```

![](living-parliament_files/figure-html/fragility-1.png)

## Where every vote went

[`vote_use()`](https://maljahmi.github.io/ggpolsci/reference/vote_use.md)
sorts each party’s votes into three kinds. In every district the winner
needed one vote more than the runner-up (`needed`); the rest of the
winner’s votes are `surplus`; every vote for a candidate who did not win
is `lost`. The kinds add up to the party’s votes, and the function
checks it.

``` r

u <- vote_use(districts_votes, ons_code, party, votes)
u$lost_share <- round(100 * u$lost / u$votes, 1)
head(u[, c("party", "seats", "votes", "needed", "surplus", "lost", "lost_share")], 4)
#>    party seats   votes  needed surplus    lost lost_share
#> 1    Lab   411 9708716 4387297 3210671 2110748       21.7
#> 2    Con   121 6828925 1625718  494390 4708817       69.0
#> 3 Reform     5 4117610   62928   17442 4037240       98.0
#> 4     LD    72 3519143 1022490  594372 1902281       54.1
```

Reform UK won 5 seats with 4.1 million votes, and 98 in 100 of its votes
are lost by this rule. Labour’s split is 45 needed, 33 surplus and 22
lost. These are counts by one rule, not a judgement of waste: the
efficiency gap counts the winner’s votes above 50% plus one, which gives
other numbers, and the two should not share a chart.

Each bar is one party’s votes. Besides color, the shade carries the
meaning (dark is needed, mid is surplus, pale is lost, as the key says),
and the party names sit under the bars.

``` r

l <- vote_use(districts_votes, ons_code, party, votes, shape = "long")
l <- l[l$party %in% c("Lab", "Con", "LD", "Reform", "SNP", "GP"), ]
l$party <- factor(l$party, levels = unique(l$party))
ggplot(l, aes(party, share, fill = party, alpha = kind)) +
  geom_col(position = position_fill(reverse = TRUE), width = 0.8) +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  scale_alpha_manual(values = c(needed = 1, surplus = 0.55, lost = 0.2),
                     name = NULL) +
  scale_y_continuous(labels = scales::percent_format(), expand = expansion(mult = c(0, 0.02))) +
  labs(x = NULL, y = "Share of the party's votes",
       title = "Where every vote went, 2024",
       subtitle = "Needed, surplus and lost votes of each party, by one rule",
       caption = attr(u, "rule")) +
  theme_polsci() +
  theme(plot.caption = element_text(hjust = 0, size = 7))
```

![](living-parliament_files/figure-html/vote-use-plot-1.png)

## The median seat

There is no geom for a median line;
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)
names the party, and the order of parties on a left-right line is a
contested claim. [A median
line](https://maljahmi.github.io/ggpolsci/articles/median-line.md) draws
the seat in the middle of the parliament, with the parties in the
conventional order, and says where the order is a choice.
