# Chart gallery

ggpolsci gives `ggplot2` charts the colors that parties really use
(keyed by Party Facts IDs), seat charts for parliaments and councils,
coalition arithmetic and color-blind checks. Every chart on this page
uses the package’s own color scales and real election results that ship
with it (`elections_example`: the 2024 UK and 2025 German elections, the
parties that won seats; `districts_example`: all 650 UK seats of 2024),
unless its title says **made-up**. Run the house-style chunk first;
after it, the code under each chart makes that chart. Sources and
licences are listed at the end.

## The 2024 UK election on one page

The three panels are charts from the sections below, put together with
`patchwork`; the code is under [Poster code](#poster-code) at the end.

![](gallery_files/figure-html/poster-1.png)

## House style (run this first)

Lato on a warm paper background, a headline that states the finding, and
direct labels instead of legends. Party colors always come from the
package scales; only the paper, ink and grays are chosen here. Besides
ggpolsci and ggplot2 the code uses **patchwork**, **systemfonts** and
**colorspace**; the charts were drawn with the **ragg** device (for the
Lato font), and the map needs **sf**.

``` r

library(ggpolsci)
```

``` r

library(ggplot2)
library(patchwork)

house_font <- if ("Lato" %in% systemfonts::system_fonts()$family) "Lato" else "sans"
house <- list(bg = "#FAF7F2",     # warm paper
              ink = "#141414",    # titles, key numbers
              text = "#3D3D3D",   # subtitles, labels
              muted = "#6E6E6E",  # axis text, captions
              grid = "#E3E0D8")   # grid lines

theme_house <- function(base_size = 11, grid = "y") {
  t <- theme_polsci(base_size = base_size, base_family = house_font,
                    ink = house$ink, paper = house$bg) +
    theme(
      panel.grid       = element_blank(),
      plot.title = element_text(face = "bold", size = rel(1.55), colour = house$ink,
                                hjust = 0, margin = margin(t = 10, b = 4), lineheight = 1.05),
      plot.subtitle = element_text(size = rel(1.0), colour = house$text, hjust = 0,
                                   margin = margin(b = 14), lineheight = 1.2),
      plot.caption = element_text(size = rel(0.72), colour = house$muted, hjust = 0,
                                  margin = margin(t = 12), lineheight = 1.2),
      plot.title.position = "plot", plot.caption.position = "plot",
      axis.text  = element_text(colour = house$muted, size = rel(0.85)),
      axis.title = element_text(colour = house$muted, size = rel(0.85)),
      axis.ticks = element_blank(),
      strip.text = element_text(face = "bold", colour = house$ink, hjust = 0,
                                size = rel(0.95), margin = margin(b = 3)),
      legend.position = "top", legend.justification = "left",
      legend.title = element_text(colour = house$text, size = rel(0.85)),
      legend.text  = element_text(colour = house$text, size = rel(0.85)),
      plot.margin = margin(14, 18, 10, 18))
  gl <- element_line(colour = house$grid, linewidth = 0.35)
  if (grid %in% c("y", "xy")) t <- t + theme(panel.grid.major.y = gl)
  if (grid %in% c("x", "xy")) t <- t + theme(panel.grid.major.x = gl)
  t
}

# Text in a party's color: darken it until it reads on the paper (3:1)
house_ink <- function(col, min_ratio = 3) {
  lum <- function(h) {
    v <- grDevices::col2rgb(h)[, 1] / 255
    v <- ifelse(v <= 0.03928, v / 12.92, ((v + 0.055) / 1.055)^2.4)
    sum(c(0.2126, 0.7152, 0.0722) * v)
  }
  ratio <- function(a, b) (max(lum(a), lum(b)) + 0.05) / (min(lum(a), lum(b)) + 0.05)
  vapply(col, function(h) {
    k <- 0
    while (ratio(h, house$bg) < min_ratio && k < 20) {
      h <- colorspace::darken(h, 0.08, space = "HLS"); k <- k + 1
    }
    h
  }, character(1), USE.NAMES = FALSE)
}

# White or near-black text on top of a fill
house_on <- function(fill) {
  v <- grDevices::col2rgb(fill) / 255
  v <- ifelse(v <= 0.03928, v / 12.92, ((v + 0.055) / 1.055)^2.4)
  ifelse(colSums(c(0.2126, 0.7152, 0.0722) * v) > 0.35, house$ink, "white")
}

# Short English names for labels (label_party("english") gives the long
# official names). GP is the Green Party of England and Wales only.
party_names <- c(Lab = "Labour", Con = "Conservative", LD = "Lib Dem", SNP = "SNP",
                 Reform = "Reform UK", GP = "Green (England & Wales)",
                 Plaid = "Plaid Cymru", SF = "Sinn Féin", DUP = "DUP", SDLP = "SDLP",
                 All = "Alliance", UUP = "UUP", Other = "Other", CDU = "CDU",
                 CSU = "CSU", AfD = "AfD", SPD = "SPD", "B90/Gr" = "Greens",
                 Linke = "Linke", SSW = "SSW")

# Independents, the Speaker and TUV have the same gray: count them as "Other"
as_other <- function(x) ifelse(x %in% c("Independent", "Speaker", "TUV"), "Other", x)

src_uk <- "Source: House of Commons Library, 2024 general election results (Open Parliament Licence v3.0)"
src_de <- "Source: Die Bundeswahlleiterin, Bundestag election 2025 (dl-de/by-2-0)"

# Draw a chart with a short rule above the title, starting at its left edge.
house_draw <- function(p) {
  grid::grid.newpage()
  grid::pushViewport(grid::viewport())
  print(p, newpage = FALSE)
  th <- if (inherits(p, "patchwork")) p$patches$annotation$theme else p$theme
  m <- th$plot.margin
  left <- if (length(m) == 4) grid::convertWidth(m[4], "pt") else grid::unit(18, "pt")
  grid::grid.lines(x = grid::unit.c(left, left + grid::unit(40, "pt")),
                   y = grid::unit(1, "npc") - grid::unit(5, "pt"),
                   gp = grid::gpar(col = house$ink, lwd = 4.5, lineend = "butt"))
  grid::popViewport()
  invisible(p)
}
knit_print.ggplot <- function(x, ...) house_draw(x)  # in R Markdown; in a script call house_draw(p)
```

## Seats and votes

### The House of Commons

``` r

uk <- subset(elections_seats, country == "GBR")
lab_votes <- uk$vote_share[uk$party == "Lab"]
n_ind <- uk$seats[uk$party == "Independent"]
n_sf <- uk$seats[uk$party == "SF"]
# seats that do not vote: the Speaker, three deputy speakers and Sinn Fein
n_nv <- uk$seats[uk$party == "Speaker"] + 3 + n_sf
uk$party <- as_other(uk$party)
uk <- aggregate(seats ~ party, data = uk, FUN = sum)
uk$party_f <- party_factor(uk$party, country = "GBR")
uk <- uk[order(uk$party_f), ]
n_lab <- uk$seats[uk$party == "Lab"]
lab_seats <- 100 * n_lab / sum(uk$seats)

# where each party sits on the arc (the same layout geom_parliament() uses)
lay <- parliament_layout(setNames(uk$seats, uk$party))
ang <- tapply(atan2(lay$y, lay$x), lay$party, mean)
uk$angle <- ang[uk$party]
uk$col <- party_colors(uk$party, country = "GBR")
uk$ink <- house_ink(uk$col)

# big parties: labels outside the arc at their angle
big <- subset(uk, party %in% c("Con", "LD"))
big$name <- party_names[big$party]
big$x <- 1.1 * cos(big$angle); big$y <- 1.1 * sin(big$angle)
big$hjust <- ifelse(big$x < 0, 1, 0)

# small parties: a short list under each end of the arc
small_p <- subset(uk, seats < 20)
small_p$side <- ifelse(small_p$angle > pi / 2, "left", "right")
small_p$name <- party_names[small_p$party]
small_p <- small_p[order(small_p$side, small_p$party == "Other", -small_p$seats), ]
small_p$i <- ave(small_p$seats, small_p$side, FUN = seq_along)
small_p$x <- ifelse(small_p$side == "left", -1.02, 0.52)
small_p$y <- -0.13 - 0.075 * (small_p$i - 1)

p_arc <- ggplot(uk, aes(seats = seats, fill = party_f)) +
  geom_parliament(majority = TRUE, non_voting = n_nv, colour = house$bg,
                  show.legend = FALSE) +
  scale_fill_party(country = "GBR", check = FALSE) +
  annotate("text", x = 0, y = 0.36, label = n_lab, family = house_font,
           fontface = "bold", size = 12, colour = uk$ink[uk$party == "Lab"]) +
  annotate("text", x = 0, y = 0.245, label = "Labour seats", family = house_font,
           size = 3.6, colour = house$text) +
  geom_text(data = big, aes(x, y, label = paste0(name, "\n", seats), hjust = hjust),
            inherit.aes = FALSE, family = house_font, fontface = "bold",
            size = 4.4, lineheight = 0.9, colour = big$ink) +
  geom_point(data = small_p, aes(x, y), inherit.aes = FALSE, shape = 16,
             size = 2.6, colour = small_p$col) +
  geom_text(data = small_p, aes(x + 0.04, y, label = paste(name, seats)),
            inherit.aes = FALSE, hjust = 0, family = house_font, size = 3.1,
            colour = house$text) +
  coord_fixed(xlim = c(-1.36, 1.36),
              ylim = c(-0.13 - 0.075 * (max(small_p$i) - 0.5), 1.08),
              expand = FALSE, clip = "off") +
  labs(title = sprintf("Labour won %.0f%% of the seats with %.0f%% of the vote",
                       lab_seats, lab_votes),
       subtitle = "House of Commons after the 4 July 2024 general election, one dot per seat",
       caption = sprintf(paste0("%s.\nOther (gray): %d Independents, the Speaker and the TUV member. ",
                                "The majority line counts the %d voting seats: the Speaker, three deputy\n",
                                "speakers and Sinn Féin's %d MPs do not vote."),
                         src_uk, n_ind, 650 - n_nv, n_sf)) +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank())
p_arc
```

![](gallery_files/figure-html/arc-1.png)

### Votes against seats

``` r

ex <- elections_seats
valid <- tapply(elections_example$valid_votes, elections_example$country, max)
ex$vote_share <- 100 * ex$votes / valid[ex$country]   # from the votes, not the rounded shares
no_seat <- 100 - sum(ex$vote_share[ex$country == "DEU"])
ex$party[ex$party %in% c("CDU", "CSU")] <- "CDU"     # the Union as one group
ex <- aggregate(cbind(votes, vote_share, seats) ~ country + party, data = ex, FUN = sum)
ex$seat_share <- 100 * ex$seats / ave(ex$seats, ex$country, FUN = sum)
ex$gap <- ex$seat_share - ex$vote_share
gap_uk <- max(abs(ex$gap[ex$country == "GBR"]))
gap_de <- max(abs(ex$gap[ex$country == "DEU"]))
ex <- subset(ex, vote_share >= 0.5 & party != "Independent")
ex$name <- ifelse(ex$country == "DEU" & ex$party == "CDU", "CDU/CSU", party_names[ex$party])
ex$panel <- factor(ex$country, c("GBR", "DEU"),
                   c("United Kingdom, 2024 (first past the post)",
                     "Germany, 2025 (proportional, second votes)"))
ex$row <- reorder(paste(ex$country, ex$name), ex$vote_share)
pct <- function(x) ifelse(x < 10, sprintf("%.1f%%", x), sprintf("%.0f%%", x))
ex$lo_lab <- pct(pmin(ex$vote_share, ex$seat_share))
ex$hi_lab <- pct(pmax(ex$vote_share, ex$seat_share))

lab_row <- subset(ex, party == "Lab")
key <- data.frame(panel = lab_row$panel, row = lab_row$row,
                  x = c(lab_row$vote_share, lab_row$seat_share),
                  label = c("votes", "seats"))
ref <- subset(ex, party == "Reform")

p_vs <- ggplot(ex, aes(y = row, colour = party)) +
  geom_segment(aes(x = vote_share, xend = seat_share, yend = row),
               linewidth = 1.6, alpha = 0.45) +
  geom_point(aes(x = vote_share), shape = 21, fill = house$bg, size = 2.8, stroke = 1.2) +
  geom_point(aes(x = seat_share), size = 3.3) +
  geom_text(aes(x = pmin(vote_share, seat_share), label = lo_lab),
            hjust = 1, nudge_x = -1.4, size = 3, family = house_font, colour = house$muted) +
  geom_text(aes(x = pmax(vote_share, seat_share), label = hi_lab),
            hjust = 0, nudge_x = 1.4, size = 3, family = house_font, colour = house$muted) +
  geom_text(data = key, aes(x = x, y = row, label = label), inherit.aes = FALSE,
            nudge_y = 0.55, size = 3, family = house_font, fontface = "italic",
            colour = house$text) +
  geom_text(data = ref, aes(x = vote_share, y = row,
                            label = sprintf("Reform UK: %.1f million votes, %d seats",
                                            votes / 1e6, seats)),
            inherit.aes = FALSE, hjust = 0, nudge_x = 6, size = 3.2,
            family = house_font, fontface = "bold", colour = house$ink) +
  scale_colour_party(country = c("GBR", "DEU"), guide = "none", check = FALSE) +
  scale_y_discrete(labels = function(x) sub("^[A-Z]{3} ", "", x)) +
  scale_x_continuous(breaks = seq(0, 60, 20), labels = function(x) paste0(x, "%"),
                     expand = c(0, 0)) +
  coord_cartesian(xlim = c(-7, 70), clip = "off") +
  facet_wrap(~panel, ncol = 1, scales = "free_y", space = "free_y") +
  labs(title = sprintf("The UK's biggest vote-to-seat gap was %.1f points;\nin the Bundestag it was %.1f",
                       gap_uk, gap_de),
       subtitle = "Share of the vote (open dot) and share of the seats (filled dot), by party. CDU and CSU together.",
       x = NULL, y = NULL,
       caption = paste0(src_uk, ".\n", src_de, ".\n",
                        "Parties with at least 0.5% of the vote that won seats; independents left out. ",
                        sprintf("In Germany %.1f%% of second votes went to parties that won no seat (5%% threshold).",
                                no_seat))) +
  theme_house(grid = "x") +
  theme(axis.text.y = element_text(colour = house$text, size = 10.5, margin = margin(r = 22)),
        strip.text = element_text(size = 10.5, margin = margin(b = 6)),
        panel.spacing.y = unit(30, "pt"))
p_vs
```

![](gallery_files/figure-html/votes-seats-1.png)

### Votes per seat, UK against Germany

``` r

no_seat <- 100 * (1 - sum(elections_seats$votes[elections_seats$country == "DEU"]) /
                    max(elections_example$valid_votes[elections_example$country == "DEU"]))
vps <- subset(elections_seats,
              (country == "GBR" & party != "Independent" & seats >= 4) | country == "DEU")
vps$per_seat <- vps$votes / vps$seats
vps$party_f <- party_factor(vps$party, country = list(c("GBR", "DEU")))
vps$nation <- factor(vps$country, c("GBR", "DEU"),
                     c("United Kingdom, 2024", "Germany, 2025\n(second votes)"))
vps <- vps[order(vps$nation, vps$per_seat), ]
vps$key <- factor(paste(vps$nation, vps$party), levels = paste(vps$nation, vps$party))
vps$name <- party_names[vps$party]
big_num <- function(x) format(round(x, -2), big.mark = ",", trim = TRUE)
de_big <- subset(vps, country == "DEU" & party != "SSW")

p_vps <- ggplot(vps, aes(per_seat, key, fill = party_f)) +
  geom_segment(aes(x = 10000, xend = per_seat, yend = key), colour = "grey75", linewidth = 0.5) +
  geom_point(shape = 21, size = 5.5, colour = house$bg, stroke = 0.8) +
  geom_text(aes(label = paste0(name, "  ", big_num(per_seat))),
            hjust = 0, nudge_x = 0.06, family = house_font, size = 3.5, colour = house$text) +
  facet_grid(nation ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_x_log10(limits = c(10000, 3e6), breaks = c(10000, 30000, 100000, 300000, 1e6),
                labels = c("10k", "30k", "100k", "300k", "1m"), expand = c(0, 0)) +
  scale_y_discrete(labels = NULL) +
  scale_fill_party(country = c("GBR", "DEU"), guide = "none", check = FALSE) +
  labs(title = sprintf("Labour won a seat for every %s votes; Reform UK for every %s",
                       big_num(vps$per_seat[vps$party == "Lab"]),
                       big_num(vps$per_seat[vps$party == "Reform"])),
       subtitle = sprintf("Votes won for each seat won, by party (log scale). In Germany every party in the Bundestag\nexcept the SSW needed about %s.",
                          format(round(mean(de_big$per_seat), -3), big.mark = ",")),
       x = "Votes per seat won (log scale)", y = NULL,
       caption = paste0("UK: parties with 4 or more seats; independents left out. ",
                        "The SSW is exempt from the 5% rule as a national minority party.\n",
                        sprintf("In Germany %.1f%% of second votes went to parties that won no seat.\n",
                                no_seat),
                        src_uk, ".\n", src_de, ".")) +
  theme_house(grid = "x") +
  theme(strip.placement = "outside",
        strip.text.y.left = element_text(angle = 0, hjust = 0, vjust = 1, size = 10.5),
        axis.title.x = element_text(hjust = 0, margin = margin(t = 6)))
p_vps
```

![](gallery_files/figure-html/votes-per-seat-1.png)

### Vote shares and seats

``` r

vs <- subset(elections_seats, country == "GBR" & vote_share >= 0.5)
vs$name <- ifelse(vs$party == "Independent", "Independents", party_names[vs$party])
vs$name <- reorder(vs$name, vs$vote_share)
vs$focus <- vs$party %in% c("Reform", "LD")
ref <- vs[vs$party == "Reform", ]; ld <- vs[vs$party == "LD", ]

p_shares <- ggplot(vs, aes(vote_share, name, fill = party)) +
  geom_col(width = 0.72, show.legend = FALSE) +
  geom_text(aes(label = sprintf("%.1f%%", vote_share)), hjust = 0, nudge_x = 0.5,
            family = house_font, size = 3.3, colour = house$text) +
  geom_text(aes(x = 44, label = seats, fontface = ifelse(focus, "bold", "plain")),
            hjust = 1, family = house_font, size = 3.5,
            colour = ifelse(vs$focus, house$ink, house$text)) +
  annotate("text", x = 44, y = nrow(vs) + 0.75, label = "Seats", hjust = 1,
           family = house_font, fontface = "bold", size = 3.3, colour = house$ink) +
  annotate("text", x = 0, y = nrow(vs) + 0.75, label = "Share of the vote", hjust = 0,
           family = house_font, fontface = "bold", size = 3.3, colour = house$ink) +
  scale_fill_party(country = "GBR", check = FALSE) +
  scale_x_continuous(expand = c(0, 0)) +
  scale_y_discrete(expand = expansion(add = c(0.6, 1.2))) +
  coord_cartesian(xlim = c(0, 45), clip = "off") +
  labs(title = sprintf("Reform UK won more votes than the Lib Dems but %d fewer seats",
                       ld$seats - ref$seats),
       subtitle = sprintf("United Kingdom general election, 4 July 2024. Reform UK: %.1f million votes; Lib Dems: %.1f million.",
                          ref$votes / 1e6, ld$votes / 1e6),
       x = NULL, y = NULL,
       caption = paste0(src_uk, ".\nParties and independents that won seats, with at least 0.5% of the vote. ",
                        "The SNP, Plaid Cymru, Sinn Féin and the DUP stand only in part of the UK.")) +
  theme_house(grid = "none") +
  theme(axis.text.x = element_blank(),
        axis.text.y = element_text(colour = house$text, size = 10.5))
p_shares
```

![](gallery_files/figure-html/vote-shares-1.png)

## How close was it

### Every seat by its winning margin

``` r

ms <- districts_example
keep <- c("Lab", "Con", "LD", "SNP", "Reform", "GP", "Plaid", "SF", "DUP")
ms$party <- factor(ifelse(ms$winner %in% keep, ms$winner, "Other"), levels = c(keep, "Other"))

# one square per seat, stacked in 1-point bins of the winning margin
ms$bin <- floor(ms$margin)
ms <- ms[order(ms$bin, ms$party, ms$margin), ]
ms$stack <- ave(ms$margin, ms$bin, FUN = seq_along)

n_close <- sum(ms$margin < 5)
med <- tapply(ms$margin, ms$winner, median)[c("Lab", "Con")]
top <- max(ms$stack)
closest <- ms[order(ms$margin), ][1:2, ]
speaker <- ms[ms$winner == "Speaker", ]

p_margin <- ggplot(ms, aes(bin + 0.5, stack, fill = party)) +
  annotate("rect", xmin = 0, xmax = 5, ymin = 0, ymax = top + 0.6, fill = "#ECE7DD") +
  geom_tile(width = 0.86, height = 0.86) +
  annotate("text", x = 0.1, y = top + 1.2, hjust = 0, vjust = 0,
           family = house_font, size = 3.4, colour = house$ink, lineheight = 1.1,
           label = sprintf("%d seats (shaded) were won by less than 5 points.\nThe two closest, %s and %s,\nwent to %s by %.2f points each.",
                           n_close, closest$constituency[1], closest$constituency[2],
                           party_names[closest$winner[1]], closest$margin[1])) +
  annotate("text", x = speaker$bin + 0.5, y = speaker$stack + 0.9, hjust = 0.5, vjust = 0,
           size = 3, family = house_font, colour = house$text, lineheight = 1.05,
           label = paste0("The Speaker\n(", speaker$constituency, ")")) +
  scale_fill_party(country = "GBR", labels = party_names, name = NULL, check = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10), expand = expansion(add = c(0.5, 1)),
                     labels = function(x) ifelse(x == 60, "60 points", x)) +
  scale_y_continuous(expand = expansion(add = c(0, 5.6))) +
  coord_fixed(ratio = 1, clip = "off") +
  guides(fill = guide_legend(nrow = 2, byrow = TRUE,
                             override.aes = list(width = 0.7, height = 0.7))) +
  labs(title = sprintf("Half of the Conservatives' seats were won by less than %d points",
                       ceiling(med["Con"])),
       subtitle = sprintf("Every seat of the 2024 election by its winning margin, one square per seat. Median margin:\nLabour %.1f points, Conservative %.1f.",
                          med["Lab"], med["Con"]),
       x = "Winner's lead over the runner-up, in percentage points", y = NULL,
       caption = paste0(src_uk, ".\n",
                        "Other (gray): Independents, the Speaker, SDLP, Alliance, UUP and TUV. ",
                        sprintf("The Speaker's seat (%s) is not contested by the main parties.",
                                speaker$constituency))) +
  theme_house(grid = "none") +
  theme(axis.text.y = element_blank(),
        axis.title.x = element_text(hjust = 0, margin = margin(t = 6)),
        legend.key.size = unit(11, "pt"), legend.text = element_text(size = 9.5),
        legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(4, "pt"))
p_margin
```

![](gallery_files/figure-html/margin-squares-1.png)

### Every seat by nation and region

``` r

es <- districts_example
es$winner <- as_other(es$winner)
es$fill <- party_margin(party_factor(es$winner, country = "GBR"), es$margin)
es$bin <- cut(es$margin, c(0, 5, 10, Inf), right = FALSE)

# nations and regions from most to fewest close seats (won by under 10 points)
close <- tapply(es$margin < 10, es$region, mean)
ord <- names(sort(close))                       # bottom to top
es$row <- match(es$region, ord)

# within a row: closest bin first, then parties in package order, then margin
es <- es[order(es$row, es$bin, party_factor(es$winner, country = "GBR"), es$margin), ]
es$seat <- ave(es$row, es$row, FUN = seq_along)

lab <- data.frame(row = seq_along(ord), region = ord,
                  pct = sprintf("%.0f%%", 100 * close[ord]))
lab$pct[nrow(lab)] <- paste(lab$pct[nrow(lab)], "won by under 10 points")
lab$n <- as.vector(table(es$row))

# a key drawn with the same scale: the three largest parties and Other
key_p <- c("Lab", "Con", "LD", "Other")
key <- expand.grid(bin = 1:3, party = key_p, stringsAsFactors = FALSE)
key$fill <- party_margin(key$party, c(2, 7, 20)[key$bin])
key$x <- 69.5 + (key$bin - 1) * 9
key$y <- 16.2 - match(key$party, key_p) * 0.75
kx <- data.frame(x = 69.5 + 0:2 * 9, label = c("under 5", "5 to 10", "10+ points"))
ky <- data.frame(y = 16.2 - seq_along(key_p) * 0.75,
                 label = c(party_names[c("Lab", "Con", "LD")], "Other (gray)"))

p_rows <- ggplot(es, aes(seat, row, fill = fill)) +
  geom_tile(width = 0.82, height = 0.72) +
  geom_tile(data = key, aes(x, y, fill = fill), width = 3.2, height = 0.55) +
  geom_text(data = kx, aes(x, 16.05, label = label), inherit.aes = FALSE,
            vjust = 0, size = 3, family = house_font, colour = house$text) +
  geom_text(data = ky, aes(64, y, label = label), inherit.aes = FALSE,
            hjust = 1, size = 3, family = house_font, colour = house$text) +
  annotate("text", x = 64, y = 16.05, label = "Winning margin", hjust = 1,
           vjust = 0, size = 3, family = house_font, fontface = "bold", colour = house$ink) +
  geom_text(data = lab, aes(x = n + 1.2, y = row, label = pct), inherit.aes = FALSE,
            hjust = 0, size = 3.1, family = house_font, colour = house$text) +
  scale_fill_party_margin(country = "GBR", guide = "none", check = FALSE) +
  scale_y_continuous(breaks = lab$row, labels = paste0(lab$region, "  "),
                     expand = expansion(add = c(0.6, 0.9))) +
  scale_x_continuous(expand = expansion(add = c(0.5, 2))) +
  coord_cartesian(clip = "off") +
  labs(title = "Close races were most common in the East of England and the South",
       subtitle = paste("Every seat of 2024, one square each, colored by winner; paler means closer.",
                        "Nations and regions\nsorted by the share of seats won by less than 10 points."),
       x = NULL, y = NULL,
       caption = paste0(src_uk, ".\nOther parties use their own colors, paler for closer races. ",
                        "Other (gray): Independents, the Speaker and TUV.")) +
  theme_house(grid = "none") +
  theme(axis.text.x = element_blank(),
        axis.text.y = element_text(colour = house$text, size = 10, hjust = 1))
p_rows
```

![](gallery_files/figure-html/every-seat-1.png)

### Seats won in each nation and region

``` r

rg <- districts_example
rg$party <- as_other(rg$winner)
reg <- as.data.frame(table(region = rg$region, party = rg$party))
reg <- subset(reg, Freq > 0)
reg$party <- party_factor(as.character(reg$party), country = "GBR")
reg <- reg[order(reg$region, reg$party), ]

# panel titles: nation or region and its number of seats, largest first
tot <- tapply(reg$Freq, reg$region, sum)
reg$panel <- factor(reg$region, levels = names(sort(tot, decreasing = TRUE)))
levels(reg$panel) <- paste0(levels(reg$panel), "  ", tot[levels(reg$panel)])

p_regions <- ggplot(reg, aes(seats = Freq, fill = party)) +
  geom_parliament(type = "grid", rows = 5, colour = house$bg, linewidth = 0.6) +
  scale_fill_party(country = "GBR", name = NULL, labels = party_names, check = FALSE) +
  facet_wrap(~panel, ncol = 3) +
  coord_fixed() +
  guides(fill = guide_legend(nrow = 2, byrow = TRUE)) +
  labs(title = "Labour won the most seats in every nation and region of Great Britain",
       subtitle = "Seats won in 2024, one square per seat, the same size in every panel. Only in Northern Ireland\ndid another party come first.",
       caption = paste0(src_uk, ".
Other (gray): Independents, the Speaker and TUV. ",
                        "Legend in the package's left-right order.")) +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank(),
        panel.spacing.y = unit(10, "pt"), panel.spacing.x = unit(14, "pt"),
        legend.key.size = unit(10, "pt"), legend.margin = margin(0, 0, 6, 0))
p_regions
```

![](gallery_files/figure-html/regions-1.png)

### Who came second

``` r

sp <- districts_example
main <- c("Lab", "Con", "LD", "SNP", "Reform", "GP")
grp <- function(v) ifelse(v %in% main, v, "Other")
sp$win <- grp(sp$winner); sp$run <- grp(sp$runner_up)
m <- as.data.frame(table(win = sp$win, run = sp$run), stringsAsFactors = FALSE)
m <- m[m$Freq > 0, ]
rows <- c(main, "Other")                                   # by seats won
second <- sort(table(sp$run), decreasing = TRUE)
cols <- c(setdiff(names(second), "Other"), "Other")        # by times second
m$win_f <- factor(m$win, rows); m$run_f <- factor(m$run, cols)

# tile strength grows with the number of seats; text color picked on the blend
m$alpha <- 0.3 + 0.7 * (sqrt(m$Freq) - min(sqrt(m$Freq))) / diff(range(sqrt(m$Freq)))
hex <- grDevices::col2rgb(party_colors(m$win, country = "GBR"))
paper <- grDevices::col2rgb(house$bg)[, 1]
mix <- hex * rep(m$alpha, each = 3) + paper * rep(1 - m$alpha, each = 3)
m$txt <- house_on(grDevices::rgb(t(mix), maxColorValue = 255))

won <- table(factor(sp$win, rows))
row_lab <- setNames(sprintf("%s, %d seats", party_names[rows], as.integer(won)), rows)
col_lab <- function(x) sub(" (", "\n(", party_names[x], fixed = TRUE)
n_ref2 <- sum(sp$runner_up == "Reform"); n_ref1 <- sum(sp$winner == "Reform")
rx <- match("Reform", cols)

p_second <- ggplot(m, aes(run_f, win_f)) +
  geom_tile(aes(fill = win, alpha = alpha), colour = house$bg, linewidth = 1.2) +
  geom_text(aes(label = Freq), colour = m$txt, family = house_font,
            fontface = "bold", size = 4.2) +
  annotate("rect", xmin = rx - 0.5, xmax = rx + 0.5, ymin = 0.5, ymax = length(rows) + 0.5,
           fill = NA, colour = house$ink, linewidth = 0.7) +
  scale_alpha_identity() +
  scale_fill_party(country = "GBR", guide = "none", check = FALSE) +
  scale_x_discrete(labels = col_lab, position = "top") +
  scale_y_discrete(limits = rev(rows), labels = row_lab) +
  coord_cartesian(clip = "off") +
  labs(title = sprintf("Reform UK finished second in %d seats, and won %d", n_ref2, n_ref1),
       subtitle = "Who won each seat (rows) and who came second (columns), 650 seats in 2024. Numbers are seats.",
       x = NULL, y = NULL,
       caption = paste0(src_uk, ".\n",
                        "Other: every other party, independents and the Speaker.")) +
  theme_house(grid = "none") +
  theme(axis.text.x.top = element_text(face = "bold", colour = house$ink, size = 10,
                                       lineheight = 0.95),
        axis.text.y = element_text(face = "bold", colour = house$ink, size = 10))
p_second
```

![](gallery_files/figure-html/second-places-1.png)

### How safe is Labour’s majority?

``` r

cu <- subset(districts_example, winner == "Lab")
need <- nrow(districts_example) %/% 2 + 1            # 326 of 650
n_sf <- sum(districts_example$winner == "SF")

# Labour seats left if its lead over the runner-up fell by x points in every
# seat it won (a seat flips when its margin is smaller than x)
cut <- seq(0, 15, by = 0.01)
curve <- data.frame(cut = cut, party = "Lab",
                    seats = nrow(cu) - vapply(cut, function(x) sum(cu$margin < x), 0))

k <- nrow(cu) - need + 1                              # losses that end the majority
tip <- sort(cu$margin)[k]
lost <- subset(cu, margin <= tip)
n_con <- sum(lost$runner_up == "Con")

p_cushion <- ggplot(curve, aes(cut, seats, colour = party)) +
  annotate("rect", xmin = tip, xmax = 15, ymin = 240, ymax = need, fill = "#ECE7DD") +
  annotate("text", x = 14.8, y = need - 6, label = "No majority", hjust = 1, vjust = 1,
           family = house_font, fontface = "bold", size = 3.4, colour = house$muted) +
  geom_hline(yintercept = need, colour = house$ink, linewidth = 0.4, linetype = "22") +
  annotate("text", x = 15, y = need + 2, label = sprintf("Nominal majority: %d seats", need),
           hjust = 1, vjust = 0, family = house_font, size = 3.3, colour = house$ink) +
  geom_step(linewidth = 1.0) +
  annotate("point", x = tip, y = need - 1, size = 3.2, colour = house$ink) +
  annotate("text", x = tip - 0.25, y = need - 6, hjust = 1, vjust = 1,
           family = house_font, size = 3.4, colour = house$ink, lineheight = 1.1,
           label = sprintf("Past %.2f points Labour drops to %d seats.\n%d of the %d seats lost\nwould go to the Conservatives.",
                           tip, need - 1, n_con, k)) +
  annotate("text", x = 0.15, y = nrow(cu) + 2, hjust = 0, vjust = 0, family = house_font,
           size = 3.4, fontface = "bold", colour = house_ink(party_colors("Lab", country = "GBR")),
           label = sprintf("%d Labour seats won", nrow(cu))) +
  scale_colour_party(country = "GBR", guide = "none", check = FALSE) +
  scale_x_continuous(breaks = seq(0, 15, 5), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq(250, 400, 50),
                     labels = function(y) ifelse(y == 400, "400 seats", y), expand = c(0, 0)) +
  coord_cartesian(ylim = c(240, 422)) +
  labs(title = sprintf("Labour's lead would have to fall by about %.1f points\neverywhere to lose its majority", tip),
       subtitle = "Labour seats left if its 2024 lead over the runner-up fell by the same amount in every seat it won",
       x = "Fall in Labour's lead over the runner-up, in percentage points", y = NULL,
       caption = paste0(src_uk, ".\n",
                        "A simple what-if: every Labour lead shrinks by the same amount and the runner-up takes the seat; seats Labour could gain are ignored.\n",
                        sprintf("A fall of %.2f points in Labour's lead is a swing of about %.1f points. ", tip, tip / 2),
                        sprintf("Nominal majority: Sinn Féin's %d MPs do not take their seats and the Speaker does not vote.",
                                n_sf))) +
  theme_house(grid = "y") +
  theme(axis.title.x = element_text(hjust = 0, margin = margin(t = 6)))
p_cushion
```

![](gallery_files/figure-html/cushion-1.png)

## Germany

### Coalitions without the AfD

``` r

de <- subset(elections_seats, country == "DEU")
co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
                        blocs = list("CDU/CSU" = c("CDU", "CSU")))

# segment ends (bars stack in the order of the party levels)
co <- co[order(co$coalition, co$party), ]
co$end <- ave(co$seats, co$coalition, FUN = cumsum)
co$start <- co$end - co$seats
# label in the middle of the segment, or of its larger side if the
# majority line runs through it
need_de <- co$need[1]
cross <- co$start < need_de & co$end > need_de
left_big <- need_de - co$start >= co$end - need_de
co$mid <- ifelse(!cross, (co$start + co$end) / 2,
                 ifelse(left_big, (co$start + need_de) / 2, (need_de + co$end) / 2))
co$txt <- house_on(party_colors(as.character(co$party), country = "DEU"))
co$name <- party_names[as.character(co$party)]
ends <- unique(co[, c("coalition", "total_seats", "seats_over_majority")])
greens <- function(x) gsub("B90/Gr", "Greens (Grüne)", x, fixed = TRUE)

p_coal <- ggplot(co, aes(seats = seats, fill = party, y = coalition, total = chamber_seats)) +
  geom_seatbar(majority = TRUE, colour = house$bg, linewidth = 0.8, size = 3.4) +
  geom_text(aes(x = mid, y = coalition, label = paste0(name, "\n", seats)),
            inherit.aes = FALSE, colour = co$txt, family = house_font,
            fontface = "bold", size = 3.4, lineheight = 0.95) +
  geom_text(data = ends, aes(x = total_seats + 6, y = coalition,
                             label = paste0(total_seats, " seats\n+", seats_over_majority, " over")),
            inherit.aes = FALSE, hjust = 0, family = house_font, size = 3.3,
            lineheight = 1.05, colour = house$text) +
  scale_fill_party(country = "DEU", guide = "none", check = FALSE) +
  scale_x_continuous(breaks = c(0, 100, 200, 300), expand = c(0, 0)) +
  scale_y_discrete(labels = greens, expand = expansion(add = c(0.55, 0.6))) +
  coord_cartesian(xlim = c(0, 420), clip = "off") +
  labs(title = "Without the AfD, only the CDU/CSU and SPD reach a majority as a pair",
       subtitle = sprintf("Minimal winning coalitions in the Bundestag elected in 2025 (%d seats), CDU and CSU counted as one bloc",
                          co$chamber_seats[1]),
       x = "Seats", y = NULL,
       caption = paste0("Seat arithmetic only. The CDU rules out working with Die Linke; ",
                        "the CDU/CSU and SPD formed the government in May 2025.\n",
                        src_de, ". Seats are allocated by second votes (Zweitstimmen).
",
                        "Coalitions from coalition_options(exclude = \"AfD\").")) +
  theme_house(grid = "x") +
  theme(axis.text.y = element_text(colour = house$ink, face = "bold", size = 10.5),
        axis.title.x = element_text(hjust = 0),
        plot.subtitle = element_text(margin = margin(b = 2)))
p_coal
```

![](gallery_files/figure-html/coalitions-1.png)

### One bar per parliament

``` r

uk_s <- subset(elections_seats, country == "GBR")
de_s <- subset(elections_seats, country == "DEU")
both <- rbind(uk_s[, c("country", "party", "seats")], de_s[, c("country", "party", "seats")])
both$country <- factor(both$country, levels = c("DEU", "GBR"),
                       labels = c("Germany\n2025", "United\nKingdom\n2024"))
both$total <- ave(both$seats, both$country, FUN = sum)
# the package's left-right order (ParlGov scores) within each country
both$party <- factor(both$party,
                     levels = c(levels(party_factor(uk_s$party, country = "GBR")),
                                levels(party_factor(de_s$party, country = "DEU"))))

# label parties with at least 5% of the seats, clear of the majority line
both <- both[order(both$country, both$party), ]
both$share <- 100 * both$seats / both$total
both$end <- ave(both$share, both$country, FUN = cumsum)
both$start <- both$end - both$share
maj <- 100 * (both$total %/% 2 + 1) / both$total
cross <- both$start < maj & both$end > maj
left_big <- maj - both$start >= both$end - maj
both$mid <- ifelse(!cross, (both$start + both$end) / 2,
                   ifelse(left_big, (both$start + maj) / 2, (maj + both$end) / 2))
both$txt <- house_on(party_colors(as.character(both$party), country = list(c("GBR", "DEU"))))
lab <- subset(both, share >= 5)
lab$text <- paste0(party_names[as.character(lab$party)], "\n", round(lab$share), "%")
union <- 100 * sum(de_s$seats[de_s$party %in% c("CDU", "CSU")]) / sum(de_s$seats)

p_bars <- ggplot(both, aes(seats = seats, fill = party, y = country, total = total)) +
  geom_seatbar(majority = TRUE, share = TRUE, colour = house$bg, linewidth = 0.6, size = 3.3) +
  geom_text(data = lab, aes(x = mid, y = country, label = text), inherit.aes = FALSE,
            colour = lab$txt, family = house_font, fontface = "bold", size = 3.4,
            lineheight = 0.95) +
  scale_fill_party(country = c("GBR", "DEU"), guide = "none", check = FALSE) +
  scale_x_continuous(breaks = c(0, 25, 50, 75, 100),
                     labels = function(x) paste0(x, "%"), expand = c(0, 0)) +
  coord_cartesian(xlim = c(0, 100), clip = "off") +
  labs(title = sprintf("Labour holds %.0f%% of the UK's seats; Germany's largest group,\nthe CDU/CSU, holds %.0f%%",
                       both$share[both$party == "Lab"], union),
       subtitle = "Share of seats in each parliament, parties ordered by left-right score (ParlGov; parties within about 0.5 points are not meaningfully ordered)",
       x = NULL, y = NULL,
       caption = paste0(src_uk, ".\n", src_de, "; seats allocated by second votes.\n",
                        "CDU and CSU sit as one group (the Union) in the Bundestag. ",
                        "Unlabeled: parties with under 5% of the seats.")) +
  theme_house(grid = "x") +
  theme(axis.text.y = element_text(colour = house$ink, face = "bold", size = 10.5,
                                   hjust = 1, lineheight = 1),
        plot.margin = margin(14, 110, 10, 18))
p_bars
```

![](gallery_files/figure-html/seatbars-1.png)

## New in 1.2

The charts in this section use the 1.2 additions. Each one is drawn from
the package’s own data and each title is computed from it.

### Government and opposition: the status fade

With `aes(status = )`, parties outside the cabinet are mixed toward the
paper and the cabinet keeps its colors.

``` r

cab <- c("CDU", "CSU", "SPD")
de_n$cabinet <- de_n$party %in% cab
n_cab <- sum(de_n$seats[de_n$cabinet])
p_status <- ggplot(de_n, aes(seats = seats, status = cabinet, fill = party_f)) +
  geom_parliament(majority = TRUE, colour = house$bg) +
  scale_fill_party(country = "DEU", name = NULL, labels = party_names, check = FALSE) +
  guides(fill = guide_legend(nrow = 1)) +
  labs(title = sprintf("The CDU/CSU and SPD government holds %d of %d seats,\n%d more than a majority",
                       n_cab, sum(de_n$seats), n_cab - (sum(de_n$seats) %/% 2 + 1)),
       subtitle = "Bundestag elected in 2025, one dot per seat; the opposition is faded",
       caption = paste0(src_de, ".\nSeats are allocated by second votes.")) +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank())
p_status
```

![](gallery_files/figure-html/new-status-1.png)

### Westminster benches

`type = "benches"` seats the parliament as the House of Commons sits:
the government on the Speaker’s right, the opposition facing it, and the
Speaker at the head.

``` r

uk_b <- uk_n
uk_b$side <- ifelse(uk_b$party == "Lab", "government",
                    ifelse(uk_b$party == "Speaker", "speaker", "opposition"))
nv_b <- uk_b$seats[uk_b$party %in% c("Speaker", "SF")] |> sum() + 3
p_benches <- ggplot(uk_b, aes(seats = seats, side = side, fill = party_f)) +
  geom_parliament(type = "benches", majority = TRUE, non_voting = nv_b,
                  colour = house$bg) +
  scale_fill_party(country = "GBR", name = NULL, labels = party_names, check = FALSE) +
  guides(fill = guide_legend(nrow = 3)) +
  labs(title = sprintf("Labour's %d seats face %d other voting seats",
                       uk_b$seats[uk_b$party == "Lab"],
                       sum(uk_b$seats) - nv_b - uk_b$seats[uk_b$party == "Lab"]),
       subtitle = "House of Commons after the 4 July 2024 election, on its benches",
       caption = paste0(src_uk, ".\nThe label counts the ", sum(uk_b$seats) - nv_b,
                        " voting seats; the Speaker, three deputy speakers and Sinn Féin do not vote.
The majority is Labour's seats minus the other voting seats.")) +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank())
p_benches
```

![](gallery_files/figure-html/new-benches-1.png)

### Tug of war between two governments

`geom_seatbar(layout = "tug")` pulls the government from the left and
the opposition from the right; where they meet shows how far a
government is over the line.

``` r

tug <- function(option, gov) {
  transform(de_n, option = option,
            side = ifelse(party %in% gov, "government", "opposition"))
}
g1 <- c("CDU", "CSU", "SPD"); g2 <- c("CDU", "CSU", "B90/Gr")
two <- rbind(tug("CDU/CSU + SPD", g1), tug("CDU/CSU + Greens", g2))
need_t <- sum(de_n$seats) %/% 2 + 1
s1 <- sum(de_n$seats[de_n$party %in% g1]); s2 <- sum(de_n$seats[de_n$party %in% g2])
p_tug <- ggplot(two, aes(seats = seats, fill = party_f, side = side, y = option)) +
  geom_seatbar(layout = "tug", majority = TRUE, colour = house$bg) +
  scale_fill_party(country = "DEU", name = NULL, labels = party_names, check = FALSE) +
  scale_x_continuous(breaks = seq(0, 600, 200), limits = c(0, sum(de_n$seats)),
                     expand = c(0.02, 0)) +
  coord_cartesian(clip = "off") +
  guides(fill = guide_legend(nrow = 1)) +
  labs(title = sprintf("The CDU/CSU and SPD have %d seats to spare;
with the Greens they fall %d short",
                       s1 - need_t, need_t - s2),
       subtitle = "Two possible governments in the 2025 Bundestag, government from the left, opposition from the right",
       x = "Seats", y = NULL,
       caption = paste0(src_de, ".")) +
  theme_house(grid = "x") +
  theme(axis.text.y = element_text(colour = house$ink, face = "bold", size = 10.5),
        plot.margin = margin(14, 80, 10, 14))
p_tug
```

![](gallery_files/figure-html/new-tug-1.png)

### The previous election as a ghost ring

`ghost = "ring"` draws the previous election outside the half circle,
each party’s share of the previous total, so a chamber that changed size
is still compared fairly.

``` r

de_g <- subset(elections_example, country == "DEU" & !lumped &
                 (seats > 0 | seats_prev %in% 1:1000))
prev_total <- sum(de_g$seats_prev, na.rm = TRUE)
p_ghost <- ggplot(de_g, aes(seats = seats, seats_prev = seats_prev,
                            fill = party_factor(party, country = "DEU"))) +
  geom_parliament(ghost = "ring", majority = TRUE, colour = house$bg) +
  scale_fill_party(country = "DEU", name = NULL, labels = party_names, check = FALSE) +
  guides(fill = guide_legend(nrow = 1)) +
  labs(title = sprintf("The AfD went from %d to %d seats while the Bundestag\nshrank from %d to %d",
                       de_g$seats_prev[de_g$party == "AfD"], de_g$seats[de_g$party == "AfD"],
                       prev_total, sum(de_g$seats)),
       subtitle = "Seats after the 2025 election; the outer ring is the 2021 result, as shares of its total",
       caption = paste0(src_de, ".\nThe FDP, with ",
                        de_g$seats_prev[de_g$party == "FDP"],
                        " seats in 2021 and none in 2025, keeps its wedge in the ring.")) +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank())
p_ghost
```

![](gallery_files/figure-html/new-ghost-1.png)

### Coalition brackets

[`geom_parliament_bracket()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament_bracket.md)
draws coalitions from
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
as brackets outside the chart, each labeled with its seats and how far
it is over the majority.

``` r

de_b <- de_n; de_b$party <- de_b$party_f
co_b <- coalition_options(de_b, party, seats, country = "DEU", exclude = "AfD",
                          blocs = list("CDU/CSU" = c("CDU", "CSU")))
n_co <- length(unique(co_b$coalition))
p_bracket <- ggplot(de_n, aes(seats = seats, fill = party_f)) +
  geom_parliament(colour = house$bg) +
  geom_parliament_bracket(aes(bloc = coalition, party = party, seats = seats),
                          data = co_b, parliament = de_b) +
  scale_fill_party(country = "DEU", name = NULL, labels = party_names, check = FALSE) +
  guides(fill = guide_legend(nrow = 1)) +
  labs(title = sprintf("Without the AfD, the Bundestag has %d minimal majority coalitions", n_co),
       subtitle = "Brackets show the smallest coalitions that reach a majority, with the CDU and CSU as one bloc;
a dotted stretch skips parties outside the coalition",
       caption = paste0(src_de, ".\nSeat arithmetic only.")) +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank())
p_bracket
```

![](gallery_files/figure-html/new-bracket-1.png)

### From votes to seats, as ribbons

`geom_seat_vote(style = "ribbon")` draws each party’s share of the votes
on the left and of the seats on the right, joined by a ribbon.

``` r

uk_v <- subset(elections_example, country == "GBR")
uk_v$party_f <- party_factor(uk_v$party, country = "GBR")
ref_v <- uk_v[uk_v$party == "Reform", ]
p_ribbon <- ggplot(uk_v, aes(votes = votes, seats = seats, fill = party_f,
                             lumped = lumped)) +
  geom_seat_vote(style = "ribbon") +
  scale_fill_party(country = "GBR", check = FALSE, guide = "none") +
  scale_x_continuous(breaks = c(1.55, 5.05), labels = c("Votes", "Seats")) +
  labs(title = sprintf("Reform UK's %.0f%% of the vote became %.1f%% of the seats",
                       100 * ref_v$votes / ref_v$valid_votes, 100 * ref_v$seats / 650),
       subtitle = "Share of the votes and of the seats in the 2024 UK election; ribbons join each party's two shares",
       x = NULL, y = "Share (%)",
       caption = paste0(src_uk, ".\nShares, not transfers of votes.")) +
  theme_house(grid = "y")
p_ribbon
```

![](gallery_files/figure-html/new-ribbon-1.png)

### Region blocks

[`geom_seat_blocks()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_blocks.md)
draws one column per region, with each party’s area equal to its seats.

``` r

rb <- districts_example
rb$party <- as_other(rb$winner)
rb <- as.data.frame(table(region = rb$region, party = rb$party), responseName = "seats")
rb <- rb[rb$seats > 0, ]
rb$party <- party_factor(as.character(rb$party), country = "GBR")
gb_share <- tapply(rb$seats[rb$party == "Lab"], rb$region[rb$party == "Lab"], sum) /
  tapply(rb$seats, rb$region, sum)[names(tapply(rb$seats[rb$party == "Lab"],
                                                 rb$region[rb$party == "Lab"], sum))]
gb_share <- gb_share[names(gb_share) != "Northern Ireland"]
p_blocks <- ggplot(rb, aes(y = region, weight = seats, fill = party)) +
  geom_seat_blocks(orientation = "y") +
  scale_fill_party(country = "GBR", name = NULL, labels = party_names, check = FALSE) +
  scale_x_continuous(expand = c(0, 0), breaks = seq(0, 1, 0.25),
                     labels = function(x) paste0(100 * x, "%")) +
  guides(fill = guide_legend(nrow = 2)) +
  labs(title = sprintf("Labour won at least %.0f%% of the seats in every region of Great Britain",
                       floor(100 * min(gb_share))),
       subtitle = "Seats won in 2024, by nation and region; each party's area is its share of the region's seats",
       x = NULL, y = NULL,
       caption = paste0(src_uk, ".\nOther (gray): Independents, the Speaker and TUV.")) +
  theme_house(grid = "none") +
  theme(axis.text.y = element_blank())
p_blocks
```

![](gallery_files/figure-html/new-blocks-1.png)

### The coalition matrix

[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) of
a
[`coalition_options()`](https://maljahmi.github.io/ggpolsci/reference/coalition_options.md)
result draws every coalition by party, with a seat bar and the majority
line.

``` r

co_m <- coalition_options(de_n, party, seats, country = "DEU", exclude = "AfD",
                          blocs = list("CDU/CSU" = c("CDU", "CSU")))
autoplot(co_m, theme = theme_house(grid = "none")) +
  labs(title = sprintf("Without the AfD, only %s is a two-party majority",
                       unique(co_m$label[co_m$n_parties == 2])),
       caption = paste0(src_de, ".\nSeat arithmetic only."))
```

![](gallery_files/figure-html/new-matrix-1.png)

## Feature demos (made-up data)

These four charts show package features with **made-up** numbers. The
county shapes in the map are real (they ship with the `sf` package); the
results are not.

### A seat grid for a small council

``` r

council <- data.frame(party = factor(c("GP", "Lab", "LD", "Con", "Reform"),
                                     levels = c("GP", "Lab", "LD", "Con", "Reform")),
                      seats = c(4, 21, 11, 12, 3))           # made-up numbers
council_names <- c(GP = "Green", Lab = "Labour", LD = "Lib Dem", Con = "Conservative",
                   Reform = "Reform UK")
need_c <- sum(council$seats) %/% 2 + 1

# where each party's squares sit (the same layout geom_parliament() uses)
lay_c <- parliament_layout(setNames(council$seats, council$party), type = "grid", rows = 3)
pos <- merge(aggregate(x ~ party, data = lay_c, FUN = mean), council)
pos$ink <- house_ink(party_colors(as.character(pos$party), country = "GBR"))
pos$name <- council_names[as.character(pos$party)]

p_council <- ggplot(council, aes(seats = seats, fill = party)) +
  geom_parliament(type = "grid", rows = 3, majority = TRUE, colour = house$bg,
                  linewidth = 1.2, size = 3.6, show.legend = FALSE) +
  geom_text(data = pos, aes(x, 3.65, label = paste0(name, "\n", seats)),
            inherit.aes = FALSE, colour = pos$ink, family = house_font,
            fontface = "bold", size = 3.9, lineheight = 0.95, vjust = 0) +
  scale_fill_party(country = "GBR", check = FALSE) +
  scale_y_continuous(expand = expansion(add = c(0.5, 1.3))) +
  labs(title = sprintf("Made-up council: Labour is %d seats short of a majority",
                       need_c - council$seats[council$party == "Lab"]),
       subtitle = sprintf("A made-up %d-seat council, one square per seat; %d seats make a majority",
                          sum(council$seats), need_c),
       caption = "Made-up numbers to show geom_parliament(type = \"grid\", majority = TRUE).") +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank())
p_council
```

![](gallery_files/figure-html/council-grid-1.png)

### A two-thirds threshold

``` r

council <- data.frame(party = factor(c("GP", "Lab", "LD", "Con", "Reform"),
                                     levels = c("GP", "Lab", "LD", "Con", "Reform")),
                      seats = c(4, 21, 11, 12, 3))           # made-up numbers
council_names <- c(GP = "Green", Lab = "Labour", LD = "Lib Dem", Con = "Conservative",
                   Reform = "Reform UK")

# each party's middle angle on the arc, for labels just outside it
lay_t <- parliament_layout(setNames(council$seats, council$party))
lay_t$a <- atan2(lay_t$y, lay_t$x)
ang_t <- tapply(lay_t$a, lay_t$party, mean)
lab_t <- council
lab_t$a <- ang_t[as.character(lab_t$party)]
lab_t$x <- 1.16 * cos(lab_t$a); lab_t$y <- 1.16 * sin(lab_t$a)
lab_t$hjust <- ifelse(abs(lab_t$x) < 0.15, 0.5, ifelse(lab_t$x < 0, 1, 0))
lab_t$ink <- house_ink(party_colors(as.character(lab_t$party), country = "GBR"))
lab_t$name <- council_names[as.character(lab_t$party)]

# how many parties a two-thirds majority needs (made-up data)
thr <- ceiling(2 * sum(council$seats) / 3)
best <- function(k) max(combn(council$seats, k, sum))
n_need <- which(vapply(1:3, best, 0) >= thr)[1]
pair <- council$party[order(-council$seats)][1:2]

p_threshold <- ggplot(council, aes(seats = seats, fill = party)) +
  geom_parliament(majority = 2/3, majority_label = "{need} of {total} needed",
                  colour = house$bg, linewidth = 1, size = 3.4,
                  show.legend = FALSE) +
  geom_text(data = lab_t, aes(x, y, label = paste0(name, " ", seats), hjust = hjust),
            inherit.aes = FALSE, colour = lab_t$ink, family = house_font,
            fontface = "bold", size = 3.9) +
  scale_fill_party(country = "GBR", check = FALSE) +
  coord_fixed(xlim = c(-1.45, 1.45), ylim = c(-0.24, 1.18), clip = "off") +
  labs(title = sprintf("Made-up council: a two-thirds rule needs %s parties",
                       c("one", "two", "three")[n_need]),
       subtitle = sprintf("The same made-up council under a %d-seat threshold.\nThe best pair, %s and %s, has %d seats together.",
                          thr, council_names[as.character(pair[1])],
                          council_names[as.character(pair[2])], best(2)),
       caption = paste("Made-up numbers to show geom_parliament(majority = 2/3).",
                       "The dashed line and its label are the package's own; the line cuts across some seats.")) +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(), axis.title = element_blank(),
        plot.subtitle = element_text(margin = margin(b = 2)))
p_threshold
```

![](gallery_files/figure-html/threshold-1.png)

### A margin map

``` r

nc <- sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)
set.seed(1)                                               # made-up results
nc$winner <- party_factor(sample(c("Dem", "Rep"), nrow(nc), replace = TRUE),
                          country = "USA")
nc$margin <- round(rexp(nrow(nc), 1 / 9), 1)

# legend labels: the bin, with the party named once at the start of its row
bin_label <- function(x) {
  bin <- sub(".*\\|", "", x)
  who <- c(Dem = "Democratic", Rep = "Republican")[sub("\\|.*", "", x)]
  ifelse(grepl("^under", bin), paste0(who, ": ", bin), bin)
}

p_map <- ggplot(nc) +
  geom_sf(aes(fill = party_margin(winner, margin)), colour = house$bg, linewidth = 0.25) +
  scale_fill_party_margin(country = "USA", name = NULL, check = FALSE,
                          labels = bin_label,
                          # the package's own key packs bins tightly; give
                          # each label room before the next key
                          guide = guide_legend(ncol = 3, theme = theme(
                            legend.byrow = TRUE,
                            legend.key.spacing.x = unit(1, "pt"),
                            legend.text = element_text(margin = margin(l = 4, r = 12))))) +
  coord_sf(expand = FALSE) +
  labs(title = "Made-up results: the darker the county, the bigger the win",
       subtitle = sprintf("Random winners and margins on the real %d counties of North Carolina", nrow(nc)),
       caption = "Made-up results to show party_margin() and scale_fill_party_margin(). Margins in points. County shapes from the sf package.") +
  theme_house(grid = "none") +
  theme(axis.text = element_blank(),
        legend.position = "inside", legend.position.inside = c(0, 0.02),
        legend.justification = c(0, 0), legend.direction = "horizontal",
        legend.key.size = unit(12, "pt"), legend.text = element_text(size = 9))
p_map
```

![](gallery_files/figure-html/map-1.png)

### Color-blind check

[`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
redraws a chart as people with simulated full red-, green- and
blue-blindness (protanopia, deuteranopia, tritanopia), and in grayscale,
would see it. Here it checks a plain version of the made-up council
grid, with a legend instead of direct labels so the small panels stay
readable. The title is computed from the same simulation (`colorspace`,
which uses the same Machado et al. model).

``` r

council <- data.frame(party = factor(c("GP", "Lab", "LD", "Con", "Reform"),
                                     levels = c("GP", "Lab", "LD", "Con", "Reform")),
                      seats = c(4, 21, 11, 12, 3))           # made-up numbers
council_names <- c(GP = "Green", Lab = "Labour", LD = "Lib Dem", Con = "Conservative",
                   Reform = "Reform UK")

# the closest pair of party colors under each simulation (CIELAB distance)
cols <- setNames(party_colors(as.character(council$party), country = "GBR"),
                 council_names[as.character(council$party)])
sims <- list("normal vision" = cols,
             "red-blindness" = colorspace::protan(cols),
             "green-blindness" = colorspace::deutan(cols),
             "blue-blindness" = colorspace::tritan(cols))
closest <- do.call(rbind, lapply(names(sims), function(s) {
  lab <- colorspace::coords(as(colorspace::hex2RGB(sims[[s]]), "LAB"))
  dm <- as.matrix(dist(lab)); dm[upper.tri(dm, diag = TRUE)] <- Inf
  i <- which(dm == min(dm), arr.ind = TRUE)[1, ]
  data.frame(sim = s, a = names(cols)[i[2]], b = names(cols)[i[1]], d = min(dm))
}))
normal <- closest[closest$sim == "normal vision", ]
worst <- closest[which.min(closest$d), ]
stopifnot(worst$sim != "normal vision")

p_check <- ggplot(council, aes(seats = seats, fill = party)) +
  geom_parliament(type = "grid", rows = 3, majority = TRUE, colour = house$bg) +
  scale_fill_party(country = "GBR", name = NULL, labels = council_names, check = FALSE) +
  guides(fill = guide_legend(nrow = 2)) +
  theme_void(base_family = house_font) +
  theme(legend.position = "bottom", legend.key.size = unit(10, "pt"),
        legend.text = element_text(size = 9), plot.margin = margin(6, 12, 6, 12))
cb <- check_colorblind(p_check)    # draws the preview and returns it

# redraw the preview in the house font, with a title on top
grid::grid.newpage()
grid::pushViewport(grid::viewport(gp = grid::gpar(fontfamily = house_font)))
grid::grid.text(sprintf("Made-up council: under simulated %s, %s and %s are the closest pair",
                        worst$sim, worst$a, worst$b),
                x = grid::unit(18, "pt"), y = grid::unit(1, "npc") - grid::unit(24, "pt"),
                just = c("left", "top"),
                gp = grid::gpar(fontsize = 17, fontface = "bold", col = house$ink))
grid::grid.lines(x = grid::unit(c(18, 58), "pt"), y = grid::unit(1, "npc") - grid::unit(5, "pt"),
                 gp = grid::gpar(col = house$ink, lwd = 4.5, lineend = "butt"))
grid::grid.text(sprintf(paste0("Their CIELAB distance is %.0f; with normal vision the closest pair, %s and %s, is %.0f apart. ",
                               "Panels from check_colorblind()."),
                        worst$d, normal$a, normal$b, normal$d),
                x = grid::unit(18, "pt"), y = grid::unit(1, "npc") - grid::unit(50, "pt"),
                just = c("left", "top"), gp = grid::gpar(fontsize = 11, col = house$text))
grid::pushViewport(grid::viewport(y = 0, height = grid::unit(1, "npc") - grid::unit(76, "pt"),
                                  just = "bottom"))
grid::grid.draw(cb)
```

![](gallery_files/figure-html/colorblind-1.png)

## Party family and European Parliament group colors

Besides party colors, the package has one color per ParlGov party family
and per European Parliament group. These are colors for families and
groups, not for parties: a party keeps its own color from
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).
Each palette is shown once, with no data.

``` r

swatch <- function(d, var, scale, title) {
  ggplot(d, aes(.data[[var]], 1, fill = .data[[var]])) +
    geom_tile(width = 0.92, height = 0.9, colour = "#00000026", linewidth = 0.3) +
    geom_text(aes(y = 0.4, label = label), vjust = 1, family = house_font,
              size = 3.1, lineheight = 0.95, colour = house$text) +
    scale +
    scale_y_continuous(limits = c(-0.1, 1.6), expand = c(0, 0)) +
    labs(title = title) +
    theme_house(grid = "none") +
    theme(axis.text = element_blank(), axis.title = element_blank(),
          plot.title = element_text(size = 11.5, margin = margin(t = 4, b = 2)),
          plot.margin = margin(4, 0, 4, 0))
}

fam <- party_family_colors
fam$family <- factor(fam$family, levels = fam$family)
fam$label <- vapply(strwrap(sub("/", "/ ", fam$family), 12, simplify = FALSE), paste, "",
                    collapse = "\n")
ep <- ep_group_colors
ep$group <- factor(ep$group, levels = ep$group)
ep$label <- as.character(ep$group)

swatch(fam, "family", scale_fill_family(guide = "none", check = FALSE),
       "Party families (ParlGov): scale_fill_family()") /
  swatch(ep, "group", scale_fill_epgroup(guide = "none", check = FALSE),
         "European Parliament groups: scale_fill_epgroup()") +
  plot_layout(heights = c(1, 1)) +
  plot_annotation(
    title = "Family and group colors, not party colors",
    theme = theme_house() + theme(plot.title = element_text(margin = margin(t = 10, b = 0))))
```

![](gallery_files/figure-html/palettes-1.png)

## Poster code

The poster at the top puts three charts together. Run the house-style
chunk and the chunks for **The House of Commons** (`p_arc`, `n_lab`),
**Vote shares and seats** (`p_shares`) and **Every seat by its winning
margin** (`p_margin`) first; then this code draws it (at 11 x 8.2
inches).

``` r

small <- theme(plot.title = element_text(size = 12.5, face = "bold", colour = house$ink,
                                         margin = margin(t = 2, b = 2)),
               plot.subtitle = element_text(size = 9, margin = margin(b = 4)),
               plot.caption = element_blank(),
               legend.text = element_text(size = 8.5),
               plot.margin = margin(4, 10, 4, 0))

# In a half-width panel the arc's labels are made smaller: the package's
# majority label (layer 1, so it stays on one line), the center number and
# its label (layers 2 and 3). The margin squares are stretched to the full
# width, and their note moves right, over the low columns, clear of the key.
resize <- function(layer, ...) ggproto(NULL, layer, ...)
set_params <- function(layer, ...) modifyList(layer$aes_params, list(...))
p_arc_poster <- p_arc
p_arc_poster$layers[[1]] <- resize(p_arc$layers[[1]],
                                   aes_params = set_params(p_arc$layers[[1]], size = 2.5))
p_arc_poster$layers[[2]] <- resize(p_arc$layers[[2]],
                                   aes_params = set_params(p_arc$layers[[2]], size = 6),
                                   data = transform(p_arc$layers[[2]]$data, y = 0.33))
p_arc_poster$layers[[3]] <- resize(p_arc$layers[[3]],
                                   aes_params = set_params(p_arc$layers[[3]], size = 3),
                                   data = transform(p_arc$layers[[3]]$data, y = 0.225))
p_margin_poster <- p_margin + coord_cartesian(clip = "off") +
  guides(fill = guide_legend(nrow = 1, override.aes = list(width = 0.7, height = 0.7)))
p_margin_poster$layers[[3]] <- resize(p_margin$layers[[3]],
                                      aes_params = set_params(p_margin$layers[[3]], vjust = 1),
                                      data = transform(p_margin$layers[[3]]$data, x = 27, y = top))

(p_arc_poster + small | p_shares + small) / (p_margin_poster + small) +
  plot_layout(heights = c(1, 0.95), widths = c(1, 1)) +
  plot_annotation(
    title = sprintf("The UK in 2024: %d seats from a third of the vote", n_lab),
    subtitle = "The 4 July 2024 general election in three charts, all drawn with ggpolsci",
    caption = paste0(src_uk, ".\nGray: in the arc, Independents, the Speaker and TUV; ",
                     "in the bottom chart also SDLP, Alliance and UUP."),
    theme = theme_house(base_size = 11) +
      theme(plot.title = element_text(size = 21, margin = margin(t = 10, b = 2)),
            plot.subtitle = element_text(margin = margin(b = 2)),
            plot.margin = margin(14, 18, 10, 18)))
```

## Data and licences

**United Kingdom** (`elections_example` UK rows and
`districts_example`): the House of Commons Library’s election results,
<https://electionresults.parliament.uk/general-elections/6/candidacies.csv>.
Contains Parliamentary information licensed under the Open Parliament
Licence v3.0
(<https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/>).
Changes: only parties that won seats are used (plus the Independent and
Speaker rows), only the first two candidates of each seat are kept in
`districts_example`, and vote shares and margins were computed from the
votes and rounded. The GP row is the Green Party of England and Wales
only.

**Germany** (`elections_example` German rows): (c) Die
Bundeswahlleiterin, Wiesbaden 2025; Data licence Germany - attribution -
version 2.0 (dl-de/by-2-0, <https://www.govdata.de/dl-de/by-2-0>).
Datasets: second votes from
<https://www.bundeswahlleiterin.de/dam/jcr/f49a47a1-735b-4e9b-b4e1-4c73cad2292e/btw25_kerg2.csv>;
seats from
<https://www.bundeswahlleiterin.de/en/bundestagswahlen/2025/ergebnisse.html>.
Changes: only parties that won seats are used, and vote shares were
computed from the votes and rounded.

**North Carolina counties** (map demo only): the `nc` shapefile that
ships with the `sf` package; the election results on it are made up.
