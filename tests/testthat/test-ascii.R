# R/ and tests/ hold ASCII only; non-ASCII characters are \uXXXX escapes.
# Roxygen comment lines (#') are the exception: they may hold UTF-8.
# A guard for local runs: under R CMD check the folder is the .Rcheck one, which
# has no R/ source, so the test skips there.
test_that("R/ and tests/ are ASCII only", {
  root <- test_path("..", "..")
  skip_if_not(dir.exists(file.path(root, "R")), "source folders are not available")
  files <- c(list.files(file.path(root, "R"), pattern = "[.]R$", full.names = TRUE),
             list.files(file.path(root, "tests"), pattern = "[.]R$",
                        recursive = TRUE, full.names = TRUE))
  expect_gt(length(files), 10)
  bad <- character()
  for (f in files) {
    lines <- readLines(f, warn = FALSE, encoding = "bytes")
    if (basename(dirname(f)) == "R") lines <- lines[!grepl("^#'", lines, useBytes = TRUE)]
    hit <- which(grepl("[^\x01-\x7F]", lines, perl = TRUE, useBytes = TRUE))
    if (length(hit) > 0) bad <- c(bad, paste0(basename(f), ":", hit))
  }
  expect_equal(bad, character())
})
