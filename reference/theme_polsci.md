# A plain figure theme for political science

A light theme built on
[`ggplot2::theme_minimal()`](https://ggplot2.tidyverse.org/reference/ggtheme.html).
It has a pale major grid, no minor grid, axis text in the ink color, a
bold title and a gray caption, both aligned to the left edge of the
plot, a legend at the bottom and bold facet labels. With the default ink
and paper the theme itself uses only black and grays, so its text, grid
and axes print well in black and white. That says nothing about the
colors of the data: two party colors can print as the same gray. See
[`check_colorblind()`](https://maljahmi.github.io/ggpolsci/reference/check_colorblind.md)
for a grayscale preview, and the grayscale check of
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md).

## Usage

``` r
theme_polsci(
  base_size = 9,
  base_family = "",
  header_family = NULL,
  base_line_size = base_size/22,
  base_rect_size = base_size/22,
  ink = "black",
  paper = "white",
  accent = "#3366FF"
)
```

## Arguments

- base_size:

  Base font size in points.

- base_family:

  Base font family. The default uses the device's font.

- header_family:

  Font family of the titles and headers. `NULL` (the default) uses
  `base_family`.

- base_line_size, base_rect_size:

  Base sizes of line and rectangle elements, as in
  [`ggplot2::theme_minimal()`](https://ggplot2.tidyverse.org/reference/ggtheme.html).

- ink, paper:

  The foreground and background colors (black and white by default),
  passed on to
  [`ggplot2::theme_minimal()`](https://ggplot2.tidyverse.org/reference/ggtheme.html).

- accent:

  The accent color of geoms that use one, such as the line of
  [`ggplot2::geom_smooth()`](https://ggplot2.tidyverse.org/reference/geom_smooth.html).

## Value

A ggplot2 theme.

## Details

The grays of the grid, the axis ticks and the caption are mixes of `ink`
and `paper`, so the theme also works on a tinted or dark paper, for
example `theme_polsci(paper = "#FAF7F2")` or
`theme_polsci(ink = "grey90", paper = "grey10")`. The seat charts of
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
and
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
take their outline, majority line and label colors from the same `ink`
and `paper`.

With many parties the bottom legend can run past the figure edge. Use
`+ ggplot2::guides(fill = ggplot2::guide_legend(nrow = 2))` or
`+ ggplot2::theme(legend.position = "right")`. AJPS wants the legend
below or inside the plot, so use `guide_legend(nrow = 2)` there.

AJPS asks for no background gridlines. To remove them, add
`+ ggplot2::theme(panel.grid = ggplot2::element_blank())`.

## Examples

``` r
library(ggplot2)
ggplot(mtcars, aes(wt, mpg)) +
  geom_point() +
  labs(title = "Fuel economy falls with weight", caption = "Source: mtcars") +
  theme_polsci()


# a dark version
ggplot(mtcars, aes(wt, mpg)) +
  geom_point() +
  theme_polsci(ink = "grey90", paper = "grey10")
```
