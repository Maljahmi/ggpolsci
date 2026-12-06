# Animating ggpolsci

The seat charts of ggpolsci move with
[gganimate](https://gganimate.com/):
[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
and
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
lay out every state of the animation on its own, each party keeps its
key from one state to the next, and the majority numbers are rounded
when the label is drawn, so a frame between two states shows whole
seats. gganimate is optional and is not imported by ggpolsci. Every
animation below has a still version after it, for print and for readers
who prefer no motion.

## A recipe that works every time

Six habits keep an animation of a political chart readable:

1.  **One state per frame of meaning.** `transition_states(state, 2, 1)`
    holds each state for 1 unit and moves between states for 2.
2.  **Smooth easing.** `ease_aes("cubic-in-out")` slows the move at both
    ends.
3.  **Fade what appears and disappears.** `enter_fade()` and
    `exit_fade()` stop dots that do not exist in both states from
    popping in.
4.  **Fix the factor levels** of the party column, so the left-right
    order of the parties and their colors do not change from state to
    state. Use one
    [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)
    for all states.
5.  **Fix `rows`** in
    [`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)
    when the chamber changes size, so the half circle keeps its shape.
6.  **Put the number in the title** with `{closest_state}`: write the
    state labels so they carry the number, such as “CDU/CSU + SPD: 328
    seats”.

Keep the GIFs small: 700 pixels wide and at most 80 frames, as here.

## The showcase: a tug of war through coalition options

The Bundestag of 2025, four possible governments one after the other.
The government is pulled from the left and the opposition from the
right; where they meet is the majority.

``` r

de <- subset(elections_example, country == "DEU" & seats > 0)
de$party <- party_factor(de$party, country = "DEU")
need <- sum(de$seats) %/% 2 + 1

options <- list(
  "CDU/CSU + SPD"            = c("CDU", "CSU", "SPD"),
  "CDU/CSU + Greens"         = c("CDU", "CSU", "B90/Gr"),
  "CDU/CSU + Greens + Linke" = c("CDU", "CSU", "B90/Gr", "Linke"),
  "AfD + CDU/CSU"            = c("AfD", "CDU", "CSU")
)
state_label <- function(name, gov) {
  s <- sum(de$seats[de$party %in% gov])
  sprintf("%s: %d seats, %s", name, s,
          if (s >= need) sprintf("%d over a majority", s - need)
          else sprintf("%d short", need - s))
}
tug <- do.call(rbind, lapply(names(options), function(nm) {
  transform(de, state = state_label(nm, options[[nm]]),
            side = ifelse(party %in% options[[nm]], "government", "opposition"))
}))
tug$state <- factor(tug$state, levels = unique(tug$state))

p_tug <- ggplot(tug, aes(seats = seats, fill = party, side = side, y = "Seats")) +
  geom_seatbar(layout = "tug", majority = TRUE) +
  scale_fill_party(country = "DEU", name = NULL, check = FALSE) +
  scale_x_continuous(breaks = seq(0, 600, 200)) +
  guides(fill = guide_legend(nrow = 1)) +
  labs(x = "Seats", y = NULL,
       caption = "Source: Die Bundeswahlleiterin, Bundestag election 2025 (dl-de/by-2-0). Seat arithmetic only.") +
  theme_polsci() +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank())
```

``` r

gif(p_tug +
      transition_states(state, transition_length = 2, state_length = 1) +
      ease_aes("cubic-in-out") + enter_fade() + exit_fade() +
      labs(title = "{closest_state}"),
    height = 300, nframes = 72)
```

![A horizontal bar of the 630 Bundestag seats that changes from one
government to the next. The government's parties are stacked from the
left and the opposition's from the right, with a dashed line at the
majority of 316 seats. The title names the government and says how many
seats it is over or short of a
majority.](animating_files/figure-html/tug-gif-1.gif)

The still version puts the four states in four rows:

``` r

p_tug + facet_wrap(vars(state), ncol = 1) +
  labs(title = "Four possible governments in the 2025 Bundestag")
```

![](animating_files/figure-html/tug-static-1.png)

## The ghost ring, 2021 to 2025

The ring of `geom_parliament(ghost = "ring")` keeps the 2021 result in
place while the seats move from their 2021 number to their 2025 number.
The Bundestag shrank from 736 to 630 seats, so the dots that do not
exist in both years fade, and the FDP, with 92 seats in 2021 and none in
2025, runs out.

``` r

g <- subset(elections_example, country == "DEU" & !lumped &
              (seats > 0 | seats_prev %in% 1:1000))
g$party <- party_factor(g$party, country = "DEU")
ghost <- rbind(
  transform(g, state = sprintf("2021: %d seats", sum(g$seats_prev)),
            seats = seats_prev),
  transform(g, state = sprintf("2025: %d seats", sum(g$seats)))
)
ghost$state <- factor(ghost$state, levels = unique(ghost$state))

p_ghost <- ggplot(ghost, aes(seats = seats, seats_prev = seats_prev, fill = party)) +
  geom_parliament(ghost = "ring", majority = TRUE, rows = 14, colour = NA) +
  scale_fill_party(country = "DEU", name = NULL, check = FALSE) +
  guides(fill = guide_legend(nrow = 1)) +
  labs(caption = "Source: Die Bundeswahlleiterin (dl-de/by-2-0). The ring is the 2021 result, as shares of its total.") +
  theme_polsci() +
  theme(axis.text = element_blank(), axis.title = element_blank(),
        axis.ticks = element_blank(), panel.grid = element_blank())
```

``` r

gif(p_ghost +
      transition_states(state, transition_length = 2, state_length = 1) +
      ease_aes("cubic-in-out") + enter_fade() + exit_fade() +
      labs(title = "Bundestag {closest_state}"),
    height = 440, nframes = 60)
```

![A half-circle seat chart of the German Bundestag that changes from the
2021 result, 736 seats, to the 2025 result, 630 seats. An outer faded
ring shows the 2021 shares and stays fixed. The dots move to their 2025
numbers: the FDP's dots fade out and the AfD's
grow.](animating_files/figure-html/ghost-gif-1.gif)

``` r

p_ghost + facet_wrap(vars(state), nrow = 1) +
  labs(title = "Bundestag 2021 and 2025")
```

![](animating_files/figure-html/ghost-static-1.png)

## From votes to seats, 2021 to 2025

`geom_seat_vote(style = "ribbon")` joins each party’s share of the votes
to its share of the seats. As states, the ribbons of 2021 become those
of 2025. A party that did not stand in 2021 (the BSW) has no votes and
no seats then, which is a true 0. Between two states the layer rounds
the seats it prints, so the labels stay whole numbers, and the vote
shares keep one decimal. For an animation you would rather not label,
`labels = FALSE` leaves out the party labels and the note on the small
parties.

``` r

r <- subset(elections_example, country == "DEU")
r$party <- party_factor(r$party, country = "DEU")
zero <- function(x) ifelse(is.na(x), 0, x)
ribbon <- rbind(
  transform(r, state = "2021", votes = zero(votes_prev), seats = zero(seats_prev)),
  transform(r, state = "2025")
)
ribbon$state <- factor(ribbon$state, levels = c("2021", "2025"))

ribbon_plot <- function(min_label = 0.03) {
  ggplot(ribbon, aes(votes = votes, seats = seats, fill = party, lumped = lumped)) +
    geom_seat_vote(style = "ribbon", min_label = min_label) +
    scale_fill_party(country = "DEU", check = FALSE, guide = "none") +
    scale_x_continuous(breaks = c(1.55, 5.05), labels = c("Votes", "Seats")) +
    labs(x = NULL, y = "Share (%)",
         caption = "Source: Die Bundeswahlleiterin (dl-de/by-2-0). Shares, not transfers of votes.") +
    theme_polsci()
}
p_ribbon <- ribbon_plot()
```

``` r

gif(ribbon_plot() +
      transition_states(state, transition_length = 2, state_length = 1) +
      ease_aes("cubic-in-out") + enter_fade() + exit_fade() +
      labs(title = "German federal election {closest_state}"),
    height = 460, nframes = 50)
```

![Two stacked bars joined by ribbons, votes on the left and seats on the
right, for the German federal election. The picture changes from 2021 to
2025: the FDP's ribbon thins to nothing, the AfD's and the Linke's grow,
and a ribbon for the BSW appears in
2025.](animating_files/figure-html/ribbon-gif-1.gif)

``` r

p_ribbon + facet_wrap(vars(state), nrow = 1) +
  labs(title = "From votes to seats, 2021 and 2025")
```

![](animating_files/figure-html/ribbon-static-1.png)

## A swingometer needle

The dial of the [swingometer
article](https://maljahmi.github.io/ggpolsci/articles/swingometer.md)
with a needle that sweeps from a swing of 14 points to the Conservatives
to 14 points to Labour. At each swing the title says who would have how
many seats. The bands are fixed; only the needle and the title move, so
this uses `transition_manual()`, one frame per swing.

``` r

bands <- swing_bands(districts_votes, "Lab", "Con", swing = seq(-15, 15, 0.25),
                     type = "uniform", exclude = c("SF", "Speaker"))

# the bands as runs of equal labels (see the swingometer article)
runs <- rle(as.character(bands$band))
end <- cumsum(runs$lengths)
start <- end - runs$lengths + 1
edges <- data.frame(band = runs$values,
                    from = bands$swing[start] - 0.125,
                    to = bands$swing[end] + 0.125)
edges$from[1] <- min(bands$swing)
edges$to[nrow(edges)] <- max(bands$swing)
edges <- edges[!is.na(edges$band), ]
fills <- c(party_colors("Lab", country = "GBR"),
           party_colors("Lab", country = "GBR", tint = 0.55),
           party_colors("Con", country = "GBR", tint = 0.55),
           party_colors("Con", country = "GBR"))
names(fills) <- levels(bands$band)
edges$fill <- fills[edges$band]

# one frame per swing, from -14 to +14 in steps of 0.5
steps <- bands[bands$swing %in% seq(-14, 14, 0.5), ]
steps$frame <- factor(sprintf("%+.1f points: Lab %d, Con %d", steps$swing,
                              steps$seats_a, steps$seats_b),
                      levels = sprintf("%+.1f points: Lab %d, Con %d", steps$swing,
                                       steps$seats_a, steps$seats_b))

p_needle <- ggplot() +
  geom_rect(data = edges, aes(xmin = from, xmax = to, ymin = 0, ymax = 1, fill = fill),
            colour = "white", linewidth = 0.4) +
  geom_segment(data = steps, aes(x = swing, xend = swing, y = 0, yend = 1),
               linewidth = 1.2) +
  scale_fill_identity() +
  scale_x_continuous(limits = c(-15, 15), breaks = seq(-15, 15, 5), expand = c(0, 0),
                     labels = function(x) ifelse(x == 0, "0", sprintf("%+d", as.integer(x)))) +
  scale_y_continuous(limits = c(0, 1.3), breaks = NULL, expand = c(0, 0)) +
  coord_radial(start = -pi / 2, end = pi / 2, inner.radius = 0.35, expand = FALSE) +
  labs(x = NULL, y = NULL,
       caption = paste0("Uniform two-party swing on the 2024 seats; positive towards Labour. ",
                        "A mechanical what-if, not a forecast.\n",
                        "Bands, left to right: Con majority, Con largest (hung), Lab largest (hung), Lab majority.")) +
  theme_polsci() +
  theme(panel.grid = element_blank(), axis.text.theta = element_text(size = 7),
        axis.ticks.theta = element_blank())
```

``` r

gif(p_needle +
      transition_manual(frame) +
      labs(title = "Swing {current_frame}"),
    height = 380, nframes = nlevels(steps$frame), fps = 10)
```

![A half-circle swingometer dial with four colored bands: a Conservative
majority at the left end, then Conservatives largest, Labour largest and
a Labour majority at the right end. A needle sweeps from the left end to
the right end. The title gives the swing and the seats of Labour and the
Conservatives at that
swing.](animating_files/figure-html/needle-gif-1.gif)

The still version is the dial of the swingometer article: see [the
swingometer](https://maljahmi.github.io/ggpolsci/articles/swingometer.md)
for the strip and the dial with the 2024 and model needles.

## Motion and access

- **Reduced motion.** A GIF cannot follow a reader’s “reduce motion”
  setting. Every animation here is followed by a still version that
  shows the same states, and the text around it says what changes. On
  your own page, put the still version in the page and offer the GIF
  behind a link or a “play” control, or wrap it in `<picture>` with a
  `prefers-reduced-motion: reduce` media query that serves the still
  image.
- **Alt text.** Give each GIF `fig.alt` that names the states, as above,
  since the title that changes is part of the image.
- **Size.** Keep GIFs to 80 frames and 700 pixels wide or fewer; for a
  long sequence, use
  [`gganimate::anim_save()`](https://gganimate.com/reference/anim_save.html)
  to a video instead.
- **Static output.** In a journal figure, use the still version.
  [`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
  takes any of the faceted plots above.
