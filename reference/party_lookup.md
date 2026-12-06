# Look up parties in the party table

Finds the rows of the party table that match names or IDs. Names are
compared with the short, English and native names and with each alias,
first exactly and then after folding case, accents and punctuation. The
names in the table are in Latin letters (Party Facts romanizes other
scripts), so type the romanized name. Text in another script is compared
exactly, apart from case.

## Usage

``` r
party_lookup(x, country = NULL, by = "auto")
```

## Arguments

- x:

  Party names or IDs. A vector of text, a factor or numbers.

- country:

  Optional ISO 3166 alpha-3 country codes (for example `"GBR"`) that
  limit the search. One code applies to every value of `x`. A vector
  with one code per value applies each code to its own value (`NA`
  searches all countries), so a bare data frame column and `df$col`
  behave the same. To search a set of countries, give a
  [`list()`](https://rdrr.io/r/base/list.html): a list of length 1 holds
  one set for every value, and a list with one entry per value holds one
  set per value, such as `list("GBR", c("DEU", "AUT"))`. Any other
  length is an error of class `ggpolsci_error_country_length`. The party
  scales
  ([`scale_fill_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md)
  and
  [`scale_color_party()`](https://maljahmi.github.io/ggpolsci/reference/scale_color_party.md))
  and the labeller of
  [`label_party()`](https://maljahmi.github.io/ggpolsci/reference/label_party.md)
  work differently: there a vector of codes is a set for the whole plot.

- by:

  What `x` holds: `"auto"`, `"partyfacts"`, `"parlgov"`, `"manifesto"`
  or `"name"`.

## Value

A data frame with an `input` column (a copy of `x`) followed by the
columns of the party table, one row per element of `x`. A value with no
match gets a row of `NA`.

## Details

With `by = "auto"`, numbers are read as Party Facts IDs and text
(including factors and digit strings such as `"9001"`) as names. For
ParlGov or Manifesto IDs, or for IDs stored as text, say so with `by`.

If one value matches two or more parties, the function stops and names
each party. Pass `country` or use IDs to settle it. Common English words
such as "Democrats" or "Republicans" match the US parties unless
`country` is given, so pass `country` for other countries' parties.

Some aliases name an older party that ParlGov counts as the same party
as a newer one, such as UMP for The Republicans (France) or PdL for
Forza Italia. The lookup then returns the newer party's row and Party
Facts ID; the notes on those rows give the older party's Party Facts ID.

Values that match no party get an `NA` row, and one message lists them.
When a name is close to names in the table (of the same countries, or of
all countries without `country`), the message asks "Did you mean" and
gives up to three. A name that holds the value as a whole word is
suggested only when `country` is given. The same message is shown once
per session. A message hidden with
[`suppressMessages()`](https://rdrr.io/r/base/message.html) or the knitr
chunk option `message = FALSE` also counts as shown. To see the messages
again, set `options(rlib_message_verbosity = "verbose")`, which shows
each message every time.

## See also

[`party_colors()`](https://maljahmi.github.io/ggpolsci/reference/party_colors.md),
[`add_party_colors()`](https://maljahmi.github.io/ggpolsci/reference/add_party_colors.md),
[`party_factor()`](https://maljahmi.github.io/ggpolsci/reference/party_factor.md)

## Examples

``` r
party_lookup(c("Lab", "Con"), country = "GBR")
#>   input partyfacts_id parlgov_id manifesto_id ches_id vparty_id wikidata_id
#> 1   Lab          1516       1556        51320    1102      1516       Q9630
#> 2   Con          1567        773        51620    1101      1567       Q9626
#>   country name_short   name_common  name_english   name_native
#> 1     GBR        Lab        Labour        Labour  Labour Party
#> 2     GBR        Con Conservatives Conservatives Conservatives
#>                                                                               aliases
#> 1                                                                                <NA>
#> 2 Conservative | Conservative Party | Conservative and Unionist Party | Tories | Tory
#>     color color_source                          source_url checked_on
#> 1 #DC241F     wikidata https://www.wikidata.org/wiki/Q9630 2026-11-05
#> 2 #0087DC     wikidata https://www.wikidata.org/wiki/Q9626 2026-11-05
#>   checked_by           family left_right left_right_source left_right_n_surveys
#> 1         MA Social democracy        4.4    parlgov_expert                    5
#> 2         MA     Conservative        7.4    parlgov_expert                    5
#>   year_first year_last valid_from valid_to
#> 1       1900        NA       <NA>     <NA>
#> 2       1834        NA       <NA>     <NA>
#>                                                                    notes
#> 1 Intentionally close to the SDLP, its sister party in Northern Ireland.
#> 2                                           Close to UUP for protanopes.
party_lookup(c("CDU", "SPD"), country = "DEU")$name_english
#> [1] "Christian Democratic Union"         "Social Democratic Party of Germany"
```
