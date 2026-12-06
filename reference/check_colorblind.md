# Preview a plot as color-blind readers may see it

Draws five copies of a plot on the current graphics device: as is, as
seen with deuteranopia, protanopia and tritanopia, and in grayscale, as
a black and white print shows it. Use it to see whether the party colors
can still be told apart.

## Usage

``` r
check_colorblind(plot = ggplot2::last_plot())

check_colourblind(plot = ggplot2::last_plot())
```

## Arguments

- plot:

  A ggplot or a patchwork figure. The default is the last plot drawn. A
  patchwork figure needs the patchwork package.

## Value

The five panels as a grid graphics tree, invisibly. The panels are its
children, named `as_is`, `deutan`, `protan`, `tritan` and `grayscale`.
They are laid out in two rows of three.

## Details

The grayscale panel turns each color into the gray of the same lightness
(CIELAB L\*). Two colors with about the same lightness become the same
gray, even when they look very different in color: Labour red and
Conservative blue are an example. The party scales do not check
grayscale, because most sets of party colors would fail.
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
checks it for journals that ask for figures that read in grayscale; see
its section on the grayscale check.

The readability message of the party scales comes once per session for
each distinct problem (a message hidden with
[`suppressMessages()`](https://rdrr.io/r/base/message.html) or the knitr
chunk option `message = FALSE` also counts as shown; set
`options(rlib_message_verbosity = "verbose")` to see it again). To turn
it off for every scale, use `options(ggpolsci.check = FALSE)`; this also
turns off the grayscale check of
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md).

The plot is built once, and each panel recolors the line, fill and text
colors of the built plot, including the colors of the theme and of
images made of colors (such as
[`ggplot2::geom_raster()`](https://ggplot2.tidyverse.org/reference/geom_tile.html)).
Messages given while the plot is built, such as the readability message
of the party scales, appear once. A patchwork figure is previewed whole.

## What the preview shows and leaves out

- The preview models one way of seeing, at full severity. It is not a
  test with color-blind readers, so it can miss problems, and it can
  show differences that milder color blindness does not.

- The simulation follows Machado et al. (2009) at full severity, that
  is, complete dichromacy. That is the cautious choice: most color-blind
  readers see more difference than the preview shows.

- Tritanopia is shown but is not used in the warnings of the party
  scales.

- The grayscale panel uses lightness only (CIELAB L\*). A printer or a
  grayscale conversion in other software can give different grays, so a
  pair close to the cutoff of
  [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  may pass in one and fail in another.

- The panels show colors only, so shapes, labels and line types still
  help readers more than the preview suggests.

- Images made of colors, such as the tiles of
  [`ggplot2::geom_raster()`](https://ggplot2.tidyverse.org/reference/geom_tile.html)
  and the bar of a continuous color legend, are recolored. An imported
  picture (an integer image, for example from
  [`ggplot2::annotation_raster()`](https://ggplot2.tidyverse.org/reference/annotation_raster.html)
  with a `nativeRaster`) is not changed, and the function says so in a
  message. Gradient and pattern fills are left as they are.

## References

Machado, G. M., Oliveira, M. M. and Fernandes, L. A. F. (2009). A
physiologically-based model for simulation of color vision deficiency.
*IEEE Transactions on Visualization and Computer Graphics* 15(6),
1291-1298.

## See also

[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md),
whose `check` argument warns about colors that are hard to tell apart.

## Examples

``` r
library(ggplot2)
uk <- data.frame(party = c("Lab", "Con", "LD", "GP", "SNP"),
                 share = c(33.7, 23.7, 12.2, 6.4, 2.5))
p <- ggplot(uk, aes(party, share, fill = party)) +
  geom_col() +
  scale_fill_party(country = "GBR", check = FALSE)
check_colorblind(p)
```
