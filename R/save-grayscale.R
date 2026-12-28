# The grayscale check of save_figure(): for journals that ask for figures
# that read in grayscale, one message names the party colors that turn into
# almost the same gray.

# Abbreviations of the journals whose color note in journal_specs asks for
# grayscale: APSR ("Should be readable in grayscale") and PSRM ("Avoid colors
# other than greyscale"). BJPolS and PA accept color, so they are not here.
grayscale_journals <- function() c("APSR", "PSRM")

# Journals whose note asks for gray figures only: PSRM. For these,
# save_figure() says so once per session even when no colors print as the
# same gray, so silence is not read as approval of a color figure.
gray_only_journals <- function() "PSRM"

# One message when the plot's party, family or EP group colors include pairs
# whose lightness differs by less than `ggpolsci.min_lightness`. Silent for
# other journals, for plots without such scales, for scales made with
# `check = FALSE` and when `options(ggpolsci.check = FALSE)`. A patchwork
# figure's sub-plots are checked together; a part that is not a ggplot gets a
# message that it was not checked. For PSRM, a plot with no such pairs gets a
# note that the journal asks for gray figures. Each message comes once per
# journal and session (the pairs message once per journal and set of pairs).
inform_grayscale <- function(plot, rules) {
  if (!isTRUE(getOption("ggpolsci.check", TRUE))) return(invisible(NULL))
  abbr <- rules$abbreviation[[1]]
  if (!abbr %in% grayscale_journals()) return(invisible(NULL))
  short <- journal_short(rules)
  gray_only <- abbr %in% gray_only_journals()
  n <- 0L
  parts <- grayscale_parts(plot)
  probs <- NULL
  # the colors of all parts are checked together: the printed figure shows
  # them side by side
  colors <- unlist(lapply(parts$plots, plot_scale_colors))
  if (length(colors)) {
    colors <- colors[!duplicated(paste(names(colors), colors, sep = "\r"))]
  }
  if (length(colors) >= 2) {
    probs <- color_problems(colors, vision = "grayscale")
    probs <- probs[probs$vision %in% "grayscale", , drop = FALSE]
    probs <- probs[!duplicated(paste(probs$a, probs$b, sep = "\r")), , drop = FALSE]
    n <- nrow(probs)
  }
  if (parts$unchecked > 0L) {
    inform_once(paste0("save_figure(): ", short, ": the grayscale check could ",
                       "not look at ", parts$unchecked, " part",
                       if (parts$unchecked > 1L) "s", " of this figure (not a ",
                       "ggplot), so those colors were not checked."),
                class = "ggpolsci_grayscale", key = list(abbr, "unchecked"))
  }
  if (n == 0) {
    if (gray_only) {
      inform_once(paste0("save_figure(): ", short, " asks for figures in ",
                         "grays only, with no other colors. save_figure() ",
                         "does not check that; it checks only that the ",
                         "party, family and EP group colors of the plot (of ",
                         "all its plots, for a patchwork figure) do not print ",
                         "as the same gray."),
                  class = "ggpolsci_grayscale", key = list(abbr, "gray_only"))
    }
    return(invisible(NULL))
  }
  shown <- seq_len(min(n, 5L))
  text <- vapply(shown, function(i) describe_problem(probs[i, ]), "")
  if (n > 5L) text <- c(text, paste0("and ", n - 5L, " more"))
  asks <- if (gray_only) "asks for figures in grays only" else
    "asks for figures that read in grayscale"
  msg <- paste0("save_figure(): ", short, " ", asks, ", and some colors ",
                "print as almost the same gray: ", paste(text, collapse = "; "),
                ". Add outlines, direct labels (`labels = TRUE` in the seat ",
                "charts), line types or shapes, or use ",
                "colors that differ more in lightness. check_colorblind() ",
                "shows the plot in grayscale.")
  # once per journal for the same set of pairs; other pairs give a new message
  inform_once(msg, class = "ggpolsci_grayscale",
              key = list(abbr, "pairs", readability_key(probs)))
  invisible(NULL)
}

# The ggplots to check: the plot itself and, for a patchwork figure, every
# sub-plot (nested patchworks too). `unchecked` counts parts that are not
# ggplots, which the check cannot read.
grayscale_parts <- function(plot) {
  plots <- list()
  unchecked <- 0L
  if (!ggplot2::is_ggplot(plot)) {
    return(list(plots = plots, unchecked = 1L))
  }
  plots <- list(plot)
  subs <- plot$patches$plots
  for (s in subs) {
    sub <- grayscale_parts(s)
    plots <- c(plots, sub$plots)
    unchecked <- unchecked + sub$unchecked
  }
  list(plots = plots, unchecked = unchecked)
}

# The matched colors of the plot's ggpolsci scales that have the check on,
# named by the values they color. The plot is built again with its messages
# held back: save_figure() has just built it, so they were given then.
plot_scale_colors <- function(plot) {
  built <- suppressMessages(ggplot2::ggplot_build(plot))
  out <- character()
  for (s in built@plot@scales$scales) {
    if (!inherits(s, "ScaleGgpolsciLookup") || !isTRUE(s$check) || s$is_empty()) next
    limits <- as.character(s$get_limits())
    limits <- limits[!is.na(limits)]
    if (length(limits) == 0) next
    # a margin scale holds "party|bin" values: take the shades it draws
    cols <- if (inherits(s, "ScaleGgpolsciMargin")) s$map(limits) else s$lookup(limits)
    keep <- !is.na(cols)
    out <- c(out, stats::setNames(cols[keep], limits[keep]))
  }
  out[!duplicated(paste(names(out), out, sep = "\r"))]
}
