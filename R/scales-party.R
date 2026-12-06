#' Party color scales for ggplot2
#'
#' Discrete color and fill scales that give each party its own color. Party
#' names or IDs are matched as in [party_lookup()]. Values that match no party,
#' and `NA`, get the `unknown` color; one message lists the values that were
#' not found (once per session). Levels of a factor that the plot does not use are never looked
#' up, unless `drop = FALSE` or `limits` keeps them.
#'
#' The names "Independent", "Ind", "Speaker", "Other" and "Others" are not parties.
#' When the party table has no party of that name, they get a neutral gray (the
#' gray of the seat-flow chart), they are not in the not-found message, and
#' the readability check leaves them out.
#'
#' Party Facts IDs stored as numbers cannot go straight into a ggplot2
#' discrete scale. Turn them into a factor and say what they are, for example
#' `fill = factor(partyfacts_id)` with `by = "partyfacts"`.
#'
#' With a character column, ggplot2 sorts the values by the computer's
#' language settings, so the order can differ between computers. A factor (or
#' [party_factor()]) fixes the order.
#'
#' To color `fill` and `colour` with one scale, pass
#' `aesthetics = c("colour", "fill")`. The readability message then comes once,
#' not once per scale.
#'
#' @section Readability check:
#' With `check = TRUE`, the scale also checks the colors of the parties in the
#' plot and gives at most one message when the plot is drawn or saved. It
#' lists up to 5 problems and then says how many more there are, and how many
#' of those are pale colors. A problem is a pair of colors that look alike, or
#' a color that is pale on white. A pair is described as "look alike" when the
#' colors are close in normal vision; otherwise it names the color blindness
#' (deuteranopia or protanopia) in which they become close.
#'
#' Each distinct message, and each distinct not-found message, is shown once
#' per session, so drawing the same plot again stays quiet. A plot with other
#' problems gives a new message. A message hidden with `suppressMessages()`
#' or the knitr chunk option `message = FALSE` also counts as shown. To see
#' the messages again, and every message every time, set
#' `options(rlib_message_verbosity = "verbose")`.
#'
#' Options:
#'
#' * `ggpolsci.check` (default `TRUE`): the default of `check` for every
#'   scale of the package. Use `options(ggpolsci.check = FALSE)` to turn the
#'   check off for the whole session, for example in a report.
#' * `ggpolsci.min_distance` (default 10): the smallest color difference
#'   (CIEDE2000) that counts as different enough. For example, use
#'   `options(ggpolsci.min_distance = 15)` for a plot with small marks.
#' * `ggpolsci.min_contrast` (default 1.5): the smallest contrast ratio
#'   against white. A color below it is called pale.
#'
#' How the check works, and what it leaves out:
#'
#' * Color blindness is simulated with the Machado et al. (2009) method, as in
#'   the colorspace package, at full severity (complete dichromacy). That is
#'   the cautious choice.
#' * Tritanopia is not checked, because it is rare.
#' * Grayscale is not checked, because most sets of party colors would fail.
#'   [check_colorblind()] shows a grayscale preview, and [save_figure()]
#'   checks grayscale for journals that ask for it.
#' * The distance cutoff of 10 is a rule of thumb. Small marks such as points
#'   and thin lines may need 15 to 20.
#' * "Pale" means a contrast below 1.5 to 1 against white, so the color is
#'   faint on white. It is not the WCAG rule for graphics, which asks for 3 to
#'   1.
#' * A white background is assumed. ggplot2's default theme has a light gray
#'   panel (grey92), on which pale colors fade more. Use a white panel (for
#'   example `theme_bw()`), or raise `ggpolsci.min_contrast` to about 1.8.
#' * Transparency (alpha) is ignored.
#' * Colors are judged alone, without the help of shapes or labels.
#' * The `unknown` color is compared only when the plot shows it, that is,
#'   when the data has `NA` or a value that matched no party. Then a party
#'   whose color looks like it is flagged as "the unknown color". The unknown
#'   color is never called pale.
#'
#' @param ... Other arguments passed on to [ggplot2::discrete_scale()], such as
#'   `name`, `breaks`, `labels`, `limits`, `guide` or `na.translate`. A first
#'   argument without a name is the legend title, as in
#'   [ggplot2::scale_fill_manual()]. Use `aesthetics = c("colour", "fill")` to
#'   color both with one scale. `palette` and `na.value` are not allowed; use
#'   `unknown` for the color of `NA`.
#' @param country Optional ISO 3166 alpha-3 country codes (for example
#'   `"GBR"`). One or more codes limit the search to those countries for every
#'   party in the plot: in a scale, a vector of codes is a set of countries
#'   (unlike in [party_lookup()], where a vector with one code per value
#'   applies each code to its own value).
#' @param by What the plotted values hold: `"auto"`, `"partyfacts"`,
#'   `"parlgov"`, `"manifesto"` or `"name"`. With `"auto"`, text (including
#'   factors and digit strings such as `"9001"`) is read as names. For IDs,
#'   say so with `by`.
#' @param order `"data"` keeps the order of the data (the factor levels, or
#'   sorted values for text; seat charts keep text in data order). `"left_right"` sorts the legend by the
#'   `left_right` score from lowest to highest, with parties that have no
#'   score last in alphabetical order. A party whose score is its family's
#'   value, not an expert score, gets a message once per session for each set of parties (see
#'   `left_right_source` in [party_table]). It does not change the order of
#'   stacked bars or the seats of [geom_parliament()]; for that, make the party column with
#'   [party_factor()]. Ignored if you pass `limits`.
#' @param tint A number from 0 to 1 that mixes the party colors with white: 0
#'   leaves them unchanged and 1 gives white. The `unknown` color is not
#'   tinted.
#' @param unknown The color for `NA` and for values that match no party.
#' @param extra Colors for parties that are not in the party table: a named
#'   character vector such as `c("My party" = "#336699")`. The names are matched
#'   like the plotted values (see [party_colors()]). They are used only for
#'   values with no match in the table, they count as found (not in the
#'   not-found message), the readability check covers them, and
#'   [cite_party_colors()] counts them as user-supplied. A name that matches
#'   a party of the table (within `country`) is an error of class
#'   `ggpolsci_error_extra_conflict`; a color that R cannot read is an error of
#'   class `ggpolsci_error_extra_color`. `tint` and `role` apply to them too.
#' @param role Only in `scale_color_party()` and `scale_colour_party()`: what
#'   the colors are for. `"fill"` (the default) leaves them as they are.
#'   `"line"` and `"text"` darken a color that is too pale against `bg` until
#'   its contrast reaches 3 to 1 (lines) or 4.5 to 1 (text), in OKLCH at the
#'   same hue (see [party_colors()]). Yellows turn olive. The `unknown` color
#'   is darkened too.
#' @param bg The background color for `role`, such as `"white"`.
#' @param check `TRUE` to check that the colors can be told apart, or `FALSE`
#'   for no check. The default is `getOption("ggpolsci.check", TRUE)`. See the
#'   section on the readability check.
#' @return A ggplot2 discrete scale.
#' @family party tools
#' @seealso [party_colors()] for the colors as a vector, [party_lookup()] for
#'   the matching rules, [party_factor()] for a party column ordered from left
#'   to right.
#' @references Machado, G. M., Oliveira, M. M. and Fernandes, L. A. F. (2009).
#'   A physiologically-based model for simulation of color vision deficiency.
#'   *IEEE Transactions on Visualization and Computer Graphics* 15(6),
#'   1291-1298.
#' @examples
#' library(ggplot2)
#' # United Kingdom, 2024 general election (vote share, percent)
#' uk <- data.frame(party = c("Lab", "Con", "LD", "GP", "SNP"),
#'                  share = c(33.7, 23.7, 12.2, 6.4, 2.5))
#' ggplot(uk, aes(party, share, fill = party)) +
#'   geom_col() +
#'   scale_fill_party(country = "GBR", check = FALSE)
#'
#' # Germany, 2025 federal election, with the legend ordered left to right
#' de <- data.frame(party = c("CDU", "AfD", "SPD", "B90/Gr", "Linke"),
#'                  share = c(22.6, 20.8, 16.4, 11.6, 8.8))
#' ggplot(de, aes(party, share, fill = party)) +
#'   geom_col() +
#'   scale_fill_party("Party", country = "DEU", order = "left_right",
#'                    check = FALSE)
#'
#' # One scale for fill and colour; stack bars left to right with party_factor()
#' uk$party <- party_factor(uk$party, country = "GBR")
#' ggplot(uk, aes(x = 1, y = share, fill = party, colour = party)) +
#'   geom_col() +
#'   scale_fill_party(country = "GBR", aesthetics = c("colour", "fill"),
#'                    order = "left_right", check = FALSE)
#'
#' # Party Facts IDs stored as numbers
#' ids <- data.frame(id = c(1516, 1567, 1388), share = c(33.7, 23.7, 12.2))
#' ggplot(ids, aes(factor(id), share, fill = factor(id))) +
#'   geom_col() +
#'   scale_fill_party(by = "partyfacts", check = FALSE)
#' @export
scale_color_party <- function(..., country = NULL, by = "auto",
                              order = c("data", "left_right"), tint = 0,
                              unknown = "grey60", extra = NULL,
                              role = c("fill", "line", "text"), bg = "white",
                              check = getOption("ggpolsci.check", TRUE)) {
  call <- rlang::current_call()
  party_scale("colour", "scale_color_party", call, ..., country = country,
              by = by, order = order, tint = tint, unknown = unknown,
              check = check, extra = extra, role = role, bg = bg)
}

#' @rdname scale_color_party
#' @export
scale_colour_party <- scale_color_party

#' @rdname scale_color_party
#' @export
scale_fill_party <- function(..., country = NULL, by = "auto",
                             order = c("data", "left_right"), tint = 0,
                             unknown = "grey60", extra = NULL,
                             check = getOption("ggpolsci.check", TRUE)) {
  call <- rlang::current_call()
  party_scale("fill", "scale_fill_party", call, ..., country = country,
              by = by, order = order, tint = tint, unknown = unknown,
              check = check, extra = extra)
}

# Shared body of the party scales. The first three arguments start with a dot
# so that nothing in `...` can clash with them.
party_scale <- function(.aesthetics, .fn, .call, ..., country, by, order, tint,
                        unknown, check, extra = NULL, role = "fill", bg = "white") {
  fn <- .fn
  by <- check_by(by, fn)
  order <- check_order(order, fn)
  check_tint(tint, fn)
  if (length(tint) != 1) {
    msg <- paste0(fn, "(): `tint` must be one number between 0 and 1.")
    cli::cli_abort("{msg}", call = NULL)
  }
  front <- scale_front(list(...), .aesthetics, fn, unknown, check,
                       country = country)
  country <- front$country
  args <- front$args
  aesthetics <- front$aesthetics
  extra <- check_extra(extra, fn)
  role <- check_role(role, fn)
  bg <- check_bg(bg, fn)
  check_extra_conflict(extra, country, by, fn)
  if (role != "fill") unknown <- role_colors(unknown_hex(unknown), role, bg)

  lookup <- function(values) {
    idx <- match_parties(values, country = country, by = by, fn = fn)
    col <- pc_table()$color[idx]
    col <- fill_extra(col, values, extra, by)
    # "Independent", "Speaker" and the like are not parties: the neutral gray
    # of the seat-flow chart, and no "not found" message
    if (by != "partyfacts") {
      neut <- is.na(col) & as.character(values) %in% neutral_party_names()
      col[neut] <- neutral_party_color()
    }
    known <- !is.na(col)
    if (any(known) && tint != 0) col[known] <- tint_color(col[known], tint)
    role_colors(col, role, bg)
  }
  if (order == "left_right" && is.null(args$limits)) {
    args$limits <- function(x) {
      lv <- order_left_right(x, country, by, fn = fn)
      if (anyNA(x)) c(lv, NA) else lv
    }
  }
  rlang::exec(lookup_scale, aesthetics, !!!args, lookup = lookup,
              unknown = unknown, check = check, fn_name = fn, kind = "party",
              country = country, by = by, noun = c("party", "parties"),
              extra = extra, .call = .call)
}

# Names that stand for no party, and the gray they get (the same gray as in the
# seat-flow chart with the default ink and paper)
neutral_party_names <- function() {
  c("Independent", "Ind", "Speaker", "Other", "Others")
}
neutral_party_color <- function() theme_mix("black", "white", 0.7)

# `unknown` as #RRGGBB (it was checked as a color already)
unknown_hex <- function(unknown) as_hex_or_na(unknown)

# Front end shared by the party, family and EP group scales: checks `unknown`
# and `check`, cleans `country` (party scales only), refuses `na.value` and
# `palette`, turns a first unnamed argument into the legend title and takes
# `aesthetics` out of the dots.
scale_front <- function(args, .aesthetics, fn, unknown, check, country = NULL,
                        source = "the party table", group = FALSE) {
  check_scale_args(unknown, check, fn)
  country <- check_scale_country(country, fn)
  check_scale_dots(args, fn, source)
  if (group) check_group_dots(args, fn)
  nm <- names(args)
  if (length(args) > 0 && (is.null(nm) || !nzchar(nm[1]))) {
    # a first argument without a name is the legend title
    if (!is.null(nm) && "name" %in% nm) {
      msg <- paste0(fn, "(): give the legend title once, as `name =`.")
      cli::cli_abort("{msg}", call = NULL)
    }
    if (is.null(nm)) nm <- rep("", length(args))
    nm[1] <- "name"
    names(args) <- nm
  }
  aesthetics <- if (is.null(args$aesthetics)) .aesthetics else args$aesthetics
  args$aesthetics <- NULL
  list(args = args, aesthetics = aesthetics, country = country)
}

#' Build a discrete scale whose colors come from a lookup function
#'
#' @param .aesthetics The aesthetic(s), for example `"fill"`.
#' @param ... Passed to `ggplot2::discrete_scale()`.
#' @param lookup A function of the scale's limits that returns hex colors,
#'   `NA` where there is no match.
#' @param unknown Color for `NA` and for values with no match.
#' @param check Whether to run the readability check.
#' @param fn_name The exported function's name, for messages.
#' @param kind `"party"`, `"family"` or `"epgroup"`.
#' @param noun Singular and plural word for the not-found message.
#' @param hint Closing sentence of the not-found message, or `NULL` for the
#'   default of the party scales.
#' @param .call The user's call, shown in ggplot2's own errors.
#' @param scale_class The ggproto class of the scale: `ScaleGgpolsciLookup` or a
#'   subclass of it. Named so that nothing in `...` can clash with it.
#' @noRd
lookup_scale <- function(.aesthetics, ..., lookup, unknown, check, fn_name,
                         kind, country = NULL, by = "auto",
                         noun = c("party", "parties"), hint = NULL,
                         extra = NULL, .call = rlang::caller_call(),
                         scale_class = ScaleGgpolsciLookup) {
  scale <- ggplot2::discrete_scale(
    .aesthetics, palette = function(n) rep(unknown, n), na.value = unknown,
    ..., call = .call, super = scale_class
  )
  scale$lookup <- lookup
  scale$unknown <- unknown
  scale$check <- check
  scale$fn_name <- fn_name
  scale$kind <- kind
  scale$country <- country
  scale$by <- by
  scale$noun <- noun
  scale$hint <- hint
  scale$extra <- extra
  scale
}

# ggplot2 clones a scale for every build. `clone()` resets `done`, so the
# messages come once per build, however the clone was made.
ScaleGgpolsciLookup <- ggplot2::ggproto(
  "ScaleGgpolsciLookup", ggplot2::ScaleDiscrete,
  lookup = NULL,
  unknown = "grey60",
  check = TRUE,
  fn_name = "scale_fill_party",
  kind = "party",
  country = NULL,
  by = "auto",
  noun = c("party", "parties"),
  hint = NULL,
  extra = NULL,
  done = FALSE,

  clone = function(self) {
    new <- ggplot2::ggproto_parent(ggplot2::ScaleDiscrete, self)$clone()
    new$done <- FALSE
    new
  },

  map = function(self, x, limits = self$get_limits()) {
    if (self$is_empty()) return(rep(self$unknown, length(x)))
    limits <- as.character(limits)
    has_na <- anyNA(limits)
    limits <- limits[!is.na(limits)]
    translate <- isTRUE(self$na.translate)
    none <- if (translate) self$unknown else NA_character_
    if (length(limits) == 0) return(rep(none, length(x)))

    cols <- self$lookup(limits)
    if (!self$done) {
      self$done <- TRUE
      inform_unmatched(unmatched_values(limits, cols), self$fn_name,
                       noun = self$noun,
                       ids_hint = self$kind == "party" && ids_hint(limits, self$by),
                       hint = self$hint,
                       suggest = if (self$kind == "party") {
                         party_suggestions(limits, cols, self$country, self$by)
                       } else list())
      if (isTRUE(self$check)) {
        shows_unknown <- (has_na && translate) || anyNA(cols)
        inform_problems(limits, cols, self$fn_name,
                        unknown = if (shows_unknown) self$unknown)
      }
    }
    cols[is.na(cols)] <- self$unknown
    out <- cols[match(as.character(x), limits)]
    out[is.na(out)] <- none
    out
  }
)

# One message that lists up to 5 readability problems among the matched colors
# (and the unknown color, when `unknown` is given)
inform_problems <- function(labels, cols, fn, unknown = NULL) {
  # the neutral grays are not parties to tell apart
  keep <- !is.na(cols) & !(as.character(labels) %in% neutral_party_names() &
                            toupper(cols) == toupper(neutral_party_color()))
  named <- stats::setNames(cols[keep], labels[keep])
  unk_label <- "the unknown color"
  if (!is.null(unknown)) {
    rgb <- as.vector(grDevices::col2rgb(unknown))
    named[[unk_label]] <- toupper(grDevices::rgb(rgb[1], rgb[2], rgb[3],
                                                 maxColorValue = 255))
  }
  if (length(named) == 0) return(invisible(NULL))
  probs <- color_problems(named)
  # the unknown color is never called pale
  probs <- probs[!(probs$type == "pale" & probs$a == unk_label), , drop = FALSE]
  n <- nrow(probs)
  if (n == 0) return(invisible(NULL))
  shown <- seq_len(min(n, 2L))
  text <- vapply(shown, function(i) describe_problem(probs[i, ]), "")
  if (n > 2L) {
    text <- c(text, paste0("and ", n - 2L, " more; run check_colorblind() for the list"))
  }
  msg <- paste0(fn, "(): some colors may be hard to tell apart: ",
                paste(text, collapse = "; "), ". Add direct labels, set colors by ",
                "hand with a manual scale, or use `check = FALSE`.")
  # once per session for each distinct set of problems, whichever function
  # gave the message
  inform_once(msg, class = "ggpolsci_readability", key = readability_key(probs))
  invisible(NULL)
}

# The content of a readability message: its problems as sorted pairs of
# (type, vision, the two color labels in sorted order). The text of the
# message names the function, so the text is not used to tell messages apart.
readability_key <- function(probs) {
  a <- as.character(probs$a)
  b <- as.character(probs$b)
  b[is.na(b)] <- ""
  lo <- ifelse(a <= b | !nzchar(b), a, b)
  hi <- ifelse(a <= b | !nzchar(b), b, a)
  vision <- as.character(probs$vision)
  vision[is.na(vision)] <- ""
  sort(paste(probs$type, vision, lo, hi, sep = " | "), method = "radix")
}

# Numbers for display are rounded down, so a value just under the cutoff never
# prints as the cutoff
describe_problem <- function(p) {
  if (p$type == "pale") {
    v <- floor(p$value * 100 + 1e-9) / 100
    return(paste0(p$a, " is pale on white (contrast ",
                  formatC(v, format = "f", digits = 2), ")"))
  }
  v <- floor(p$value * 10 + 1e-9) / 10
  if (identical(p$vision, "grayscale")) {
    return(paste0(p$a, " and ", p$b, " look alike in grayscale (lightness ",
                  "difference ", formatC(v, format = "f", digits = 1), ")"))
  }
  how <- switch(p$vision, deutan = " with deuteranopia",
                protan = " with protanopia", tritan = " with tritanopia", "")
  paste0(p$a, " and ", p$b, " look alike", how, " (distance ",
         formatC(v, format = "f", digits = 1), ")")
}

check_order <- function(order, fn) {
  ok <- c("data", "left_right")
  if (identical(order, ok)) return("data")
  if (!is.character(order) || length(order) != 1 || is.na(order) ||
      !order %in% ok) {
    msg <- paste0(fn, "(): `order` must be \"data\" or \"left_right\".")
    cli::cli_abort("{msg}", call = NULL)
  }
  order
}

check_scale_args <- function(unknown, check, fn) {
  is_color <- is.character(unknown) && length(unknown) == 1 && !is.na(unknown) &&
    !inherits(try(grDevices::col2rgb(unknown), silent = TRUE), "try-error")
  if (!is_color) {
    msg <- paste0(fn, "(): `unknown` must be one color, for example \"grey60\".")
    cli::cli_abort("{msg}", call = NULL)
  }
  if (!is.logical(check) || length(check) != 1 || is.na(check)) {
    msg <- paste0(fn, "(): `check` must be TRUE or FALSE.")
    cli::cli_abort("{msg}", call = NULL)
  }
  invisible()
}

# `na.value` and `palette` would clash with the scale's own
check_scale_dots <- function(args, fn, source = "the party table") {
  nm <- names(args)
  if ("na.value" %in% nm) {
    msg <- paste0(fn, "(): use `unknown` instead of `na.value`.")
    cli::cli_abort("{msg}", call = NULL)
  }
  if ("palette" %in% nm) {
    msg <- paste0(fn, "(): the colors come from ", source, ", so `palette` ",
                  "is not used. To set colors by hand, use a manual scale.")
    cli::cli_abort("{msg}", call = NULL)
  }
  invisible()
}

# The family and EP scales have no `country`, `by`, `order` or `tint`
check_group_dots <- function(args, fn) {
  bad <- intersect(c("country", "by", "order", "tint"), names(args))
  if (length(bad) > 0) {
    msg <- paste0(fn, "(): this scale has no `", bad[1], "` argument.")
    cli::cli_abort("{msg}", call = NULL)
  }
  invisible()
}

# Clean the country codes now, so a typo errors when the scale is made. The
# codes are checked against the data when the table can be read.
check_scale_country <- function(country, fn) {
  if (is.null(country)) return(NULL)
  if (!is.character(country) && !is.factor(country)) {
    msg <- paste0(fn, "(): `country` must be ISO 3166 alpha-3 codes, for ",
                  "example \"GBR\".")
    cli::cli_abort("{msg}", call = NULL)
  }
  codes <- unique(clean_codes(country))
  codes <- codes[!is.na(codes)]
  tbl <- tryCatch(pc_table(), error = function(e) NULL)
  if (!is.null(tbl)) check_countries(codes, tbl, fn)
  if (length(codes) == 0) NULL else codes
}
