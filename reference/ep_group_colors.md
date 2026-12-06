# Colors for the groups of the European Parliament

The groups of the 2024-2029 Parliament, with the colors from the
Parliament's results site. Groups that have ended are not included.

## Usage

``` r
ep_group_colors
```

## Format

A data frame with 9 rows and 7 columns:

- group:

  Character. The short name of the group, such as "EPP".

- name:

  Character. The full official name.

- aliases:

  Character. Other names, separated by " \| ".

- color:

  Character. The color as uppercase `#RRGGBB`.

- source_url:

  Character. A link that supports the color.

- checked_on:

  Date. The day the row was checked.

- checked_by:

  Character. Initials of the person who checked it.

## Source

The European Parliament's results site,
<https://results.elections.europa.eu/en/>.

## Details

The aliases include older and French names of the same groups, so plots
of past terms match: EPP-ED, PPE and PPE-DE (EPP); PES and PSE (S&D);
ELDR and ALDE (Renew); Verts/ALE, the French abbreviation of Greens/EFA;
and GUE/NGL (The Left). ALDE and ELDR take Renew Europe's color, their
successor's. Groups that ended, such as ID, EFDD and ENF, are not
matched; recode them first.

The official colors of EPP and ECR (distance 6.0) and of S&D and The
Left (6.7) look alike in normal vision.

`source_url` can hold several links. Several links are separated by ";
", each optionally followed by a label in parentheses.

## License

CC0 1.0. The colors are public facts, and each row has a source link.

## Examples

``` r
ep_group_colors[, c("group", "color")]
#>        group   color
#> 1        EPP #0155A0
#> 2        S&D #FF0000
#> 3        PfE #003366
#> 4        ECR #1866A5
#> 5      Renew #0099FF
#> 6 Greens/EFA #008200
#> 7   The Left #E42527
#> 8        ESN #212F3C
#> 9         NI #666666
```
