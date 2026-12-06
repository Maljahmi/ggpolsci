#' Save a figure at journal size
#'
#' Saves a plot at the package's default size (`"single"` is 3.5 inches wide,
#' `"double"` is 7 inches) and, for raster files, 300 dpi. With `journal`, it
#' also applies the journal's file type and dpi rules from [`journal_specs`]
#' (the table holds no width rules yet, so the default widths are used), and
#' the function says where each rule it used comes from and which values are
#' package defaults. The file type comes from the
#' extension. PDF and EPS files use the Cairo devices, which embed fonts. Where
#' Cairo does not work (for example macOS without XQuartz), they fall back to
#' ggplot2's default device with a message. TIFF files are compressed with
#' LZW: on macOS they are written by ragg if it is installed, elsewhere by R's
#' Cairo TIFF device.
#'
#' The message about a journal's rules comes once per journal in a session, so
#' a later save to the same journal with another width or file type does not
#' repeat the sources or the package defaults it used.
#'
#' With a journal, only the minimum resolution and the preferred file types are
#' applied (and a width, if the journal's rows give one). Font and color advice
#' in `journal_specs` is not applied; the function tells you when a journal has
#' some. For journals that ask for
#' figures that read in grayscale, the colors are checked; see the section on
#' the grayscale check.
#'
#' @param plot A ggplot. The default is the last plot drawn.
#' @param file File name, with an extension such as `.pdf`, `.png` or `.tiff`.
#' @param journal Optional journal name or abbreviation, matched without regard
#'   to case or accents. See [`journal_specs`] for the journals covered.
#' @param width `"single"`, `"double"`, or a width in inches above 0.
#' @param height Height in inches above 0. The default is 0.75 times the width.
#' @param ... Passed to [ggplot2::ggsave()], except `dpi` and `units`. `dpi`
#'   sets the resolution of raster files; with a journal it cannot be lower
#'   than the journal's minimum. Sizes are always in inches, so `units` is not
#'   allowed.
#' @return `file`, invisibly.
#' @section Legends:
#' [theme_polsci()] puts the legend at the bottom. With many parties the legend
#' can run past the edge of a 3.5-inch figure. Use more rows, for example
#' `+ ggplot2::guides(fill = ggplot2::guide_legend(nrow = 2))`, or move the
#' legend with `+ ggplot2::theme(legend.position = "right")`.
#' @section Grayscale check:
#' APSR asks for figures that are readable in grayscale, and PSRM asks for no
#' colors other than grays. When `journal` is one of these, the function
#' checks the colors of the plot's party, family and EP group scales after
#' saving. Two colors whose CIELAB lightness (L*, from 0 for black to 100 for
#' white) differs by less than 10 print as almost the same gray, and one
#' message names those pairs. Labour red and Conservative blue are such a
#' pair. The fix is something other than color: outlines, direct labels,
#' line types or shapes, or colors that differ more in lightness. The file is
#' saved either way. For PSRM, a message (once per session) also says that
#' the journal asks for gray figures when no pair is close: passing the check
#' does not make a color figure fine for PSRM.
#'
#' The cutoff comes from the option `ggpolsci.min_lightness` (default 10).
#' L* is made so that equal steps look like equal steps of gray, and a step
#' of 10 is a tenth of the range from black to white. Grays closer than that
#' are hard to tell apart in a small legend key, or after printing, which
#' shifts grays. Like the other cutoffs, 10 is a rule of thumb; raise it for
#' small marks. Other grayscale conversions, such as those of printers or
#' office software, can give different grays, so a pair close to the cutoff
#' may pass here and still look alike in another conversion.
#'
#' For a patchwork figure, the colors of all its plots are checked together,
#' since they print side by side; a part that is not a ggplot is not checked,
#' and a message says so. Only the party, family and EP group
#' scales are checked. Scales made with
#' `check = FALSE` and manual scales, such as
#' `scale_fill_manual(values = party_colors(...))`, are not checked, and
#' `options(ggpolsci.check = FALSE)` turns the check off. [check_colorblind()]
#' shows the plot in grayscale.
#' @examples
#' library(ggplot2)
#' p <- ggplot(mtcars, aes(wt, mpg)) + geom_point() + theme_polsci()
#' out <- tempfile(fileext = ".png")
#' save_figure(p, out)
#' unlink(out)
#' @export
save_figure <- function(plot = ggplot2::last_plot(), file, journal = NULL,
                        width = c("single", "double"), height = NULL, ...) {
  if (is.null(plot)) {
    sf_abort(paste0("save_figure(): plot is NULL. Pass a ggplot, ",
                    "or leave plot out to save the last plot."))
  }
  if (is.character(plot)) {
    sf_abort(paste0("save_figure(): the plot comes first, then the file name: ",
                    "save_figure(plot, file). Got a text value for `plot`; ",
                    "pass the plot first, then the file name, e.g. ",
                    "save_figure(p, \"fig.pdf\"); or name it: ",
                    "file = \"fig.pdf\"."))
  }
  if (missing(file)) {
    sf_abort(paste0("save_figure(): `file` is missing. Use ",
                    "save_figure(plot, file), e.g. save_figure(p, \"fig.pdf\")."))
  }
  dots <- list(...)
  if ("units" %in% names(dots)) {
    sf_abort("save_figure(): sizes are in inches, so units = cannot be used.")
  }
  dpi <- dots[["dpi"]]
  dots[["dpi"]] <- NULL
  if (is.character(width) && length(width) > 1L) width <- width[[1]]
  s <- figure_settings(file, journal, width, height, dpi = dpi,
                       device_given = !is.null(dots[["device"]]))
  args <- c(list(filename = file, plot = plot, width = s$width,
                 height = s$height, units = "in", dpi = s$dpi), dots)
  chose_device <- !is.null(s$device) && is.null(args$device)
  if (chose_device) {
    args$device <- s$device
    # extra device arguments only go with the device chosen here
    for (nm in names(s$device_args)) {
      if (is.null(args[[nm]])) args[[nm]] <- s$device_args[[nm]]
    }
  }
  # a user-supplied grDevices::tiff gets the same device choice as the default
  if (file_ext(file) %in% c("tif", "tiff") && identical(args$device, grDevices::tiff) &&
      is.null(args$type)) {
    if (use_ragg_tiff()) {
      args$device <- "tiff"
    } else if (has_cairo()) {
      args$type <- "cairo"
    }
  }
  # compression only goes with a TIFF device that takes it: the one chosen
  # here, ggsave()'s default, "tiff", or a device function with that argument
  dev <- args$device
  takes_compression <- chose_device || is.null(dev) || identical(dev, "tiff") ||
    (is.function(dev) && "compression" %in% names(formals(dev)))
  if (file_ext(file) %in% c("tif", "tiff") && is.null(args$compression) &&
      takes_compression) {
    args$compression <- "lzw"
  }
  # a bad option stops before the file is written
  if (!is.null(journal)) option_number("ggpolsci.min_lightness", 10)
  do.call(ggplot2::ggsave, args)
  if (!is.null(journal)) inform_grayscale(plot, journal_rules(journal))
  invisible(file)
}

# Width, height, dpi and device for a file, with a journal's rules if given.
figure_settings <- function(file, journal, width, height, dpi = NULL,
                            device_given = FALSE) {
  ext <- file_ext(file)
  if (identical(ext, "")) {
    sf_abort(paste0("save_figure(): the file name needs an extension, ",
                    "such as .pdf or .png."))
  }
  width_ok <- (is.character(width) && length(width) == 1L &&
                 width %in% c("single", "double")) ||
    positive_number(width)
  if (!width_ok) {
    sf_abort(paste0("save_figure(): width must be \"single\", \"double\" ",
                    "or a number of inches above 0."))
  }
  if (!is.null(height) && !positive_number(height)) {
    sf_abort("save_figure(): height must be a number of inches above 0.")
  }
  if (!is.null(dpi) && !positive_number(dpi)) {
    sf_abort("save_figure(): dpi must be a number above 0.")
  }
  vector_file <- ext %in% c("pdf", "eps", "svg")

  rules <- NULL
  if (!is.null(journal)) rules <- journal_rules(journal)
  # first row of a rule, or NULL
  row_of <- function(name) {
    if (is.null(rules)) return(NULL)
    r <- rules[rules$rule == name, , drop = FALSE]
    if (nrow(r)) r[1, , drop = FALSE] else NULL
  }
  num_of <- function(r) {
    if (is.null(r)) NA_real_ else suppressWarnings(as.numeric(r$value[[1]]))
  }
  used <- list()                 # rule rows that shaped this save
  defaults <- character()        # values that are package defaults
  short <- if (is.null(rules)) NULL else journal_short(rules)

  if (is.numeric(width)) {
    w <- width
  } else {
    key <- if (identical(width, "double")) "double_width_in" else "single_width_in"
    r <- row_of(key)
    w <- num_of(r)
    if (is.na(w)) {
      w <- if (identical(width, "double")) 7 else 3.5
      defaults <- c(defaults, paste0("width ", format(w), " in"))
    } else {
      used <- c(used, list(r))
    }
  }
  h <- if (is.null(height)) 0.75 * w else height

  min_dpi <- num_of(row_of("min_dpi"))
  floor_dpi <- if (is.na(min_dpi)) 300 else max(300, min_dpi)
  if (!is.null(dpi)) {
    if (!vector_file && !is.na(min_dpi) && dpi < min_dpi) {
      sf_abort(paste0("save_figure(): ", short, " asks for at least ",
                      format(min_dpi), " dpi; dpi = ", format(dpi),
                      " is lower."))
    }
    out_dpi <- dpi
  } else {
    out_dpi <- floor_dpi
    if (!vector_file) {
      if (is.na(min_dpi)) {
        defaults <- c(defaults, "300 dpi")
      } else {
        used <- c(used, list(row_of("min_dpi")))
      }
    }
  }

  types <- row_of("file_types")
  if (is.null(types)) {
    if (!is.null(rules)) defaults <- c(defaults, "any file type")
  } else {
    ok <- trimws(strsplit(tolower(types$value[[1]]), ",", fixed = TRUE)[[1]])
    if (!ext %in% ok) {
      sf_abort(paste0("save_figure(): ", short, " prefers ",
                      paste(ok, collapse = ", "),
                      ". Use one of these extensions, or drop `journal =`."))
    }
    used <- c(used, list(types))
  }

  if (!is.null(rules)) say_rules_source(rules, used, defaults, short)
  device <- NULL
  device_args <- list()
  # PDF and EPS: Cairo embeds fonts. Where Cairo does not work, ggplot2's
  # default device (grDevices::pdf or postscript) writes the file instead.
  if (ext %in% c("pdf", "eps")) {
    if (has_cairo()) {
      device <- if (ext == "pdf") grDevices::cairo_pdf else grDevices::cairo_ps
    } else if (!device_given) {
      inform_once(paste0("save_figure(): Cairo does not work in this R, so ",
                         "the .", ext, " file is written with ggplot2's ",
                         "default device; fonts may not be embedded."),
                  class = "ggpolsci_no_cairo", key = "no_cairo")
    }
  }
  # Without ragg, ggplot2 uses grDevices::tiff, which on macOS defaults to
  # quartz and ignores the compression. The cairo TIFF writer on macOS was also
  # seen to write uncompressed files, so there ragg (if installed) writes the
  # TIFF; elsewhere ask for Cairo where R has it.
  if (ext %in% c("tif", "tiff")) {
    if (use_ragg_tiff()) {
      device <- "tiff"
    } else if (has_cairo()) {
      device <- grDevices::tiff
      device_args <- list(type = "cairo")
    }
  }
  list(width = w, height = h, dpi = out_dpi, device = device,
       device_args = device_args)
}

# Rows of journal_specs for one journal. Errors if the journal is unknown.
journal_rules <- function(journal) {
  js <- js_table()
  key <- fold_text(journal)
  hit <- rep(FALSE, nrow(js))
  if (length(key) == 1L && !is.na(key)) {
    hit <- fold_text(js$journal) == key | fold_text(js$abbreviation) == key
  }
  if (!any(hit)) {
    avail <- unique(js$journal)
    sf_abort(paste0("save_figure(): journal \"", paste(journal, collapse = ", "),
                    "\" is not in journal_specs. Available journals: ",
                    paste(avail, collapse = ", "),
                    ". Check the spelling, or drop `journal =`."))
  }
  rules <- js[hit, , drop = FALSE]
  rules[rules$journal == rules$journal[[1]], , drop = FALSE]
}

# Short name for messages: the abbreviation if the table has one
journal_short <- function(rules) {
  a <- rules$abbreviation[[1]]
  if (is.na(a) || !nzchar(a)) rules$journal[[1]] else a
}

# "a", "a and b", "a, b and c"
join_and <- function(x) {
  n <- length(x)
  if (n <= 1L) return(x)
  paste0(paste(x[-n], collapse = ", "), " and ", x[[n]])
}

# "url (checked date)" for one rule row
source_phrase <- function(row) {
  d <- suppressWarnings(as.Date(row$checked_on[[1]]))
  when <- if (is.na(d)) "check date not recorded" else paste0("checked ", format(d))
  paste0(row$source_url[[1]], " (", when, ")")
}

# Tell the user where each applied rule came from and what is a default (once
# per journal and session)
say_rules_source <- function(rules, used, defaults, short) {
  name <- rules$journal[[1]]
  if (length(used)) {
    src <- unique(vapply(used, source_phrase, character(1)))
    first <- paste0("save_figure(): Using ", name, " figure rules from ",
                    join_and(src), ".")
  } else {
    has_any <- any(rules$rule %in% c("single_width_in", "double_width_in",
                                     "min_dpi", "file_types"))
    applies <- if (has_any) " that apply to this file" else ""
    first <- paste0("save_figure(): journal_specs has no size, resolution or ",
                    "file-type rules for ", name, applies, ", ",
                    "so the package defaults apply.")
  }
  extra <- character()
  if (length(used) && length(defaults)) {
    extra <- c(extra, paste0("Package defaults: ",
                             paste(defaults, collapse = ", "), "."))
  }
  kinds <- c(font = any(rules$rule == "font"),
             color = any(rules$rule == "color_note"))
  if (any(kinds)) {
    what <- paste(names(kinds)[kinds], collapse = " and ")
    extra <- c(extra, paste0(short, " also gives ", what, " advice, which ",
                             "save_figure() does not apply; see journal_specs."))
  }
  # classed, and shown once per journal in a session
  inform_once(first, class = "ggpolsci_journal_rules", key = name, lines = extra)
}

# Error with the text kept literal and the line width widened to fit
sf_abort <- function(msg) {
  old <- options(cli.width = max(80L, nchar(msg, type = "width") + 10L))
  on.exit(options(old))
  cli::cli_abort("{msg}", call = NULL)
}

# One finite number above 0
positive_number <- function(x) {
  is.numeric(x) && length(x) == 1L && is.finite(x) && x > 0
}

# Cairo devices need a cairo build of R that can also load Cairo (on macOS it
# needs XQuartz). Checked once per session by writing a tiny PDF; a function
# so tests can mock it.
cairo_state <- new.env(parent = emptyenv())
has_cairo <- function() {
  if (is.null(cairo_state$ok)) cairo_state$ok <- cairo_probe()
  cairo_state$ok
}

cairo_probe <- function() {
  if (!isTRUE(unname(capabilities("cairo")))) return(FALSE)
  f <- tempfile(fileext = ".pdf")
  on.exit(unlink(f), add = TRUE)
  before <- grDevices::dev.cur()
  opened <- tryCatch({
    suppressWarnings(grDevices::cairo_pdf(f, width = 1, height = 1))
    !identical(grDevices::dev.cur(), before)
  }, error = function(e) FALSE)
  if (!opened) return(FALSE)
  tryCatch({
    grid::grid.newpage()
    grid::grid.rect()
  }, error = function(e) NULL)
  grDevices::dev.off()
  if (before > 1L) grDevices::dev.set(before)
  file.exists(f) && isTRUE(file.size(f) > 0)
}

# macOS with ragg installed: TIFFs are written by ragg (mockable in tests)
use_ragg_tiff <- function() {
  identical(unname(Sys.info()["sysname"]), "Darwin") &&
    requireNamespace("ragg", quietly = TRUE)
}

# Lowercase extension without the dot ("" if none)
file_ext <- function(file) {
  parts <- strsplit(basename(file), ".", fixed = TRUE)[[1]]
  if (length(parts) < 2L) return("")
  ext <- parts[[length(parts)]]
  if (grepl("^[[:alnum:]]+$", ext)) tolower(ext) else ""
}
