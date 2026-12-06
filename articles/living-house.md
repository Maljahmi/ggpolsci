# A living House: all 435 districts, swing by swing

This is the per-seat parliament of [the UK
article](https://maljahmi.github.io/ggpolsci/articles/living-parliament.md)
applied to the US House: one dot for each of the 435 districts of 2024,
kept in place by its id (`"AL-01"`, and `"AK-AL"` for a state with one
seat) from one swing to the next. The data is `us_house_2024`, from the
MIT Election Data and Science Lab (CC0).

Read it with three cautions in mind.

- **A uniform swing is a thought experiment.** It moves the same number
  of points in every district. Real swings differ between states and
  between districts, and nobody is forecasting anything here.
- **The district lines are those of 2024.** Many states drew new lines
  for 2022 and some again for 2024, so a district id does not mean the
  same place in other years. Follow a district through a swing, never
  across elections or a redistricting.
- **Dots are not places.** Districts are laid out by party block, not on
  a map.

## The data: who wins each district at a swing

`us_house_2024` has one row per district.
`seats_at_swing(by = "district")` needs one row per candidate, so the
Democrat, the Republican and everybody else are three rows each. The
`uncontested` districts stay in the data, but `hold` keeps them where
they are: a uniform swing would otherwise hand a party votes it never
had (in Washington’s 4th district two Republicans ran, and a swing of 5
points away from the Republicans would give the seat to a write-in
candidate).

``` r

h <- us_house_2024
table(h$winner)
#> 
#> Dem Rep 
#> 215 220
sum(h$uncontested)
#> [1] 37

# One row per candidate. FL-20 and OK-03 have no counted votes (NA); they are
# held, so their winner gets one vote and the numbers are never used.
long <- function(d) {
  d$dem[is.na(d$dem)] <- as.integer(d$winner[is.na(d$dem)] == "Dem")
  d$rep[is.na(d$rep)] <- as.integer(d$winner[is.na(d$rep)] == "Rep")
  d$other[is.na(d$other)] <- 0L
  data.frame(id = rep(d$id, 3), party = rep(c("Dem", "Rep", "Other"), each = nrow(d)),
             votes = c(d$dem, d$rep, d$other), held = rep(d$uncontested, 3),
             stringsAsFactors = FALSE)
}
lg <- long(h)
swing_house <- function(swings) {
  s <- seats_at_swing(lg, c("Dem", "Rep"), swings, type = "uniform",
                      by = "district", id = "id", hold = lg$held)
  s$uncontested <- s$id %in% h$id[h$uncontested]
  s
}
swings <- c(-5, 0, 5)
d <- swing_house(swings)
stopifnot(all(d$winner %in% c("Dem", "Rep")))
tapply(d$changed, d$swing, sum)
#> -5  0  5 
#> 46  0 22
```

The swing is “uniform”: at +5, the Democrats gain 5 points of the vote
in each district and the Republicans lose 5; at -5 it goes the other
way. A swing of 0 is the actual 2024 result in all 435 districts, which
the check below confirms. The shares are shares of the votes cast for a
candidate: the blank, void, over- and under-votes of the source file are
not counted as votes for anyone.

**The 37 uncontested districts do not move.** The source file lists them
where the winner had no candidate of the other major party against them,
or no count was reported. With no opponent there is nobody to swing
votes to, so they are held and the chart does not call a changed seat
there. A real contest in such a seat could go the other way; this chart
cannot say so.

``` r

base <- d[d$swing == 0, ]
stopifnot(nrow(base) == 435, !any(base$changed),
          all(base$winner == h$winner[match(base$id, h$id)]),
          sum(base$winner == "Rep") == 220, sum(base$winner == "Dem") == 215)
```

## Labels on the blocks

A chart that depends on color alone fails in print and for readers who
cannot tell red from blue, so each block carries its party’s name and
its seats. This small helper places a label just outside the arc, at the
middle of the block. It merges parties with fewer than 2% of the seats
into one “Others” label, and leaves a group that is still too small
without a label.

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

## Small multiples for print

Print gets three panels, not a film: a swing of -5 (toward the
Republicans), the actual result, and +5 (toward the Democrats). The
districts that change hands stay in full color with a thin dark outline,
and the panel titles count them; the districts that do not change are
faded. Each party’s closest districts sit at the edge facing the other
party, so a district that flips moves a short way.

Besides color, three things carry the meaning: the label on each block,
the dark outline and full strength of a district that changes hands (a
faded dot is unchanged), and the position of a block (Democrats left,
Republicans right). In grayscale the changed districts are the dark
ones.

``` r

d$winner <- factor(d$winner, levels = c("Dem", "Rep"))
d$key <- ifelse(is.na(d$margin), 100, d$margin)
d$key <- ifelse(d$winner == "Dem", -d$key, d$key)
n_flip <- tapply(d$changed, d$swing, sum)
d$panel <- factor(d$swing, levels = swings, labels = c(
  paste0("-5 (toward Republicans): ", n_flip[["-5"]], " seats change"),
  "0: the 2024 result",
  paste0("+5 (toward Democrats): ", n_flip[["5"]], " seats change")))
names_us <- c(Dem = "Democrats", Rep = "Republicans")
lab <- do.call(rbind, lapply(seq_along(swings), function(i) {
  counts <- table(d$winner[d$swing == swings[i]])
  cbind(arc_labels(counts, names_us[names(counts)], lean = 0.15), panel = levels(d$panel)[i])
}))
lab$panel <- factor(lab$panel, levels = levels(d$panel))

ggplot(d, aes(fill = winner, id = id, rank = key, alpha = changed,
              colour = changed, linewidth = changed)) +
  geom_parliament() +
  geom_text(data = lab, aes(x, y, label = label, hjust = hjust, vjust = vjust),
            inherit.aes = FALSE, size = 2.5, lineheight = 0.9) +
  facet_wrap(~ panel, nrow = 1) +
  scale_fill_party(country = "USA", check = FALSE, guide = "none") +
  scale_alpha_manual(values = c(`FALSE` = 0.5, `TRUE` = 1), guide = "none") +
  scale_colour_manual(values = c(`FALSE` = "white", `TRUE` = "grey25"), guide = "none") +
  scale_linewidth_manual(values = c(`FALSE` = 0.2, `TRUE` = 0.12), guide = "none") +
  coord_fixed(clip = "off") +
  expand_limits(x = c(-1.2, 1.2), y = 1.22) +
  labs(title = "The House under a uniform swing, 2024 districts",
       subtitle = "Democrats left, Republicans right. Seats by party block, not by place. Districts that change hands are in full color, outlined.",
       caption = paste0("Swing: points of the vote moved between the Democratic and the Republican ",
                        "candidate in every district.\nA mechanical what-if, not a forecast. ",
                        sum(h$uncontested), " uncontested seats do not move. 2024 district lines.")) +
  theme_void(base_size = 9) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(size = 7.5),
        plot.caption = element_text(hjust = 0, size = 7),
        strip.text = element_text(margin = margin(t = 6, b = 2)),
        plot.margin = margin(4, 4, 4, 4))
```

![](living-house_files/figure-html/small-multiples-1.png)

## The same data, animated

`transition_states(frame)` tweens each district from its place at one
swing to its place at the next, because `id` is the same in every state.
The animation runs on the 2024 lines only. The labels name the blocks
and move with them.

``` r

steps <- seq(-5, 5, by = 2.5)
a <- swing_house(steps)
a$winner <- factor(a$winner, levels = c("Dem", "Rep"))
a$key <- ifelse(is.na(a$margin), 100, a$margin)
a$key <- ifelse(a$winner == "Dem", -a$key, a$key)
a$frame <- ifelse(a$swing == 0, "The 2024 result",
                  sprintf("Swing of %.1f points to the %s", abs(a$swing),
                          ifelse(a$swing < 0, "Republicans", "Democrats")))
a$frame <- factor(a$frame, levels = unique(a$frame[order(a$swing)]))
alab <- do.call(rbind, lapply(seq_along(steps), function(i) {
  counts <- table(a$winner[a$swing == steps[i]])
  cbind(arc_labels(counts, names_us[names(counts)], with_seats = FALSE, lean = 0.15),
        frame = a$frame[a$swing == steps[i]][1])
}))
```

``` r

p <- ggplot(a, aes(fill = winner, id = id, rank = key)) +
  geom_parliament() +
  geom_text(data = alab, aes(x, y, label = label, hjust = hjust, vjust = vjust),
            inherit.aes = FALSE, size = 3) +
  scale_fill_party(country = "USA", check = FALSE, guide = "none") +
  coord_fixed(clip = "off") +
  expand_limits(x = c(-1.2, 1.2), y = 1.22) +
  labs(title = "{closest_state}",
       subtitle = "Seats by party block, not by place. A what-if on 2024 lines, not a forecast.") +
  theme_void(base_size = 10) +
  transition_states(frame, 2, 1) +
  ease_aes("cubic-in-out")
animate(p, nframes = 60, fps = 10, width = 700, height = 340, units = "px",
        res = 96, renderer = gifski_renderer())
```

![](living-house_files/figure-html/animation-1.gif)

## Fragility: the districts decided by under 5 points

Map `marginal` and the close districts become rings: the fill is mixed
toward the paper and the outline keeps the party’s color, so the shape
carries the information and the chart still reads in grayscale. The cut
here is a lead under 5 points of the district’s votes. The uncontested
seats are never rings, and the margin says nothing about the chance that
a district flips. The key in the middle of the arc says which is which,
and the blocks are labeled, so the shape of the dot and the name of the
block carry the meaning when color does not.

``` r

now <- d[d$swing == 0, ]
now$marginal <- !now$uncontested & now$margin < 5
c(under_5 = sum(now$marginal), under_2 = sum(!now$uncontested & now$margin < 2))
#> under_5 under_2 
#>      38      11
now_lab <- arc_labels(table(now$winner), names_us, lean = 0.15)

ggplot(now, aes(fill = winner, id = id, rank = key, marginal = marginal)) +
  geom_parliament() +
  geom_text(data = now_lab, aes(x, y, label = label, hjust = hjust, vjust = vjust),
            inherit.aes = FALSE, size = 3, lineheight = 0.9) +
  # the key, inside the arc
  annotate("point", x = -0.27, y = c(0.28, 0.14), shape = 21, size = 3.2,
           fill = c("grey35", "white"), colour = "grey35", stroke = c(0.3, 1)) +
  annotate("text", x = -0.2, y = c(0.28, 0.14), hjust = 0, size = 2.8,
           label = c("5+ points", "under 5 points")) +
  scale_fill_party(country = "USA", check = FALSE, guide = "none") +
  coord_fixed(clip = "off") +
  expand_limits(x = c(-1.2, 1.2), y = 1.22) +
  labs(title = "Size of majority, 2024",
       subtitle = paste0("Rings: districts won by under 5 points (", sum(now$marginal),
                         " of 435). Seats by party block, not by place."),
       caption = paste0(sum(h$uncontested), " uncontested seats are plain dots. 2024 district lines.")) +
  theme_void(base_size = 10) +
  theme(plot.title = element_text(face = "bold"),
        plot.caption = element_text(hjust = 0, size = 7))
```

![](living-house_files/figure-html/fragility-1.png)
