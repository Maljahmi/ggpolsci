# Party colors shaded by winning margin, for margin maps

A discrete fill scale for values made by
[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md).
Each district gets its winner's party color in a shade for its margin
bin: the closer the race, the lighter the shade. Parties are matched as
in
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).
A winner that matches no party gets shades of the `unknown` gray, one
per bin, so its margins still show; winners not in the table all get the
same grays, so group them as "Other" first. `NA` (no margin) gets one
flat gray apart from those shades.

## Usage

``` r
scale_fill_party_margin(
  ...,
  country = NULL,
  by = "auto",
  unknown = "grey60",
  extra = NULL,
  check = getOption("ggpolsci.check", TRUE)
)
```

## Arguments

- ...:

  Other arguments passed on to
  [`ggplot2::discrete_scale()`](https://ggplot2.tidyverse.org/reference/discrete_scale.html),
  such as `name`, `labels`, `limits` or `guide`. A first argument
  without a name is the legend title. `palette` and `na.value` are not
  allowed; the shade of `NA` comes from `unknown`.

- country:

  Optional ISO 3166 alpha-3 country codes (for example `"GBR"`). One or
  more codes limit the search to those countries for every party in the
  plot: in a scale, a vector of codes is a set of countries (unlike in
  [`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md),
  where a vector with one code per value applies each code to its own
  value).

- by:

  What the plotted values hold: `"auto"`, `"partyfacts"`, `"parlgov"`,
  `"manifesto"` or `"name"`. With `"auto"`, text (including factors and
  digit strings such as `"9001"`) is read as names. For IDs, say so with
  `by`.

- unknown:

  The gray for winners that match no party. They get shades of it, one
  per bin, made as for a party color. `NA` (no margin) gets one flat
  shade that is none of them and stays visible on white: one step
  lighter than the lightest (#EEEEEE for the default gray and three
  bins) when that is not near white, else one step darker than the
  darkest, else (for black) a gray between them. The legend title names
  it ("pale gray", "dark gray" or "mid gray": no margin).

- extra:

  Colors for winners that are not in the party table: a named character
  vector, as in
  [`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).
  Their shades are made like those of a table color.

- check:

  `TRUE` to check that the colors can be told apart, or `FALSE` for no
  check. The default is `getOption("ggpolsci.check", TRUE)`. See the
  section on the readability check.

## Value

A ggplot2 discrete scale.

## Details

How the shades are made:

- Neighboring shades of a party are far enough apart for the readability
  check: about `ggpolsci.min_distance + 1` (11 by default) in CIEDE2000.
  A `ggpolsci.min_distance` below 10 quiets the check but does not
  shrink the steps. When a party has very many bins, fewer steps of that
  size fit; then the steps are smaller and the check names them.

- When there is room, the safest bin is the party color itself, and the
  shades lighten in equal steps to a pale shade (CIELAB lightness L\*
  80, or less when a raised `ggpolsci.min_contrast` calls L\* 80 pale)
  for the closest bin.

- A light party color has no room to lighten that far without turning
  pale on white. It gets as many lighter shades as stay readable, and
  darker shades for the safer bins. So the party color can be the middle
  or the closest bin. For example, the Liberal Democrats' own orange
  (#FAA61A) marks their "5 to 10" seats, and their safe seats are a
  darker orange-brown; the SNP's yellow marks its closest seats. This
  keeps lighter = closer for every party, which a map in grayscale or
  print needs, but the full party color does not always mean "safe": say
  so in the caption when it matters.

- A very dark party color (L\* under 20, such as black) lightens to
  grays. Its closest bin is kept clear of the `unknown` color.

- Lighter always means closer, within each party.

- The closest shades sit near L\* 80 and so are pastels: close seats of
  parties with similar hues (for example Labour, the Greens and Plaid)
  can look alike, more so with color blindness. Label them, or group
  parties.

Every party gets every bin, so the shade of a margin does not depend on
which bins a map happens to have: a 6-point margin gets the same shade
in every map of a series. A factor from
[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
keeps every bin as a level, also after subsetting, so a map whose
districts all sit in one end bin still gets every bin. A text column has
only the bins that its labels imply: "5 to 10" and "10 or more" also
imply "under 5", but "under 5" alone implies no other bin.

## The legend

The legend has one row per party, in the order of the parties (the
levels of `winner` when it is a factor, else sorted), with its keys
running from the closest bin to the safest, left to right, so each
column is one bin. The party name is the label of the last key of its
row. The default title is short, on two lines: "Winning margin" over
"(points)". `NA` values get a key of their own, alone in the last row
and with no label, so the key columns stay packed; the default title
then gains a third line that names it, such as "pale gray: no margin".
With your own `name =`, say what that key means in the title or a
caption. The default title does not name the bins; to name them, give
your own title with `name =` (for example one that lists "under 5, 5 to
10, 10 or more"), or say it in a caption. At single-column width, put
the legend at the bottom with
`theme(legend.position = "bottom", legend.title.position = "top")`.

In ggplot2 4.0 a layer draws legend keys only for the values in its
data, so a bin that no district has would get an empty key. The scale's
own legend draws every key, so every row is full. With your own
`guide =` (or
[`ggplot2::guides()`](https://ggplot2.tidyverse.org/reference/guides.html)),
ggplot2's own rule applies.

Set the legend title with `name =`. The scale sets its own title, and a
scale's title beats one given with
[`ggplot2::labs()`](https://ggplot2.tidyverse.org/reference/labs.html).

## Black and white

In gray, a shade can show the margin or the winner, not both: a safe
seat of a pale party prints like a close seat of a dark one. For print
without color, give each winner its own panel
(`facet_grid(cols = vars(winner))`), so that the shade has only the
margin to show, or use
[`seat_safety()`](https://maljahmi.github.io/ggpolsci/reference/seat_safety.md),
which shows the margin by position.

## Readability check

With `check = TRUE`, one message names the problems among the shades in
the legend, at most 5 of them:

- the palest shade of a party, when it is pale on white;

- two neighboring shades of one party that are too close (this can
  happen only when a party runs out of room: very many bins, or a high
  `ggpolsci.min_distance`);

- the same bin of two parties (or of a party and the shade of the
  `unknown` gray for that bin, when the map has a winner not in the
  table) that look alike, in normal vision or with deuteranopia or
  protanopia.

Shades cannot separate two parties whose colors look alike with color
blindness. The options and the once-per-session rule are those of
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).

A map with more than 8 winners gives one message (whatever `check` says)
that suggests grouping the small parties as "Other" before calling
[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md).

## See also

[`party_margin()`](https://maljahmi.github.io/ggpolsci/reference/party_margin.md)
to make the values,
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
for plain party colors.

## Examples

``` r
library(ggplot2)
# A tile map of made-up districts; the parties are in left-right order
d <- expand.grid(x = 1:5, y = 1:4)
d$winner <- party_factor(rep(c("Lab", "Lab", "Con", "LD", "Lab"), 4),
                         country = "GBR")
d$margin <- c(2, 8, 14, 4, 11, 6, 1, 20, 9, 3,
              16, 7, 12, 25, 0.5, 5, 18, 3, 13, 9)
d$result <- party_margin(d$winner, d$margin)
ggplot(d, aes(x, y, fill = result)) +
  geom_tile(colour = "white") +
  scale_fill_party_margin(country = "GBR", check = FALSE) +
  coord_equal() +
  theme_void()


# Every seat of the 2024 UK election (real results). The independents,
# the Speaker and the TUV are not in the party table, so they are grouped
# as "Other". Each region is a row: its seats by winner, from left to
# right, and by margin, closest first, within each winner.
uk <- districts_example
uk$winner[uk$winner %in% c("Independent", "Speaker", "TUV")] <- "Other"
uk$winner <- party_factor(uk$winner, country = "GBR")
#> party_factor(): 1 party not found: Other. Check the spelling; ?party_table says which parties are included.
uk <- uk[order(uk$region, uk$winner, uk$margin, method = "radix"), ]
uk$seat <- stats::ave(seq_len(nrow(uk)), uk$region, FUN = seq_along)
uk$region <- factor(uk$region,
                    levels = rev(sort(unique(uk$region), method = "radix")))
ggplot(uk, aes(seat, region, fill = party_margin(winner, margin))) +
  geom_tile(height = 0.8) +
  scale_fill_party_margin(country = "GBR", check = FALSE) +
  labs(x = "Seats", y = NULL) +
  theme_minimal() +
  theme(legend.key.size = unit(9, "pt"), legend.text = element_text(size = 7),
        legend.title = element_text(size = 8), panel.grid = element_blank())
#> scale_fill_party_margin(): 1 party not found: Other. Check the spelling; ?party_table says which parties are included.
#> scale_fill_party_margin(): the map has 13 winning parties, so the legend is long. Think about grouping the small parties as "Other" before calling party_margin().
```
