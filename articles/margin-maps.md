# Margin maps: the real 2024 UK result, and a map of made-up results

A margin map colors each district in its winner’s party color and shades
it by how close the race was: the closer the race, the lighter the
shade. This article draws two. The first uses the real result of the
2024 general election in the United Kingdom, from `districts_example`.
The second is a map of North Carolina with **made-up results**: its
winners and margins are random numbers, there only to show how
[`geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) works,
and they say nothing about any election.

## Every seat of the 2024 UK election (real results)

`districts_example` holds the real result of each of the 650
constituencies at the general election of 4 July 2024, from the House of
Commons Library: the winner, the runner-up and their shares of the valid
votes.

``` r

uk <- districts_example
head(uk[, c("constituency", "region", "winner", "runner_up",
            "winner_share", "runner_up_share")])
#>                         constituency     region winner runner_up winner_share
#> 1                   Aberafan Maesteg      Wales    Lab    Reform        49.89
#> 2                     Aberdeen North   Scotland    SNP       Lab        34.52
#> 3                     Aberdeen South   Scotland    SNP       Lab        32.83
#> 4 Aberdeenshire North and Moray East   Scotland    SNP       Con        35.23
#> 5                 Airdrie and Shotts   Scotland    Lab       SNP        51.47
#> 6                          Aldershot South East    Lab       Con        40.71
#>   runner_up_share
#> 1           20.93
#> 2           30.34
#> 3           24.72
#> 4           32.77
#> 5           30.88
#> 6           29.01
```

### From vote shares to a margin

The margin is the gap between the winner and the runner-up, in
percentage points. With vote shares in percent, subtract them:

``` r

uk$gap <- uk$winner_share - uk$runner_up_share
head(uk[, c("constituency", "winner_share", "runner_up_share", "gap", "margin")])
#>                         constituency winner_share runner_up_share   gap margin
#> 1                   Aberafan Maesteg        49.89           20.93 28.96  28.96
#> 2                     Aberdeen North        34.52           30.34  4.18   4.18
#> 3                     Aberdeen South        32.83           24.72  8.11   8.11
#> 4 Aberdeenshire North and Moray East        35.23           32.77  2.46   2.47
#> 5                 Airdrie and Shotts        51.47           30.88 20.59  20.58
#> 6                          Aldershot        40.71           29.01 11.70  11.71
```

`districts_example` already has a `margin` column, computed from the
votes rather than from the rounded shares, so the two differ by at most
0.01 points. The margin keeps two decimals, so that no seat changes bin
at the default breaks through rounding. Use `margin` here. Shares
written as proportions (0.43 rather than 43) must be multiplied by 100
first;
[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
gives a message when every margin is 1 or less.

### Winner and bin in one value

[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
joins the winner and the margin bin into one value. The default bins are
“under 5”, “5 to 10” and “10 or more” points.

``` r

uk$result <- party_margin(uk$winner, uk$margin)
head(uk$result)
#> [1] Lab|10 or more SNP|under 5    SNP|5 to 10    SNP|under 5    Lab|10 or more
#> [6] Lab|10 or more
#> 45 Levels: All|under 5 All|5 to 10 All|10 or more Con|under 5 ... UUP|10 or more
```

### Every seat as a tile

A map of the UK draws big rural seats large and city seats small. Here
each seat gets one tile instead. The independents, the Speaker and the
TUV are not in the party table (they are not parties, or have no Party
Facts entry), so they are grouped as “Other” before plotting.
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
puts the winners in left-right order. Each region is a row: its seats
run by winner, from left to right, and by margin within each winner, the
closest first.

``` r

uk$winner[uk$winner %in% c("Independent", "Speaker", "TUV")] <- "Other"
uk$winner <- party_factor(uk$winner, country = "GBR")
#> party_factor(): 1 party not found: Other. Check the spelling; ?party_table says which parties are included.
#> ℹ This message is shown once per session.
#> 4 parties (All, DUP, Reform, SF) have family-level left-right scores, not expert scores; their order may not be meaningful.
uk$result <- party_margin(uk$winner, uk$margin)

uk <- uk[order(uk$region, uk$winner, uk$margin, method = "radix"), ]
uk$seat <- ave(seq_len(nrow(uk)), uk$region, FUN = seq_along)
uk$region <- factor(uk$region,
                    levels = rev(sort(unique(uk$region), method = "radix")))

ggplot(uk, aes(seat, region, fill = result)) +
  geom_tile(height = 0.8) +
  scale_fill_party_margin(country = "GBR") +
  labs(x = "Seats", y = NULL) +
  theme_minimal() +
  theme(legend.key.size = unit(9, "pt"), legend.text = element_text(size = 7),
        legend.title = element_text(size = 8), panel.grid = element_blank())
#> scale_fill_party_margin(): 1 party not found: Other. Check the spelling; ?party_table says which parties are included.
#> scale_fill_party_margin(): the map has 13 winning parties, so the legend is long. Think about grouping the small parties as "Other" before calling party_margin().
#> scale_fill_party_margin(): some colors may be hard to tell apart: Con 10 or more and UUP 10 or more look alike with protanopia (distance 2.6); Plaid under 5 and the unknown color look alike with protanopia (distance 2.8); and 65 more; run check_colorblind() for the list. Shades cannot separate parties that look alike with color blindness. Add direct labels, set colors by hand with a manual scale, or use `check = FALSE`.
```

![Tiles for all 650 UK seats of 2024, one row per region. In each row
the seats form blocks by winning party, in left-right order, and within
each block they run from the closest race, in a light shade, to the
safest, in the full or a darker party color. Labour red fills most of
the English rows, Conservative blue follows it, and the Liberal
Democrats' orange blocks are clear in the South East and South West. The
legend has one row per party with three shades each, plus a gray row for
Other.](margin-maps_files/figure-html/tiles-1.png)

[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
and the scale each printed messages:

- “Other” is not a party in the table. Its seats get shades of gray, one
  per bin, so their margins still show.
- The seats have 13 winners, so the legend is long. For a smaller
  legend, group more of the small parties as “Other”.
- The readability check names shades that look alike. With 13 winners
  times 3 bins, some do, and several pairs look alike with color
  blindness. Shades cannot fix that. Direct labels or fewer parties can,
  and `check = FALSE` turns the message off.

### The legend

The legend has one row per party, in the left-right order of
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md).
Its keys run from the closest bin on the left to the safest on the
right, so each column is one bin, and the party name labels the last
key. The default title, “Winning margin (points)” on two lines, does not
name the bins; give your own with `name =` if the reader needs them. A
seat with an `NA` margin gets a flat gray key of its own, alone in the
last row and with no label, so the other columns stay packed; the
default title then gains a line that names it, such as “pale gray: no
margin”.

Lighter always means closer within a party, which keeps the map readable
in grayscale and print. A light party color has no room to lighten, so
it gets darker shades for its safer seats. The Liberal Democrats’ own
orange marks their “5 to 10” seats (11 of them), and their 51 safe seats
are a darker orange-brown. So the full party color does not always mean
“safe”.

The scale’s legend draws every key, also for a bin in which a party won
no seat (ggplot2 4.0 would otherwise leave that key empty). Set the
title with `name =` in the scale: the scale sets its own title, and a
scale’s title beats one given with
[`labs()`](https://ggplot2.tidyverse.org/reference/labs.html).

### A real map

`ons_code` is the ONS code of each constituency, such as “E14001063”. It
joins to the `PCON24CD` column of the ONS “Westminster Parliamentary
Constituencies (July 2024)” boundaries, which you can read with
[`sf::st_read()`](https://r-spatial.github.io/sf/reference/st_read.html)
and draw with
[`geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) as
below. The package ships no boundaries.

## A map of made-up results

**The results in this section are made up.** The 100 counties of North
Carolina, from a file that comes with sf, stand in for districts. The
winners and margins are random numbers for the Democratic and Republican
parties of the party table.

``` r

nc <- sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)

set.seed(2026)
nc$winner <- sample(c("Dem", "Rep"), nrow(nc), replace = TRUE)
nc$margin <- round(rexp(nrow(nc), rate = 1 / 10), 1)   # made up
nc$result <- party_margin(nc$winner, nc$margin)
table(nc$result)
#> 
#>    Dem|under 5    Dem|5 to 10 Dem|10 or more    Rep|under 5    Rep|5 to 10 
#>             18              8             27             18              9 
#> Rep|10 or more 
#>             20
```

``` r

ggplot(nc) +
  geom_sf(aes(fill = result), colour = "white", linewidth = 0.2) +
  scale_fill_party_margin(country = "USA") +
  theme_void() +
  theme(legend.position = "bottom", legend.title.position = "top")
```

![A map of North Carolina's 100 counties with made-up results, each
county in one of three blue shades for Democratic or three red shades
for Republican wins, lighter for closer made-up margins. The legend at
the bottom has a row for each
party.](margin-maps_files/figure-html/nc-map-1.png)

The two parties’ colors are far apart and so are their shades, so the
scale gives no message here.

## Reading a margin map

- The margin does not show who came second, or the winner’s share. A
  3-point win over Reform and a 3-point win over the Conservatives get
  the same shade, and a seat in the safest bin can be won on 35% of the
  vote. Map `runner_up` or `winner_share` to show those.
- The margin is not the swing needed. If votes move only between the
  first two, a seat changes hands at a swing of about half its margin: a
  10-point seat needs a 5-point swing.
- Some seats are not contested by the main parties, such as the
  Speaker’s seat (Chorley: 60.6 points over the Greens). Their margin
  says nothing about competition, but they look safe; set it to `NA` to
  show such a seat in the flat “no margin” gray.
- In list PR and mixed systems, the color shows the party with the most
  votes in the district, which need not win the seat, or more seats than
  the runner-up. In Germany in 2025, 23 candidates who won the most
  first votes in their constituency got no seat, because their party’s
  second votes did not cover them.
- The bins are not the “lean”, “likely” and “safe” ratings of
  forecasters (such as the Cook Political Report); they describe a
  result that is already known.
- In Australia, the AEC’s margin is the winner’s two-candidate-preferred
  share minus 50, half the gap between the final two candidates. Double
  it for a gap comparable to a UK margin.
- In two-round systems, use the margin of the deciding round.
- A margin map loses the winner in grayscale, because the bins differ in
  lightness and the parties differ in hue.
- Large rural districts outweigh dense cities on a map. A hex or tile
  chart, like the one above, can read better for seats.
