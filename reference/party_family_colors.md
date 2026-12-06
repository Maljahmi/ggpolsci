# Colors for the ten ParlGov party families

One color for each of ParlGov's nine families and for "no family", with
a short reason for each choice.
[`scale_fill_family()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
and
[`scale_color_family()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_family.md)
use them.

## Usage

``` r
party_family_colors
```

## Format

A data frame with 10 rows and 6 columns:

- family:

  Character. The family name, as in `party_table$family`.

- family_short:

  Character. A short name for the family.

- color:

  Character. The color as uppercase `#RRGGBB`.

- rationale:

  Character. A one-line reason for the color.

- checked_on:

  Date. The day the row was checked.

- checked_by:

  Character. Initials of the person who checked it.

## Source

ParlGov's family scheme
([doi:10.7910/DVN/2VZ5ZC](https://doi.org/10.7910/DVN/2VZ5ZC) ). The
colors are the package's own choices.

## Details

The families and their membership are ParlGov's choices; for example,
ParlGov puts the SNP in social democracy and Plaid Cymru in special
issue. "Liberal" is the European sense (the FDP, the Liberal Democrats).
The colors follow European conventions (conservative blue, social
democratic red), the reverse of US party colors, so US figures should
use
[`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).

The ten colors pass the package's similarity check together, in normal
vision and in simulated deuteranopia and protanopia. Tritanopia is not
checked. Its weakest pair is Special issue and Liberal.

## License

CC0 1.0. The colors are public facts and the family names come from
ParlGov (CC0).

## Examples

``` r
party_family_colors[, c("family", "color")]
#>                 family   color
#> 1  Communist/Socialist #8B001E
#> 2      Green/Ecologist #008E60
#> 3     Social democracy #C1421A
#> 4              Liberal #FEC400
#> 5  Christian democracy #D98519
#> 6             Agrarian #BDCA8F
#> 7         Conservative #5D80C0
#> 8           Right-wing #454367
#> 9        Special issue #F2A0BE
#> 10           no family #5E5E5F
```
