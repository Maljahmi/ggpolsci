# A median line: the seat in the middle of the parliament

The package does not turn a party order into a scale, and the scores in
`party_table` are ParlGov’s expert placements, not a measure for every
chart. A median line is still easy to draw with a grid parliament: put
the parties in a conventional left-to-right order and the majority line
falls at the median seat, since the middle of the seats is also the
majority line.
[`median_party()`](https://maljahmi.github.io/ggpolsci/reference/median_party.md)
names the party that holds it.

Three things to say on the chart. The order is conventional and
contestable (where do the Greens, the SNP and the Liberal Democrats
sit?), so it is a list you give and not a metric scale. A median seat
describes the median member, not the median voter, and needs one
dimension and one fixed order (Black 1948). And the seats of parties
left out of the order are left out of the line.

## The order and the median

``` r

u <- subset(elections_example, country == "GBR" & seats > 0)
ord <- c("SF", "GP", "Plaid", "SNP", "Lab", "SDLP", "LD", "All", "Con",
         "UUP", "DUP", "TUV", "Reform")
u <- u[u$party %in% ord, ]
u <- u[order(match(u$party, ord)), ]
u$party <- factor(u$party, levels = ord)
m <- median_party(u, party, seats, order = ord)
m[, c("party", "seats", "median_seat", "split")]
#>   party seats median_seat split
#> 1   Lab   411         322 FALSE
total <- sum(u$seats)
```

`Independent` (6 seats) and `Speaker` (1) are not in the order, so the
line is the middle of the other 643 seats.

## The chart

The strip is a grid parliament, fourteen seats high, with the parties in
the order above. The rule marks the median seat and is labeled above the
strip, with the party that holds it. The parties are named under the
strip, and the small ones are put together as “Others”; so the meaning
does not rest on color: the position along the strip is the order, the
label names each block, and the rule and its label mark the median.

``` r

rows <- 14
counts <- setNames(u$seats, as.character(u$party))
lay <- parliament_layout(counts, rows = rows, type = "grid")
med <- m$median_seat
mx <- lay$x[med]
# a party code under each block of at least 1.5% of the seats; smaller parties next
# to each other are one "Others" block, and a block still too small has no label
show <- c(Lab = "Labour", LD = "Lib Dem", Con = "Conservative")
small <- counts / total < 0.015
run <- cumsum(c(TRUE, !small[-1] | !small[-length(small)]))
lab <- do.call(rbind, lapply(split(seq_along(counts), run), function(k) {
  n <- sum(counts[k])
  if (n / total < 0.015) return(NULL)
  name <- if (length(k) == 1L) names(counts)[k] else "Others"
  data.frame(label = paste0(name, "\n", n),
             x = mean(range(lay$x[lay$party %in% names(counts)[k]])))
}))
who <- show[[as.character(m$party)]]

ggplot(u, aes(seats = seats, fill = party)) +
  geom_parliament(type = "grid", rows = rows) +
  annotate("segment", x = mx, xend = mx, y = 0.2, yend = rows + 1.1, linewidth = 0.7) +
  annotate("point", x = mx, y = rows + 1.1, shape = 25, fill = "black", size = 2.6) +
  annotate("text", x = mx, y = rows + 2, fontface = "bold", size = 3.2,
           label = sprintf("Median seat: %d of %d (%s)", med, total, who)) +
  geom_text(data = lab, aes(x = x, y = -0.2, label = label), vjust = 1, size = 2.8,
            lineheight = 0.9, inherit.aes = FALSE) +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  coord_fixed(clip = "off") +
  expand_limits(y = c(-2.2, rows + 2.6)) +
  labs(title = paste0("The median seat is ", who, "'s"),
       caption = paste0("Parties in conventional left-to-right order, not a measured scale. ",
                        "Independents and the Speaker are left out (", 650 - total, " seats).")) +
  theme_void(base_size = 9) +
  theme(plot.title = element_text(face = "bold"),
        plot.caption = element_text(hjust = 0, size = 7),
        plot.margin = margin(4, 4, 4, 4))
```

![A grid of 643 dots, fourteen rows high, the parties in a conventional
left-to-right order from the small left parties (Others) on the left,
through Labour in red, the Liberal Democrats, to the Conservatives in
blue and the small right parties on the right. Under the strip each
block is named with its seats. A vertical rule through the Labour block
is labeled Median seat, 322 of 643,
Labour.](median-line_files/figure-html/chart-1.png)

With an even number of seats there is no single middle seat: the 650
seats of the House of Commons have two, 325 and 326. The chart above
leaves out 7 seats and has 643, so it has one, the 322nd. The table
above says which party holds it, and `split` is `TRUE` when the two
middle seats belong to different parties.

## Reference

Black, D. (1948). On the rationale of group decision-making. *Journal of
Political Economy* 56(1), 23-34.
