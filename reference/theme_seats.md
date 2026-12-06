# A theme for seat charts

[`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md)
with no axis text, axis titles or ticks and no panel grid, and the
legend at the bottom. Use it with
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md),
whose seat positions mean nothing to the reader. The bars of
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
and the blocks of
[`geom_seat_blocks()`](https://maljahmi.github.io/ggpolsci/reference/geom_seat_blocks.md)
have axes that mean something, so keep the axes there.

## Usage

``` r
theme_seats(...)
```

## Arguments

- ...:

  Passed to
  [`theme_polsci()`](https://maljahmi.github.io/ggpolsci/reference/theme_polsci.md):
  `base_size`, `ink`, `paper` and so on.

## Value

A ggplot2 theme.

## Examples

``` r
seats <- data.frame(party = c("Lab", "Con", "LD"), seats = c(411, 121, 72))
ggplot2::ggplot(seats, ggplot2::aes(seats = seats, fill = party)) +
  geom_parliament() +
  theme_seats()
```
