# Poll trend

A poll tracker is a scatter of polls with a smooth line through them,
one color for each party. There is no function for it in ggpolsci,
because `ggplot2` already does the work and
[`scale_colour_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
adds the party colors. This article shows the recipe. **The polls here
are made up**: they are drawn at random in the article with
[`set.seed()`](https://rdrr.io/r/base/Random.html), around a story that
is not real, so that the code runs without any data. Swap in your own
polls with the same columns.

## Polls with the columns the chart needs

The recipe needs one row for each poll and party: the date of the poll,
the party and its share.

``` r

set.seed(2026)
parties <- c(SPD = 24, CDU = 28, AfD = 17, "B90/Gr" = 14, FDP = 6)
# the share each party moves by over the year, in points
drift <- c(SPD = 4, CDU = -4, AfD = 3, "B90/Gr" = -3, FDP = 1)
n_polls <- 40
dates <- sort(as.Date("2026-01-01") + sample(0:364, n_polls))
t <- as.numeric(dates - min(dates)) / 364

polls <- do.call(rbind, lapply(names(parties), function(p) {
  data.frame(date = dates, party = p,
             share = parties[[p]] + drift[[p]] * t + rnorm(n_polls, sd = 1.2))
}))
head(polls, 3)
#>         date party    share
#> 1 2026-01-12   SPD 24.19967
#> 2 2026-02-04   SPD 23.94708
#> 3 2026-02-11   SPD 24.72901
```

Each party has 40 polls. A loess line needs about 6 or more polls for
each party; with fewer, the line is not worth drawing, and
[`geom_smooth()`](https://ggplot2.tidyverse.org/reference/geom_smooth.html)
will stop or warn.

## The chart

The points are drawn faint (`alpha = 0.3`) so that the line stands out
and the spread of the polls stays visible. `span` sets how closely the
line follows the polls: a small `span` follows each bump, a large one is
smoother. Set `se = FALSE` to leave out the band, which is not a margin
of error of the polls.

``` r

ggplot(polls, aes(date, share, colour = party)) +
  geom_point(alpha = 0.3) +
  geom_smooth(method = "loess", span = 0.3, se = FALSE) +
  scale_colour_party(country = "DEU", by = "name") +
  scale_x_date(date_labels = "%b") +
  labs(x = NULL, y = "Share of the vote (%)", colour = NULL,
       title = "A poll tracker: each poll and a smooth line for each party",
       caption = "Made-up polls, drawn with set.seed(2026); not real data. Loess, span 0.3.") +
  theme_polsci()
```

![](poll-trend_files/figure-html/tracker-1.png)

The parties are named and colored by
[`scale_colour_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md):
`country = "DEU"` tells it which country’s “SPD” is meant. Use
`by = "partyfacts"` if your polls have Party Facts IDs.

## What to check

- **How many polls.** Count the polls for each party before you smooth.
  Few polls give a line that follows the noise.
- **The span.** Try `span = 0.2`, `0.3` and `0.5` and keep the one that
  shows the movement the polls show, not more.
- **The pollster.** Polls of different pollsters differ in house effects
  that a line through all of them does not remove. If you have the
  pollster, show it with a point shape.
- **The caption.** Say where the polls come from and that the line is a
  smooth of them, not a forecast.
