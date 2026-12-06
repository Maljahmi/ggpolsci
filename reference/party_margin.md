# Winner and winning margin as one value, for margin maps

Turns each district's winner and winning margin into one value of the
form `"<winner>|<bin>"`, for example `"Lab|under 5"`. Give the result to
[`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md)
to shade each winner's color by how close the race was.

## Usage

``` r
party_margin(winner, margin, breaks = c(5, 10))
```

## Arguments

- winner:

  The winning party of each district: a character vector or a factor. A
  blank name counts as no winner, like `NA`. Give a factor (for example
  from
  [`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md))
  to set the order of the parties in the legend.

- margin:

  The winning margin of each district, in percentage points (numbers of
  0 or more, or `NA`). It must have the same length as `winner`. If
  every margin is 1 or less, the function gives one message that the
  margins look like shares (0 to 1). An uncontested seat should be `NA`
  (the "no margin" gray); a margin of 100 or `Inf` puts it in the top
  bin.

- breaks:

  The bin limits in percentage points: finite, positive numbers in
  increasing order. `c(5, 10)` makes three bins.

## Value

A factor with one value per district, of the form `"winner|bin"`.

## Details

The margin is the gap between the first and the second candidate or
party, in percentage points of the valid votes, in the count that
decided the seat. It is a distance, so it is 0 or more. A margin of
`NA`, for example an uncontested seat, gives `NA`, and so does a missing
or blank winner.

The bins are closed on the left. With the default `breaks = c(5, 10)`
they are "under 5" (0 up to, but not including, 5), "5 to 10" and "10 or
more". The bin is written into the value itself, not kept in an
attribute, because attributes are lost when a column is subset or passed
through ggplot2.

The levels run party by party, closest bin first. The parties come in
the order of `levels(winner)` if `winner` is a factor, and in sorted
order otherwise. Every party gets every bin as a level.

## Reading a margin map

- The margin does not show who came second, or the winner's share. A
  3-point win over Reform and a 3-point win over the Conservatives get
  the same shade, and a seat in the safest bin can be won on 35% of the
  vote. Map `runner_up` or `winner_share` to show those.

- The margin is not the swing needed. If votes move only between the
  first two, a seat changes hands at a swing of about half its margin: a
  10-point seat needs a 5-point swing.

- Some seats are not contested by the main parties, such as the
  Speaker's seat (Chorley: 60.6 points over the Greens). Their margin
  says nothing about competition, but they look safe; set it to `NA` to
  show such a seat in the flat "no margin" gray.

- In list PR and mixed systems, the color shows the party with the most
  votes in the district, which need not win the seat, or more seats than
  the runner-up. In Germany in 2025, 23 candidates who won the most
  first votes in their constituency got no seat, because their party's
  second votes did not cover them.

- The bins are not the "lean", "likely" and "safe" ratings of
  forecasters (such as the Cook Political Report); they describe a
  result that is already known.

- In Australia, the AEC's margin is the winner's two-candidate-preferred
  share minus 50, half the gap between the final two candidates. Double
  it for a gap comparable to a UK margin.

- In two-round systems, use the margin of the deciding round.

- A margin map loses the winner in grayscale, because the bins differ in
  lightness and the parties differ in hue.

- Large rural districts weigh more on a map than dense cities. A hex or
  tile map can read better for seats.

## See also

[`scale_fill_party_margin()`](https://maljahmi.github.io/ggpolsci/reference/scale_fill_party_margin.md)

## Examples

``` r
party_margin(c("Lab", "Con", "Lab", NA), c(3, 12, 7.5, 2))
#> [1] Lab|under 5    Con|10 or more Lab|5 to 10    <NA>          
#> 6 Levels: Con|under 5 Con|5 to 10 Con|10 or more Lab|under 5 ... Lab|10 or more

# Your own bins
party_margin(c("Lab", "Con"), c(3, 12), breaks = c(2.5, 10))
#> [1] Lab|2.5 to 10  Con|10 or more
#> 6 Levels: Con|under 2.5 Con|2.5 to 10 Con|10 or more ... Lab|10 or more

# A tile map of made-up districts
if (requireNamespace("ggplot2", quietly = TRUE)) {
  d <- expand.grid(x = 1:4, y = 1:3)
  d$winner <- factor(rep(c("Lab", "Con", "Lab", "Con"), 3),
                     levels = c("Lab", "Con"))
  d$margin <- c(2, 8, 14, 4, 11, 6, 1, 20, 9, 3, 16, 7)
  d$result <- party_margin(d$winner, d$margin)
  ggplot2::ggplot(d, ggplot2::aes(x, y, fill = result)) +
    ggplot2::geom_tile() +
    ggplot2::theme_void()
}
```
