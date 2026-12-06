# Figure rules of political science journals

Some figure rules from journals' author guidelines: minimum resolution,
preferred file types, and short notes on fonts and color. The table
holds no figure widths yet, and other rules are not recorded. AJPS, for
example, asks for no background gridlines and for legends below or
inside the figure with no box. Read the guidelines at each row's
`source_url` before you submit.

## Usage

``` r
journal_specs
```

## Format

A data frame with one row per rule and 7 columns:

- journal:

  Character. The full journal name.

- abbreviation:

  Character. The usual abbreviation, such as "APSR".

- rule:

  Character. The rule name (see Details).

- value:

  Character. The rule: a number for `min_dpi`, a comma-separated list
  for `file_types`, and text for `font` and `color_note`.

- source_url:

  Character. The guidelines page the rule comes from.

- checked_on:

  Date. The day the rule was checked.

- checked_by:

  Character. Initials of the person who checked it.

## Source

The author guidelines of APSR, AJPS, BJPolS, PA, IO and PSRM, and
Cambridge's artwork guide, which they point to. Each row's `source_url`
links the page.

## Details

JOP, EJPR and CPS are not covered yet, because their pages could not be
read automatically.

For APSR, PA, IO and PSRM, `min_dpi` is Cambridge's artwork guide's 1000
dpi for line drawings, which include charts. BJPolS's own page says 300.

One row is one rule. The rules in the table are `min_dpi`, `file_types`,
`font` and `color_note`.
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
also reads the rule names `single_width_in` and `double_width_in` if a
row has them, but no row does yet. `file_types` lists the publisher's
preferred formats, and
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
saves only in those. Of these rules,
[`save_figure()`](https://maljahmi.github.io/ggpolsci/reference/save_figure.md)
applies `min_dpi` and `file_types`; the `font` and `color_note` rows are
advice that it reports but does not apply.

`source_url` can hold several links. Several links are separated by ";
", each optionally followed by a label in parentheses.

## License

CC0 1.0. The rules are public facts, and each row has a source link.

## Examples

``` r
journal_specs[journal_specs$abbreviation == "APSR", c("rule", "value")]
#>         rule
#> 2    min_dpi
#> 3 file_types
#> 4 color_note
#>                                                                                                                         value
#> 2                                                                                                                        1000
#> 3                                                                                                            tif,tiff,eps,pdf
#> 4 Should be readable in grayscale; if in color, vary colors by intensity and tone, not by shade (steps of 15-85% recommended)
```
