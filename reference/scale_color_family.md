# Color scales for party families and European Parliament groups

Discrete color and fill scales for ParlGov party families (such as
"Social democracy") and for European Parliament groups (such as "EPP").
Values that match nothing, and `NA`, get the `unknown` color; one
message lists the values that were not found (once per session). Levels
of a factor that the plot does not use are never looked up, unless
`drop = FALSE` or `limits` keeps them. Case, accents and punctuation do
not matter. These scales have no `country`, `by`, `order` or `tint`
argument.

## Usage

``` r
scale_color_family(
  ...,
  unknown = "grey60",
  check = getOption("ggpolsci.check", TRUE)
)

scale_colour_family(
  ...,
  unknown = "grey60",
  check = getOption("ggpolsci.check", TRUE)
)

scale_fill_family(
  ...,
  unknown = "grey60",
  check = getOption("ggpolsci.check", TRUE)
)

scale_color_epgroup(
  ...,
  unknown = "grey60",
  check = getOption("ggpolsci.check", TRUE)
)

scale_colour_epgroup(
  ...,
  unknown = "grey60",
  check = getOption("ggpolsci.check", TRUE)
)

scale_fill_epgroup(
  ...,
  unknown = "grey60",
  check = getOption("ggpolsci.check", TRUE)
)
```

## Arguments

- ...:

  Other arguments passed on to
  [`ggplot2::discrete_scale()`](https://ggplot2.tidyverse.org/reference/discrete_scale.html),
  such as `name`, `breaks`, `labels`, `limits`, `guide` or
  `na.translate`. A first argument without a name is the legend title,
  as in
  [`ggplot2::scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html).
  Use `aesthetics = c("colour", "fill")` to color both with one scale.
  `palette` and `na.value` are not allowed; use `unknown` for the color
  of `NA`.

- unknown:

  The color for `NA` and for values that match nothing.

- check:

  `TRUE` to check that the colors can be told apart, or `FALSE` for no
  check. The default is `getOption("ggpolsci.check", TRUE)`. See
  [`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md).

## Value

A ggplot2 discrete scale.

## Families

Values match the family name or its short code. The ten families (with
codes) are Communist/Socialist (com), Green/Ecologist (eco), Social
democracy (soc), Liberal (lib), Christian democracy (chr), Agrarian
(agr), Conservative (con), Right-wing (right), Special issue (spec) and
no family (none). Values from other schemes, such as CHES names, "Green"
or "Social Democrats", are not matched; recode them first.

## European Parliament groups

Values match the group abbreviation (EPP, S&D, PfE, ECR, Renew,
Greens/EFA, The Left, ESN, NI), the full name or an alias such as "Renew
Europe". Older and French names of current groups match through the
aliases: EPP-ED, PPE and PPE-DE (EPP); PES and PSE (S&D); ELDR and ALDE
(Renew); Verts/ALE, the French abbreviation of Greens/EFA; and GUE/NGL
(The Left). ALDE and ELDR get Renew Europe's color, their successor's.
Groups that ended, such as ID, EFDD and ENF, are not matched; recode
them first.

The official colors of EPP and ECR, and of S&D and The Left, look alike,
so the readability message usually appears on a plot of all the groups.
It comes once per session. Use `check = FALSE` to turn it off for one
scale, or `options(ggpolsci.check = FALSE)` for all of them.

## Readability check

With `check = TRUE`, the scales run the same readability check as
[`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md);
see its section on the readability check. Each distinct message is shown
once per session. A message hidden with
[`suppressMessages()`](https://rdrr.io/r/base/message.html) or the knitr
chunk option `message = FALSE` also counts as shown; set
`options(rlib_message_verbosity = "verbose")` to see the messages again.
The option `ggpolsci.check` sets the default of `check` for every scale.

## See also

[`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
for the party scales.

## Examples

``` r
library(ggplot2)
fam <- data.frame(family = c("Social democracy", "Conservative",
                             "Green/Ecologist"),
                  n = c(3, 2, 1))
ggplot(fam, aes(family, n, fill = family)) +
  geom_col() +
  scale_fill_family(check = FALSE)


# European Parliament groups
ep <- data.frame(group = c("EPP", "S&D", "Renew", "Greens/EFA"),
                 seats = c(188, 136, 77, 53))
ggplot(ep, aes(group, seats, fill = group)) +
  geom_col() +
  scale_fill_epgroup(check = FALSE)
```
