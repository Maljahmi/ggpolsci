## Submission

This is a new submission.

## Test environments

* Local: Windows 11, R 4.5.2, `R CMD check --as-cran`.
* To do before submitting: GitHub Actions (Windows, macOS and Ubuntu; R
  release and oldrel-1) and win-builder (R-devel).

## R CMD check results

Expected: 0 errors | 0 warnings | 1 note

* The note is "New submission", with the URL note below.
* The local check also gave a warning (qpdf missing) and notes for pandoc
  and HTML Tidy. These are tools missing on the test machine, not package
  problems. Confirm on win-builder.

## URL notes

R CMD check reports HTTP 403 for
https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/
(in R/data.R and README.md). The page is the official text of the Open
Parliament Licence v3.0. The site blocks automated requests, so the check
gets 403. The URL works in a browser. The National Archives site has no copy
of this licence.
