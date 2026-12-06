# How far each party is from the thresholds of the US House and Senate

For each party and each rule in
[chamber_thresholds](https://maljahmi.github.io/ggpolsci/reference/chamber_thresholds.md)
(a majority, cloture, a veto override and so on), the number of seats
the rule needs and how many the party is short of it. The numbers are
those at full membership with every member present and voting: a vacancy
or an absence changes them, and the rules are as of the `as_of` date of
the table (2026-12-04).

## Usage

``` r
threshold_gaps(seats, chamber = c("House", "Senate"))
```

## Arguments

- seats:

  The seats of each party: a named numeric vector, or a data frame with
  the columns `party` and `seats`. Whole numbers of 0 or more; all
  together at most the size of the chamber (435 in the House, 100 in the
  Senate). Put a caucus together before the call, for example the two
  independents who sit with the Democrats.

- chamber:

  `"House"` or `"Senate"`.

## Value

A data frame with one row per party and rule: `chamber`, `rule`,
`party`, `seats`, `need` (the seats the rule needs at full membership),
`gap` (`need` minus `seats`: positive is the number of seats still
needed, 0 or less means the party has the rule alone) and `has` (`gap`
is 0 or less). The attribute `as_of` holds the date of the rules.

## See also

[chamber_thresholds](https://maljahmi.github.io/ggpolsci/reference/chamber_thresholds.md)
for the rules and their sources,
[`geom_seatbar()`](https://maljahmi.github.io/ggpolsci/reference/geom_seatbar.md)
for the chart.

## Examples

``` r
# An illustrative 53-47 Senate
g <- threshold_gaps(c(Republican = 53, Democratic = 47), "Senate")
g[g$party == "Republican", c("rule", "need", "gap", "has")]
#>                                      rule need gap   has
#> 1             Majority of the full Senate   51  -2  TRUE
#> 3                  Cloture on legislation   60   7 FALSE
#> 5                      Override of a veto   67  14 FALSE
#> 7            Conviction after impeachment   67  14 FALSE
#> 9  Proposal of a constitutional amendment   67  14 FALSE
#> 11                  Expulsion of a member   67  14 FALSE
```
