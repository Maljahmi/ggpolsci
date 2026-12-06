# Party color scales for ggplot2

Discrete color and fill scales that give each party its own color. Party
names or IDs are matched as in
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md).
Values that match no party, and `NA`, get the `unknown` color; one
message lists the values that were not found (once per session). Levels
of a factor that the plot does not use are never looked up, unless
`drop = FALSE` or `limits` keeps them.

## Usage

``` r
scale_color_party(
  ...,
  country = NULL,
  by = "auto",
  order = c("data", "left_right"),
  tint = 0,
  unknown = "grey60",
  extra = NULL,
  role = c("fill", "line", "text"),
  bg = "white",
  check = getOption("ggpolsci.check", TRUE)
)

scale_colour_party(
  ...,
  country = NULL,
  by = "auto",
  order = c("data", "left_right"),
  tint = 0,
  unknown = "grey60",
  extra = NULL,
  role = c("fill", "line", "text"),
  bg = "white",
  check = getOption("ggpolsci.check", TRUE)
)

scale_fill_party(
  ...,
  country = NULL,
  by = "auto",
  order = c("data", "left_right"),
  tint = 0,
  unknown = "grey60",
  extra = NULL,
  check = getOption("ggpolsci.check", TRUE)
)
```

## Arguments

- ...:

  Other arguments passed on to
  [`ggplot2::discrete_scale()`](https://ggplot2.tidyverse.org/reference/discrete_scale.html),
  such as `name`, `breaks`, `labels`, `limits`, `guide` or
  `na.translate`. A first argument without a name is the legend title,
  as in
  [`ggplot2::scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html).
  Use `aesthetics = c("colour", "fill")` to color both with one scale.
  `palette` and `na.value` are not allowed; use `unknown` for the color
  of `NA`.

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

- order:

  `"data"` keeps the order of the data (the factor levels, or sorted
  values for text; seat charts keep text in data order). `"left_right"`
  sorts the legend by the `left_right` score from lowest to highest,
  with parties that have no score last in alphabetical order. A party
  whose score is its family's value, not an expert score, gets a message
  once per session for each set of parties (see `left_right_source` in
  [party_table](https://maljahmi.github.io/ggpolsci/reference/party_table.md)).
  It does not change the order of stacked bars or the seats of
  [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md);
  for that, make the party column with
  [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md).
  Ignored if you pass `limits`.

- tint:

  A number from 0 to 1 that mixes the party colors with white: 0 leaves
  them unchanged and 1 gives white. The `unknown` color is not tinted.

- unknown:

  The color for `NA` and for values that match no party.

- extra:

  Colors for parties that are not in the party table: a named character
  vector such as `c("My party" = "#336699")`. The names are matched like
  the plotted values (see
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)).
  They are used only for values with no match in the table, they count
  as found (not in the not-found message), the readability check covers
  them, and
  [`cite_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
  counts them as user-supplied. A name that matches a party of the table
  (within `country`) is an error of class
  `ggpolsci_error_extra_conflict`; a color that R cannot read is an
  error of class `ggpolsci_error_extra_color`. `tint` and `role` apply
  to them too.

- role:

  Only in `scale_color_party()` and `scale_colour_party()`: what the
  colors are for. `"fill"` (the default) leaves them as they are.
  `"line"` and `"text"` darken a color that is too pale against `bg`
  until its contrast reaches 3 to 1 (lines) or 4.5 to 1 (text), in OKLCH
  at the same hue (see
  [`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)).
  Yellows turn olive. The `unknown` color is darkened too.

- bg:

  The background color for `role`, such as `"white"`.

- check:

  `TRUE` to check that the colors can be told apart, or `FALSE` for no
  check. The default is `getOption("ggpolsci.check", TRUE)`. See the
  section on the readability check.

## Value

A ggplot2 discrete scale.

## Details

The names "Independent", "Ind", "Speaker", "Other" and "Others" are not
parties. When the party table has no party of that name, they get a
neutral gray (the gray of the seat-flow chart), they are not in the
not-found message, and the readability check leaves them out.

Party Facts IDs stored as numbers cannot go straight into a ggplot2
discrete scale. Turn them into a factor and say what they are, for
example `fill = factor(partyfacts_id)` with `by = "partyfacts"`.

With a character column, ggplot2 sorts the values by the computer's
language settings, so the order can differ between computers. A factor
(or
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md))
fixes the order.

To color `fill` and `colour` with one scale, pass
`aesthetics = c("colour", "fill")`. The readability message then comes
once, not once per scale.

## Readability check

With `check = TRUE`, the scale also checks the colors of the parties in
the plot and gives at most one message when the plot is drawn or saved.
It lists up to 5 problems and then says how many more there are, and how
many of those are pale colors. A problem is a pair of colors that look
alike, or a color that is pale on white. A pair is described as "look
alike" when the colors are close in normal vision; otherwise it names
the color blindness (deuteranopia or protanopia) in which they become
close.

Each distinct message, and each distinct not-found message, is shown
once per session, so drawing the same plot again stays quiet. A plot
with other problems gives a new message. A message hidden with
[`suppressMessages()`](https://rdrr.io/r/base/message.html) or the knitr
chunk option `message = FALSE` also counts as shown. To see the messages
again, and every message every time, set
`options(rlib_message_verbosity = "verbose")`.

Options:

- `ggpolsci.check` (default `TRUE`): the default of `check` for every
  scale of the package. Use `options(ggpolsci.check = FALSE)` to turn
  the check off for the whole session, for example in a report.

- `ggpolsci.min_distance` (default 10): the smallest color difference
  (CIEDE2000) that counts as different enough. For example, use
  `options(ggpolsci.min_distance = 15)` for a plot with small marks.

- `ggpolsci.min_contrast` (default 1.5): the smallest contrast ratio
  against white. A color below it is called pale.

How the check works, and what it leaves out:

- Color blindness is simulated with the Machado et al. (2009) method, as
  in the colorspace package, at full severity (complete dichromacy).
  That is the cautious choice.

- Tritanopia is not checked, because it is rare.

- Grayscale is not checked, because most sets of party colors would
  fail.
  [`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
  shows a grayscale preview, and
  [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  checks grayscale for journals that ask for it.

- The distance cutoff of 10 is a rule of thumb. Small marks such as
  points and thin lines may need 15 to 20.

- "Pale" means a contrast below 1.5 to 1 against white, so the color is
  faint on white. It is not the WCAG rule for graphics, which asks for 3
  to 1.

- A white background is assumed. ggplot2's default theme has a light
  gray panel (grey92), on which pale colors fade more. Use a white panel
  (for example
  [`theme_bw()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)),
  or raise `ggpolsci.min_contrast` to about 1.8.

- Transparency (alpha) is ignored.

- Colors are judged alone, without the help of shapes or labels.

- The `unknown` color is compared only when the plot shows it, that is,
  when the data has `NA` or a value that matched no party. Then a party
  whose color looks like it is flagged as "the unknown color". The
  unknown color is never called pale.

## References

Machado, G. M., Oliveira, M. M. and Fernandes, L. A. F. (2009). A
physiologically-based model for simulation of color vision deficiency.
*IEEE Transactions on Visualization and Computer Graphics* 15(6),
1291-1298.

## See also

[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md)
for the colors as a vector,
[`party_lookup()`](https://maljahmi.github.io/ggpolsci/reference/party_lookup.md)
for the matching rules,
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
for a party column ordered from left to right.

Other party tools:
[`check_parties()`](https://maljahmi.github.io/ggpolsci/reference/check_parties.md),
[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
[`party_lump()`](https://maljahmi.github.io/ggpolsci/reference/party_lump.md)

## Examples

``` r
library(ggplot2)
# United Kingdom, 2024 general election (vote share, percent)
uk <- data.frame(party = c("Lab", "Con", "LD", "GP", "SNP"),
                 share = c(33.7, 23.7, 12.2, 6.4, 2.5))
ggplot(uk, aes(party, share, fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR", check = FALSE)


# Germany, 2025 federal election, with the legend ordered left to right
de <- data.frame(party = c("CDU", "AfD", "SPD", "B90/Gr", "Linke"),
                 share = c(22.6, 20.8, 16.4, 11.6, 8.8))
ggplot(de, aes(party, share, fill = party)) +
  geom_col() +
  scale_fill_party("Party", country = "DEU", order = "left_right",
                   check = FALSE)


# One scale for fill and colour; stack bars left to right with party_factor()
uk$party <- party_factor(uk$party, country = "GBR")
ggplot(uk, aes(x = 1, y = share, fill = party, colour = party)) +
  geom_col() +
  scale_fill_party(country = "GBR", aesthetics = c("colour", "fill"),
                   order = "left_right", check = FALSE)


# Party Facts IDs stored as numbers
ids <- data.frame(id = c(1516, 1567, 1388), share = c(33.7, 23.7, 12.2))
ggplot(ids, aes(factor(id), share, fill = factor(id))) +
  geom_col() +
  scale_fill_party(by = "partyfacts", check = FALSE)
```
