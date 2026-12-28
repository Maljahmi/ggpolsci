#' Plot the result of party_history()
#'
#' Draws a [party_history()] result as party lifelines: one line for each party
#' across the elections, in the party's color, with a point at each election
#' and the party's name at the end of its line. The paper, the ink and the
#' text follow the theme. Set the look with the `theme` argument.
#'
#' @section Lines and gaps:
#' A line breaks where the party has no figure ("no figure in ParlGov", not
#' "did not stand") and where the country had no election for more than
#' `max_gap` years (see [party_history()]); the caption says so when a line
#' breaks. A party with one figure only is drawn as a point.
#'
#' @section Colors and shapes:
#' The colors come from [party_table], matched by Party Facts ID. A bloc, and a
#' party with no ID, take the color of its name for the country (a bloc, the
#' color of its first member), and are gray when that finds no party; there is
#' no not-found message. A color that is pale on the paper is darkened until
#' it is readable as a line, and as a label. Each party has its own point
#' shape, for readers who cannot tell the colors apart. There are 6 shapes, so
#' with more than 6 parties the shapes are used again (one warning).
#'
#' @section End labels:
#' Each party is named at its last figure, just right of the point, in its
#' color. Labels that would overlap are moved up or down, keeping their order,
#' and the axis is made longer to the right so that they fit. A label is also
#' kept clear of the other lines that run under its text: it is moved to the
#' nearest free height, and when there is none, it is put just above its last
#' point. The width of a label assumes a panel about 480 pt wide, so on a much
#' narrower figure the labels can overlap. If they still
#' cannot fit (more than 10 parties, or too many at the same height), the
#' chart has a legend and no labels, so that a line never loses its name.
#' With `labels = FALSE` there is a legend too.
#'
#' @param object A result of [party_history()].
#' @param labels Whether to name the lines at their ends (default `TRUE`).
#' @param points Whether to draw a point at each election (default `TRUE`).
#' @param country The country used to find the colors of parties that have no
#'   Party Facts ID. `NULL` (the default) uses the one that [party_history()]
#'   kept in the result.
#' @param theme A complete ggplot2 theme, `theme_polsci()` by default.
#' @param ... Not used.
#' @return A ggplot object.
#' @family party history
#' @seealso [party_history()]
#' @examples
#' h <- party_history(country = "GBR", from = 1945)
#' ggplot2::autoplot(h)
#'
#' # The CDU and the CSU as one line; the line breaks across 1933 to 1949
#' de <- party_history(country = "DEU", from = 1919, top = 5,
#'                     blocs = list("CDU/CSU" = c("CDU", "CSU")))
#' ggplot2::autoplot(de, points = FALSE)
#' @exportS3Method ggplot2::autoplot
autoplot.ggpolsci_history <- function(object, labels = TRUE, points = TRUE, country = NULL,
                                      theme = theme_polsci(), ...) {
  check_autoplot_theme(theme)
  for (a in c("labels", "points")) {
    v <- get(a)
    if (!(is.logical(v) && length(v) == 1L && !is.na(v))) {
      cli::cli_abort(paste0("autoplot(): `", a, "` must be TRUE or FALSE."),
                     class = "ggpolsci_error_autoplot_args", call = NULL)
    }
  }
  if (!is.null(country) && !(is.character(country) && length(country) >= 1L && !anyNA(country))) {
    cli::cli_abort("autoplot(): `country` must be a country code, such as \"GBR\".",
                   class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  pd <- history_plot_data(object, country, theme)
  plot_history(pd, labels, points, theme)
}

history_shapes <- c(16, 17, 15, 18, 4, 3)

# The data of the chart: the rows, the colors of lines and labels, and the
# theme's ink and paper
history_plot_data <- function(object, country, theme) {
  need <- c("election_date", "party", "partyfacts_id", "group", "value", "segment")
  miss <- setdiff(need, names(object))
  if (length(miss) > 0) {
    msg <- paste0("autoplot(): the data lacks the columns of party_history(): ",
                  paste(miss, collapse = ", "), ".")
    cli::cli_abort("{msg}", class = "ggpolsci_error_autoplot_args", call = NULL)
  }
  df <- as.data.frame(object)[, need]
  if (nrow(df) == 0) {
    cli::cli_abort("autoplot(): the data has no rows.", class = "ggpolsci_error_autoplot_args",
                   call = NULL)
  }
  groups <- unique(df$group)
  df$group <- factor(df$group, levels = groups)
  df <- df[order(as.integer(df$group), df$election_date), , drop = FALSE]
  if (is.null(country)) country <- attr(object, "country")
  paper <- paper_or_white(theme$rect$fill)
  if (length(paper) != 1L) paper <- "white"
  ink <- theme$text$colour
  if (is.null(ink) || length(ink) != 1L || is.na(ink)) ink <- "black"
  first <- match(groups, df$group)
  pname <- as.character(df$party[first])
  pid <- vapply(groups, function(g) {
    v <- df$partyfacts_id[df$group == g]
    v <- v[!is.na(v)]
    if (length(v) == 0) NA_integer_ else as.integer(v[1])
  }, 1L)
  blocs <- attr(object, "blocs")
  base <- history_base_colors(pname, pid, blocs, country)
  list(df = df, groups = groups, names = pname, country = attr(object, "country"), ink = ink, paper = paper,
       line = role_colors(base, "line", paper), text = role_colors(base, "text", paper),
       value = if (identical(attr(object, "value"), "seat_share")) "Seat share (%)" else
         "Vote share (%)",
       source = attr(object, "source"), added = attr(object, "added_years"),
       added_source = attr(object, "added_source"),
       max_gap = attr(object, "max_gap"))
}

# One color for each party: by Party Facts ID, then by name for the country
# (a bloc by its first member), then gray; no messages
history_base_colors <- function(pname, pid, blocs, country) {
  n <- length(pname)
  idx <- rep(NA_integer_, n)
  has_id <- !is.na(pid)
  if (any(has_id)) {
    idx[has_id] <- match_parties(pid[has_id], by = "partyfacts", fn = "autoplot",
                                 on_ambiguous = "mark")
  }
  by_name <- function(x) {
    tryCatch(as.integer(match_parties(x, country = country, by = "name", fn = "autoplot",
                                      on_ambiguous = "mark")),
             error = function(e) rep(NA_integer_, length(x)))
  }
  todo <- which(is.na(idx))
  if (length(todo) > 0) {
    nm <- pname[todo]
    idx[todo] <- by_name(nm)
    # a bloc takes the color of its first member
    left <- todo[is.na(idx[todo])]
    if (length(left) > 0 && length(blocs) > 0) {
      first_member <- vapply(pname[left], function(b) {
        if (b %in% names(blocs)) blocs[[b]][1] else NA_character_
      }, "")
      ok <- !is.na(first_member)
      if (any(ok)) idx[left[ok]] <- by_name(first_member[ok])
    }
  }
  colors_from_rows(idx, 0)
}

# The labels of the line ends, moved apart on y. Labels that are far apart on
# x cannot collide, so only the pairs that overlap on x are pushed. Returns the
# new y and whether the result fits (every pair apart, all inside [lo, hi]).
history_dodge <- function(y, x, width, gap, lo, hi, obstacles = NULL) {
  n <- length(y)
  y0 <- y
  y <- pmin(pmax(y, lo), hi)
  ord <- order(y, seq_len(n))
  near <- function(i, j) abs(x[i] - x[j]) < max(width[i], width[j])
  if (n > 1) {
    for (it in seq_len(1000)) {
      moved <- FALSE
      for (a in seq_len(n - 1)) for (b in (a + 1):n) {
        i <- ord[a]
        j <- ord[b]
        if (near(i, j) && y[j] - y[i] < gap - 1e-9) {
          d <- (gap - (y[j] - y[i])) / 2
          y[i] <- y[i] - d
          y[j] <- y[j] + d
          moved <- TRUE
        }
      }
      y <- pmin(pmax(y, lo), hi)
      if (!moved) break
    }
  }
  # the lines under a label: `obstacles[[i]]` are the heights of the other
  # lines inside the x-span of label i. A label that sits on one moves to the
  # nearest free height; if there is none, it goes just above its last point.
  vjust <- rep(0.5, n)
  if (!is.null(obstacles)) {
    clear <- gap * 0.75  # half a label, with room for a figure that is shorter than usual
    clash <- function(i, v) any(abs(obstacles[[i]] - v) < clear - 1e-9)
    for (i in seq_len(n)) {
      if (length(obstacles[[i]]) == 0 || !clash(i, y[i])) next
      cand <- c(obstacles[[i]] + clear * 1.05, obstacles[[i]] - clear * 1.05)
      cand <- cand[cand >= lo & cand <= hi]
      ok <- vapply(cand, function(v) {
        !clash(i, v) && !any(vapply(setdiff(seq_len(n), i), function(j) {
          near(i, j) && abs(y[j] - v) < gap * 0.97
        }, TRUE))
      }, TRUE)
      if (any(ok)) {
        cand <- cand[ok]
        y[i] <- cand[which.min(abs(cand - y0[i]))]
      } else {
        vjust[i] <- 0
        y[i] <- min(y0[i] + 0.1 * gap, hi)
      }
    }
  }
  fits <- TRUE
  if (n > 1) {
    for (a in seq_len(n - 1)) for (b in (a + 1):n) {
      i <- ord[a]
      j <- ord[b]
      if (near(i, j) && abs(y[j] - y[i]) < gap * 0.97 &&
          all(vjust[c(i, j)] == 0.5)) fits <- FALSE
    }
  }
  list(y = y, fits = fits, vjust = vjust)
}

# The heights of the other lines inside the x-span of each label: for the label
# of group g (x from `from[g]` to `from[g] + width[g]`), the value of every
# other line at 25 places of the span, joined within each stretch of a line
history_obstacles <- function(shown, groups, from, width) {
  grid_n <- 25L
  lapply(seq_along(groups), function(k) {
    xs <- seq(from[k], from[k] + width[k], length.out = grid_n)
    others <- shown[shown$group != groups[k], , drop = FALSE]
    key <- paste(others$group, others$segment, sep = "
")
    out <- numeric()
    for (s in split(seq_len(nrow(others)), key)) {
      sx <- as.numeric(others$election_date[s])
      sy <- others$value[s]
      if (length(s) == 1L) {
        if (sx >= min(xs) && sx <= max(xs)) out <- c(out, sy)
      } else {
        v <- stats::approx(sx, sy, xout = xs, rule = 1, ties = mean)$y
        out <- c(out, v[!is.na(v)])
      }
    }
    out
  })
}

history_caption <- function(pd, gaps) {
  parlgov <- identical(pd$source, "ParlGov")
  added <- if (length(pd$added) > 0) sort(unique(pd$added)) else NULL
  official <- identical(pd$added_source, "official")
  from <- if (official) "official results" else "other data"
  # the seat counts of Malta and Cyprus (2026) are from press reports
  if (official && !is.null(added) && isTRUE(pd$country %in% c("MLT", "CYP"))) {
    from <- "official and press sources"
  }
  txt <- if (!parlgov) {
    if (official && !is.null(added)) paste0("Source: ", from, ".") else character()
  } else if (is.null(added)) {
    "Source: ParlGov."
  } else {
    yrs <- if (length(added) == 1L) as.character(added) else if (official) {
      paste0(min(added), "-", max(added))
    } else {
      paste0(paste(utils::head(added, -1), collapse = ", "), " and ", utils::tail(added, 1))
    }
    paste0("Source: ParlGov; ", yrs, " from ", from, ".")
  }
  if (gaps) {
    mg <- if (is.null(pd$max_gap)) 7 else pd$max_gap
    what <- if (!parlgov) "the data" else if (is.null(added)) "ParlGov" else if (official) "ParlGov or the official results" else "ParlGov or the added data"
    txt <- c(txt, paste0("Gaps: no figure in ", what, ", or no election for more than ",
                         format(mg), if (identical(mg, 1)) " year." else " years."))
  }
  if (length(txt) == 0) NULL else paste(txt, collapse = " ")
}

plot_history <- function(pd, labels, points, theme) {
  df <- pd$df
  groups <- pd$groups
  n <- length(groups)
  shown <- df[!is.na(df$value), , drop = FALSE]
  gaps <- anyNA(df$value) || any(df$segment > 1L)
  # shapes: six, used again beyond that
  if (points && n > length(history_shapes)) {
    cli::cli_warn(c(paste0("autoplot(): ", n, " parties, but only ", length(history_shapes),
                           " point shapes, so the shapes are used again."),
                    i = "The colors and the names tell the lines apart."),
                  class = "ggpolsci_warning_history_shapes")
  }
  shapes <- stats::setNames(rep_len(history_shapes, n), groups)
  # the points: all of them, or only those that a line cannot draw (a stretch
  # of one point)
  seg_key <- paste(shown$group, shown$segment)
  alone <- stats::ave(seq_len(nrow(shown)), seg_key, FUN = length) == 1L
  pts <- if (points) shown else shown[alone, , drop = FALSE]

  # the end labels
  last <- do.call(rbind, lapply(groups, function(g) {
    s <- shown[shown$group == g, , drop = FALSE]
    s[which.max(as.numeric(s$election_date)), , drop = FALSE]
  }))
  ymax <- max(shown$value) * 1.06
  x0 <- min(as.numeric(df$election_date))
  x1 <- max(as.numeric(df$election_date))
  span <- max(x1 - x0, 1)
  size_pt <- 8.1
  panel_pt <- 480
  label_pt <- nchar(pd$names) * size_pt * 0.55
  use_labels <- labels && n <= 10
  ext <- 0
  if (use_labels) {
    f <- min(0.4, max(label_pt) / panel_pt + 0.02)
    total <- span / (1 - f)
    ext <- total - span
    width <- label_pt / panel_pt * total
    gap <- 0.035 * ymax
    lx <- as.numeric(last$election_date) + 0.01 * total
    obst <- history_obstacles(shown, as.character(last$group), lx, width)
    dd <- history_dodge(last$value, lx, width, gap, 0.02 * ymax, 0.98 * ymax,
                        obstacles = obst)
    use_labels <- dd$fits
  }
  p <- ggplot2::ggplot() +
    ggplot2::geom_line(
      ggplot2::aes(x = .data$election_date, y = .data$value, colour = .data$group,
                   group = interaction(.data$group, .data$segment)),
      data = shown, linewidth = 0.7, na.rm = TRUE)
  if (nrow(pts) > 0) {
    p <- p + ggplot2::geom_point(
      ggplot2::aes(x = .data$election_date, y = .data$value, colour = .data$group,
                   shape = .data$group),
      data = pts, size = 1.8, na.rm = TRUE)
  }
  lab_of <- function(b) pd$names[match(b, groups)]
  guide <- if (use_labels) "none" else ggplot2::guide_legend(title = NULL)
  p <- p +
    ggplot2::scale_colour_manual(values = stats::setNames(pd$line, groups), breaks = groups,
                                 labels = lab_of, name = NULL, guide = guide) +
    ggplot2::scale_shape_manual(values = shapes, breaks = groups, labels = lab_of, name = NULL,
                                guide = guide)
  if (use_labels) {
    lab <- data.frame(x = last$election_date, y = dd$y, v = dd$vjust,
                      label = pd$names[match(last$group, groups)],
                      col = pd$text[match(last$group, groups)], stringsAsFactors = FALSE)
    lab$x <- lab$x + 0.012 * (span + ext)
    # a label that had to move away from the last point of its line gets a thin
    # leader line from the point to the label, in the color of the line
    away <- abs(dd$y - last$value) > 0.3 * gap
    if (any(away)) {
      seg <- data.frame(x = last$election_date[away], xend = lab$x[away] - 0.004 * (span + ext),
                        y = last$value[away], yend = dd$y[away], group = last$group[away],
                        stringsAsFactors = FALSE)
      p <- p + ggplot2::geom_segment(
        ggplot2::aes(x = .data$x, xend = .data$xend, y = .data$y, yend = .data$yend,
                     colour = .data$group),
        data = seg, linewidth = 0.3, inherit.aes = FALSE)
    }
    p <- p + ggplot2::geom_text(
      ggplot2::aes(x = .data$x, y = .data$y, label = .data$label, colour = I(.data$col),
                   vjust = .data$v, size = ggplot2::from_theme(0.9 * fontsize)),
      data = lab, hjust = 0, inherit.aes = FALSE)
  }
  # the names are drawn in the right margin, which is as wide as the longest one
  if (use_labels) {
    size <- 0.9 * ggplot2::calc_element("text", theme)$size
    theme <- theme + ggplot2::theme(
      plot.margin = ggplot2::margin(5.5, max(nchar(pd$names)) * size * 0.62 + 12, 5.5, 5.5))
  }
  p +
    ggplot2::scale_x_date(limits = range(df$election_date), date_labels = "%Y",
                          oob = function(x, ...) x,  # the names are past the last year
                          expand = ggplot2::expansion(mult = c(0.02, 0))) +
    ggplot2::scale_y_continuous(limits = c(0, ymax), expand = c(0, 0)) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(x = NULL, y = pd$value, caption = wrap_caption(history_caption(pd, gaps))) +
    theme
}
