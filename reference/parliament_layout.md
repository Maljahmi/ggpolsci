# Seat positions for a half-circle or grid seat chart

Places one dot per seat on rows of a half circle, from the left end of
the arc to the right end, or one square per seat in a grid (see the
section Grid). Seats go to parties in the order of `seats`, so the first
party sits on the far left.

## Usage

``` r
parliament_layout(seats, rows = NULL, type = c("arc", "grid"))
```

## Arguments

- seats:

  A vector of whole numbers of 0 or more, one per party, in the order
  the parties should sit from left to right. The total must be at least
  1.

- rows:

  The number of rows of dots or squares: one whole number of 1 or more.
  The default depends on the total number of seats.

- type:

  `"arc"` (the default) for a half circle, or `"grid"` for a grid of
  squares. See the section "Grid".

## Value

A data frame with one row per seat and columns `party` (the names of
`seats`, or the position of the party if `seats` has no names), `x`, `y`
and `row` (1 is the inner row). The half circle has a radius of 1 and
its center is at (0, 0). For the grid, `x` is the column (1 is the left
column), `y` counts up from 1 at the bottom row, and `row` counts down
from 1 at the top row.

## Details

The number of rows grows with the number of seats (5 rows for 100 seats,
10 for 350, 13 for 650). Each row is a half circle with a radius between
0.4 and 1, and the seats are shared between rows in proportion to the
row's length. Seats that do not divide evenly go to the rows with the
largest remainders, outer rows first. Seats are then sorted by angle, so
a party fills a wedge from the inner row to the outer row.

## Grid

With `type = "grid"`, the seats sit in a grid of squares instead of a
half circle. The grid has `rows` rows (by default
`ceiling(sqrt(seats / 2))`, which makes it about twice as wide as it is
tall). Seats are placed column by column from the left, each column from
the top down, so a party fills whole columns and then part of one.

## See also

[`geom_parliament()`](https://maljahmi.github.io/ggpolsci/reference/geom_parliament.md)

## Examples

``` r
parliament_layout(c(Left = 40, Center = 20, Right = 40))
#>      party           x         y row
#> 1     Left -0.40000000 0.0000000   1
#> 2     Left -0.55000000 0.0000000   2
#> 3     Left -0.70000000 0.0000000   3
#> 4     Left -0.85000000 0.0000000   4
#> 5     Left -1.00000000 0.0000000   5
#> 6     Left -0.99371221 0.1119645   5
#> 7     Left -0.84208305 0.1157417   4
#> 8     Left -0.69045291 0.1152162   3
#> 9     Left -0.53798118 0.1143514   2
#> 10    Left -0.97492791 0.2225209   5
#> 11    Left -0.81847969 0.2293273   4
#> 12    Left -0.38042261 0.1236068   1
#> 13    Left -0.66207207 0.2272896   3
#> 14    Left -0.94388333 0.3302791   5
#> 15    Left -0.77962961 0.3386409   4
#> 16    Left -0.50245000 0.2237052   2
#> 17    Left -0.90096887 0.4338837   5
#> 18    Left -0.61563163 0.3331632   3
#> 19    Left -0.72625649 0.4416464   4
#> 20    Left -0.84672420 0.5320321   5
#> 21    Left -0.32360680 0.2351141   1
#> 22    Left -0.44495935 0.3232819   2
#> 23    Left -0.55239836 0.4299489   3
#> 24    Left -0.78183148 0.6234898   5
#> 25    Left -0.65935460 0.5364248   4
#> 26    Left -0.70710678 0.7071068   5
#> 27    Left -0.58017017 0.6212106   4
#> 28    Left -0.47409710 0.5150067   3
#> 29    Left -0.36802183 0.4087297   2
#> 30    Left -0.62348980 0.7818315   5
#> 31    Left -0.23511410 0.3236068   1
#> 32    Left -0.49017827 0.6944244   4
#> 33    Left -0.38286371 0.5860165   3
#> 34    Left -0.53203208 0.8467242   5
#> 35    Left -0.27500000 0.4763140   2
#> 36    Left -0.39105528 0.7547024   4
#> 37    Left -0.43388374 0.9009689   5
#> 38    Left -0.28118680 0.6410413   3
#> 39    Left -0.28464767 0.8009218   4
#> 40    Left -0.33027906 0.9438833   5
#> 41  Center -0.12360680 0.3804226   1
#> 42  Center -0.16995935 0.5230811   2
#> 43  Center -0.17183984 0.6785802   3
#> 44  Center -0.22252093 0.9749279   5
#> 45  Center -0.17293761 0.8322215   4
#> 46  Center -0.11196448 0.9937122   5
#> 47  Center -0.05749065 0.5469870   2
#> 48  Center -0.05780554 0.6976091   3
#> 49  Center -0.05800605 0.8480185   4
#> 50  Center  0.00000000 0.4000000   1
#> 51  Center  0.00000000 1.0000000   5
#> 52  Center  0.05800605 0.8480185   4
#> 53  Center  0.05780554 0.6976091   3
#> 54  Center  0.05749065 0.5469870   2
#> 55  Center  0.11196448 0.9937122   5
#> 56  Center  0.17293761 0.8322215   4
#> 57  Center  0.22252093 0.9749279   5
#> 58  Center  0.17183984 0.6785802   3
#> 59  Center  0.12360680 0.3804226   1
#> 60  Center  0.16995935 0.5230811   2
#> 61   Right  0.33027906 0.9438833   5
#> 62   Right  0.28464767 0.8009218   4
#> 63   Right  0.28118680 0.6410413   3
#> 64   Right  0.43388374 0.9009689   5
#> 65   Right  0.39105528 0.7547024   4
#> 66   Right  0.27500000 0.4763140   2
#> 67   Right  0.53203208 0.8467242   5
#> 68   Right  0.38286371 0.5860165   3
#> 69   Right  0.49017827 0.6944244   4
#> 70   Right  0.23511410 0.3236068   1
#> 71   Right  0.62348980 0.7818315   5
#> 72   Right  0.36802183 0.4087297   2
#> 73   Right  0.47409710 0.5150067   3
#> 74   Right  0.58017017 0.6212106   4
#> 75   Right  0.70710678 0.7071068   5
#> 76   Right  0.65935460 0.5364248   4
#> 77   Right  0.78183148 0.6234898   5
#> 78   Right  0.55239836 0.4299489   3
#> 79   Right  0.32360680 0.2351141   1
#> 80   Right  0.44495935 0.3232819   2
#> 81   Right  0.84672420 0.5320321   5
#> 82   Right  0.72625649 0.4416464   4
#> 83   Right  0.61563163 0.3331632   3
#> 84   Right  0.90096887 0.4338837   5
#> 85   Right  0.50245000 0.2237052   2
#> 86   Right  0.77962961 0.3386409   4
#> 87   Right  0.94388333 0.3302791   5
#> 88   Right  0.66207207 0.2272896   3
#> 89   Right  0.38042261 0.1236068   1
#> 90   Right  0.81847969 0.2293273   4
#> 91   Right  0.97492791 0.2225209   5
#> 92   Right  0.53798118 0.1143514   2
#> 93   Right  0.69045291 0.1152162   3
#> 94   Right  0.84208305 0.1157417   4
#> 95   Right  0.99371221 0.1119645   5
#> 96   Right  0.40000000 0.0000000   1
#> 97   Right  0.55000000 0.0000000   2
#> 98   Right  0.70000000 0.0000000   3
#> 99   Right  0.85000000 0.0000000   4
#> 100  Right  1.00000000 0.0000000   5
parliament_layout(c(Left = 40, Center = 20, Right = 40), type = "grid")
#>      party  x y row
#> 1     Left  1 8   1
#> 2     Left  1 7   2
#> 3     Left  1 6   3
#> 4     Left  1 5   4
#> 5     Left  1 4   5
#> 6     Left  1 3   6
#> 7     Left  1 2   7
#> 8     Left  1 1   8
#> 9     Left  2 8   1
#> 10    Left  2 7   2
#> 11    Left  2 6   3
#> 12    Left  2 5   4
#> 13    Left  2 4   5
#> 14    Left  2 3   6
#> 15    Left  2 2   7
#> 16    Left  2 1   8
#> 17    Left  3 8   1
#> 18    Left  3 7   2
#> 19    Left  3 6   3
#> 20    Left  3 5   4
#> 21    Left  3 4   5
#> 22    Left  3 3   6
#> 23    Left  3 2   7
#> 24    Left  3 1   8
#> 25    Left  4 8   1
#> 26    Left  4 7   2
#> 27    Left  4 6   3
#> 28    Left  4 5   4
#> 29    Left  4 4   5
#> 30    Left  4 3   6
#> 31    Left  4 2   7
#> 32    Left  4 1   8
#> 33    Left  5 8   1
#> 34    Left  5 7   2
#> 35    Left  5 6   3
#> 36    Left  5 5   4
#> 37    Left  5 4   5
#> 38    Left  5 3   6
#> 39    Left  5 2   7
#> 40    Left  5 1   8
#> 41  Center  6 8   1
#> 42  Center  6 7   2
#> 43  Center  6 6   3
#> 44  Center  6 5   4
#> 45  Center  6 4   5
#> 46  Center  6 3   6
#> 47  Center  6 2   7
#> 48  Center  6 1   8
#> 49  Center  7 8   1
#> 50  Center  7 7   2
#> 51  Center  7 6   3
#> 52  Center  7 5   4
#> 53  Center  7 4   5
#> 54  Center  7 3   6
#> 55  Center  7 2   7
#> 56  Center  7 1   8
#> 57  Center  8 8   1
#> 58  Center  8 7   2
#> 59  Center  8 6   3
#> 60  Center  8 5   4
#> 61   Right  8 4   5
#> 62   Right  8 3   6
#> 63   Right  8 2   7
#> 64   Right  8 1   8
#> 65   Right  9 8   1
#> 66   Right  9 7   2
#> 67   Right  9 6   3
#> 68   Right  9 5   4
#> 69   Right  9 4   5
#> 70   Right  9 3   6
#> 71   Right  9 2   7
#> 72   Right  9 1   8
#> 73   Right 10 8   1
#> 74   Right 10 7   2
#> 75   Right 10 6   3
#> 76   Right 10 5   4
#> 77   Right 10 4   5
#> 78   Right 10 3   6
#> 79   Right 10 2   7
#> 80   Right 10 1   8
#> 81   Right 11 8   1
#> 82   Right 11 7   2
#> 83   Right 11 6   3
#> 84   Right 11 5   4
#> 85   Right 11 4   5
#> 86   Right 11 3   6
#> 87   Right 11 2   7
#> 88   Right 11 1   8
#> 89   Right 12 8   1
#> 90   Right 12 7   2
#> 91   Right 12 6   3
#> 92   Right 12 5   4
#> 93   Right 12 4   5
#> 94   Right 12 3   6
#> 95   Right 12 2   7
#> 96   Right 12 1   8
#> 97   Right 13 8   1
#> 98   Right 13 7   2
#> 99   Right 13 6   3
#> 100  Right 13 5   4
```
