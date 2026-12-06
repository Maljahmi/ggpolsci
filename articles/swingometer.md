# Swingometer: a strip for print, a dial for the web

A swingometer shows what a uniform swing between two parties would do to
the seats. Its bands say, at each swing, who would have a majority and,
if nobody would, who would be the largest party. This article builds one
for Labour and the Conservatives from the 2024 UK result, with
[`swing_bands()`](https://maljahmi.github.io/ggpolsci/reference/swing_bands.md),
as a **strip** for print and as a half-circle **dial** for the web.

## The bands

``` r

bands <- swing_bands(districts_votes, "Lab", "Con", swing = seq(-15, 15, 0.25),
                     type = "uniform", exclude = c("SF", "Speaker"))
head(bands[, c("swing", "seats_a", "seats_b", "need", "band")], 3)
#>    swing seats_a seats_b need         band
#> 1 -15.00     137     418  322 Con majority
#> 2 -14.75     143     413  322 Con majority
#> 3 -14.50     148     406  322 Con majority
attr(bands, "type")
#> [1] "uniform"
```

A positive swing is towards Labour (`party_a`). Sinn Féin and the
Speaker are in `exclude`, so the majority line is the 322 seats of the
642 voting seats (excluding Sinn Féin and the Speaker), not the nominal
326. The needle of the data sits at a swing of 0, where Labour has 411
seats and the Conservatives 121, the real result.

The bands are runs of swings with the same label. Their edges, half a
step either side of the grid points, are what the strip and the dial
draw:

``` r

runs <- rle(as.character(bands$band))
end <- cumsum(runs$lengths)
start <- end - runs$lengths + 1
step <- 0.25
edges <- data.frame(band = runs$values,
                    from = bands$swing[start] - step / 2,
                    to = bands$swing[end] + step / 2)
edges$from[1] <- min(bands$swing)
edges$to[nrow(edges)] <- max(bands$swing)
edges <- edges[!is.na(edges$band), ]
fills <- c(party_colors("Lab", country = "GBR"),
           party_colors("Lab", country = "GBR", tint = 0.55),
           party_colors("Con", country = "GBR", tint = 0.55),
           party_colors("Con", country = "GBR"))
names(fills) <- levels(bands$band)
edges$fill <- fills[edges$band]
# dark text on the two light tints, white on the two solid bands
edges$text <- ifelse(edges$band %in% levels(bands$band)[2:3], "#1A1A1A", "white")
edges
#>                 band    from      to    fill    text
#> 1       Con majority -15.000 -10.375 #0087DC   white
#> 2 Con largest (hung) -10.375  -7.625 #8CC9EF #1A1A1A
#> 3 Lab largest (hung)  -7.625  -4.625 #EF9C9A #1A1A1A
#> 4       Lab majority  -4.625  15.000 #DC241F   white
```

## What the model says at the observed swing

``` r

uk <- subset(elections_example, country == "GBR")
change <- data.frame(party = uk$party, share_now = uk$vote_share,
                     share_before = uk$vote_share_prev)
obs <- swing(change, "Lab", "Con")$swing
lab_move <- uk$vote_share[uk$party == "Lab"] - uk$vote_share_prev[uk$party == "Lab"]
con_move <- uk$vote_share[uk$party == "Con"] - uk$vote_share_prev[uk$party == "Con"]
```

Between 2019 and 2024 the Butler swing from the Conservatives to Labour
was 10.7 points (from
[`swing()`](https://maljahmi.github.io/ggpolsci/reference/swing.md)):
Labour +1.5, the Conservatives -19.9. A swing is a summary, not a flow
of voters; most of what the Conservatives lost did not go to Labour.
Here the 2024 results are swung back uniformly by that amount, and the
seats are compared with the actual 2019 seats on the old boundaries.
This is a hindcast run backwards: the shares it implies are not the 2019
shares, so the two sets of seats are not expected to match.

``` r

back <- swing_bands(districts_votes, "Lab", "Con", swing = -obs,
                    exclude = c("SF", "Speaker"))
actual <- c(Lab = uk$seats_prev[uk$party == "Lab"],
            Con = uk$seats_prev[uk$party == "Con"])
c(model_Lab = back$seats_a, model_Con = back$seats_b, actual)
#> model_Lab model_Con       Lab       Con 
#>       214       330       202       365
unique(uk$basis_prev)
#> [1] "actual (2019 boundaries)"
```

Swung back, the 2024 seats give the Conservatives 330 and Labour 214;
the actual 2019 result was 365 and 202 (Labour without the Speaker, who
is his own row). They do not match, and they should not: the 2019 seats
are on the old boundaries, the reversed shares are not the 2019 shares,
and a uniform swing ignores the third parties. The comparison is a check
on the size of the swing, not a test of the model.

## The strip (print)

The strip is the print default: plain
[`coord_cartesian()`](https://ggplot2.tidyverse.org/reference/coord_cartesian.html),
the band names inside the bands, and the needles above.

``` r

now <- bands[bands$swing == 0, ]
ggplot(edges) +
  geom_rect(aes(xmin = from, xmax = to, ymin = 0, ymax = 1, fill = fill),
            colour = "white", linewidth = 0.4) +
  geom_text(aes(x = (from + to) / 2, y = 0.5, label = gsub(" ", "\n", band), colour = text),
            size = 2.5, fontface = "bold", lineheight = 0.9) +
  annotate("segment", x = 0, xend = 0, y = -0.05, yend = 1.2, linewidth = 0.8) +
  annotate("text", x = 0.3, y = 1.3, size = 3, vjust = 0, hjust = 0,
           fontface = "bold",
           label = sprintf("2024 result: Lab %d, Con %d", now$seats_a, now$seats_b)) +
  annotate("segment", x = -obs, xend = -obs, y = -0.05, yend = 1.2,
           linewidth = 0.8, linetype = "22") +
  annotate("text", x = -14.8, y = 1.3, size = 3, vjust = 0, hjust = 0,
           label = sprintf("2024 seats, swing run backwards: Lab %d, Con %d\n(actual 2019, old boundaries: Lab %d, Con %d)",
                           back$seats_a, back$seats_b, actual[["Lab"]], actual[["Con"]])) +
  scale_fill_identity() + scale_colour_identity() +
  scale_x_continuous(breaks = seq(-15, 15, 5), expand = c(0.01, 0),
                     labels = function(x) ifelse(x == 0, "0", sprintf("%+d", as.integer(x)))) +
  scale_y_continuous(breaks = NULL, limits = c(-0.05, 1.9)) +
  labs(title = "Who would have a majority? Uniform Labour-Conservative swing, 2024 seats",
       x = "Swing, in points: negative to the Conservatives, positive to Labour", y = NULL,
       caption = paste0("Source: House of Commons Library (districts_votes). ",
                        "Type of swing: uniform two-party (Butler). A mechanical what-if, not a forecast.")) +
  theme_polsci() +
  theme(panel.grid = element_blank())
```

![A horizontal strip of four colored bands along a swing axis from 15
points to the Conservatives on the left to 15 points to Labour on the
right. From the left: Conservative blue for a Conservative majority, a
lighter blue for Conservatives largest in a hung parliament, a lighter
red for Labour largest, and Labour red for a Labour majority, which
covers the right of the strip. A solid needle at 0 is labeled with the
real 2024 seats. A dashed needle near 11 points to the Conservatives,
inside the Conservative majority band, is labeled with the model seats
at the observed swing next to the actual 2019
seats.](swingometer_files/figure-html/strip-1.png)

## The dial (web)

The same bands on a half circle:
`coord_radial(start = -pi / 2, end = pi / 2)` turns the swing axis into
an angle, so a swing of -15 sits at the left end and +15 at the right.

``` r

ggplot(edges) +
  geom_rect(aes(xmin = from, xmax = to, ymin = 0, ymax = 1, fill = fill),
            colour = "white", linewidth = 0.4) +
  annotate("segment", x = 0, xend = 0, y = 0, yend = 1, linewidth = 1) +
  annotate("segment", x = -obs, xend = -obs, y = 0, yend = 1,
           linewidth = 0.8, linetype = "22") +
  annotate("text", x = 0, y = 1.18, size = 3, label = "2024") +
  annotate("text", x = -obs, y = 1.15, size = 3, hjust = 1,
           label = "swung\nback", lineheight = 0.9) +
  scale_fill_identity() +
  scale_x_continuous(limits = c(-15, 15), breaks = seq(-15, 15, 5), expand = c(0, 0),
                     labels = function(x) ifelse(x == 0, "0", sprintf("%+d", as.integer(x)))) +
  scale_y_continuous(limits = c(0, 1.3), breaks = NULL, expand = c(0, 0)) +
  coord_radial(start = -pi / 2, end = pi / 2, inner.radius = 0.35, expand = FALSE) +
  labs(title = "Labour-Conservative swing",
       subtitle = "Uniform two-party swing, 2024 seats",
       x = NULL, y = NULL,
       caption = "Bands, left to right: Con majority, Con largest (hung),\nLab largest (hung), Lab majority.") +
  theme_polsci() +
  theme(panel.grid = element_blank(), axis.text.theta = element_text(size = 7),
        axis.ticks.theta = element_blank())
```

![A half-circle dial, a swingometer. The same four bands as the strip
run along the arc from the left end, 15 points to the Conservatives, to
the right end, 15 points to Labour. A solid needle points from the
center to the 2024 result near the top of the dial, in the Labour
majority band, and a dashed needle points to the model at the observed
swing, in the Conservative majority band near the left
end.](swingometer_files/figure-html/dial-1.png)

Text on a curved band is hard to read, so the dial names its bands in
the caption; the strip carries the names inside the bands.

## What this does not show

- Uniform two-party swing is a mechanical what-if, not a forecast. In
  2024 Reform UK was runner-up in 98 seats, and the model cannot move
  votes to or from it.
- Boundaries and parties change between elections. The hindcast applies
  a 2019-to-2024 swing, backwards, to 2024 seats; it is not a count of
  2019.
- A band says who has the most seats at a swing, not who governs: a hung
  parliament can still produce a government.
- A uniform swing is clamped at 0% and 100% of a party’s vote in each
  district and not renormalized, so seats at large swings (such as -15)
  rest on that clamp.
- The type of swing is part of the answer. With `type = "proportional"`
  the bands move.
