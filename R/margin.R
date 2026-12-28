#' @include scales-party.R
NULL

#' Winner and winning margin as one value, for margin maps
#'
#' Turns each district's winner and winning margin into one value of the form
#' `"<winner>|<bin>"`, for example `"Lab|under 5"`. Give the result to
#' [scale_fill_party_margin()] to shade each winner's color by how close the
#' race was.
#'
#' The margin is the gap between the first and the second candidate or party,
#' in percentage points of the valid votes, in the count that decided the
#' seat. It is a distance, so it is 0 or more. A margin of `NA`, for example
#' an uncontested seat, gives `NA`, and so does a missing or blank winner.
#'
#' The bins are closed on the left. With the default `breaks = c(5, 10)` they
#' are "under 5" (0 up to, but not including, 5), "5 to 10" and "10 or more".
#' The bin is written into the value itself, not kept in an attribute, because
#' attributes are lost when a column is subset or passed through ggplot2.
#'
#' The levels run party by party, closest bin first. The parties come in the
#' order of `levels(winner)` if `winner` is a factor, and in sorted order
#' otherwise. Every party gets every bin as a level.
#'
#' @section Reading a margin map:
#' * The margin does not show who came second, or the winner's share. A
#'   3-point win over Reform and a 3-point win over the Conservatives get the
#'   same shade, and a seat in the safest bin can be won on 35% of the vote.
#'   Map `runner_up` or `winner_share` to show those.
#' * The margin is not the swing needed. If votes move only between the first
#'   two, a seat changes hands at a swing of about half its margin: a 10-point
#'   seat needs a 5-point swing.
#' * Some seats are not contested by the main parties, such as the Speaker's
#'   seat (Chorley: 60.6 points over the Greens). Their margin says nothing
#'   about competition, but they look safe; set it to `NA` to show such a
#'   seat in the flat "no margin" gray.
#' * In list PR and mixed systems, the color shows the party with the most
#'   votes in the district, which need not win the seat, or more seats than
#'   the runner-up. In Germany in 2025, 23 candidates who won the most first
#'   votes in their constituency got no seat, because their party's second
#'   votes did not cover them.
#' * The bins are not the "lean", "likely" and "safe" ratings of forecasters
#'   (such as the Cook Political Report); they describe a result that is
#'   already known.
#' * In Australia, the AEC's margin is the winner's two-candidate-preferred
#'   share minus 50, half the gap between the final two candidates. Double it
#'   for a gap comparable to a UK margin.
#' * In two-round systems, use the margin of the deciding round.
#' * A margin map loses the winner in grayscale, because the bins differ in
#'   lightness and the parties differ in hue.
#' * Large rural districts weigh more on a map than dense cities. A hex or tile
#'   map can read better for seats.
#'
#' @param winner The winning party of each district: a character vector or a
#'   factor. A blank name counts as no winner, like `NA`. Give a factor (for
#'   example from [party_factor()]) to set the order of the parties in the
#'   legend.
#' @param margin The winning margin of each district, in percentage points
#'   (numbers of 0 or more, or `NA`). It must have the same length as
#'   `winner`. If every margin is 1 or less, the function gives one message
#'   that the margins look like shares (0 to 1). An uncontested seat should be
#'   `NA` (the "no margin" gray); a margin of 100 or `Inf` puts it in the
#'   top bin.
#' @param breaks The bin limits in percentage points: finite, positive numbers
#'   in increasing order. `c(5, 10)` makes three bins.
#' @return A factor with one value per district, of the form `"winner|bin"`.
#' @seealso [scale_fill_party_margin()]
#' @examples
#' party_margin(c("Lab", "Con", "Lab", NA), c(3, 12, 7.5, 2))
#'
#' # Your own bins
#' party_margin(c("Lab", "Con"), c(3, 12), breaks = c(2.5, 10))
#'
#' # A tile map of made-up districts
#' if (requireNamespace("ggplot2", quietly = TRUE)) {
#'   d <- expand.grid(x = 1:4, y = 1:3)
#'   d$winner <- factor(rep(c("Lab", "Con", "Lab", "Con"), 3),
#'                      levels = c("Lab", "Con"))
#'   d$margin <- c(2, 8, 14, 4, 11, 6, 1, 20, 9, 3, 16, 7)
#'   d$result <- party_margin(d$winner, d$margin)
#'   ggplot2::ggplot(d, ggplot2::aes(x, y, fill = result)) +
#'     ggplot2::geom_tile() +
#'     ggplot2::theme_void()
#' }
#' @export
party_margin <- function(winner, margin, breaks = c(5, 10)) {
  fn <- "party_margin"
  if (!is.numeric(margin)) {
    if (is.logical(margin) && all(is.na(margin))) {
      margin <- as.numeric(margin)
    } else {
      cli::cli_abort(c(paste0(fn, "(): `margin` must be numbers."),
                       i = "Pass the winning margin in percentage points."),
                     call = NULL)
    }
  }
  if (length(winner) != length(margin)) {
    msg <- paste0(fn, "(): `winner` and `margin` must have the same length.")
    cli::cli_abort("{msg}", call = NULL)
  }
  if (any(margin < 0, na.rm = TRUE)) {
    cli::cli_abort(c(paste0(fn, "(): margins are distances of 0 or more."),
                     i = "Check the sign of `margin`."),
                   call = NULL)
  }
  ok <- is.numeric(breaks) && length(breaks) >= 1 && all(is.finite(breaks)) &&
    all(breaks > 0) && all(diff(breaks) > 0)
  if (!ok) {
    cli::cli_abort(c(paste0(fn, "(): `breaks` must be finite, positive and ",
                            "increasing."),
                     i = "For example, `breaks = c(5, 10)`."),
                   call = NULL)
  }
  known <- margin[!is.na(margin)]
  if (length(known) > 0 && all(known <= 1)) {
    inform_once(paste0(fn, "(): the margins look like shares (0-1); pass ",
                       "percentage points."),
                "ggpolsci_margin_shares")
  }

  bins <- margin_bin_labels(breaks)
  w <- as.character(winner)
  # a blank winner is no winner
  blank <- function(v) !is.na(v) & !nzchar(trimws(v))
  w[blank(w)] <- NA_character_
  parties <- if (is.factor(winner)) levels(winner) else
    sort(unique(w[!is.na(w)]), method = "radix")
  parties <- parties[!is.na(parties) & !blank(parties)]
  lev <- if (length(parties) == 0) character() else
    paste(rep(parties, each = length(bins)), bins, sep = "|")
  idx <- findInterval(margin, breaks) + 1L
  value <- paste(w, bins[idx], sep = "|")
  value[is.na(w) | is.na(margin)] <- NA_character_
  factor(value, levels = lev)
}

# Bin text for a set of breaks: "under 5", "5 to 10", "10 or more"
margin_bin_labels <- function(breaks) {
  # never in scientific notation, which the scale could not read back
  b <- vapply(breaks, function(x) format(x, trim = TRUE, scientific = FALSE),
              character(1))
  n <- length(b)
  c(paste("under", b[1]),
    if (n > 1) paste(b[-n], "to", b[-1]),
    paste(b[n], "or more"))
}

# Split "party|bin" values at the last "|". Returns party, bin and bin_rank
# (the place of the bin in the full set rebuilt from all the break numbers in
# the labels present, and in `extra_breaks`); the full bin text is in
# attribute `bins`, and the break numbers in attribute `breaks`.
split_margin_values <- function(x, fn, extra_breaks = NULL) {
  x <- as.character(x)
  bad <- function(what) {
    cli::cli_abort(c(paste0(fn, "(): ", what),
                     i = "Make the values with party_margin()."),
                   call = NULL)
  }
  n <- length(x)
  party <- rep(NA_character_, n)
  bin <- rep(NA_character_, n)
  has <- !is.na(x)
  m <- regmatches(x[has], regexec("^(.*)[|]([^|]*)$", x[has]))
  if (any(lengths(m) != 3L)) {
    bad("the values are not in the form \"party|bin\".")
  }
  party[has] <- vapply(m, `[`, character(1), 2L)
  bin[has] <- vapply(m, `[`, character(1), 3L)

  num <- "([0-9]+(?:[.][0-9]+)?)"
  nums <- function(b) {
    for (pat in c(paste0("^under ", num, "$"), paste0("^", num, " to ", num, "$"),
                  paste0("^", num, " or more$"))) {
      r <- regmatches(b, regexec(pat, b, perl = TRUE))[[1]]
      if (length(r) > 0) return(as.numeric(r[-1]))
    }
    NULL
  }
  ubin <- unique(bin[has])
  found <- lapply(ubin, nums)
  if (any(vapply(found, is.null, logical(1)))) {
    bad("a bin is not in the form made by party_margin().")
  }
  breaks <- sort(unique(c(unlist(found), extra_breaks)))
  bins <- if (length(breaks) > 0) margin_bin_labels(breaks) else character()
  if (!all(ubin %in% bins)) {
    bad("the bins do not fit together.")
  }
  rank <- match(bin, bins)
  out <- data.frame(party = party, bin = bin, bin_rank = rank,
                    stringsAsFactors = FALSE)
  attr(out, "bins") <- bins
  attr(out, "breaks") <- breaks
  out
}

#' Party colors shaded by winning margin, for margin maps
#'
#' A discrete fill scale for values made by [party_margin()]. Each district
#' gets its winner's party color in a shade for its margin bin: the closer the
#' race, the lighter the shade. Parties are matched as in
#' [scale_fill_party()]. A winner that matches no party gets shades of the
#' `unknown` gray, one per bin, so its margins still show; winners not in the
#' table all get the same grays, so group them as "Other" first. `NA` (no
#' margin) gets one flat gray apart from those shades.
#'
#' How the shades are made:
#'
#' * Neighboring shades of a party are far enough apart for the readability
#'   check: about `ggpolsci.min_distance + 1` (11 by default) in CIEDE2000.
#'   A `ggpolsci.min_distance` below 10 quiets the check but does not shrink
#'   the steps. When a party has very many bins, fewer steps of that size
#'   fit; then the steps are smaller and the check names them.
#' * When there is room, the safest bin is the party color itself, and the
#'   shades lighten in equal steps to a pale shade (CIELAB lightness L* 80,
#'   or less when a raised `ggpolsci.min_contrast` calls L* 80 pale) for the
#'   closest bin.
#' * A light party color has no room to lighten that far without turning
#'   pale on white. It gets as many lighter shades as stay readable, and
#'   darker shades for the safer bins. So the party color can be the middle or
#'   the closest bin. For example, the Liberal Democrats' own orange
#'   (#FAA61A) marks their "5 to 10" seats, and their safe seats are a darker
#'   orange-brown; the SNP's yellow marks its closest seats. This keeps
#'   lighter = closer for every party, which a map in grayscale or print
#'   needs, but the full party color does not always mean "safe": say so in
#'   the caption when it matters.
#' * A very dark party color (L* under 20, such as black) lightens to grays.
#'   Its closest bin is kept clear of the `unknown` color.
#' * Lighter always means closer, within each party.
#' * The closest shades sit near L* 80 and so are pastels: close seats of
#'   parties with similar hues (for example Labour, the Greens and Plaid) can
#'   look alike, more so with color blindness. Label them, or group parties.
#'
#' Every party gets every bin, so the shade of a margin does not depend on
#' which bins a map happens to have: a 6-point margin gets the same shade in
#' every map of a series. A factor from [party_margin()] keeps every bin as a
#' level, also after subsetting, so a map whose districts all sit in one end
#' bin still gets every bin. A text column has only the bins that its labels
#' imply: "5 to 10" and "10 or more" also imply "under 5", but "under 5"
#' alone implies no other bin.
#'
#' @section The legend:
#' The legend has one row per party, in the order of the parties (the levels
#' of `winner` when it is a factor, else sorted), with its keys running from
#' the closest bin to the safest, left to right, so each column is one bin.
#' The party name is the label of the last key of its row. The default title
#' is short, on two lines: "Winning margin" over "(points)". `NA` values get a
#' key of their own, alone in the last row and with no label, so the key
#' columns stay packed; the default title then gains a third line that names
#' it, such as "pale gray: no margin". With your own `name =`, say what that
#' key means in the title or a caption. The default title does not name the
#' bins; to
#' name them, give your own title with `name =` (for example one that lists
#' "under 5, 5 to 10, 10 or more"), or say it in a caption. At single-column
#' width, put the legend at the bottom with
#' `theme(legend.position = "bottom", legend.title.position = "top")`.
#'
#' In ggplot2 4.0 a layer draws legend keys only for the values in its data,
#' so a bin that no district has would get an empty key. The scale's own
#' legend draws every key, so every row is full. With your own `guide =` (or
#' [ggplot2::guides()]), ggplot2's own rule applies.
#'
#' Set the legend title with `name =`. The scale sets its own title, and a
#' scale's title beats one given with [ggplot2::labs()].
#'
#' @section Black and white:
#' In gray, a shade can show the margin or the winner, not both: a safe seat
#' of a pale party prints like a close seat of a dark one. For print without
#' color, give each winner its own panel (`facet_grid(cols = vars(winner))`),
#' so that the shade has only the margin to show, or use [seat_safety()],
#' which shows the margin by position.
#'
#' @section Readability check:
#' With `check = TRUE`, one message names the problems among the shades in
#' the legend, at most 5 of them:
#'
#' * the palest shade of a party, when it is pale on white;
#' * two neighboring shades of one party that are too close (this can happen
#'   only when a party runs out of room: very many bins, or a high
#'   `ggpolsci.min_distance`);
#' * the same bin of two parties (or of a party and the shade of the
#'   `unknown` gray for that bin, when the map has a winner not in the table)
#'   that look alike, in normal vision or with deuteranopia or protanopia.
#'
#' Shades cannot separate two parties whose colors look alike with color
#' blindness. The options and the once-per-session rule are those of
#' [scale_fill_party()].
#'
#' A map with more than 8 winners gives one message (whatever `check` says)
#' that suggests grouping the small parties as "Other" before calling
#' [party_margin()].
#'
#' @inheritParams scale_color_party
#' @param extra Colors for winners that are not in the party table: a named
#'   character vector, as in [scale_fill_party()]. Their shades are made like
#'   those of a table color.
#' @param ... Other arguments passed on to [ggplot2::discrete_scale()], such as
#'   `name`, `labels`, `limits` or `guide`. A first argument without a name is
#'   the legend title. `palette` and `na.value` are not allowed; the shade of
#'   `NA` comes from `unknown`.
#' @param unknown The gray for winners that match no party. They get shades
#'   of it, one per bin, made as for a party color. `NA` (no margin) gets one
#'   flat shade that is none of them and stays visible on white: one step
#'   lighter than the lightest (#EEEEEE for the default gray and three bins)
#'   when that is not near white, else one step darker than the darkest, else
#'   (for black) a gray between them. The legend title names it ("pale gray",
#'   "dark gray" or "mid gray": no margin).
#' @return A ggplot2 discrete scale.
#' @seealso [party_margin()] to make the values, [scale_fill_party()] for
#'   plain party colors.
#' @examples
#' library(ggplot2)
#' # A tile map of made-up districts; the parties are in left-right order
#' d <- expand.grid(x = 1:5, y = 1:4)
#' d$winner <- party_factor(rep(c("Lab", "Lab", "Con", "LD", "Lab"), 4),
#'                          country = "GBR")
#' d$margin <- c(2, 8, 14, 4, 11, 6, 1, 20, 9, 3,
#'               16, 7, 12, 25, 0.5, 5, 18, 3, 13, 9)
#' d$result <- party_margin(d$winner, d$margin)
#' ggplot(d, aes(x, y, fill = result)) +
#'   geom_tile(colour = "white") +
#'   scale_fill_party_margin(country = "GBR", check = FALSE) +
#'   coord_equal() +
#'   theme_void()
#'
#' # Every seat of the 2024 UK election (real results). The independents,
#' # the Speaker and the TUV are not in the party table, so they are grouped
#' # as "Other". Each region is a row: its seats by winner, from left to
#' # right, and by margin, closest first, within each winner.
#' uk <- districts_example
#' uk$winner[uk$winner %in% c("Independent", "Speaker", "TUV")] <- "Other"
#' uk$winner <- party_factor(uk$winner, country = "GBR")
#' uk <- uk[order(uk$region, uk$winner, uk$margin, method = "radix"), ]
#' uk$seat <- stats::ave(seq_len(nrow(uk)), uk$region, FUN = seq_along)
#' uk$region <- factor(uk$region,
#'                     levels = rev(sort(unique(uk$region), method = "radix")))
#' ggplot(uk, aes(seat, region, fill = party_margin(winner, margin))) +
#'   geom_tile(height = 0.8) +
#'   scale_fill_party_margin(country = "GBR", check = FALSE) +
#'   labs(x = "Seats", y = NULL) +
#'   theme_minimal() +
#'   theme(legend.key.size = unit(9, "pt"), legend.text = element_text(size = 7),
#'         legend.title = element_text(size = 8), panel.grid = element_blank())
#' @export
scale_fill_party_margin <- function(..., country = NULL, by = "auto",
                                    unknown = "grey60", extra = NULL,
                                    check = getOption("ggpolsci.check", TRUE)) {
  call <- rlang::current_call()
  fn <- "scale_fill_party_margin"
  by <- check_by(by, fn)
  front <- scale_front(list(...), "fill", fn, unknown, check, country = country)
  country <- front$country
  extra <- check_extra(extra, fn)
  check_extra_conflict(extra, country, by, fn)
  args <- front$args
  # the guide and the title are set when the scale is trained, unless given
  user_name <- "name" %in% names(args)
  user_guide <- "guide" %in% names(args)
  if (!"labels" %in% names(args)) args$labels <- margin_key_labels(fn)
  lookup <- function(parties) {
    idx <- match_parties(parties, country = country, by = by, fn = fn)
    fill_extra(pc_table()$color[idx], parties, extra, by)
  }
  scale <- rlang::exec(lookup_scale, front$aesthetics, !!!args, lookup = lookup,
                       unknown = unknown, check = check, fn_name = fn,
                       kind = "party", country = country, by = by,
                       noun = c("party", "parties"), extra = extra,
                       .call = call, scale_class = ScaleGgpolsciMargin)
  scale$user_name <- user_name
  scale$user_guide <- user_guide
  scale
}

# Every party of the trained values times every bin, party by party, closest
# bin first. The parties keep the order of the factor levels, or are sorted.
# `extra_breaks` are the break numbers of the levels of a factor input, so a
# map with values in one end bin still gets every bin.
margin_limits <- function(x, is_factor, fn, extra_breaks = NULL) {
  x <- as.character(x)
  has_na <- anyNA(x)
  x <- x[!is.na(x)]
  if (length(x) == 0) return(if (has_na) NA_character_ else character())
  s <- split_margin_values(x, fn, extra_breaks = extra_breaks)
  parties <- unique(s$party)
  if (!is_factor) parties <- sort(parties, method = "radix")
  bins <- attr(s, "bins")
  out <- paste(rep(parties, each = length(bins)), bins, sep = "|")
  if (has_na) c(out, NA) else out
}

# Legend labels: the party name on the safest bin of each party, "" elsewhere.
# The NA key has no label either: a label would widen the first key column
# and pull the ramps apart, so the title says what the NA key means.
margin_key_labels <- function(fn) {
  function(breaks) {
    br <- as.character(breaks)
    out <- rep("", length(br))
    ok <- !is.na(br)
    if (!any(ok)) return(out)
    s <- split_margin_values(br[ok], fn)
    last <- s$bin_rank == stats::ave(s$bin_rank, s$party, FUN = max)
    out[ok][last] <- s$party[last]
    out
  }
}

# The legend of the margin scale: ggplot2's legend, but every layer draws
# every key. In ggplot2 4.0 a layer with `show.legend = NA` draws keys only
# for the values in its own data, which would leave the keys of bins that no
# district has empty. Only layers that already show in this legend get here.
#' @noRd
GuideGgpolsciMargin <- ggplot2::ggproto("GuideGgpolsciMargin",
  ggplot2::GuideLegend,
  get_layer_key = function(self, params, layers, data, theme = NULL) {
    layers <- lapply(layers, function(layer) {
      show <- layer$show.legend
      if (!anyNA(show)) return(layer)
      show[is.na(show)] <- TRUE
      ggplot2::ggproto(NULL, layer, show.legend = show)
    })
    ggplot2::ggproto_parent(ggplot2::GuideLegend, self)$get_layer_key(
      params, layers, data, theme
    )
  }
)

# The margin scale's default legend: one column per bin, read row by row
margin_guide <- function(n_bins) {
  # the keys of a row nearly touch, so a party's shades read as one ramp; the
  # party name keeps a small gap from its key
  theme <- ggplot2::theme(
    legend.byrow = TRUE,
    legend.key.spacing.x = grid::unit(1, "pt"),
    legend.text = ggplot2::element_text(margin = ggplot2::margin(l = 4))
  )
  ggplot2::new_guide(
    title = ggplot2::waiver(), theme = theme, direction = NULL,
    override.aes = list(), nrow = NULL, ncol = n_bins, reverse = FALSE,
    order = 0, position = NULL, available_aes = "any", name = "legend",
    super = GuideGgpolsciMargin
  )
}

#' @noRd
ScaleGgpolsciMargin <- ggplot2::ggproto(
  "ScaleGgpolsciMargin", ScaleGgpolsciLookup,
  user_name = FALSE,
  user_guide = FALSE,
  # the break numbers of the levels of a factor input
  level_breaks = NULL,

  get_limits = function(self) {
    if (self$is_empty() || !is.null(self$limits)) {
      return(ggplot2::ggproto_parent(ScaleGgpolsciLookup, self)$get_limits())
    }
    margin_limits(self$range$range, isTRUE(self$range$factor), self$fn_name,
                  extra_breaks = self$level_breaks)
  },

  # ggplot2 builds the guides before it maps the values, so the guide and
  # the title are set here
  train = function(self, x) {
    ggplot2::ggproto_parent(ScaleGgpolsciLookup, self)$train(x)
    # a factor from party_margin() has every bin as a level, also after
    # subsetting, so its bins are kept even when no value is in them
    if (is.factor(x)) {
      lv <- levels(x)
      lv <- lv[!is.na(lv)]
      if (length(lv) > 0) {
        b <- attr(split_margin_values(lv, self$fn_name), "breaks")
        self$level_breaks <- sort(unique(c(self$level_breaks, b)))
      }
    }
    if (self$is_empty()) return(invisible())
    lim <- as.character(self$get_limits())
    has_na <- anyNA(lim) && isTRUE(self$na.translate)
    lim <- lim[!is.na(lim)]
    if (length(lim) == 0) return(invisible())
    bins <- attr(split_margin_values(lim, self$fn_name), "bins")
    if (!isTRUE(self$user_name)) {
      self$name <- "Winning margin\n(points)"
      # the NA key has no label, so the title names it
      if (has_na) {
        self$name <- paste0(self$name, "\n",
                            margin_na_word(self$unknown, length(bins)),
                            ": no margin")
      }
    }
    if (!isTRUE(self$user_guide)) {
      self$guide <- margin_guide(length(bins))
    }
    invisible()
  },

  map = function(self, x, limits = self$get_limits()) {
    if (self$is_empty()) return(rep(self$unknown, length(x)))
    limits <- as.character(limits)
    has_na <- anyNA(limits)
    limits <- limits[!is.na(limits)]
    translate <- isTRUE(self$na.translate)
    if (length(limits) == 0) {
      return(rep(if (translate) self$unknown else NA_character_, length(x)))
    }

    s <- split_margin_values(limits, self$fn_name)
    n_bins <- length(attr(s, "bins"))
    # winners not in the table get shades of the unknown gray, so their
    # margins still show; NA (no margin) gets one flat shade apart from them
    gray <- margin_ramp(self$unknown, n_bins, self$unknown)
    none <- if (translate) margin_na_color(gray) else NA_character_
    parties <- unique(s$party)
    party_cols <- self$lookup(parties)
    ramps <- lapply(party_cols, function(cl) {
      if (is.na(cl)) NULL else margin_ramp(cl, n_bins, self$unknown)
    })
    which_party <- match(s$party, parties)
    cols <- vapply(seq_along(limits), function(j) {
      r <- ramps[[which_party[j]]]
      if (is.null(r)) NA_character_ else r[s$bin_rank[j]]
    }, character(1))

    if (!self$done) {
      self$done <- TRUE
      # the not-found message names parties, not "party|bin" values
      inform_unmatched(unmatched_values(parties, party_cols), self$fn_name,
                       noun = self$noun,
                       ids_hint = ids_hint(parties, self$by),
                       hint = self$hint,
                       suggest = party_suggestions(parties, party_cols,
                                                   self$country, self$by))
      inform_many_winners(parties, self$fn_name)
      if (isTRUE(self$check)) {
        # the grays of winners not in the table, bin by bin, or the
        # flat NA shade when only NA shows
        unk <- if (anyNA(party_cols)) gray else if (has_na && translate) none
        inform_margin_problems(s, cols, self$fn_name, unknown = unk)
      }
    }
    unmatched <- is.na(cols)
    cols[unmatched] <- gray[s$bin_rank[unmatched]]
    out <- cols[match(as.character(x), limits)]
    out[is.na(out)] <- none
    out
  }
)

# More than 8 winners make a long legend
inform_many_winners <- function(parties, fn) {
  n <- length(unique(parties))
  if (n <= 8) return(invisible(NULL))
  msg <- paste0(fn, "(): the map has ", n, " winning parties, so the legend ",
                "is long. Think about grouping the small parties as \"Other\" ",
                "before calling party_margin().")
  inform_once(msg, class = "ggpolsci_many_winners")
  invisible(NULL)
}

# The three targeted checks of the margin scale, in one message: the palest
# bin of each party, neighboring bins of one party, and the same bin of two
# parties (and the unknown color, when `unknown` is given: one color, or one
# per bin). `s` is from split_margin_values() and `cols` holds the colors, NA
# for unmatched parties.
inform_margin_problems <- function(s, cols, fn, unknown = NULL) {
  min_distance <- option_number("ggpolsci.min_distance", 10)
  min_contrast <- option_min_contrast()
  label <- paste(s$party, s$bin)
  known <- !is.na(cols)
  empty <- data.frame(type = character(), a = character(), b = character(),
                      vision = character(), value = numeric(),
                      stringsAsFactors = FALSE)
  pale <- empty
  near <- empty
  for (pty in unique(s$party[known])) {
    i <- which(known & s$party == pty)
    i <- i[order(s$bin_rank[i], method = "radix")]
    contrast <- contrast_ratio(cols[i])
    j <- which.min(contrast)
    if (contrast[j] < min_contrast) {
      pale <- rbind(pale, data.frame(type = "pale", a = label[i[j]],
                                     b = NA_character_, vision = NA_character_,
                                     value = contrast[j],
                                     stringsAsFactors = FALSE))
    }
    if (length(i) >= 2) {
      d <- color_distance(cols[i[-length(i)]], cols[i[-1]])
      k <- which(d < min_distance)
      if (length(k) > 0) {
        near <- rbind(near, data.frame(type = "similar", a = label[i[k]],
                                       b = label[i[k + 1]], vision = "normal",
                                       value = d[k], stringsAsFactors = FALSE))
      }
    }
  }
  across <- empty
  unk_label <- "the unknown color"
  for (rank in sort(unique(s$bin_rank), method = "radix")) {
    i <- which(known & s$bin_rank == rank)
    named <- stats::setNames(cols[i], label[i])
    if (!is.null(unknown) && length(i) > 0) {
      unk <- if (length(unknown) > 1) unknown[rank] else unknown
      rgb <- as.vector(grDevices::col2rgb(unk))
      named[[unk_label]] <- rgba_to_hex(rgb[1], rgb[2], rgb[3])
    }
    if (length(named) < 2) next
    probs <- color_problems(named, min_distance = min_distance,
                            min_contrast = min_contrast)
    across <- rbind(across, probs[probs$type == "similar", , drop = FALSE])
  }
  similar <- rbind(near, across)
  similar <- similar[order(similar$value, method = "radix"), , drop = FALSE]
  pale <- pale[order(pale$value, method = "radix"), , drop = FALSE]
  probs <- rbind(similar, pale)
  n <- nrow(probs)
  if (n == 0) return(invisible(NULL))
  shown <- seq_len(min(n, 2L))
  text <- vapply(shown, function(i) describe_problem(probs[i, ]), "")
  if (n > 2L) {
    text <- c(text, paste0("and ", n - 2L, " more; run check_colorblind() for the list"))
  }
  # only for a pair of two parties that look alike with color blindness
  cvd_pair <- across$vision %in% c("deutan", "protan") &
    across$a != unk_label & across$b != unk_label
  note <- if (any(cvd_pair)) {
    "Shades cannot separate parties that look alike with color blindness. "
  } else ""
  msg <- paste0(fn, "(): some colors may be hard to tell apart: ",
                paste(text, collapse = "; "), ". ", note, "Add direct labels, ",
                "set colors by hand with a manual scale, or use `check = FALSE`.")
  inform_once(msg, class = "ggpolsci_readability", key = readability_key(probs))
  invisible(NULL)
}

# The lightest L* that is not pale on white: the L* of the luminance Y at
# which the contrast against white equals `min_contrast`
pale_lightness <- function(min_contrast) {
  y <- 1.05 / min_contrast - 0.05
  if (y <= 0) return(0)
  if (y > 216 / 24389) 116 * y^(1 / 3) - 16 else y * 24389 / 27
}

#' Mix a color with another in sRGB
#'
#' `col` is a color or its 0-255 RGB values; `with` likewise. Returns the
#' 0-255 RGB values of the mix, not rounded, so a solver sees a continuous
#' function of `amount` (0 gives `col`, 1 gives `with`).
#' @noRd
mix_color <- function(col, with, amount) {
  a <- if (is.numeric(col)) col else rgba_matrix(col)[1:3, 1]
  b <- if (is.numeric(with)) with else rgba_matrix(with)[1:3, 1]
  a + (b - a) * amount
}

# L* and CIEDE2000 distance of 0-255 RGB values, and their hex
rgb_lightness <- function(v) {
  farver::convert_colour(matrix(v, 1), from = "rgb", to = "lab")[1, 1]
}
rgb_distance <- function(v, w) {
  farver::compare_colour(matrix(v, 1), matrix(w, 1), from_space = "rgb",
                         method = "cie2000")[1, 1]
}
rgb_hex <- function(v) {
  v <- round_half_up(pmin(pmax(v, 0), 255))
  rgba_to_hex(v[1], v[2], v[3])
}

# Up to `k` steps of CIEDE2000 size `step` from `p` along the sRGB line to
# `with` (both 0-255 RGB). Returns the colors reached, fewer than `k` when
# the line ends first.
ramp_walk <- function(p, k, step, with) {
  out <- list()
  t0 <- 0
  cur <- p
  for (i in seq_len(k)) {
    f <- function(t) rgb_distance(cur, mix_color(p, with, t)) - step
    if (f(1) < 0) break
    t0 <- stats::uniroot(f, c(t0, 1), tol = 1e-7)$root
    cur <- mix_color(p, with, t0)
    out[[i]] <- cur
  }
  out
}

#' Shades of one party color for `n_bins` margin bins
#'
#' Returns `n_bins` hex colors from the closest bin to the safest. With
#' `s = max(min_distance, 10) + 1`:
#' The target for the closest bin is L* 80, or the pale limit (the L* whose
#' contrast on white is `min_contrast`) when that is lower.
#' 1. Room to lighten: when `n_bins - 1` equal CIEDE2000 steps of at least
#'    `s` toward white can end at the target, the step is solved so the
#'    closest bin lands on it, and the safest bin is `color`. If rounding to
#'    hex makes the closest bin pale, the target steps back a little.
#' 2. No room: `k` steps of `s` toward white, the most that are not pale once
#'    rounded to hex, then `n_bins - 1 - k` steps of `s` toward black.
#'    If the line to black ends first (very many bins), the largest step that
#'    fits is used instead.
#' 3. Very dark (L* under 20): as in 1, but the target is lowered until the
#'    closest bin is `min_distance` or more from `unknown` (it stays at the
#'    target when no lower one can do that).
#' Solving runs on unrounded mixes; colors are rounded to hex at the end.
#' @noRd
margin_ramp <- function(color, n_bins, unknown) {
  min_distance <- option_number("ggpolsci.min_distance", 10)
  min_contrast <- option_min_contrast()
  # a lowered min_distance (to quiet the check) does not shrink the steps
  s <- max(min_distance, 10) + 1
  l_cap <- pale_lightness(min_contrast)
  p <- rgba_matrix(color)[1:3, 1]
  if (n_bins <= 1) return(rgb_hex(p))
  white <- c(255, 255, 255)
  black <- c(0, 0, 0)
  hexes <- function(cols) unname(vapply(cols, rgb_hex, character(1)))
  n_steps <- n_bins - 1

  # rules 1 and 3: equal steps toward white
  last_l <- function(step) {
    w <- ramp_walk(p, n_steps, step, white)
    if (length(w) < n_steps) 101 else rgb_lightness(w[[n_steps]])
  }
  up_ramp <- function(target, low) {
    step <- if (low >= target) s else {
      stats::uniroot(function(st) last_l(st) - target,
                     c(s, max(s, rgb_distance(p, white))), tol = 1e-4)$root
    }
    hexes(c(rev(ramp_walk(p, n_steps, step, white)), list(p)))
  }
  # the closest bin targets L* 80, or the pale limit when that is lower
  target <- min(80, l_cap)
  not_pale <- function(hex) contrast_ratio(hex) >= min_contrast
  l_p <- rgb_lightness(p)
  low <- if (l_p < target) last_l(s) else Inf
  if (low <= target) {
    if (l_p >= 20) {
      # rounding to hex can lighten the closest bin a little; step back
      for (tg in unique(pmax(target - c(0, 0.1, 0.2, 0.4), low))) {
        r <- up_ramp(tg, low)
        if (not_pale(r[1])) return(r)
      }
      return(r)
    }
    # rule 3: the closest bin lies on the line to white at L* = target
    point_at <- function(target) {
      t <- stats::uniroot(function(t) rgb_lightness(mix_color(p, white, t)) - target,
                          c(0, 1), tol = 1e-7)$root
      rgb_hex(mix_color(p, white, t))
    }
    for (tg in seq(target, low, by = -0.5)) {
      if (color_distance(point_at(tg), unknown) < min_distance) next
      r <- up_ramp(tg, low)
      if (color_distance(r[1], unknown) >= min_distance && not_pale(r[1])) {
        return(r)
      }
    }
    return(up_ramp(target, low))
  }

  # rule 2: lighten while not pale, then darken
  no_room <- function(step) {
    up <- ramp_walk(p, n_steps, step, white)
    # the lighter shades that are not pale once rounded to hex (they get
    # lighter along the walk, so count up to the first pale one)
    ok <- if (length(up) == 0) logical(0) else not_pale(hexes(up))
    k <- if (all(ok)) length(ok) else which(!ok)[1] - 1L
    down <- ramp_walk(p, n_steps - k, step, black)
    if (length(down) < n_steps - k) return(NULL)
    c(rev(up[seq_len(k)]), list(p), down)
  }
  cols <- no_room(s)
  if (is.null(cols)) {
    lo <- 0
    hi <- s
    for (i in 1:20) {
      mid <- (lo + hi) / 2
      if (is.null(no_room(mid))) hi <- mid else lo <- mid
    }
    cols <- no_room(lo)
  }
  hexes(cols)
}

# The flat shade for NA (no margin), apart from every shade of `ramp` (the
# shades of the unknown color) and visible on white:
# 1. one step of the ramp's size lighter than its lightest shade, when that
#    stays 3 or more (CIEDE2000) from white (#EEEEEE, for the default gray
#    and three bins, is 3.5 from white);
# 2. else one step darker than its darkest shade;
# 3. else (a ramp that ends at black) the lightest gray that is visible on
#    white and the step size from every shade, or failing that, the gray
#    farthest from them.
margin_na_color <- function(ramp) {
  s <- max(option_number("ggpolsci.min_distance", 10), 10) + 1
  white <- c(255, 255, 255)
  visible <- function(hex) color_distance(hex, "#FFFFFF") >= 3
  up <- ramp_walk(rgba_matrix(ramp[1])[1:3, 1], 1, s, white)
  if (length(up) == 1 && visible(rgb_hex(up[[1]]))) return(rgb_hex(up[[1]]))
  down <- ramp_walk(rgba_matrix(ramp[length(ramp)])[1:3, 1], 1, s, c(0, 0, 0))
  if (length(down) == 1) return(rgb_hex(down[[1]]))
  v <- 254:0
  grays <- grDevices::rgb(v, v, v, maxColorValue = 255)
  grays <- grays[vapply(grays, visible, logical(1))]
  apart <- vapply(grays, function(g) min(color_distance(g, ramp)), numeric(1))
  ok <- which(apart >= s - 0.5)
  if (length(ok) > 0) grays[ok[1]] else grays[which.max(apart)]
}

# How the title names the NA key: "pale gray" when it is lighter than every
# shade of the unknown color's ramp, "dark gray" when darker, else "mid gray"
margin_na_word <- function(unknown, n_bins) {
  gray <- margin_ramp(unknown, n_bins, unknown)
  l <- colors_to_lab(c(margin_na_color(gray), gray))[, 1]
  if (l[1] > max(l[-1])) "pale gray" else if (l[1] < min(l[-1])) "dark gray" else "mid gray"
}
