# User-supplied colors (`extra =`) and colors for lines and text (`role =`).
# Nothing here is exported.

# The `extra` argument: NULL, or a named character vector of valid colors.
# Returns the colors as uppercase #RRGGBB, with trimmed names.
check_extra <- function(extra, fn) {
  if (is.null(extra)) return(NULL)
  nm <- names(extra)
  shape_ok <- is.character(extra) && length(extra) > 0 && !is.null(nm) &&
    !anyNA(nm) && all(nzchar(trimws(nm)))
  if (!shape_ok) {
    msg <- paste0(fn, "(): `extra` must be a named character vector of ",
                  "colors, for example c(\"My party\" = \"#336699\").")
    cli::cli_abort("{msg}", class = "ggpolsci_error_extra_names", call = NULL)
  }
  nm <- trimws(nm)
  dup <- unique(nm[duplicated(fold_text(nm)) | duplicated(fold_text(nm), fromLast = TRUE)])
  if (length(dup) > 0) {
    msg <- paste0(fn, "(): `extra` names a party more than once: ",
                  paste(dup, collapse = ", "), ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_extra_names", call = NULL)
  }
  alpha <- vapply(unname(extra), function(col) {
    !is.na(as_hex_or_na(col)) && grDevices::col2rgb(col, alpha = TRUE)[4, 1] < 255
  }, NA)
  if (any(alpha)) {
    msg <- paste0(fn, "(): `extra` has colors with transparency: ",
                  paste0(nm[alpha], " = \"", unname(extra)[alpha], "\"", collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "Use opaque colors; the alpha would be dropped."),
                   class = "ggpolsci_error_extra_color", call = NULL)
  }
  hex <- vapply(unname(extra), as_hex_or_na, "")
  if (anyNA(hex)) {
    msg <- paste0(fn, "(): `extra` has colors that R cannot read: ",
                  paste0(nm[is.na(hex)], " = \"", unname(extra)[is.na(hex)], "\"",
                         collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "Use color names or hex codes such as \"#336699\"."),
                   class = "ggpolsci_error_extra_color", call = NULL)
  }
  stats::setNames(hex, nm)
}

# "#RRGGBB" for one color, NA when R cannot read it. A bare number would be a
# palette index in R, so it counts as unreadable.
as_hex_or_na <- function(col) {
  if (is.na(col) || !nzchar(trimws(col)) || grepl("^[0-9]+$", trimws(col))) {
    return(NA_character_)
  }
  rgb <- tryCatch(grDevices::col2rgb(col), error = function(e) NULL)
  if (is.null(rgb)) return(NA_character_)
  toupper(grDevices::rgb(rgb[1], rgb[2], rgb[3], maxColorValue = 255))
}

# For each value, the position of its entry in `extra`, or NA. Values are
# matched like party values: text exactly, then after folding case, accents
# and punctuation; IDs as whole numbers.
extra_index <- function(values, extra, by = "auto") {
  if (is.null(extra) || length(values) == 0) return(rep(NA_integer_, length(values)))
  if (is.factor(values)) values <- as.character(values)
  nm <- names(extra)
  id_mode <- by %in% c("partyfacts", "parlgov", "manifesto") ||
    (identical(by, "auto") && is.numeric(values))
  if (id_mode) {
    v <- id_values(values)
    k <- id_values(nm)
    i <- match(v, k)
    i[is.na(v)] <- NA_integer_
    return(i)
  }
  v <- as.character(values)
  i <- match(v, nm)
  miss <- is.na(i) & !is.na(v)
  if (any(miss)) {
    f <- fold_text(v[miss])
    j <- match(f, fold_text(nm))
    j[!nzchar(f)] <- NA_integer_
    i[miss] <- j
  }
  i[is.na(v)] <- NA_integer_
  i
}

# Stop when a name of `extra` is a party of the table (within `country`)
check_extra_conflict <- function(extra, country, by, fn) {
  if (is.null(extra)) return(invisible())
  idx <- match_parties(names(extra), country = country, by = by, fn = fn,
                       on_ambiguous = "mark")
  amb <- vapply(attr(idx, "ambiguous"), function(r) !is.null(r), NA)
  abort_extra_conflict(names(extra)[!is.na(idx) | amb], fn)
}

abort_extra_conflict <- function(bad, fn) {
  bad <- unique(bad)
  if (length(bad) == 0) return(invisible())
  msg <- paste0(fn, "(): `extra` has colors for parties that are in the party ",
                "table: ", paste(bad, collapse = ", "), ".")
  cli::cli_abort(c("{msg}", i = paste0("`extra` is for parties the table does ",
                                       "not have. Remove these names; the ",
                                       "table's colors are used.")),
                 class = "ggpolsci_error_extra_conflict", call = NULL)
}

# Fill the `NA` colors of `col` (one per value) from `extra`
fill_extra <- function(col, values, extra, by) {
  if (is.null(extra)) return(col)
  i <- extra_index(values, extra, by)
  need <- is.na(col) & !is.na(i)
  col[need] <- unname(extra[i[need]])
  col
}

# The entries of `extra` that a set of values uses: values with no table row
# and an entry in `extra`. `rows` are the matched table rows of the values.
extra_used <- function(values, rows, extra, by) {
  if (is.null(extra)) return(character())
  i <- extra_index(values, extra, by)
  unique(names(extra)[i[is.na(rows) & !is.na(i)]])
}

# ---- role: colors for lines and text ----------------------------------------

check_role <- function(role, fn) {
  ok <- c("fill", "line", "text")
  if (identical(role, ok)) return("fill")
  if (!is.character(role) || length(role) != 1 || is.na(role) || !role %in% ok) {
    msg <- paste0(fn, "(): `role` must be \"fill\", \"line\" or \"text\".")
    cli::cli_abort("{msg}", call = NULL)
  }
  role
}

check_bg <- function(bg, fn) {
  hex <- if (is.character(bg) && length(bg) == 1) as_hex_or_na(bg) else NA_character_
  if (is.na(hex)) {
    msg <- paste0(fn, "(): `bg` must be one color, for example \"white\".")
    cli::cli_abort("{msg}", call = NULL)
  }
  hex
}

# The contrast a role asks for (WCAG 2): 3 to 1 for lines and graphics, 4.5 to
# 1 for text. A fill is left as it is.
role_target <- function(role) {
  switch(role, line = 3, text = 4.5, NULL)
}

# Colors made readable for `role` on `bg`; NA stays NA, fills stay as they are
role_colors <- function(col, role, bg) {
  target <- role_target(role)
  if (is.null(target) || length(col) == 0) return(col)
  out <- col
  todo <- !is.na(col)
  u <- unique(col[todo])
  fixed <- vapply(u, contrast_color, "", bg = bg, target = target)
  out[todo] <- unname(fixed[match(col[todo], u)])
  out
}

# One color moved in OKLCH until its WCAG contrast against `bg` reaches
# `target`: the hue stays, lightness drops in steps of 0.01 (it rises on a dark
# `bg`), and chroma is cut back to the sRGB gamut. A color that already
# passes is returned unchanged. If even black (or white) is not enough, the
# result is that extreme.
contrast_color <- function(col, bg, target) {
  if (contrast_ratio(col, bg) >= target) return(col)
  lch <- farver::convert_colour(t(grDevices::col2rgb(col)), "rgb", "oklch")
  l0 <- lch[1, 1]
  c0 <- lch[1, 2]
  h <- lch[1, 3]
  if (is.na(h) || c0 < 1e-4) {
    c0 <- 0
    h <- 0
  }
  dark_bg <- contrast_ratio("#000000", bg) < contrast_ratio("#FFFFFF", bg)
  step <- if (dark_bg) 0.01 else -0.01
  l <- l0
  repeat {
    l <- min(1, max(0, l + step))
    hex <- oklch_hex(l, max_chroma(l, c0, h), h)
    if (contrast_ratio(hex, bg) >= target || l <= 0 || l >= 1) return(hex)
  }
}

# Linear sRGB of an OKLab color (Ottosson 2020)
oklab_linear <- function(l, a, b) {
  l_ <- (l + 0.3963377774 * a + 0.2158037573 * b)^3
  m_ <- (l - 0.1055613458 * a - 0.0638541728 * b)^3
  s_ <- (l - 0.0894841775 * a - 1.2914855480 * b)^3
  c(4.0767416621 * l_ - 3.3077115913 * m_ + 0.2309699292 * s_,
    -1.2684380046 * l_ + 2.6097574011 * m_ - 0.3413193965 * s_,
    -0.0041960863 * l_ - 0.7034186147 * m_ + 1.7076147010 * s_)
}

in_gamut <- function(l, chroma, h) {
  rad <- h * pi / 180
  rgb <- oklab_linear(l, chroma * cos(rad), chroma * sin(rad))
  all(rgb >= -1e-4 & rgb <= 1 + 1e-4)
}

# The largest chroma at or below `chroma` that stays inside sRGB
max_chroma <- function(l, chroma, h) {
  if (in_gamut(l, chroma, h)) return(chroma)
  lo <- 0
  hi <- chroma
  for (k in 1:25) {
    mid <- (lo + hi) / 2
    if (in_gamut(l, mid, h)) lo <- mid else hi <- mid
  }
  lo
}

oklch_hex <- function(l, chroma, h) {
  rgb <- farver::convert_colour(matrix(c(l, chroma, h), 1), "oklch", "rgb")
  rgb <- matrix(pmin(255, pmax(0, round(rgb))), 1)
  toupper(grDevices::rgb(rgb[1, 1], rgb[1, 2], rgb[1, 3], maxColorValue = 255))
}
