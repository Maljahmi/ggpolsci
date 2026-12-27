## Submission

This is a new submission.

## Test environments

* Local: Windows 11 x64, R 4.5.2, `R CMD check --as-cran` with
  `NOT_CRAN=false` (2026-12-26). The PDF manual builds.
* GitHub Actions: macOS, Windows and Ubuntu (see
  `.github/workflows/R-CMD-check.yaml` for the R versions): all pass.

To do before submitting: win-builder (R-devel and R-release).

## R CMD check results

0 errors | 0 warnings | 2 notes

1. CRAN incoming feasibility: "New submission", and one URL that fails only
   for automated requests (see below). Names in the DESCRIPTION that a spell
   checker may flag are authors and data sources (Doring, Regel, Manow, Laakso,
   Taagepera, Machado, Oliveira, Fernandes, ParlGov).
2. HTML manual: "Skipping checking math rendering: package 'V8' unavailable".
   This is only because V8 is not installed on the local machine.

## URL notes

* https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/
  returns HTTP 403 to automated requests (in the documentation of
  `elections_example`, `districts_votes`, `districts_example` and
  `constituency_winners`). It is the official text of the Open Parliament
  Licence v3.0 and works in a browser. The National Archives site has no copy
  of this license.

## Data licenses

Some datasets hold third-party data under open licenses. They are listed in
`inst/COPYRIGHTS` and on the help page of each dataset.
