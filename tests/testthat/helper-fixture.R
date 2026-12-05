# Test helpers shared by every test file.

# The 26-column fixture table, read as UTF-8 with the package's column types.
fixture_table <- function() {
  path <- testthat::test_path("fixtures", "party_colors_fixture.csv")
  cols <- party_table_columns()
  int_cols <- c("partyfacts_id", "parlgov_id", "manifesto_id", "ches_id", "vparty_id",
                "left_right_n_surveys", "year_first", "year_last")
  date_cols <- c("checked_on", "valid_from", "valid_to")
  classes <- rep("character", length(cols))
  names(classes) <- cols
  classes[int_cols] <- "integer"
  classes[date_cols] <- "Date"
  classes["left_right"] <- "numeric"
  utils::read.csv(path, colClasses = classes, na.strings = "",
                  fileEncoding = "UTF-8", stringsAsFactors = FALSE)
}

# Make pc_table() return `tbl` for the rest of the calling test
local_party_table <- function(tbl = fixture_table(), env = parent.frame()) {
  testthat::local_mocked_bindings(pc_table = function() tbl, .env = env)
}

# vdiffr is only suggested, so skip the snapshot when it is not installed.
# Snapshots need ggplot2 4.0.0 or later and never run on CRAN. On CI they
# run only on the Linux jobs: one system is enough to catch a change. The
# CI job pinned to the oldest ggplot2 sets GGPOLSCI_SNAPSHOTS=false, since
# the snapshots are made with the current ggplot2.
expect_doppelganger_skip <- function(title, fig, ...) {
  testthat::skip_if_not_installed("vdiffr")
  testthat::skip_on_cran()
  testthat::skip_if_not(utils::packageVersion("ggplot2") >= "4.0.0",
                        "snapshots need ggplot2 4.0.0 or later")
  if (nzchar(Sys.getenv("CI"))) testthat::skip_on_os(c("windows", "mac"))
  testthat::skip_if(identical(Sys.getenv("GGPOLSCI_SNAPSHOTS"), "false"),
                    "snapshots are turned off (GGPOLSCI_SNAPSHOTS=false)")
  vdiffr::expect_doppelganger(title, fig, ...)
}
