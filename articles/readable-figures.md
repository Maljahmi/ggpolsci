# Readable and citable figures

A figure is readable if people can tell the parties apart, also in print
and also with color blindness. This guide shows how ggpolsci checks
that, what to do when it complains, and how to save and cite the figure.

## The readability message

We start with the seats of the German parties in 2025.

``` r

library(ggpolsci)
library(ggplot2)

de <- subset(elections_example, country == "DEU" & seats > 0)
de$party <- reorder(de$party, de$seats)

p <- ggplot(de, aes(seats, party, fill = party)) +
  geom_col(show.legend = FALSE) +
  scale_fill_party(country = "DEU") +
  labs(x = "Seats", y = NULL) +
  theme_polsci()
p
#> scale_fill_party(): some colors may be hard to tell apart: B90/Gr and SPD look alike with deuteranopia (distance 7.2). Add direct labels, set colors by hand with a manual scale, or use `check = FALSE`.
#> ℹ This message is shown once per session.
```

![](readable-figures_files/figure-html/seats-1.png)

The scale prints a message when it draws the plot. Each message is shown
once per session, so drawing the same plot again stays quiet. A message
hidden with [`suppressMessages()`](https://rdrr.io/r/base/message.html)
or the chunk option `message = FALSE` also counts as shown;
`options(rlib_message_verbosity = "verbose")` shows each message every
time. The message says that the Greens (B90/Gr) and the SPD look alike
with deuteranopia, a common kind of red-green color blindness. The
number is their color distance, 7.2.

The check uses two measures:

- **Color distance** (CIEDE2000). Two colors closer than 10 are flagged.
  It is measured as a person with normal vision sees them, and again as
  simulated for deuteranopia and protanopia. A pair is flagged if it is
  too close in any of the three. Change the cutoff with
  `options(ggpolsci.min_distance = 15)`.
- **Contrast against white.** A color with a contrast below 1.5 is
  flagged as pale. Change the cutoff with
  `options(ggpolsci.min_contrast = 1.8)`.

Parties from the same family can be close on purpose. In the United
Kingdom, Labour and the SDLP are sister parties, and the party table
says the colors are intentionally close.

``` r

uk <- subset(elections_example, country == "GBR" & party %in% c("Lab", "SDLP"))
ggplot(uk, aes(1, party, fill = party)) +
  geom_col(show.legend = FALSE) +
  scale_fill_party(country = "GBR") +
  labs(x = NULL, y = NULL) +
  theme_polsci() +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank(),
        panel.grid = element_blank())
#> scale_fill_party(): some colors may be hard to tell apart: Lab and SDLP
#> look alike (distance 7.2). Add direct labels, set colors by hand with a manual
#> scale, or use `check = FALSE`.
```

![](readable-figures_files/figure-html/uk-1.png)

The two bars have the same length, so only the colors differ. The pair
looks alike in normal vision (distance 7.2). With names on the axis,
that is fine for a reader, and the message is only a reminder.

## See it with `check_colorblind()`

[`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
draws the plot five times: as is, as seen with deuteranopia, protanopia
and tritanopia, and in grayscale, as a black and white print shows it.

``` r

check_colorblind(p)
```

![](readable-figures_files/figure-html/colorblind-1.png)

It builds the plot once more, but the readability message does not come
again: it was shown above. Look at the green and red bars in the
deuteranopia panel. Tritanopia is shown here, but it is not part of the
message of the scales, because it is rare. In the grayscale panel, each
color becomes the gray of the same lightness, so two colors of about the
same lightness look alike there even when their hues differ.

## What you can do

- **Label directly.** Put the name or the number on the bar or the seat,
  so color is not the only clue. In the plot above the names are on the
  axis, so the colors are not needed to read it.
- **Change one color.** Make a manual scale from the party colors and
  replace the one that clashes. A manual scale makes no check, so look
  at it with
  [`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md).
  (The chart below has no message for that reason.)
- **Lighten the colors with `tint`.** `tint` mixes every party color
  with white: 0 leaves it unchanged and 1 gives white. Pale colors get
  paler, and colors that look alike stay alike. It suits lighter fills,
  such as a background area under dark labels, not the readability
  check.
- **Turn the check off** with `check = FALSE`, when you know the colors
  are fine, or for every scale with `options(ggpolsci.check = FALSE)`.
  That only hides the message.

``` r

cols <- party_colors(levels(de$party), country = "DEU")
cols["B90/Gr"] <- "#8BC34A"  # a lighter green

p_fix <- ggplot(de, aes(seats, party, fill = party)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = seats), hjust = -0.2) +
  scale_fill_manual(values = cols) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.1))) +
  labs(x = "Seats", y = NULL) +
  theme_polsci()
p_fix
```

![](readable-figures_files/figure-html/manual-1.png)

The light green `#8BC34A` is your own choice. It is not the color of the
Greens. Say so in the figure note.

## What the checks leave out

- Transparency is ignored. A color drawn with `alpha = 0.5` is checked
  as if it were solid.
- Tritanopia is shown by
  [`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
  but is not part of the message.
- Grayscale is shown by
  [`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
  but is not part of the message, because most sets of party colors
  would fail it.
  [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  checks it for journals that ask for figures that read in grayscale.
- The simulation shows one way of seeing, at full severity. It is not a
  test with color-blind readers.

## Save for a journal

[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
saves at a standard size. With `journal =` it uses the resolution and
file types from `journal_specs`.

``` r

f <- save_figure(p, tempfile(fileext = ".pdf"), journal = "APSR")
#> save_figure(): Using American Political Science Review figure rules from https://www.cambridge.org/core/services/authors/journals-artwork-guide (checked 2026-11-05).
#> ℹ Package defaults: width 3.5 in.
#> ℹ APSR also gives color advice, which save_figure() does not apply; see journal_specs.
#> save_figure(): APSR asks for figures that read in grayscale, and some colors print as almost the same gray: CSU and B90/Gr look alike in grayscale (lightness difference 2.3); Linke and SPD look alike in grayscale (lightness difference 2.7); CSU and SPD look alike in grayscale (lightness difference 6.7); B90/Gr and SPD look alike in grayscale (lightness difference 9.1); CSU and Linke look alike in grayscale (lightness difference 9.5). Add outlines, direct labels (`labels = TRUE` in the seat charts), line types or shapes, or use colors that differ more in lightness. check_colorblind() shows the plot in grayscale.
file.exists(f)
#> [1] TRUE
unlink(f)
```

The first message says where the rules come from: the journal’s author
guidelines, at the link in `journal_specs`, checked on that date. The
package defaults it used (here the 3.5-inch width) are named, and so is
the advice it does not apply.
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
builds the plot again, but the readability message does not come again.
APSR asks for figures that read in grayscale, so
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
also checks the party colors in grayscale: two colors whose lightness
differs by less than 10 (on a scale from 0 for black to 100 for white)
print as almost the same gray, and one message names those pairs. The
fix is something other than color, such as direct labels, outlines or
line types. Other grayscale conversions can give different grays, so
treat a pair close to the cutoff with care. Manual scales are not
checked. PSRM asks for grays only, so for PSRM
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
says that once even when no pair is close. A file type that the journal
does not prefer, such as a PNG for APSR, is an error.

`journal_specs` holds only some rules: resolution, preferred file types
and short notes on fonts and color. Read the current guidelines before
you submit. For APSR, PA, IO and PSRM, `min_dpi` is 1000, because
Cambridge’s artwork guide counts charts as line drawings. Here the
source is Cambridge University Press’s artwork guide, which APSR’s
instructions point to. BJPolS’s own page says 300. See
[`?journal_specs`](https://maljahmi.github.io/ggpolsci/reference/journal_specs.md).
To see whether your journal is in the table:

``` r

unique(journal_specs$journal)
#> [1] "American Journal of Political Science" 
#> [2] "American Political Science Review"     
#> [3] "British Journal of Political Science"  
#> [4] "Political Analysis"                    
#> [5] "International Organization"            
#> [6] "Political Science Research and Methods"
```

The rules are only those in the table, so a journal missing from it
still has its own rules.

AJPS asks for no background gridlines, all text in black, words spelled
out and the same font size across figures.
[`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
draws a light grid and a gray caption, so remove the grid and make the
caption black.
[`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
gives the English names.

``` r

p_fix +
  scale_y_discrete(labels = label_party("english", country = "DEU")) +
  labs(caption = "Source: Federal Returning Officer.") +
  theme(panel.grid = element_blank(),
        plot.caption = element_text(colour = "black"))
```

![](readable-figures_files/figure-html/ajps-1.png)

## Cite the colors

``` r

cite_party_colors(p)
#> [1] "Party colors from ggpolsci 1.5.0: 7 parties; sources: Wikidata (6), manual (1); checked 2026-11-05. Party IDs, names, families and left-right scores: Party Facts (Döring and Regel 2019) and ParlGov (Döring and Manow 2024)."
```

The sentence names the package version, the DOI when there is one, where
the colors come from and when they were checked. Put it in the figure
note. Run it on the plot with the party scale:
[`cite_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/cite_party_colors.md)
stops on a plot that has none, such as one with a manual scale. If you
changed a color or used `tint`, add a line about it yourself.
