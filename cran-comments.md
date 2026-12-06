## Submission

This is a new submission. It has not been sent to CRAN yet; this file records
what has been checked so far.

## Test environments

What has been run:

* Local: Windows 11, R 4.5.2, `R CMD check` (not `--as-cran`): 0 errors,
  0 warnings, 0 notes.

What has not been run yet:

* `R CMD check --as-cran`.
* win-builder (R-devel and R-release).
* macOS and Linux (the GitHub Actions workflow is in `.github/workflows`, but
  it has not run on a public repository).

## R CMD check results

Local: 0 errors | 0 warnings | 0 notes, on Windows with R 4.5.2. Expect at
least the "New submission" note from CRAN's own checks. The results of the runs
that have not been done are not known, and this file will be updated when they
are.

## URL notes

R CMD check may report HTTP 403 for
https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/
(in R/data.R and the documentation). The page is the official text of the Open
Parliament Licence v3.0. The site blocks automated requests, so a check can get
403. The URL works in a browser. The National Archives site has no copy of this
licence.
