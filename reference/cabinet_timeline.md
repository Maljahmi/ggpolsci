# The cabinets of one country over time

Prepares the data of the cabinet timeline (see
[`autoplot.ggpolsci_cabinets()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_cabinets.md)):
for one country, each cabinet that was in office in the window, with the
parties of its coalition, the seats each party had after the last
election, and the cabinet's dates. The result is tidy data (one row per
cabinet party) that you can also plot yourself.

## Usage

``` r
cabinet_timeline(
  data = ggpolsci::parlgov_cabinets,
  country,
  from = NULL,
  to = NULL
)
```

## Arguments

- data:

  A data frame like
  [parlgov_cabinets](https://maljahmi.github.io/ggpolsci/reference/parlgov_cabinets.md):
  one row per cabinet party with the columns `country`, `cabinet_id`,
  `cabinet_name`, `start_date`, `end_date`, `caretaker`,
  `prime_minister`, `party_name_short` and `seats`. It may have
  `partyfacts_id`, which the chart uses for colors.

- country:

  One country code, such as `"DEU"`. A single string given as `data`
  (with `country` missing) is the country.

- from, to:

  The start and the end of the window: a year (a number) or a Date, or
  `NULL` for no limit.

## Value

A data frame of class `ggpolsci_cabinets` with the columns of `data`, in
the order of cabinet and party described above. The attributes `country`
and `window` (the two dates of `from` and `to`, `NA` where there is no
limit) describe how it was made.

## Details

A cabinet is kept when it was in office on some day of the window, that
is, when it ends after `from` and starts on or before `to`. The cabinets
keep their full dates; the chart cuts them at the window. Within a
cabinet the prime minister's party comes first, then the others by seats
(most first).

## See also

[`autoplot.ggpolsci_cabinets()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_cabinets.md),
[parlgov_cabinets](https://maljahmi.github.io/ggpolsci/reference/parlgov_cabinets.md)

Other cabinets:
[`autoplot.ggpolsci_cabinets()`](https://maljahmi.github.io/ggpolsci/reference/autoplot.ggpolsci_cabinets.md),
[`parlgov_cabinets`](https://maljahmi.github.io/ggpolsci/reference/parlgov_cabinets.md)

## Examples

``` r
cabinet_timeline(country = "DEU", from = 1990)
#> Cabinets: DEU, 1987-2024, 11 cabinets
#>    country cabinet_id cabinet_name start_date   end_date last_in_release
#> 1      DEU        286     Kohl III 1987-03-11 1991-01-18           FALSE
#> 2      DEU        286     Kohl III 1987-03-11 1991-01-18           FALSE
#> 3      DEU        862      Kohl IV 1991-01-18 1994-11-17           FALSE
#> 4      DEU        862      Kohl IV 1991-01-18 1994-11-17           FALSE
#> 5      DEU        778       Kohl V 1994-11-17 1998-10-27           FALSE
#> 6      DEU        778       Kohl V 1994-11-17 1998-10-27           FALSE
#> 7      DEU        107  Schroeder I 1998-10-27 2002-10-22           FALSE
#> 8      DEU        107  Schroeder I 1998-10-27 2002-10-22           FALSE
#> 9      DEU        529 Schroeder II 2002-10-22 2005-11-22           FALSE
#> 10     DEU        529 Schroeder II 2002-10-22 2005-11-22           FALSE
#> 11     DEU         85     Merkel I 2005-11-22 2009-10-28           FALSE
#> 12     DEU         85     Merkel I 2005-11-22 2009-10-28           FALSE
#> 13     DEU        472    Merkel II 2009-10-28 2013-12-17           FALSE
#> 14     DEU        472    Merkel II 2009-10-28 2013-12-17           FALSE
#> 15     DEU       1071   Merkel III 2013-12-17 2017-09-24           FALSE
#> 16     DEU       1071   Merkel III 2013-12-17 2017-09-24           FALSE
#> 17     DEU       1515    Merkel IV 2017-09-24 2018-03-14           FALSE
#> 18     DEU       1515    Merkel IV 2017-09-24 2018-03-14           FALSE
#> 19     DEU       1528     Merkel V 2018-03-14 2021-12-08           FALSE
#> 20     DEU       1528     Merkel V 2018-03-14 2021-12-08           FALSE
#> 21     DEU       1661       Scholz 2021-12-08 2024-08-12            TRUE
#> 22     DEU       1661       Scholz 2021-12-08 2024-08-12            TRUE
#> 23     DEU       1661       Scholz 2021-12-08 2024-08-12            TRUE
#>    caretaker prime_minister party_id_parlgov partyfacts_id party_name_short
#> 1      FALSE           TRUE             1727           211          CDU+CSU
#> 2      FALSE          FALSE              543           573              FDP
#> 3      FALSE           TRUE             1727           211          CDU+CSU
#> 4      FALSE          FALSE              543           573              FDP
#> 5      FALSE           TRUE             1727           211          CDU+CSU
#> 6      FALSE          FALSE              543           573              FDP
#> 7      FALSE           TRUE              558           383              SPD
#> 8      FALSE          FALSE              772          1816          B90/Gru
#> 9      FALSE           TRUE              558           383              SPD
#> 10     FALSE          FALSE              772          1816          B90/Gru
#> 11     FALSE           TRUE             1727           211          CDU+CSU
#> 12     FALSE          FALSE              558           383              SPD
#> 13     FALSE           TRUE             1727           211          CDU+CSU
#> 14     FALSE          FALSE              543           573              FDP
#> 15     FALSE           TRUE             1727           211          CDU+CSU
#> 16     FALSE          FALSE              558           383              SPD
#> 17      TRUE           TRUE             1727           211          CDU+CSU
#> 18      TRUE          FALSE              558           383              SPD
#> 19     FALSE           TRUE             1727           211          CDU+CSU
#> 20     FALSE          FALSE              558           383              SPD
#> 21     FALSE           TRUE              558           383              SPD
#> 22     FALSE          FALSE              772          1816          B90/Gru
#> 23     FALSE          FALSE              543           573              FDP
#>    seats
#> 1    223
#> 2     46
#> 3    319
#> 4     79
#> 5    294
#> 6     47
#> 7    298
#> 8     47
#> 9    251
#> 10    55
#> 11   226
#> 12   222
#> 13   239
#> 14    93
#> 15   311
#> 16   193
#> 17   246
#> 18   153
#> 19   246
#> 20   153
#> 21   206
#> 22   118
#> 23    92

cabinet_timeline(country = "NLD", from = 2000, to = 2024)
#> Cabinets: NLD, 1998-2024, 14 cabinets
#>    country cabinet_id   cabinet_name start_date   end_date last_in_release
#> 1      NLD        749         Kok II 1998-08-03 2002-07-22           FALSE
#> 2      NLD        749         Kok II 1998-08-03 2002-07-22           FALSE
#> 3      NLD        749         Kok II 1998-08-03 2002-07-22           FALSE
#> 4      NLD        763   Balkenende I 2002-07-22 2002-10-16           FALSE
#> 5      NLD        763   Balkenende I 2002-07-22 2002-10-16           FALSE
#> 6      NLD        763   Balkenende I 2002-07-22 2002-10-16           FALSE
#> 7      NLD       1105  Balkenende II 2002-10-16 2003-05-27           FALSE
#> 8      NLD       1105  Balkenende II 2002-10-16 2003-05-27           FALSE
#> 9      NLD       1105  Balkenende II 2002-10-16 2003-05-27           FALSE
#> 10     NLD        124 Balkenende III 2003-05-27 2006-07-07           FALSE
#> 11     NLD        124 Balkenende III 2003-05-27 2006-07-07           FALSE
#> 12     NLD        124 Balkenende III 2003-05-27 2006-07-07           FALSE
#> 13     NLD         65  Balkenende IV 2006-07-07 2007-02-22           FALSE
#> 14     NLD         65  Balkenende IV 2006-07-07 2007-02-22           FALSE
#> 15     NLD         69   Balkenende V 2007-02-22 2010-02-23           FALSE
#> 16     NLD         69   Balkenende V 2007-02-22 2010-02-23           FALSE
#> 17     NLD         69   Balkenende V 2007-02-22 2010-02-23           FALSE
#> 18     NLD        652  Balkenende VI 2010-02-23 2010-10-14           FALSE
#> 19     NLD        652  Balkenende VI 2010-02-23 2010-10-14           FALSE
#> 20     NLD        804        Rutte I 2010-10-14 2012-04-23           FALSE
#> 21     NLD        804        Rutte I 2010-10-14 2012-04-23           FALSE
#> 22     NLD       1028       Rutte II 2012-04-23 2012-11-05           FALSE
#> 23     NLD       1028       Rutte II 2012-04-23 2012-11-05           FALSE
#> 24     NLD       1041      Rutte III 2012-11-05 2017-03-15           FALSE
#> 25     NLD       1041      Rutte III 2012-11-05 2017-03-15           FALSE
#> 26     NLD       1506       Rutte IV 2017-03-15 2017-10-26           FALSE
#> 27     NLD       1506       Rutte IV 2017-03-15 2017-10-26           FALSE
#> 28     NLD       1530        Rutte V 2017-10-26 2021-01-15           FALSE
#> 29     NLD       1530        Rutte V 2017-10-26 2021-01-15           FALSE
#> 30     NLD       1530        Rutte V 2017-10-26 2021-01-15           FALSE
#> 31     NLD       1530        Rutte V 2017-10-26 2021-01-15           FALSE
#> 32     NLD       1648       Rutte VI 2021-01-15 2022-01-10           FALSE
#> 33     NLD       1648       Rutte VI 2021-01-15 2022-01-10           FALSE
#> 34     NLD       1648       Rutte VI 2021-01-15 2022-01-10           FALSE
#> 35     NLD       1648       Rutte VI 2021-01-15 2022-01-10           FALSE
#> 36     NLD       1669     Rutte VII  2022-01-10 2024-08-12            TRUE
#> 37     NLD       1669     Rutte VII  2022-01-10 2024-08-12            TRUE
#> 38     NLD       1669     Rutte VII  2022-01-10 2024-08-12            TRUE
#> 39     NLD       1669     Rutte VII  2022-01-10 2024-08-12            TRUE
#>    caretaker prime_minister party_id_parlgov partyfacts_id party_name_short
#> 1      FALSE           TRUE              742          1234             PvdA
#> 2      FALSE          FALSE             1409           828              VVD
#> 3      FALSE          FALSE              345            45              D66
#> 4      FALSE           TRUE              235          1157              CDA
#> 5      FALSE          FALSE              456          1528              LPF
#> 6      FALSE          FALSE             1409           828              VVD
#> 7       TRUE           TRUE              235          1157              CDA
#> 8       TRUE          FALSE              456          1528              LPF
#> 9       TRUE          FALSE             1409           828              VVD
#> 10     FALSE           TRUE              235          1157              CDA
#> 11     FALSE          FALSE             1409           828              VVD
#> 12     FALSE          FALSE              345            45              D66
#> 13      TRUE           TRUE              235          1157              CDA
#> 14      TRUE          FALSE             1409           828              VVD
#> 15     FALSE           TRUE              235          1157              CDA
#> 16     FALSE          FALSE              742          1234             PvdA
#> 17     FALSE          FALSE             1206          1459               CU
#> 18      TRUE           TRUE              235          1157              CDA
#> 19      TRUE          FALSE             1206          1459               CU
#> 20     FALSE           TRUE             1409           828              VVD
#> 21     FALSE          FALSE              235          1157              CDA
#> 22      TRUE           TRUE             1409           828              VVD
#> 23      TRUE          FALSE              235          1157              CDA
#> 24     FALSE           TRUE             1409           828              VVD
#> 25     FALSE          FALSE              742          1234             PvdA
#> 26      TRUE           TRUE             1409           828              VVD
#> 27      TRUE          FALSE              742          1234             PvdA
#> 28     FALSE           TRUE             1409           828              VVD
#> 29     FALSE          FALSE              235          1157              CDA
#> 30     FALSE          FALSE              345            45              D66
#> 31     FALSE          FALSE             1206          1459               CU
#> 32      TRUE           TRUE             1409           828              VVD
#> 33      TRUE          FALSE              235          1157              CDA
#> 34      TRUE          FALSE              345            45              D66
#> 35      TRUE          FALSE             1206          1459               CU
#> 36     FALSE           TRUE             1409           828              VVD
#> 37     FALSE          FALSE              345            45              D66
#> 38     FALSE          FALSE              235          1157              CDA
#> 39     FALSE          FALSE             1206          1459               CU
#>    seats
#> 1     45
#> 2     38
#> 3     14
#> 4     43
#> 5     26
#> 6     24
#> 7     43
#> 8     26
#> 9     24
#> 10    44
#> 11    28
#> 12     6
#> 13    44
#> 14    27
#> 15    41
#> 16    33
#> 17     6
#> 18    41
#> 19     6
#> 20    31
#> 21    21
#> 22    31
#> 23    21
#> 24    41
#> 25    38
#> 26    33
#> 27     9
#> 28    33
#> 29    19
#> 30    19
#> 31     5
#> 32    33
#> 33    19
#> 34    19
#> 35     5
#> 36    34
#> 37    24
#> 38    15
#> 39     5
```
