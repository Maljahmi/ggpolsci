# Color math: distance, contrast, color-blind simulation, tints, the problem
# finder and the exported color-blind preview, check_colorblind().

# Machado, Oliveira & Fernandes (2009), severity 1; rows give output R, G, B
cvd_matrices <- list(
  deutan = matrix(c( 0.367322, 0.860646, -0.227968,
                     0.280085, 0.672501,  0.047413,
                    -0.011820, 0.042940,  0.968881), 3, byrow = TRUE),
  protan = matrix(c( 0.152286,  1.052583, -0.204868,
                     0.114503,  0.786281,  0.099216,
                    -0.003882, -0.048116,  1.051998), 3, byrow = TRUE),
  tritan = matrix(c( 1.255528, -0.076749, -0.178779,
                    -0.078411,  0.930809,  0.147602,
                     0.004733,  0.691367,  0.303900), 3, byrow = TRUE))

#' Is each element a #RRGGBB or #RRGGBBAA string?
#' @noRd
is_hex <- function(x) {
  is.character(x) & !is.na(x) & grepl("^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$", x)
}

# sRGB (0-1) to linear RGB and back
srgb_to_linear <- function(x) {
  ifelse(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055)^2.4)
}
linear_to_srgb <- function(x) {
  ifelse(x <= 0.0031308, x * 12.92, 1.055 * x^(1 / 2.4) - 0.055)
}

# Any R color to a 4 x n integer matrix (r, g, b, alpha); NA columns are NA
rgba_matrix <- function(col) {
  col <- as.character(col)
  out <- matrix(NA_real_, 4, length(col))
  ok <- !is.na(col)
  if (any(ok)) out[, ok] <- grDevices::col2rgb(col[ok], alpha = TRUE)
  out
}

# 0-255 channels (and optional alpha) to uppercase hex; alpha is kept only
# when it is not fully opaque
rgba_to_hex <- function(r, g, b, alpha = rep(255, length(r))) {
  if (length(r) == 0) return(character())
  hex2 <- function(v) sprintf("%02X", as.integer(v))
  out <- paste0("#", hex2(r), hex2(g), hex2(b))
  has_alpha <- !is.na(alpha) & alpha < 255
  out[has_alpha] <- paste0(out[has_alpha], hex2(alpha[has_alpha]))
  out[is.na(r) | is.na(g) | is.na(b)] <- NA_character_
  out
}

# Round half up: 127.5 becomes 128. Floating point error can leave a value a
# hair under a tie, and that rounds down.
round_half_up <- function(x) floor(x + 0.5)

#' Simulate color-blind vision (Machado, Oliveira & Fernandes 2009)
#'
#' `"grayscale"` gives the gray of the same CIELAB lightness, as a black and
#' white print shows the color.
#' @noRd
simulate_cvd <- function(col, type = c("deutan", "protan", "tritan", "grayscale")) {
  if (is.character(type) && length(type) == 1L) type <- sub("^greyscale$", "grayscale", type)
  type <- match.arg(type)
  if (type == "grayscale") return(simulate_gray(col))
  m <- rgba_matrix(col)
  lin <- srgb_to_linear(m[1:3, , drop = FALSE] / 255)
  sim <- cvd_matrices[[type]] %*% lin
  sim <- pmin(pmax(sim, 0), 1)
  rgb <- round_half_up(linear_to_srgb(sim) * 255)
  rgba_to_hex(rgb[1, ], rgb[2, ], rgb[3, ], m[4, ])
}

# Colors to Lab (D65), one row per color
colors_to_lab <- function(col) {
  m <- t(rgba_matrix(col)[1:3, , drop = FALSE])
  farver::convert_colour(m, from = "rgb", to = "lab")
}

# Colors to the gray of the same CIELAB lightness L*; alpha is kept
simulate_gray <- function(col) {
  m <- rgba_matrix(col)
  if (length(col) == 0) return(character())
  l <- colors_to_lab(col)[, 1]
  rgb <- farver::convert_colour(cbind(l, 0, 0), from = "lab", to = "rgb")
  rgb <- round_half_up(pmin(pmax(rgb, 0), 255))
  rgba_to_hex(rgb[, 1], rgb[, 2], rgb[, 3], m[4, ])
}

#' CIEDE2000 distance, elementwise with recycling
#'
#' Both colors are simulated first when `vision` is a color blindness. For
#' `"grayscale"` the distance is the difference in CIELAB lightness L*, the
#' only way two grays differ.
#' @noRd
color_distance <- function(a, b, vision = c("normal", "deutan", "protan", "tritan",
                                            "grayscale")) {
  if (is.character(vision) && length(vision) == 1L) vision <- sub("^greyscale$", "grayscale", vision)
  vision <- match.arg(vision)
  n <- if (length(a) == 0 || length(b) == 0) 0L else max(length(a), length(b))
  a <- rep_len(as.character(a), n)
  b <- rep_len(as.character(b), n)
  if (vision == "grayscale") {
    return(unname(abs(colors_to_lab(a)[, 1] - colors_to_lab(b)[, 1])))
  }
  if (vision != "normal") {
    a <- simulate_cvd(a, vision)
    b <- simulate_cvd(b, vision)
  }
  lab_a <- colors_to_lab(a)
  lab_b <- colors_to_lab(b)
  vapply(seq_len(n), function(i) {
    if (anyNA(lab_a[i, ]) || anyNA(lab_b[i, ])) return(NA_real_)
    as.numeric(farver::compare_colour(lab_a[i, , drop = FALSE], lab_b[i, , drop = FALSE],
                                      from_space = "lab", method = "cie2000"))
  }, numeric(1))
}

# WCAG 2 relative luminance
relative_luminance <- function(col) {
  lin <- srgb_to_linear(rgba_matrix(col)[1:3, , drop = FALSE] / 255)
  as.numeric(c(0.2126, 0.7152, 0.0722) %*% lin)
}

#' WCAG 2 contrast ratio, elementwise with recycling
#' @noRd
contrast_ratio <- function(a, b = "#FFFFFF") {
  n <- if (length(a) == 0 || length(b) == 0) 0L else max(length(a), length(b))
  la <- relative_luminance(rep_len(as.character(a), n))
  lb <- relative_luminance(rep_len(as.character(b), n))
  (pmax(la, lb) + 0.05) / (pmin(la, lb) + 0.05)
}

#' Mix colors with white in sRGB; both arguments are recycled
#' @noRd
tint_color <- function(col, tint) {
  if (!is.numeric(tint) || anyNA(tint) || any(tint < 0 | tint > 1)) {
    cli::cli_abort(c("tint_color(): `tint` must be numbers between 0 and 1.",
                     "i" = "Use 0 for the color itself and 1 for white."),
                   call = NULL)
  }
  n <- if (length(col) == 0 || length(tint) == 0) 0L else max(length(col), length(tint))
  m <- rgba_matrix(rep_len(as.character(col), n))
  tint <- rep_len(tint, n)
  mixed <- round_half_up(m[1:3, , drop = FALSE] +
                           (255 - m[1:3, , drop = FALSE]) * rep(tint, each = 3))
  rgba_to_hex(mixed[1, ], mixed[2, ], mixed[3, ], m[4, ])
}

# A numeric option that must be one positive finite number, at most `max`
option_number <- function(name, default, max = Inf, why = NULL) {
  value <- getOption(name, default)
  if (!positive_number(value)) {
    msg <- paste0("`options(", name, ")` must be one positive, finite number, ",
                  "not ", paste(format(utils::head(value, 3)), collapse = ", "),
                  ". Use options(", name, " = ", format(default), ") for the ",
                  "default.")
    cli::cli_abort("{msg}", call = NULL)
  }
  if (value > max) {
    msg <- paste0("`options(", name, ")` must be at most ", format(max), why,
                  ", not ", format(value), ". Use options(", name, " = ",
                  format(default), ") for the default.")
    cli::cli_abort("{msg}", call = NULL)
  }
  value
}

# The contrast threshold: no color has a contrast above 21 (black on white)
option_min_contrast <- function() {
  option_number("ggpolsci.min_contrast", 1.5, max = 21,
                why = " (the contrast of black on white)")
}

#' Find look-alike and pale colors in a named color vector
#'
#' Returns one "similar" row per pair whose smallest distance over the color
#' visions in `vision` (by default normal, deutan and protan) is below
#' `min_distance`, then, when `vision` has `"grayscale"`, one "similar" row
#' with vision "grayscale" per pair whose lightness differs by less than
#' `min_lightness`, then one "pale" row per color whose contrast against white
#' is below `min_contrast`. A pair that is also below `min_distance` in normal
#' vision is labeled "normal", with that distance; otherwise the label is the
#' vision with the smallest distance.
#' @noRd
color_problems <- function(colors,
                           min_distance = option_number("ggpolsci.min_distance", 10),
                           min_contrast = option_min_contrast(),
                           vision = c("normal", "deutan", "protan"),
                           min_lightness = option_number("ggpolsci.min_lightness", 10)) {
  # read the options now, so a bad value is an error even when unused
  force(min_distance)
  force(min_contrast)
  force(min_lightness)
  all_visions <- c("normal", "deutan", "protan", "tritan", "grayscale")
  if (is.character(vision)) vision <- sub("^greyscale$", "grayscale", vision)
  if (!is.character(vision) || length(vision) == 0 || anyNA(vision) ||
      !all(vision %in% all_visions)) {
    cli::cli_abort(paste0("color_problems(): `vision` must be one or more of ",
                          paste0("\"", all_visions, "\"", collapse = ", "), "."),
                   call = NULL)
  }
  labels <- names(colors)
  if (is.null(labels)) labels <- as.character(seq_along(colors))
  colors <- as.character(colors)
  # NA colors cannot be compared; skip them
  known <- !is.na(colors)
  labels <- labels[known]
  colors <- colors[known]
  visions <- intersect(all_visions[1:4], vision)

  empty <- data.frame(type = character(), a = character(), b = character(),
                      vision = character(), value = numeric(),
                      stringsAsFactors = FALSE)
  similar <- empty
  gray <- empty
  if (length(colors) >= 2) {
    idx <- utils::combn(length(colors), 2)
    if (length(visions) > 0) {
      d <- vapply(visions, function(v) {
        color_distance(colors[idx[1, ]], colors[idx[2, ]], v)
      }, numeric(ncol(idx)))
      d <- matrix(d, ncol = length(visions))
      best <- apply(d, 1, which.min)
      # a pair that is close in normal vision is named for normal vision
      if (visions[1] == "normal") best[d[, 1] < min_distance] <- 1L
      value <- d[cbind(seq_len(nrow(d)), best)]
      keep <- which(value < min_distance)
      if (length(keep) > 0) {
        similar <- data.frame(type = "similar",
                              a = labels[idx[1, keep]],
                              b = labels[idx[2, keep]],
                              vision = visions[best[keep]],
                              value = value[keep],
                              stringsAsFactors = FALSE)
        similar <- similar[order(similar$value, method = "radix"), , drop = FALSE]
      }
    }
    if ("grayscale" %in% vision) {
      dl <- color_distance(colors[idx[1, ]], colors[idx[2, ]], "grayscale")
      keep <- which(dl < min_lightness)
      if (length(keep) > 0) {
        gray <- data.frame(type = "similar",
                           a = labels[idx[1, keep]],
                           b = labels[idx[2, keep]],
                           vision = "grayscale",
                           value = dl[keep],
                           stringsAsFactors = FALSE)
        gray <- gray[order(gray$value, method = "radix"), , drop = FALSE]
      }
    }
  }
  similar <- rbind(similar, gray)

  pale <- empty
  if (length(colors) >= 1) {
    contrast <- contrast_ratio(colors)
    low <- which(contrast < min_contrast)
    if (length(low) > 0) {
      pale <- data.frame(type = "pale",
                         a = labels[low],
                         b = NA_character_,
                         vision = NA_character_,
                         value = contrast[low],
                         stringsAsFactors = FALSE)
      pale <- pale[order(pale$value, method = "radix"), , drop = FALSE]
    }
  }

  out <- rbind(similar, pale)
  rownames(out) <- NULL
  out
}

#' Preview a plot as color-blind readers may see it
#'
#' Draws five copies of a plot on the current graphics device: as is, as seen
#' with deuteranopia, protanopia and tritanopia, and in grayscale, as a black
#' and white print shows it. Use it to see whether the party colors can still
#' be told apart.
#'
#' The grayscale panel turns each color into the gray of the same lightness
#' (CIELAB L*). Two colors with about the same lightness become the same gray,
#' even when they look very different in color: Labour red and Conservative
#' blue are an example. The party scales do not check grayscale, because
#' most sets of party colors would fail. [save_figure()] checks it for
#' journals that ask for figures that read in grayscale; see its section on
#' the grayscale check.
#'
#' The readability message of the party scales comes once per session for
#' each distinct problem (a message hidden with `suppressMessages()` or the
#' knitr chunk option `message = FALSE` also counts as shown; set
#' `options(rlib_message_verbosity = "verbose")` to see it again). To turn it
#' off for every scale, use `options(ggpolsci.check = FALSE)`; this also turns
#' off the grayscale check of [save_figure()].
#'
#' The plot is built once, and each panel recolors the line, fill and text
#' colors of the built plot, including the colors of the theme and of images
#' made of colors (such as [ggplot2::geom_raster()]). Messages given while
#' the plot is built, such as the readability message of the party scales,
#' appear once. A patchwork figure is previewed whole.
#'
#' @section What the preview shows and leaves out:
#' * The preview models one way of seeing, at full severity. It is not a test
#'   with color-blind readers, so it can miss problems, and it can show
#'   differences that milder color blindness does not.
#' * The simulation follows Machado et al. (2009) at full severity, that is,
#'   complete dichromacy. That is the cautious choice: most color-blind
#'   readers see more difference than the preview shows.
#' * Tritanopia is shown but is not used in the warnings of the party scales.
#' * The grayscale panel uses lightness only (CIELAB L*). A printer or a
#'   grayscale conversion in other software can give different grays, so a
#'   pair close to the cutoff of [save_figure()] may pass in one and fail in
#'   another.
#' * The panels show colors only, so shapes, labels and line types still help
#'   readers more than the preview suggests.
#' * Images made of colors, such as the tiles of [ggplot2::geom_raster()] and
#'   the bar of a continuous color legend, are recolored. An imported picture
#'   (an integer image, for example from [ggplot2::annotation_raster()] with
#'   a `nativeRaster`) is not changed, and the function says so in a message.
#'   Gradient and pattern fills are left as they are.
#'
#' @param plot A ggplot or a patchwork figure. The default is the last plot
#'   drawn. A patchwork figure needs the patchwork package.
#' @return The five panels as a grid graphics tree, invisibly. The panels are
#'   its children, named `as_is`, `deutan`, `protan`, `tritan` and
#'   `grayscale`. They are laid out in two rows of three.
#' @seealso [scale_fill_party()], whose `check` argument warns about colors
#'   that are hard to tell apart.
#' @references Machado, G. M., Oliveira, M. M. and Fernandes, L. A. F. (2009).
#'   A physiologically-based model for simulation of color vision deficiency.
#'   *IEEE Transactions on Visualization and Computer Graphics* 15(6),
#'   1291-1298.
#' @examples
#' library(ggplot2)
#' uk <- data.frame(party = c("Lab", "Con", "LD", "GP", "SNP"),
#'                  share = c(33.7, 23.7, 12.2, 6.4, 2.5))
#' p <- ggplot(uk, aes(party, share, fill = party)) +
#'   geom_col() +
#'   scale_fill_party(country = "GBR", check = FALSE)
#' check_colorblind(p)
#' @export
check_colorblind <- function(plot = ggplot2::last_plot()) {
  if (!ggplot2::is_ggplot(plot)) {
    msg <- paste0("check_colorblind(): `plot` must be a ggplot. ",
                  "Draw a plot first, or pass one.")
    inform_wide(msg, abort = TRUE)
  }
  # one build, so scale messages come once
  base <- if (inherits(plot, "patchwork")) {
    rlang::check_installed("patchwork", reason = "to preview a patchwork figure.")
    patchwork::patchworkGrob(plot)
  } else {
    ggplot2::ggplotGrob(plot)
  }
  seen <- new.env(parent = emptyenv())
  panels <- list(as_is = list("As is", NULL),
                 deutan = list("Deuteranopia", "deutan"),
                 protan = list("Protanopia", "protan"),
                 tritan = list("Tritanopia", "tritan"),
                 grayscale = list("Grayscale", "grayscale"))
  # two rows of three; the last cell stays empty
  cells <- lapply(seq_along(panels), function(i) {
    p <- panels[[i]]
    g <- simulate_grob(base, p[[2]], seen)
    preview_panel(g, p[[1]], names(panels)[i],
                  row = (i - 1L) %/% 3L + 1L, col = (i - 1L) %% 3L + 1L)
  })
  if (isTRUE(seen$image)) {
    msg <- paste0("check_colorblind(): an image in this plot (such as an ",
                  "imported picture) was not changed in the preview.")
    inform_wide(msg, class = "ggpolsci_image")
  }
  out <- grid::gTree(children = do.call(grid::gList, cells),
                     vp = grid::viewport(layout = grid::grid.layout(2, 3)),
                     name = "colorblind_preview")
  grid::grid.newpage()
  grid::grid.draw(out)
  invisible(out)
}

#' @rdname check_colorblind
#' @export
check_colourblind <- check_colorblind

# A message or an error on one line, so fixed phrases are not split
inform_wide <- function(msg, class = NULL, abort = FALSE) {
  old <- options(cli.width = max(80L, nchar(msg, type = "width") + 10L))
  on.exit(options(old))
  if (abort) {
    cli::cli_abort("{msg}", call = NULL)
  }
  cli::cli_inform("{msg}", class = class)
}

# One panel: a title above the plot, placed in cell (row, col) of the layout
preview_panel <- function(g, title, name, row, col) {
  bar <- grid::unit(1.6, "lines")
  g$vp <- grid::viewport(y = 0, height = grid::unit(1, "npc") - bar,
                         just = "bottom")
  head <- grid::textGrob(title, y = grid::unit(1, "npc") - 0.5 * bar,
                         gp = grid::gpar(fontface = "bold", fontsize = 11),
                         name = "title")
  grid::gTree(children = grid::gList(head, g), name = name,
              vp = grid::viewport(layout.pos.row = row, layout.pos.col = col))
}

# Recolor colors: through simulate_cvd(), or, when `type` is NULL, only into
# uppercase #RRGGBB (ggplot2 writes opaque colors with an FF alpha). Numbers
# are palette numbers (0 is transparent), as grid reads them.
recolor <- function(col, type) {
  col <- as.character(col)
  # grid draws palette number 0 as transparent, but col2rgb() rejects it
  col[!is.na(col) & col == "0"] <- "transparent"
  if (!is.null(type)) return(simulate_cvd(col, type))
  m <- rgba_matrix(col)
  rgba_to_hex(m[1, ], m[2, ], m[3, ], m[4, ])
}

# Apply recolor() to the colors in `gp$col` and `gp$fill` of a grob and of
# every grob inside it, and to images made of color names. Other fills
# (gradients, patterns) stay as they are. Any other image is left alone and
# noted in `seen$image`.
simulate_grob <- function(g, type, seen = new.env(parent = emptyenv())) {
  if (inherits(g, "gList")) {
    out <- lapply(g, simulate_grob, type = type, seen = seen)
    return(structure(out, class = "gList"))
  }
  if (!inherits(g, "grob")) return(g)
  gp <- g$gp
  if (!is.null(gp)) {
    for (nm in c("col", "fill")) {
      if (is.character(gp[[nm]]) || is.numeric(gp[[nm]])) {
        gp[[nm]] <- recolor(gp[[nm]], type)
      }
    }
    g$gp <- gp
  }
  if (inherits(g, "rastergrob")) {
    r <- g$raster
    if (is.character(r)) {
      v <- as.vector(r)
      u <- unique(v)
      r[] <- recolor(u, type)[match(v, u)]
      g$raster <- r
    } else {
      seen$image <- TRUE
    }
  }
  if (inherits(g, "gTree")) {
    for (i in seq_along(g$children)) {
      g$children[[i]] <- simulate_grob(g$children[[i]], type, seen)
    }
  }
  if (inherits(g, "gtable")) {
    for (i in seq_along(g$grobs)) {
      g$grobs[[i]] <- simulate_grob(g$grobs[[i]], type, seen)
    }
  }
  g
}
