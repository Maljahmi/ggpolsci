# Vote thresholds of the US House and Senate, with their sources

One row for each rule that sets a number of seats in the House or the
Senate: a majority, cloture, the override of a veto, the proposal of a
constitutional amendment, conviction after impeachment and expulsion.
Every row cites the clause of the Constitution or the Senate rule that
sets it.
[`threshold_gaps()`](https://maljahmi.github.io/ggpolsci/reference/threshold_gaps.md)
gives each party's distance to them.

## Usage

``` r
chamber_thresholds
```

## Format

A data frame with 10 rows and 8 columns:

- chamber:

  Character. "House" (435 seats) or "Senate" (100).

- rule:

  Character. The name of the rule.

- fraction:

  Numeric. The share of the base the rule asks for.

- base:

  Character. What the share is of: all members, members present, members
  present and voting, or senators duly chosen and sworn.

- seats_at_full_membership:

  Integer. The seats the rule needs when the chamber is full and
  everyone votes.

- source:

  Character. The Constitution (article, section, clause) or the Senate
  rule.

- as_of:

  Date. The day the rules were checked, 2026-12-04.

- caveat:

  Character. What the number leaves out.

## Source

The Constitution of the United States, Art. I, ss. 3, 5 and 7 and Art.
V, and the Standing Rules of the Senate, Rule XXII. Built by
`data-raw/chamber_thresholds.R`.

## Details

`fraction` is the share the rule asks for. At `0.5` the rule needs more
than half, so 51 of 100 and 218 of 435; at any other fraction it needs
at least that share, so 60 of 100 for three-fifths and 67 and 290 for
two-thirds. `seats_at_full_membership` is the number at full membership
with every member present and voting. Two-thirds of those present, or
present and voting, is a smaller number when members are absent, and a
vacancy changes every number: the `caveat` column says what else to
know. A vote to change the Senate's own rules needs two-thirds of the
senators present and voting for cloture, which the table does not list.
Rules and precedents change, so the table is dated by `as_of`.

## License

The text of the Constitution and the Senate rules is in the public
domain; the table is released with the package under the MIT license.

## See also

[`threshold_gaps()`](https://maljahmi.github.io/ggpolsci/reference/threshold_gaps.md)

## Examples

``` r
chamber_thresholds[, c("chamber", "rule", "seats_at_full_membership", "source")]
#>    chamber                                   rule seats_at_full_membership
#> 1   Senate            Majority of the full Senate                       51
#> 2   Senate                 Cloture on legislation                       60
#> 3   Senate                     Override of a veto                       67
#> 4   Senate           Conviction after impeachment                       67
#> 5   Senate Proposal of a constitutional amendment                       67
#> 6   Senate                  Expulsion of a member                       67
#> 7    House             Majority of the full House                      218
#> 8    House                     Override of a veto                      290
#> 9    House Proposal of a constitutional amendment                      290
#> 10   House                  Expulsion of a member                      290
#>                                                                                                                           source
#> 1  U.S. Constitution, Art. I, s. 5, cl. 1 (a majority is a quorum); Art. I, s. 3, cl. 4 (the Vice President's tie-breaking vote)
#> 2                                                                           Standing Rules of the Senate, Rule XXII, paragraph 2
#> 3                                                                                         U.S. Constitution, Art. I, s. 7, cl. 2
#> 4                                                                                         U.S. Constitution, Art. I, s. 3, cl. 6
#> 5                                                                                                      U.S. Constitution, Art. V
#> 6                                                                                         U.S. Constitution, Art. I, s. 5, cl. 2
#> 7                                                                U.S. Constitution, Art. I, s. 5, cl. 1 (a majority is a quorum)
#> 8                                                                                         U.S. Constitution, Art. I, s. 7, cl. 2
#> 9                                                                                                      U.S. Constitution, Art. V
#> 10                                                                                        U.S. Constitution, Art. I, s. 5, cl. 2
```
