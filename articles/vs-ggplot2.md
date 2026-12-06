# ggpolsci compared with plain ggplot2

Every ggpolsci function builds on ggplot2, so nothing here needs
ggpolsci. The question is what it saves you. This article draws six
figures twice: once with plain ggplot2 and once with ggpolsci, from the
same data frame. Both versions run when this page is built, so what you
see is what the code gives.

How the lines are counted:
[`library()`](https://rdrr.io/r/base/library.html) calls and loading
data are not counted, and neither are blank lines and comments. The
count is made when this page is built, from the source of each chunk, so
it cannot drift from the code. Every line is at most 80 characters wide.
The plain ggplot2 versions are what a competent user would write to get
the same figure, with no extra code to make them look long. The figures
are the same kind of figure and not identical to the pixel: they differ
in details such as fonts and spacing.

## 1. Party-colored bars

The vote shares of six parties in the United Kingdom in 2024, in
left-right order.

``` r

uk <- subset(elections_example, country == "GBR" &
               party %in% c("Lab", "Con", "LD", "GP", "SNP", "Reform"))
```

Plain ggplot2:

``` r

lvl <- c("GP", "SNP", "LD", "Lab", "Con", "Reform")
ggplot(transform(uk, party = factor(party, levels = lvl)),
       aes(party, vote_share, fill = party)) +
  geom_col() +
  scale_fill_manual(values = c(GP = "#02A95B", SNP = "#FFF95D", LD = "#FAA61A",
                               Lab = "#DC241F", Con = "#0087DC",
                               Reform = "#12B6CF")) +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p1-plain-1.png)

ggpolsci:

``` r

ggplot(uk, aes(party_factor(party, country = "GBR"), vote_share,
               fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR") +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p1-pkg-1.png)

|  | Plain ggplot2 | ggpolsci |
|:---|:---|:---|
| Lines of code | 8 | 5 |
| What you must know or compute yourself | The hex code of each party (found one by one), and the left-right order of the parties. | Nothing: the colors have a source and a check date, the order is party_factor()’s, and the scale warns when two colors look alike. |

This pair is close to a tie on lines. The gain is not in the line count:
the colors come from a checked table (each has a source), the parties
run from left to right, and the scale tells you when the SNP yellow is
pale on white or two colors are hard to tell apart.

## 2. A seat chart

The Bundestag elected in 2025, 630 seats, in left-right order, with the
majority marked. This is the pair that shows the most.

``` r

de <- subset(elections_example, country == "DEU" & !lumped & seats > 0)
```

Plain ggplot2: you work out how many seats go in each row, put every
seat on its row, order the seats by angle so that each party gets a
wedge, and draw the circle without distortion.

``` r

lvl <- c("Linke", "B90/Gr", "SPD", "CDU", "CSU", "AfD", "SSW")
cols <- c(Linke = "#BE3075", `B90/Gr` = "#409A3C", SPD = "#E3000F",
          CDU = "#000000", CSU = "#008AC5", AfD = "#80CDEC", SSW = "#003C8F")
n <- sum(de$seats)
rows <- 10
r <- seq(1, 2.8, length.out = rows)
k <- round(n * r / sum(r))
k[rows] <- k[rows] + n - sum(k)
seat <- do.call(rbind, lapply(seq_len(rows), function(i)
  data.frame(r = r[i], a = pi * (1 - (seq_len(k[i]) - 0.5) / k[i]))))
seat <- seat[order(-seat$a), ]
de2 <- de[match(lvl, de$party), ]
seat$party <- factor(rep(de2$party, de2$seats), levels = lvl)
seat$x <- seat$r * cos(seat$a)
seat$y <- seat$r * sin(seat$a)
cut <- mean(seat$a[ceiling((n + 1) / 2) + 0:1])
ggplot(seat, aes(x, y, colour = party)) +
  geom_point(size = 2) +
  annotate("segment", x = 0.8 * cos(cut), y = 0.8 * sin(cut),
           xend = 3 * cos(cut), yend = 3 * sin(cut), linetype = 2) +
  annotate("text", x = 3 * cos(cut), y = 3.1 * sin(cut),
           label = "Majority: 316 of 630") +
  scale_colour_manual(values = cols, name = NULL) +
  coord_fixed() + theme_void() + theme(legend.position = "bottom")
```

![](vs-ggplot2_files/figure-html/p2-plain-1.png)

ggpolsci:

``` r

ggplot(de, aes(seats = seats, fill = party_factor(party, country = "DEU"))) +
  geom_parliament(majority = TRUE) +
  scale_fill_party(country = "DEU", name = NULL, check = FALSE) +
  theme_seats()
```

![](vs-ggplot2_files/figure-html/p2-pkg-1.png)

|  | Plain ggplot2 | ggpolsci |
|:---|:---|:---|
| Lines of code | 24 | 4 |
| What you must know or compute yourself | The geometry of a hemicycle (rows, radii, seats per row, angles), how to hand the seats to the parties in order, the majority seat, coord_fixed() and a blank theme, plus the hex codes. | Nothing: seats and the party colors are the aesthetics, and majority = TRUE finds the line. |

This is the headline pair. The plain version is only a long list of the
things a hemicycle needs. Nothing in it is hard, but each step is a
chance to get a wedge wrong, and it is a chart that people draw again
and again.

## 3. Party lifelines

The vote share of the six parties with the highest peak in the United
Kingdom, from 1945 to 2024, one line each, named at the end of the line.

Plain ggplot2: the data has the Conservatives’ vote on one row and their
seats on another in some years, and a party that was renamed has two
names, so you sum the rows by Party Facts ID and name the line yourself.
A party that did not stand in an election needs an empty row, or the
line runs straight across the gap.

``` r

uk <- subset(parlgov_elections, country == "GBR" & !lumped &
               election_date >= as.Date("1945-01-01"))
v <- aggregate(vote_share ~ partyfacts_id + election_date, uk, sum)
peak <- tapply(v$vote_share, v$partyfacts_id, max)
top <- as.numeric(names(sort(peak, decreasing = TRUE))[1:6])
grid <- expand.grid(partyfacts_id = top, election_date = unique(uk$election_date))
v <- merge(grid, v, all.x = TRUE)
ids <- c(`1567` = "Con", `1516` = "Lab", `1388` = "LD", `7364` = "Reform",
         `601` = "UKIP", `1794` = "GP")
v$party <- ids[as.character(v$partyfacts_id)]
ends <- do.call(rbind, lapply(split(na.omit(v), na.omit(v)$party),
                              function(d) d[which.max(d$election_date), ]))
ggplot(v, aes(election_date, vote_share, colour = party)) +
  geom_line() +
  geom_text(data = ends, aes(label = party), hjust = -0.2) +
  scale_colour_manual(values = c(Con = "#0087DC", Lab = "#DC241F",
                                 LD = "#FAA61A", Reform = "#12B6CF",
                                 UKIP = "#6D3177", GP = "#02A95B"),
                      guide = "none") +
  scale_x_date(expand = expansion(mult = c(0.02, 0.12))) +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p3-plain-1.png)

ggpolsci:

``` r

autoplot(party_history("GBR", from = 1945, top = 6)) +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p3-pkg-1.png)

|  | Plain ggplot2 | ggpolsci |
|:---|:---|:---|
| Lines of code | 21 | 2 |
| What you must know or compute yourself | That one party can sit on two rows, which ID names the same party, how to break a line where the party did not stand, where to put the end labels, and every hex code. | Nothing: rows are summed by Party Facts ID, lines break at gaps, the end labels keep clear of each other, and the colors come from the table. |

The plain version names the parties by hand, and it still leaves out
what
[`party_history()`](https://maljahmi.github.io/ggpolsci/reference/party_history.md)
does beyond this: `blocs =` to join the CDU and the CSU, leader lines
for labels that had to move, and the source line that says which years
are not from ParlGov.

## 4. The effective number of parties

The effective number of parties (Laakso and Taagepera 1979) of the votes
and of the seats in each German election since 1949.

Plain ggplot2: the formula is one line, and the rest is applying it to
every election.

``` r

de <- subset(parlgov_elections, country == "DEU" & !lumped &
               election_date >= as.Date("1949-01-01"))
enp <- function(x) 1 / sum((x / sum(x))^2)
res <- do.call(rbind, lapply(split(de, de$election_date), function(d)
  data.frame(election_date = d$election_date[1],
             votes = enp(d$vote_share[!is.na(d$vote_share)]),
             seats = enp(d$seats[!is.na(d$seats)]))))
ggplot(res, aes(election_date)) +
  geom_line(aes(y = votes, colour = "Votes")) +
  geom_line(aes(y = seats, colour = "Seats")) +
  labs(x = NULL, y = "Effective number of parties", colour = NULL) +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p4-plain-1.png)

ggpolsci:

``` r

autoplot(party_system("DEU", from = 1949)) +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p4-pkg-1.png)

|  | Plain ggplot2 | ggpolsci |
|:---|:---|:---|
| Lines of code | 12 | 2 |
| What you must know or compute yourself | The formula, that ParlGov leaves the vote or the seats of a party missing on some rows, and which rows are lumped (“others”) and must be left out. | Nothing: the data and the rows are matched for you, and blocs = joins parties such as the CDU and the CSU. |

The two versions give the same numbers for Germany since 1949 (checked
in this page: they agree). The formula is one line, `1 / sum(p^2)`, so
there is not much to save. What you get is the data, already in the
shape the formula needs, and the matching: in other countries a party’s
votes and seats can sit on rows with different names, and ggpolsci sums
them by Party Facts ID first.

## 5. Seat flow

Which seats of the UK changed hands between the notional 2019 result and
the 2024 election, by pairs of parties.

``` r

other <- c("TUV", "PPC")
uk19 <- constituency_winners[constituency_winners$country == "GBR", ]
uk24 <- transform(districts_example, id = ons_code)
uk19$winner[uk19$winner %in% other] <- "Other"
uk24$winner[uk24$winner %in% other] <- "Other"
```

Plain ggplot2: a flow chart needs a ribbon for every pair of parties,
which means building the polygons by hand (or another package). The
honest minimum is a matrix of the same flows, with a tile for each pair.

``` r

m <- merge(uk19[c("id", "winner")], uk24[c("id", "winner")], by = "id",
           suffixes = c("_2019", "_2024"))
flows <- as.data.frame(table(from = m$winner_2019, to = m$winner_2024))
ggplot(subset(flows, Freq > 0), aes(to, from, fill = Freq)) +
  geom_tile() +
  geom_text(aes(label = Freq), size = 3) +
  scale_fill_gradient(low = "grey90", high = "grey30", guide = "none") +
  scale_y_discrete(limits = rev) +
  labs(x = "2024", y = "2019") +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p5-plain-1.png)

ggpolsci:

``` r

autoplot(seat_flow(uk24, uk19, id, winner, country = "GBR"))
```

![](vs-ggplot2_files/figure-html/p5-pkg-1.png)

|  | Plain ggplot2 | ggpolsci |
|:---|:---|:---|
| Lines of code | 10 | 1 |
| What you must know or compute yourself | How to match the seats of two elections by id and count them for each pair of parties. The matrix has no ribbons, no party colors, no left-right order, no split between seats held and seats that changed hands, and no new or abolished seats. | Nothing: seats are matched by id, held seats are faint ribbons, seats that changed hands are in the color of the party that took them, and counts are on the ribbons. |

These two figures are not the same kind: a flow chart against a matrix.
The matrix is the most that is reasonable to write by hand. The ggpolsci
matrix is `autoplot(flow, type = "matrix")`, one more argument. The flow
chart is what most readers want, and it is the one that is long to build
in plain ggplot2.

## 6. A poll trend

A poll tracker for Germany with made-up polls: each poll as a faint
point, a smooth line for each party.

``` r

set.seed(2026)
parties <- c(SPD = 24, CDU = 28, AfD = 17, "B90/Gr" = 14, FDP = 6)
drift <- c(SPD = 4, CDU = -4, AfD = 3, "B90/Gr" = -3, FDP = 1)
dates <- sort(as.Date("2026-01-01") + sample(0:364, 40))
t <- as.numeric(dates - min(dates)) / 364
polls <- do.call(rbind, lapply(names(parties), function(p)
  data.frame(date = dates, party = p,
             share = parties[[p]] + drift[[p]] * t + rnorm(40, sd = 1.2))))
```

Plain ggplot2:

``` r

ggplot(polls, aes(date, share, colour = party)) +
  geom_point(alpha = 0.3) +
  geom_smooth(method = "loess", span = 0.3, se = FALSE) +
  scale_colour_manual(values = c(SPD = "#E3000F", CDU = "#000000",
                                 AfD = "#80CDEC", `B90/Gr` = "#409A3C",
                                 FDP = "#FFED00")) +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p6-plain-1.png)

ggpolsci:

``` r

ggplot(polls, aes(date, share, colour = party)) +
  geom_point(alpha = 0.3) +
  geom_smooth(method = "loess", span = 0.3, se = FALSE) +
  scale_colour_party(country = "DEU", by = "name") +
  theme_minimal()
```

![](vs-ggplot2_files/figure-html/p6-pkg-1.png)

|  | Plain ggplot2 | ggpolsci |
|:---|:---|:---|
| Lines of code | 7 | 5 |
| What you must know or compute yourself | The hex code of each party. | Nothing: the country says which parties are meant. |

Plain ggplot2 is just as good here. ggpolsci adds only the color scale,
and the scale is a one-line gain, not a different way of working. (The
yellow of the FDP is pale on white, which the scale would warn about.)

## Summary

| Figure                             | Plain ggplot2 | ggpolsci |
|:-----------------------------------|--------------:|---------:|
| 1\. Party-colored bars             |             8 |        5 |
| 2\. Seat chart (Bundestag 2025)    |            24 |        4 |
| 3\. Party lifelines (UK 1945-2024) |            21 |        2 |
| 4\. Effective number of parties    |            12 |        2 |
| 5\. Seat flow (UK 2019-2024)       |            10 |        1 |
| 6\. Poll trend                     |             7 |        5 |
| All six                            |            82 |       19 |

Lines of code, not counting
[`library()`](https://rdrr.io/r/base/library.html), loading data, blank
lines and comments. The longest line of any chunk above is 82
characters. Pair 5 compares a flow chart with a matrix, as explained
there.

## Where plain ggplot2 is just as good

- **A bar chart or a line chart with a few parties** (pairs 1 and 6). If
  you have your own colors, or the figure has two parties,
  [`scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
  is as short, and you control every hex code. The reason to use
  ggpolsci is the source of the colors and the check, not the typing.
- **A formula you already trust** (pair 4). The effective number of
  parties is one line. Write it yourself if you have the rows in the
  right shape.
- **Any chart with no party in it.** ggpolsci has nothing to add to a
  scatter plot of districts or a regression table.
- **A figure whose look is yours.**
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  and
  [`theme_seats()`](https://maljahmi.github.io/ggpolsci/reference/theme_seats.md)
  are small themes. If your journal or newsroom has a style, use that.
- **When you need a layout ggpolsci does not make.** The package draws
  semicircles, grids, benches and bars. For another shape, such as a
  circle with a hole or a parliament drawn by hand, write the geometry
  yourself.

ggpolsci is a good fit when the work is the part that repeats: the seats
of a hemicycle, the colors of 1,360 parties, lifelines over many
elections, and the checks around them. For packages that draw
parliaments with their own approaches, see the related packages in the
[README](https://github.com/Maljahmi/ggpolsci#related-packages).
