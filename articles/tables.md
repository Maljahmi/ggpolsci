# Party-colored tables

A results table says the same thing as a chart, in numbers. This article
colors one with the parties’ own colors, in two ways: a small swatch of
the fill color, and the party’s name in a text color that stays readable
on white. The tables are built with **tinytable**; the same recipe works
with **gt** (see the last section). Both are optional and only needed to
run the code here.

## The data

The 2024 UK result from `elections_example`: the parties that won seats,
with the seats they held before (`seats_prev`).

``` r

uk <- subset(elections_example, country == "GBR" & seats > 0 &
             !party %in% c("Speaker", "Independent"))
uk <- uk[order(-uk$seats), ]
uk$party_name <- label_party("common", country = "GBR")(uk$party)
uk$change <- uk$seats - uk$seats_prev
uk[, c("party_name", "votes", "vote_share", "seats", "seats_prev", "change")]
#>       party_name   votes vote_share seats seats_prev change
#> 1         Labour 9708716       33.7   411        202    209
#> 2  Conservatives 6828925       23.7   121        365   -244
#> 3       Lib Dems 3519143       12.2    72         11     61
#> 4            SNP  724758        2.5     9         48    -39
#> 5      Sinn Féin  210891        0.7     7          7      0
#> 7      Reform UK 4117610       14.3     5          0      5
#> 8            DUP  172058        0.6     5          8     -3
#> 9         Greens 1843124        6.4     4          1      3
#> 10   Plaid Cymru  194811        0.7     4          4      0
#> 11          SDLP   86861        0.3     2          2      0
#> 12      Alliance  117191        0.4     1          1      0
#> 13           UUP   94779        0.3     1         NA     NA
#> 14           TUV   48685        0.2     1         NA     NA
```

`seats_prev` is the seats of the previous election (2019, on the old
boundaries), so `change` is the change in seats. It is missing for the
UUP and the TUV, which ParlGov lists with no 2019 seats: the tables
below print “new” for a party that held no seat then. The Independents
and the Speaker are not in this table; Labour’s 2019 figure of 202
leaves the Speaker out.

## Two colors per party

[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
gives the fill color of each party. With `role = "text"` it darkens a
color that is too pale against the background, in OKLCH at the same hue,
until its contrast is 4.5 to 1. Yellow becomes olive:

``` r

fill <- party_colors(uk$party, country = "GBR")
#> party_colors(): 1 party not found: TUV. Check the spelling; ?party_table says which parties are included.
#> ℹ This message is shown once per session.
text <- party_colors(uk$party, country = "GBR", role = "text", bg = "white")
data.frame(party = uk$party, fill, text)
#>         party    fill    text
#> Lab       Lab #DC241F #DC241F
#> Con       Con #0087DC #0078C4
#> LD         LD #FAA61A #A36900
#> SNP       SNP #FFF95D #7D7800
#> SF         SF #326760 #326760
#> Reform Reform #12B6CF #008193
#> DUP       DUP #D46A4C #BC5537
#> GP         GP #02A95B #008647
#> Plaid   Plaid #008672 #008672
#> SDLP     SDLP #FF0000 #EA0000
#> All       All #F6CB2F #8F7300
#> UUP       UUP #9999FF #6E6BCC
#> TUV       TUV #999999 #757575
```

## A table with swatches and colored names

The first column is empty and takes the fill color; the party name takes
the text color.
[`style_tt()`](https://vincentarelbundock.github.io/tinytable/man/style_tt.html)
colors one set of cells at a time, so a short loop goes over the rows.

``` r

library(tinytable)
tab <- data.frame(" " = "", Party = uk$party_name,
                  Votes = format(uk$votes, big.mark = ","),
                  `Share of votes (%)` = sprintf("%.1f", uk$vote_share),
                  Seats = uk$seats,
                  `Change in seats` = ifelse(is.na(uk$change), "new", sprintf("%+d", uk$change)),
                  check.names = FALSE)
t1 <- tt(tab, width = 1, caption = "UK general election, 4 July 2024: parties that won seats.") |>
  style_tt(j = 3:6, align = "r") |>
  style_tt(j = 1, align = "c")
for (k in seq_len(nrow(tab))) {
  t1 <- t1 |>
    style_tt(i = k, j = 1, background = fill[k]) |>
    style_tt(i = k, j = 2, color = text[k], bold = TRUE)
}
t1
```

|     | Party         | Votes     | Share of votes (%) | Seats | Change in seats |
|-----|---------------|-----------|--------------------|-------|-----------------|
|     | Labour        | 9,708,716 | 33.7               | 411   | +209            |
|     | Conservatives | 6,828,925 | 23.7               | 121   | -244            |
|     | Lib Dems      | 3,519,143 | 12.2               | 72    | +61             |
|     | SNP           | 724,758   | 2.5                | 9     | -39             |
|     | Sinn Féin     | 210,891   | 0.7                | 7     | +0              |
|     | Reform UK     | 4,117,610 | 14.3               | 5     | +5              |
|     | DUP           | 172,058   | 0.6                | 5     | -3              |
|     | Greens        | 1,843,124 | 6.4                | 4     | +3              |
|     | Plaid Cymru   | 194,811   | 0.7                | 4     | +0              |
|     | SDLP          | 86,861    | 0.3                | 2     | +0              |
|     | Alliance      | 117,191   | 0.4                | 1     | +0              |
|     | UUP           | 94,779    | 0.3                | 1     | new             |
|     | TUV           | 48,685    | 0.2                | 1     | new             |

UK general election, 4 July 2024: parties that won seats.
{#tinytable_oa917effomhec408eg1j .table .tinytable
style="table-layout: fixed; width: 100% !important; margin-left: auto; margin-right: auto;"
quarto-disable-processing="true"}

The swatch column is narrow because it holds no text; `width = 1` makes
the table fill the page.

## Colored seat shares

The same loop colors a cell by the party instead of a name. Here the
Bundestag of 2025, with the seats in the party’s color and white or
black type on top, chosen by the contrast with the fill:

``` r

de <- subset(elections_example, country == "DEU" & seats > 0)
de <- de[order(-de$seats), ]
de$share <- 100 * de$seats / sum(de$seats)
dfill <- party_colors(de$party, country = "DEU")
# white type on dark fills, black on light ones
lum <- function(h) {
  v <- grDevices::col2rgb(h)[, 1] / 255
  v <- ifelse(v <= 0.03928, v / 12.92, ((v + 0.055) / 1.055)^2.4)
  sum(c(0.2126, 0.7152, 0.0722) * v)
}
on <- ifelse(vapply(dfill, lum, 0) > 0.18, "black", "white")

tab2 <- data.frame(Party = de$party,
                   Seats = de$seats,
                   `Share of seats (%)` = sprintf("%.1f", de$share),
                   `Seats in 2021` = de$seats_prev,
                   check.names = FALSE)
t2 <- tt(tab2, width = 0.8,
         caption = "Bundestag election, 23 February 2025: seats by party.") |>
  style_tt(j = 2:4, align = "r")
for (k in seq_len(nrow(tab2))) {
  t2 <- t2 |>
    style_tt(i = k, j = 1:2, background = dfill[k], color = on[k], bold = TRUE)
}
t2
```

| Party  | Seats | Share of seats (%) | Seats in 2021 |
|--------|-------|--------------------|---------------|
| CDU    | 164   | 26.0               | 152           |
| AfD    | 152   | 24.1               | 83            |
| SPD    | 120   | 19.0               | 206           |
| B90/Gr | 85    | 13.5               | 118           |
| Linke  | 64    | 10.2               | 39            |
| CSU    | 44    | 7.0                | 45            |
| SSW    | 1     | 0.2                | 1             |

Bundestag election, 23 February 2025: seats by party.
{#tinytable_mwgtcdizndezbcpl90py .table .tinytable
style="table-layout: fixed; width: 80% !important; margin-left: auto; margin-right: auto;"
quarto-disable-processing="true"}

## With gt

The recipe is the same in **gt**: one `tab_style()` per set of cells,
with `cell_text(color = )` for the name and `cell_fill(color = )` for
the swatch. This block is not run when the article is built, because gt
is not a dependency of the site.

``` r

library(gt)
g <- gt(tab2)
for (k in seq_len(nrow(tab2))) {
  g <- g |>
    tab_style(style = list(cell_fill(color = dfill[k]),
                           cell_text(color = on[k], weight = "bold")),
              locations = cells_body(columns = 1:2, rows = k))
}
g
```

## Notes on the colors

- Color is not the only way a row is told apart: the name is always in
  the row. A color-blind reader loses nothing.
- Use `role = "text"` only for type. A swatch is a fill, so it takes the
  party’s own color;
  [`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
  and the readability message of the scales apply to charts, not to
  tables.
- Sources: `elections_example` (Open Parliament Licence v3.0 for the UK
  rows; Die Bundeswahlleiterin, dl-de/by-2-0, for the German rows).
