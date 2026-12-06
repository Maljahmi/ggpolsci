# Comparing countries with party families

Party colors tell you who is who inside one country. To compare
countries, you need a scheme that fits every country. Party families do
that: each party is put in one family, such as social democracy or
conservative, and each family has one color. This guide compares the
seats of the United Kingdom (2024) and Germany (2025) by family.

## The scheme

The families are ParlGov’s. ParlGov is a database of parties, elections
and cabinets. The colors are this package’s choices: one color per
family, each with a short reason. The table `party_family_colors` lists
the ten families. A party that ParlGov puts in no family has the family
“no family”.

``` r

library(ggpolsci)
library(ggplot2)

party_family_colors[, c("family", "color")]
#>                 family   color
#> 1  Communist/Socialist #8B001E
#> 2      Green/Ecologist #008E60
#> 3     Social democracy #C1421A
#> 4              Liberal #FEC400
#> 5  Christian democracy #D98519
#> 6             Agrarian #BDCA8F
#> 7         Conservative #5D80C0
#> 8           Right-wing #454367
#> 9        Special issue #F2A0BE
#> 10           no family #5E5E5F
```

See
[`?party_family_colors`](https://maljahmi.github.io/ggpolsci/reference/party_family_colors.md)
for more. The colors follow European conventions: social democrats are
red and conservatives are blue. That is the reverse of the colors of the
two big American parties, so for a figure of US parties use
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
instead.

## Seats by family

We use seats, not votes. `elections_example` also lists parties that won
no seat, and an Others row that adds up the small ones, so we keep the
rows with seats (`seats > 0`). Their vote shares do not add up to 100
percent, while their seats are complete: 650 for the United Kingdom and
630 for Germany.

[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
finds each party in the party table. We match by Party Facts ID and keep
the family. [`aggregate()`](https://rdrr.io/r/stats/aggregate.html) adds
up the seats.

``` r

e <- subset(elections_example, seats > 0)
e$family <- party_lookup(e$partyfacts_id)$family

fam <- aggregate(seats ~ country + family, data = e, FUN = sum)
fam
#>    country              family seats
#> 1      DEU Christian democracy   208
#> 2      DEU Communist/Socialist    64
#> 3      GBR Communist/Socialist     7
#> 4      GBR        Conservative   127
#> 5      DEU     Green/Ecologist    85
#> 6      GBR     Green/Ecologist     4
#> 7      GBR             Liberal    73
#> 8      DEU          Right-wing   152
#> 9      GBR          Right-wing     5
#> 10     DEU    Social democracy   120
#> 11     GBR    Social democracy   422
#> 12     DEU       Special issue     1
#> 13     GBR       Special issue     4
```

## The part the table does not cover

Three rows of `e` get no family (`NA`): the independents, the Speaker,
and the TUV, a Northern Ireland party that is not in the party table.
[`aggregate()`](https://rdrr.io/r/stats/aggregate.html) drops rows with
`NA`, so we add them back as their own group. Then every seat is
counted, and we count the unmatched seats in code.

``` r

unmatched <- aggregate(seats ~ country, data = subset(e, is.na(family)),
                       FUN = sum)
unmatched$family <- NA_character_
fam <- rbind(fam, unmatched[names(fam)])
fam$share <- 100 * fam$seats / ave(fam$seats, fam$country, FUN = sum)
tapply(e$seats * is.na(e$family), e$country, sum)
#> DEU GBR 
#>   0   8
```

That is 8 seats in the United Kingdom and 0 in Germany.
[`scale_fill_family()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
draws `NA` in gray, the `unknown` color, and prints no message for it. A
family name that the scale does not know is drawn in gray too, but with
a message that lists it.

## The chart

``` r

fam$family <- factor(fam$family, levels = party_family_colors$family)

ggplot(fam, aes(share, country, fill = family)) +
  geom_col(position = position_stack(reverse = TRUE)) +
  scale_fill_family(name = "Family",
                    labels = function(x) ifelse(is.na(x), "Not in the table", x)) +
  scale_y_discrete(labels = c(DEU = "Germany", GBR = "United Kingdom")) +
  guides(fill = guide_legend(nrow = 3)) +
  labs(x = "Share of seats (percent)", y = NULL) +
  theme_polsci()
```

![](party-families_files/figure-html/chart-1.png)

The gray piece is “Not in the table”: seats of independents, the Speaker
and the TUV, which the party table does not cover. The figure compares
the two parliaments on one scale. Families are ParlGov’s, so they are a
rough guide: they put parties from different countries together that
differ in many ways.

Take care with the families. For countries in ParlGov, the families are
ParlGov’s codes. Some are provisional, and they can disagree with a
party’s memberships. For example, GERB in Bulgaria is coded Right-wing
though it belongs to the EPP, the IDU and the CDI; Momentum in Hungary
is coded Conservative though it belongs to ALDE; and Katter’s Australian
Party in Australia is coded Social democracy. The 42 countries that
ParlGov does not cover (USA, MEX, CHL, COL, CRI, KOR, BRA, IDN, ZAF,
TWN, URY, GHA, IND, PHL, TUN, LBN, IRQ, MAR, JOR, EGY, UKR, SRB, MKD,
MNE, ALB, MDA, GEO, ARG, PER, BOL, ECU, KEN, SEN, ZMB, NGA, MYS, THA,
LKA, PAK, ARM, BIH, XKX) were coded by hand with stated rules (see
[`?party_table`](https://maljahmi.github.io/ggpolsci/reference/party_table.md)),
so a chart of families across countries mixes two schemes. Also, 208 of
the 532 ParlGov-linked rows have no expert-survey input, so 186 of them
sit at the family value and 22 have no score.

Seat shares also reflect the electoral system. Under first past the
post, Labour turned 33.7 percent of the vote into 63.2 percent of the
seats. Germany’s proportional system, with a 5 percent threshold, keeps
seats closer to votes: the SPD won 16.4 percent of the vote and 19.0
percent of the seats. The chart compares parliaments, not voters.

## European Parliament groups

[`scale_fill_epgroup()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
and
[`scale_color_epgroup()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
do the same for the groups of the European Parliament. They match a
group by its short name (EPP, S&D, Renew), its full name, or an alias.
Older names match their successors, so “EPP-ED” gets the color of EPP.
`ep_group_colors` lists the groups, their aliases and their colors. A
group that has ended, such as ID, is not matched. Recode each party to
the group it joined: most ID parties joined Patriots for Europe, and the
AfD helped found Europe of Sovereign Nations (ESN).

The chart below uses old names only: EPP-ED, PES and ALDE.

``` r

old <- data.frame(group = c("EPP-ED", "PES", "ALDE"), n = 1)
ggplot(old, aes(group, n, fill = group)) +
  geom_col(show.legend = FALSE) +
  scale_fill_epgroup() +
  labs(x = NULL, y = NULL) +
  theme_polsci() +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(),
        panel.grid = element_blank())
```

![](party-families_files/figure-html/ep-1.png)

The colors the Parliament’s results site uses for S&D and The Left look
alike, as do those for EPP and ECR. A plot of all the groups therefore
prints the readability message about them. The [readable-figures
guide](https://maljahmi.github.io/ggpolsci/articles/readable-figures.md)
explains the message and what you can do. Using `check = FALSE` only
turns the message off. The colors still look alike.
