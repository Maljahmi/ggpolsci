# Save a figure at journal size

Saves a plot at the package's default size (`"single"` is 3.5 inches
wide, `"double"` is 7 inches) and, for raster files, 300 dpi. With
`journal`, it also applies the journal's file type and dpi rules from
[`journal_specs`](https://maljahmi.github.io/ggpolsci/reference/journal_specs.md)
(the table holds no width rules yet, so the default widths are used),
and the function says where each rule it used comes from and which
values are package defaults. The file type comes from the extension. PDF
and EPS files use the Cairo devices, which embed fonts. Where Cairo does
not work (for example macOS without XQuartz), they fall back to
ggplot2's default device with a message. TIFF files are compressed with
LZW: on macOS they are written by ragg if it is installed, elsewhere by
R's Cairo TIFF device.

## Usage

``` r
save_figure(
  plot = ggplot2::last_plot(),
  file,
  journal = NULL,
  width = c("single", "double"),
  height = NULL,
  ...
)
```

## Arguments

- plot:

  A ggplot. The default is the last plot drawn.

- file:

  File name, with an extension such as `.pdf`, `.png` or `.tiff`.

- journal:

  Optional journal name or abbreviation, matched without regard to case
  or accents. See
  [`journal_specs`](https://maljahmi.github.io/ggpolsci/reference/journal_specs.md)
  for the journals covered.

- width:

  `"single"`, `"double"`, or a width in inches above 0.

- height:

  Height in inches above 0. The default is 0.75 times the width.

- ...:

  Passed to
  [`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html),
  except `dpi` and `units`. `dpi` sets the resolution of raster files;
  with a journal it cannot be lower than the journal's minimum. Sizes
  are always in inches, so `units` is not allowed.

## Value

`file`, invisibly.

## Details

The message about a journal's rules comes once per journal in a session,
so a later save to the same journal with another width or file type does
not repeat the sources or the package defaults it used.

With a journal, only the minimum resolution and the preferred file types
are applied (and a width, if the journal's rows give one). Font and
color advice in `journal_specs` is not applied; the function tells you
when a journal has some. For journals that ask for figures that read in
grayscale, the colors are checked; see the section on the grayscale
check.

## Legends

[`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
puts the legend at the bottom. With many parties the legend can run past
the edge of a 3.5-inch figure. Use more rows, for example
`+ ggplot2::guides(fill = ggplot2::guide_legend(nrow = 2))`, or move the
legend with `+ ggplot2::theme(legend.position = "right")`.

## Grayscale check

APSR asks for figures that are readable in grayscale, and PSRM asks for
no colors other than grays. When `journal` is one of these, the function
checks the colors of the plot's party, family and EP group scales after
saving. Two colors whose CIELAB lightness (L\*, from 0 for black to 100
for white) differs by less than 10 print as almost the same gray, and
one message names those pairs. Labour red and Conservative blue are such
a pair. The fix is something other than color: outlines, direct labels,
line types or shapes, or colors that differ more in lightness. The file
is saved either way. For PSRM, a message (once per session) also says
that the journal asks for gray figures when no pair is close: passing
the check does not make a color figure fine for PSRM.

The cutoff comes from the option `ggpolsci.min_lightness` (default 10).
L\* is made so that equal steps look like equal steps of gray, and a
step of 10 is a tenth of the range from black to white. Grays closer
than that are hard to tell apart in a small legend key, or after
printing, which shifts grays. Like the other cutoffs, 10 is a rule of
thumb; raise it for small marks. Other grayscale conversions, such as
those of printers or office software, can give different grays, so a
pair close to the cutoff may pass here and still look alike in another
conversion.

For a patchwork figure, the colors of all its plots are checked
together, since they print side by side; a part that is not a ggplot is
not checked, and a message says so. Only the party, family and EP group
scales are checked. Scales made with `check = FALSE` and manual scales,
such as `scale_fill_manual(values = party_colors(...))`, are not
checked, and `options(ggpolsci.check = FALSE)` turns the check off.
[`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
shows the plot in grayscale.

## Examples

``` r
library(ggplot2)
p <- ggplot(mtcars, aes(wt, mpg)) + geom_point() + theme_polsci()
out <- tempfile(fileext = ".png")
save_figure(p, out)
unlink(out)
```
