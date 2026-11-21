#' Color scales for party families and European Parliament groups
#'
#' Discrete color and fill scales for ParlGov party families (such as "Social
#' democracy") and for European Parliament groups (such as "EPP"). Values that
#' match nothing, and `NA`, get the `unknown` color; one message lists the
#' values that were not found (once per session). Levels of a factor that the plot does not use
#' are never looked up, unless `drop = FALSE` or `limits` keeps them. Case, accents and punctuation do not matter. These
#' scales have no `country`, `by`, `order` or `tint` argument.
#'
#' @section Families:
#' Values match the family name or its short code. The ten families (with
#' codes) are Communist/Socialist (com), Green/Ecologist (eco), Social
#' democracy (soc), Liberal (lib), Christian democracy (chr), Agrarian (agr),
#' Conservative (con), Right-wing (right), Special issue (spec) and no family
#' (none). Values from other schemes, such as CHES names, "Green" or "Social
#' Democrats", are not matched; recode them first.
#'
#' @section European Parliament groups:
#' Values match the group abbreviation (EPP, S&D, PfE, ECR, Renew,
#' Greens/EFA, The Left, ESN, NI), the full name or an alias such as "Renew
#' Europe". Older and French names of current groups match through the
#' aliases: EPP-ED, PPE and PPE-DE (EPP); PES and PSE (S&D); ELDR and ALDE
#' (Renew); Verts/ALE, the French abbreviation of Greens/EFA; and GUE/NGL (The
#' Left). ALDE and ELDR get Renew Europe's color, their successor's. Groups
#' that ended, such as ID, EFDD and ENF, are not matched; recode them first.
#'
#' The official colors of EPP and ECR, and of S&D and The Left, look alike, so
#' the readability message usually appears on a plot of all the groups. It
#' comes once per session. Use `check = FALSE` to turn it off for one scale,
#' or `options(ggpolsci.check = FALSE)` for all of them.
#'
#' @section Readability check:
#' With `check = TRUE`, the scales run the same readability check as
#' [scale_color_party()]; see its section on the readability check. Each
#' distinct message is shown once per session. A message hidden with
#' `suppressMessages()` or the knitr chunk option `message = FALSE` also
#' counts as shown; set `options(rlib_message_verbosity = "verbose")` to see
#' the messages again. The option `ggpolsci.check` sets the default of
#' `check` for every scale.
#'
#' @param ... Other arguments passed on to [ggplot2::discrete_scale()], such as
#'   `name`, `breaks`, `labels`, `limits`, `guide` or `na.translate`. A first
#'   argument without a name is the legend title, as in
#'   [ggplot2::scale_fill_manual()]. Use `aesthetics = c("colour", "fill")` to
#'   color both with one scale. `palette` and `na.value` are not allowed; use
#'   `unknown` for the color of `NA`.
#' @param unknown The color for `NA` and for values that match nothing.
#' @param check `TRUE` to check that the colors can be told apart, or `FALSE`
#'   for no check. The default is `getOption("ggpolsci.check", TRUE)`. See
#'   [scale_color_party()].
#' @return A ggplot2 discrete scale.
#' @seealso [scale_color_party()] for the party scales.
#' @examplesIf exists("party_table")
#' library(ggplot2)
#' fam <- data.frame(family = c("Social democracy", "Conservative",
#'                              "Green/Ecologist"),
#'                   n = c(3, 2, 1))
#' ggplot(fam, aes(family, n, fill = family)) +
#'   geom_col() +
#'   scale_fill_family(check = FALSE)
#'
#' # European Parliament groups
#' ep <- data.frame(group = c("EPP", "S&D", "Renew", "Greens/EFA"),
#'                  seats = c(188, 136, 77, 53))
#' ggplot(ep, aes(group, seats, fill = group)) +
#'   geom_col() +
#'   scale_fill_epgroup(check = FALSE)
#' @name scale_color_family
#' @export
scale_color_family <- function(..., unknown = "grey60",
                               check = getOption("ggpolsci.check", TRUE)) {
  call <- rlang::current_call()
  group_scale("colour", "scale_color_family", call, ..., unknown = unknown,
              check = check, kind = "family")
}

#' @rdname scale_color_family
#' @export
scale_colour_family <- scale_color_family

#' @rdname scale_color_family
#' @export
scale_fill_family <- function(..., unknown = "grey60",
                              check = getOption("ggpolsci.check", TRUE)) {
  call <- rlang::current_call()
  group_scale("fill", "scale_fill_family", call, ..., unknown = unknown,
              check = check, kind = "family")
}

#' @rdname scale_color_family
#' @export
scale_color_epgroup <- function(..., unknown = "grey60",
                                check = getOption("ggpolsci.check", TRUE)) {
  call <- rlang::current_call()
  group_scale("colour", "scale_color_epgroup", call, ..., unknown = unknown,
              check = check, kind = "epgroup")
}

#' @rdname scale_color_family
#' @export
scale_colour_epgroup <- scale_color_epgroup

#' @rdname scale_color_family
#' @export
scale_fill_epgroup <- function(..., unknown = "grey60",
                               check = getOption("ggpolsci.check", TRUE)) {
  call <- rlang::current_call()
  group_scale("fill", "scale_fill_epgroup", call, ..., unknown = unknown,
              check = check, kind = "epgroup")
}

# Shared body of the family and EP group scales (same dot-first argument
# names as party_scale())
group_scale <- function(.aesthetics, .fn, .call, ..., unknown, check, kind) {
  fn <- .fn
  front <- scale_front(list(...), .aesthetics, fn, unknown, check,
                       source = if (kind == "family") "the family table" else "the EP group table",
                       group = TRUE)
  lookup <- function(values) group_colors(values, kind)
  if (kind == "family") {
    noun <- c("family", "families")
    hint <- paste0("Use ParlGov family names or codes, for example ",
                   "\"Social democracy\" or \"soc\".")
  } else {
    noun <- c("group", "groups")
    hint <- "Use group names or abbreviations, for example \"EPP\" or \"S&D\"."
  }
  rlang::exec(lookup_scale, front$aesthetics, !!!front$args, lookup = lookup,
              unknown = unknown, check = check, fn_name = fn, kind = kind,
              noun = noun, hint = hint, .call = .call)
}

# Colors for family or EP group values; NA where nothing matches. Matching
# is on folded text. An NA alias is no alias.
group_colors <- function(values, kind) {
  if (kind == "family") {
    tbl <- pf_table()
    n <- nrow(tbl)
    rows <- rep(seq_len(n), 2)
    text <- c(tbl$family, tbl$family_short)
  } else {
    tbl <- ep_table()
    n <- nrow(tbl)
    al <- strsplit(ifelse(is.na(tbl$aliases), "", tbl$aliases), " | ",
                   fixed = TRUE)
    rows <- c(rep(seq_len(n), 2), rep(seq_len(n), lengths(al)))
    text <- c(tbl$group, tbl$name, trimws(unlist(al, use.names = FALSE)))
  }
  folded <- fold_text(text)
  usable <- !is.na(folded) & nzchar(folded)
  hit <- match(fold_text(values), folded[usable])
  tbl$color[rows[usable][hit]]
}
