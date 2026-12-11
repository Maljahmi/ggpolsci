# Interactive seat flow for HTML reports

Draws a
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
result as an interactive chart for R Markdown, Quarto, the RStudio
viewer or a web page. It is the flow of
[autoplot()](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_seat_flow.md)
with three additions:

## Usage

``` r
seat_flow_widget(
  object,
  country = NULL,
  view = c("all", "changed"),
  periods = c("Before", "Now"),
  lump = 0,
  theme = theme_polsci(),
  width = NULL,
  height = NULL,
  elementId = NULL
)
```

## Arguments

- object:

  A result of
  [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md).

- country:

  The country used to find the party colors. `NULL` (the default) uses
  the one that
  [`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)
  kept in the result.

- view:

  The view shown first: `"all"` (the default) or `"changed"`. The
  buttons switch between them.

- periods:

  The labels of the two elections, before and now, such as
  `c("2019", "2024")`. The default is `c("Before", "Now")`.

- lump:

  Parties with fewer seats than this, both before and now, are drawn
  together as "Other" (default 0: none). It keeps a flow with many small
  parties readable. A seat that went from one of them to another still
  counts as a change of hands.

- theme:

  A complete ggplot2 theme,
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
  by default. The paper and ink of the theme are those of the plot.

- width, height:

  The size of the widget, as CSS (such as `"100%"` or `"600px"`) or a
  number of pixels. The default fills the width of the page, with the
  height that keeps the chart's shape.

- elementId:

  The id of the widget's HTML element. `NULL` (the default) lets
  htmlwidgets choose one.

## Value

An htmlwidget. Print it to see it.

## Details

- Hover (or tap) a party to fade the other ribbons and see a summary:
  the seats it kept, won and lost, with the largest moves, and its net
  change.

- Hover a ribbon to see its exact count, including the small ones that
  have no label.

- Two buttons switch between all the seats and only the seats that
  changed hands.

The chart shows seats, not voters, like the static one: the party order,
the colors, the faint ribbons of small changes and the outlines of seats
in redrawn districts are the same. The colors, the paper and the ink
come from `theme`. The widget needs the htmlwidgets package, and no
other JavaScript library.

## See also

[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md),
[`autoplot.ggpolsci_seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_seat_flow.md)

Other seat flow:
[`autoplot.ggpolsci_seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_seat_flow.md),
[`seat_flow()`](https://maljahmi.github.io/ggpolsci/reference/seat_flow.md)

## Examples

``` r
flow <- seat_flow(us_house_2024, us_house_2022, id, winner,
                  country = "USA", redrawn = redrawn)
if (requireNamespace("htmlwidgets", quietly = TRUE)) {
  seat_flow_widget(flow, periods = c("2022", "2024"))
}

{"x":{"rows":{"from":["Rep","Rep","Dem","Dem"],"to":["Rep","Dem","Rep","Dem"],"seats":[211,11,9,204],"redrawn":[31,7,4,25],"kind":["held","changed","changed","held"],"small":[false,false,false,false]},"order_all":["Dem","Rep"],"order_changed_left":["Dem","Rep"],"order_changed_right":["Rep","Dem"],"colors":{"Rep":"#E9151E","Dem":"#003CBA"},"ink":"#000000","paper":"#FFFFFF","periods":["2022","2024"],"view":"all","n":435,"changed":20,"redrawn_given":true,"label_min":6.524999999999999,"title_all":"20 of 435 seats changed hands","title_changed":"Where the 20 seats that changed hands went","caption_all":"Seats, not voters: each ribbon is the seats that went from one party to another. 20 seats changed hands (11 in redrawn districts, outlined).","caption_changed":"Seats, not voters: each ribbon is the seats that went from one party to another. Seats that a party kept are left out. 20 seats changed hands (11 in redrawn districts, outlined).","aria":"Seat flow from 2022 to 2024: 20 of 435 seats changed hands."},"evals":[],"jsHooks":[]}
```
