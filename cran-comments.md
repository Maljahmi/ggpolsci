## Submission

This is a new submission. It has not been sent to CRAN yet.

## Test environments

* Local: Windows 11 x64, R 4.5.2, `R CMD check --as-cran` with `NOT_CRAN=false`
  (2026-12-05): 0 errors, 0 warnings, 2 notes. The PDF manual builds.

Not run yet: win-builder (R-devel and R-release), macOS and Linux (the GitHub
Actions workflow is in `.github/workflows`, but it has not run on a public
repository).

## R CMD check results

0 errors | 0 warnings | 2 notes

1. CRAN incoming feasibility: "New submission". The same note lists URLs that
   returned 404 because the GitHub repository and the pkgdown site are not
   public yet (github.com/Maljahmi/ggpolsci, maljahmi.github.io/ggpolsci).
   They will resolve once the repository is public.
2. HTML manual: "Skipping checking math rendering: package 'V8' unavailable".
   This is only because V8 is not installed on the local machine.

## URL notes

* https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/
  may return HTTP 403 to automated requests (in the documentation of
  `elections_example`, `districts_votes`, `districts_example` and
  `constituency_winners`). It is the official text of the Open Parliament
  Licence v3.0 and works in a browser. The National Archives site has no copy
  of this licence.
* https://partyfacts.org/ failed once with a TLS error on the local machine;
  the site works in a browser.
