# Coalition brackets: ink arcs outside a half-circle seat chart, one per
# coalition (bloc), over the seats of its member parties.

#' Coalition brackets around a seat chart
#'
#' A ggplot2 layer that draws a bracket outside the half circle of
#' [geom_parliament()] for each coalition: an ink arc over the seats of its
#' member parties, with a tick at each end, and a label with the seat
#' arithmetic, such as "328 of 630, +12 over". Brackets of different
#' coalitions sit on their own radii, stacked outward, so overlapping
#' alternatives can be compared.
#'
#' @section Data:
#' `data` has one row per coalition and member party, as the output of
#' [coalition_options()] has. Map `bloc` to the coalition (`coalition` in
#' that output), `party` to the member party and `seats` to its seats.
#' Optional aesthetics: `need`, the seats the coalition needs (by default
#' more than half of the chamber; map the `need` column of
#' [coalition_options()] for a threshold), and `total`, the chamber's seats
#' (such as `chamber_seats`), which is then checked against `parliament`.
#'
#' To keep the CDU and the CSU as one actor, make the coalitions with
#' `coalition_options(blocs = list("CDU/CSU" = c("CDU", "CSU")))`: each
#' coalition with the bloc then holds both parties, each with its own seats.
#'
#' @section Layout:
#' A layer cannot see the seats of another layer, so `parliament` gives the
#' whole chamber again: the same data as the [geom_parliament()] layer (a
#' data frame where the `party` and `seats` of the mapping, or columns of
#' those names, give each party's seats), or a named vector of seats in
#' seat order. The brackets are laid out on the same half circle, with the
#' same `rows`, so give `rows` here when you give it to [geom_parliament()].
#' Parties are seated in the order of the levels of the party column (or of
#' first appearance, for text): use the same factor, for example from
#' [party_factor()], in both layers. The layer cannot see the other layer, so
#' it cannot check `rows`, `type` or `non_voting`: the brackets fit only a
#' `type = "arc"` chart (the default) with the same `rows`, and a chart drawn
#' with another `type` or other `rows` puts the arcs between the wrong seats. A member party missing from
#' `parliament`, seats that differ from it, or a `total` that differs from
#' its seats is an error of class `ggpolsci_error_layout_mismatch`.
#'
#' Each end of a bracket sits halfway between the last seat of one party and
#' the first seat of the next, so the bracket covers the member parties'
#' dots exactly.
#'
#' @section Parties not seated together:
#' When the members of a coalition do not sit next to each other (parties
#' with no seats do not count), the bracket is split into one arc per run of
#' neighboring members, joined by a dotted arc over the parties between them,
#' and the label goes on the run with the most seats. A dotted stretch
#' therefore skips parties outside the coalition. With
#' `noncontiguous = "error"`, such a coalition is an error of class
#' `ggpolsci_error_bracket_split`. Coalitions from
#' `coalition_options(type = "connected")`, seated in left-right order with
#' [party_factor()], are seated together.
#'
#' @section Labels:
#' `label` is a template with `{seats}` (the coalition's seats), `{total}`
#' (the chamber's seats), `{need}`, `{over}` (seats over the need, below 0
#' when short) and `{bloc}` (the coalition's name). Unless it holds
#' `{over}`, the label goes on with the margin: "+12 over" or "4 short".
#' `FALSE` draws no label. The label sits on the bracket, at the middle of
#' its longest run, on a patch of the paper. Numbers are rounded, so the
#' frames between two states of an animation show whole seats.
#'
#' The brackets take the room outside the seats. To name the parties too, use
#' `geom_parliament(labels = "inside")`.
#'
#' At most `max_brackets` coalitions are drawn (3 by default; 2 is better on
#' a chart 3.5 inches wide): the first ones in the order of the levels of
#' `bloc`, with one message naming how many were left out.
#'
#' What this does not show: whether a coalition can or will form. A bracket
#' adds up seats; it says nothing about policy, about parties that will not
#' work together (such as a cordon sanitaire), or about which coalition is
#' likely.
#'
#' @section Theme:
#' The brackets and labels are in the theme's ink, and the patch under a
#' label in its paper (the `geom` element of [ggplot2::theme()], ggplot2
#' 4.0), so they read the same in grayscale. Give `colour`, `linewidth`,
#' `size` or `family` to the layer to change them.
#'
#' @inheritParams ggplot2::layer
#' @param mapping Set of aesthetic mappings made with [ggplot2::aes()]:
#'   `bloc`, `party` and `seats` are required; `need` and `total` are
#'   optional (see the section Data).
#' @param data A data frame with one row per coalition and member party,
#'   such as the output of [coalition_options()].
#' @param ... Other arguments passed on to the layer, such as `colour` (the
#'   ink of the arcs), `linewidth`, `size` (the label's text size, in mm as
#'   in [ggplot2::geom_text()]) or `family`.
#' @param parliament The whole chamber: a data frame with the party and seats
#'   columns of the mapping, or a named vector of seats in seat order. See
#'   the section Layout.
#' @param rows The number of rows of the seat chart, as given to
#'   [geom_parliament()]: one whole number of 1 or more, or `NULL` (the
#'   default) for the same default.
#' @param label The label of each bracket: a template (see the section
#'   Labels), or `FALSE` for none.
#' @param noncontiguous `"split"` (the default) draws a coalition whose
#'   parties are not seated together as one arc per run, joined by a dotted
#'   arc; `"error"` makes it an error.
#' @param ghost `"none"` (the default), `"ring"` or `"ticks"`: set it to the
#'   `ghost` of the [geom_parliament()] layer, and the brackets start outside
#'   the ghost ring instead of running through it.
#' @param max_brackets The most coalitions to draw: one whole number of 1 or
#'   more (3 by default).
#' @param na.rm If `FALSE` (the default), rows with missing values are
#'   removed with a warning; if `TRUE`, without one.
#' @param inherit.aes If `FALSE` (the default), the layer does not use the
#'   plot's mapping, which is usually that of the seats.
#' @return A list of a ggplot2 layer and a coord, which `+` adds to a plot.
#' @family coalitions
#' @seealso [geom_parliament()], [coalition_options()]
#' @examples
#' # Germany, 2025: the smallest coalitions without the AfD, with the CDU and
#' # the CSU as one bloc, over the Bundestag in left-right order
#' de <- subset(elections_example, country == "DEU" & seats > 0)
#' de$party <- party_factor(de$party, country = "DEU")
#' co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
#'                         blocs = list("CDU/CSU" = c("CDU", "CSU")))
#' ggplot2::ggplot(de, ggplot2::aes(seats = seats, fill = party)) +
#'   geom_parliament(labels = "inside") +
#'   geom_parliament_bracket(ggplot2::aes(bloc = coalition, party = party,
#'                                        seats = seats),
#'                           data = co, parliament = de) +
#'   scale_fill_party(country = "DEU", name = "Party", check = FALSE) +
#'   ggplot2::theme_void()
#' @export
geom_parliament_bracket <- function(mapping = NULL, data = NULL, ...,
                                    parliament, rows = NULL,
                                    label = "{seats} of {total}",
                                    noncontiguous = c("split", "error"),
                                    max_brackets = 3,
                                    ghost = c("none", "ring", "ticks"),
                                    na.rm = FALSE, show.legend = FALSE,
                                    inherit.aes = FALSE) {
  fn <- "geom_parliament_bracket"
  if (missing(parliament) || is.null(parliament)) {
    cli::cli_abort(c(paste0(fn, "(): needs `parliament`, the whole chamber: ",
                            "the data of the geom_parliament() layer, or a ",
                            "named vector of seats."),
                     i = "The brackets are laid out on the same seats."),
                   class = "ggpolsci_error_args", call = NULL)
  }
  rows <- check_rows(rows, fn)
  noncontiguous <- match.arg(noncontiguous)
  ghost <- match.arg(ghost)
  if (!(isFALSE(label) ||
        (is.character(label) && length(label) == 1L && !is.na(label)))) {
    cli::cli_abort(paste0(fn, "(): `label` must be one string or FALSE."),
                   class = "ggpolsci_error_args", call = NULL)
  }
  ok <- is.numeric(max_brackets) && length(max_brackets) == 1L &&
    is.finite(max_brackets) && max_brackets >= 1 &&
    abs(max_brackets - round(max_brackets)) < 1e-8
  if (!ok) {
    cli::cli_abort(paste0(fn, "(): `max_brackets` must be one whole number ",
                          "of 1 or more."), class = "ggpolsci_error_args", call = NULL)
  }
  chamber <- bracket_chamber(parliament, mapping, fn)
  layer <- ggplot2::layer(
    geom = GeomParliamentBracket, stat = StatParliamentBracket, data = data,
    mapping = mapping, position = "identity", show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = rlang::list2(chamber = chamber, rows = rows, label = label,
                          noncontiguous = noncontiguous,
                          max_brackets = round(max_brackets), ghost = ghost,
                          na.rm = na.rm,
                          ...)
  )
  list(layer, ggplot2::coord_cartesian(ratio = 1, default = TRUE))
}

# The seats of each party of the chamber, named, in seat order: from a named
# vector as it is, or from a data frame through the `party` and `seats` of
# the mapping (or its columns `party` and `seats`). Parties of a factor sit
# in the order of its levels, text in the order of first appearance; rows of
# one party are added up and parties with no seats left out.
bracket_chamber <- function(parliament, mapping, fn) {
  if (is.numeric(parliament) && !is.null(names(parliament))) {
    seats <- check_seats(parliament, fn)
    return(seats[seats > 0])
  }
  if (!is.data.frame(parliament)) {
    cli::cli_abort(paste0(fn, "(): `parliament` must be a data frame or a ",
                          "named vector of seats."), class = "ggpolsci_error_args", call = NULL)
  }
  get <- function(aes_name) {
    quo <- if (!is.null(mapping)) mapping[[aes_name]] else NULL
    if (!is.null(quo)) {
      val <- tryCatch(rlang::eval_tidy(quo, data = parliament),
                      error = function(e) NULL)
      if (!is.null(val) && length(val) == nrow(parliament)) return(val)
    }
    if (aes_name %in% names(parliament)) return(parliament[[aes_name]])
    cli::cli_abort(c(paste0(fn, "(): could not find the ", aes_name, " of ",
                            "each party in `parliament`."),
                     i = paste0("Give it the column of the mapping, or a ",
                                "column called `", aes_name, "`.")),
                   class = "ggpolsci_error_layout_mismatch", call = NULL)
  }
  party <- get("party")
  seats <- get("seats")
  keep <- !is.na(party) & !is.na(seats)
  party <- fill_in_data_order(party[keep])
  if (!is.factor(party)) party <- factor(party, levels = unique(party))
  seats <- check_seats(seats[keep], fn)
  out <- tapply(seats, droplevels(party), sum)
  out <- stats::setNames(as.numeric(out), names(out))
  out[out > 0]
}

#' @noRd
StatParliamentBracket <- ggplot2::ggproto("StatParliamentBracket", ggplot2::Stat,
  required_aes = c("bloc", "party", "seats"),
  optional_aes = c("need", "total"),

  compute_panel = function(data, scales, chamber, rows = NULL,
                           label = "{seats} of {total}",
                           noncontiguous = "split", max_brackets = 3,
                           ghost = "none") {
    # the coalitions of the whole layer, so a coalition keeps its tier and
    # its group in every state of an animation
    all_blocs <- bracket_blocs(data$bloc)
    by_frame(data, function(d) {
      bracket_panel(d, chamber, rows, noncontiguous, max_brackets,
                    ghost = ghost, all_blocs = all_blocs)
    })
  }
)

# The brackets of one panel (or one state of an animation): one row per run
# of neighboring member parties, with the angles of its ends (`a0` at the
# left, `a1` at the right), its radius `r`, the coalition's tier (1 is the
# innermost), its seats and the chamber's, and the seats it needs
bracket_blocs <- function(bloc) {
  if (is.factor(bloc)) {
    lev <- levels(bloc)
    lev[lev %in% as.character(bloc[!is.na(bloc)])]
  } else {
    unique(as.character(bloc[!is.na(bloc)]))
  }
}

bracket_panel <- function(data, chamber, rows, noncontiguous, max_brackets,
                          fn = "geom_parliament_bracket", ghost = "none",
                          all_blocs = bracket_blocs(data$bloc)) {
  n_total <- sum(chamber)
  lay <- seat_layout(n_total, rows, fn)
  theta <- atan2(lay$y, lay$x)
  last_seat <- cumsum(chamber)
  first_seat <- last_seat - chamber + 1
  # the boundary between seat k and seat k + 1, halfway between their angles
  edge <- function(k) {
    if (k <= 0) return(pi)
    if (k >= n_total) return(0)
    (theta[k] + theta[k + 1]) / 2
  }
  blocs <- all_blocs
  if (length(blocs) > max_brackets) {
    left <- length(blocs) - max_brackets
    inform_once(paste0(fn, "(): drew the first ", max_brackets, " of ",
                       length(blocs), " coalitions; ", left, " ",
                       if (left == 1) "was" else "were", " left out. Filter ",
                       "the data or raise `max_brackets`."),
                class = "ggpolsci_bracket_max",
                key = c(max_brackets, length(blocs)))
    blocs <- blocs[seq_len(max_brackets)]
  }
  dot <- lay$dot
  outer <- max(sqrt(lay$x^2 + lay$y^2)) + dot
  if (!identical(ghost, "none")) outer <- ghost_outer_radius(outer, dot) + 0.02
  base <- outer + max(0.06, 1.5 * dot)
  spacing <- 0.15
  pieces <- lapply(seq_along(blocs), function(tier) {
    b <- blocs[tier]
    d <- data[as.character(data$bloc) == b, , drop = FALSE]
    if (nrow(d) == 0) return(data.frame())
    party <- as.character(d$party)
    seats <- tapply(d$seats, factor(party, levels = unique(party)), sum)
    seats <- seats[seats > 0]
    members <- names(seats)
    unknown <- setdiff(members, names(chamber))
    if (length(unknown) > 0) {
      cli::cli_abort(c(paste0(fn, "(): ", paste(unknown, collapse = ", "),
                              " of the coalition \"", b, "\" ",
                              if (length(unknown) == 1) "is" else "are",
                              " not in `parliament`."),
                       i = "Give `parliament` the whole chamber, with the same party names."),
                     class = "ggpolsci_error_layout_mismatch", call = NULL)
    }
    differ <- members[abs(seats[members] - chamber[members]) > 1e-8]
    if (length(differ) > 0) {
      cli::cli_abort(c(paste0(fn, "(): the seats of ", differ[1], " in the ",
                              "coalition \"", b, "\" (", seats[[differ[1]]],
                              ") differ from `parliament` (",
                              chamber[[differ[1]]], ")."),
                       i = "Use the same seats in both layers."),
                     class = "ggpolsci_error_layout_mismatch", call = NULL)
    }
    if (!is.null(d$total)) {
      tot <- unique(stats::na.omit(d$total))
      if (length(tot) > 0 && any(abs(tot - n_total) > 1e-8)) {
        cli::cli_abort(c(paste0(fn, "(): the coalition \"", b, "\" is in a ",
                                "chamber of ", tot[1], " seats, but ",
                                "`parliament` has ", n_total, "."),
                         i = "Use the same chamber in both layers."),
                       class = "ggpolsci_error_layout_mismatch", call = NULL)
      }
    }
    pos <- sort(match(members, names(chamber)))
    runs <- split(pos, cumsum(c(1, diff(pos) != 1)))
    if (length(runs) > 1 && identical(noncontiguous, "error")) {
      cli::cli_abort(c(paste0(fn, "(): the parties of the coalition \"", b,
                              "\" are not seated together."),
                       i = paste0("Seat the parties in left-right order with ",
                                  "party_factor(), or use ",
                                  "`noncontiguous = \"split\"`.")),
                     class = "ggpolsci_error_bracket_split", call = NULL)
    }
    a0 <- vapply(runs, function(p) edge(first_seat[min(p)] - 1), 0)
    a1 <- vapply(runs, function(p) edge(last_seat[max(p)]), 0)
    run_seats <- vapply(runs, function(p) sum(chamber[p]), 0)
    need <- if (!is.null(d$need) && any(!is.na(d$need))) {
      d$need[!is.na(d$need)][1]
    } else {
      floor(n_total / 2) + 1
    }
    r <- base + (tier - 1) * spacing
    mid <- (a0 + a1) / 2
    k <- seq_along(runs)
    # the box of each run's arc, and room for its label
    box <- lapply(k, function(i) {
      t <- seq(a1[i], a0[i], length.out = 25)
      c(min(r * cos(t)), max(r * cos(t)), min(r * sin(t)), max(r * sin(t)))
    })
    box <- do.call(rbind, box)
    data.frame(
      x = r * cos(mid), y = r * sin(mid), bloc = b, tier = tier, run = k,
      n_runs = length(runs), a0 = unname(a0), a1 = unname(a1), r = r,
      tick = 0.4 * spacing, run_seats = unname(run_seats),
      longest = k == which.max(run_seats),
      bloc_seats = sum(seats), total = n_total, need = need,
      group = tier * 100 + k,
      xmin = box[, 1] - 0.1, xmax = box[, 2] + 0.1,
      ymin = pmax(box[, 3], 0), ymax = box[, 4] + 0.1,
      stringsAsFactors = FALSE
    )
  })
  pieces <- pieces[vapply(pieces, nrow, 0L) > 0]
  if (length(pieces) == 0) return(data.frame())
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out
}

# The label of a bracket from its numbers, rounded; NULL for none
bracket_text <- function(label, bloc, seats, total, need) {
  if (isFALSE(label)) return(NULL)
  seats <- round(seats)
  total <- round(total)
  need <- round(need)
  over <- seats - need
  txt <- label
  txt <- gsub("{bloc}", bloc, txt, fixed = TRUE)
  txt <- gsub("{seats}", seats, txt, fixed = TRUE)
  txt <- gsub("{total}", total, txt, fixed = TRUE)
  txt <- gsub("{need}", need, txt, fixed = TRUE)
  if (grepl("{over}", label, fixed = TRUE)) {
    return(gsub("{over}", over, txt, fixed = TRUE))
  }
  paste0(txt, ", ", if (over >= 0) paste0("+", over, " over") else paste0(-over, " short"))
}

#' @noRd
GeomParliamentBracket <- ggplot2::ggproto("GeomParliamentBracket", ggplot2::Geom,
  required_aes = c("x", "y"),
  default_aes = ggplot2::aes(colour = ggplot2::from_theme(ink), linewidth = 0.5,
                             alpha = NA,
                             size = ggplot2::from_theme(0.8 * fontsize),
                             family = ggplot2::from_theme(family),
                             paper = ggplot2::from_theme(paper_or_white(paper))),

  draw_panel = function(data, panel_params, coord, label = "{seats} of {total}",
                        chamber = NULL, rows = NULL, noncontiguous = "split",
                        max_brackets = 3) {
    if (!isTRUE(coord$is_linear()) || inherits(coord, "CoordFlip")) {
      cli::cli_abort(paste0("geom_parliament_bracket(): needs a Cartesian ",
                            "coord, such as coord_cartesian() or ",
                            "coord_fixed()."), class = "ggpolsci_error_args", call = NULL)
    }
    if (nrow(data) == 0) return(grid::nullGrob())
    data <- data[order(data$tier, -data$a0), , drop = FALSE]
    ink <- ggplot2::alpha(data$colour, data$alpha)
    lwd <- data$linewidth * ggplot2::.pt
    to_npc <- function(r, a) {
      coord$transform(data.frame(x = r * cos(a), y = r * sin(a)), panel_params)
    }
    n <- 60
    # the arcs, and a tick at each end pointing in toward the seats
    pts <- do.call(rbind, lapply(seq_len(nrow(data)), function(i) {
      to_npc(data$r[i], seq(data$a0[i], data$a1[i], length.out = n))
    }))
    arcs <- grid::polylineGrob(pts$x, pts$y, id.lengths = rep(n, nrow(data)),
                               default.units = "npc",
                               gp = grid::gpar(col = ink, lwd = lwd,
                                               lineend = "butt"))
    ends <- c(data$a0, data$a1)
    outer <- to_npc(rep(data$r, 2), ends)
    inner <- to_npc(rep(data$r - data$tick, 2), ends)
    ticks <- grid::segmentsGrob(outer$x, outer$y, inner$x, inner$y,
                                default.units = "npc",
                                gp = grid::gpar(col = rep(ink, 2), lwd = rep(lwd, 2),
                                                lineend = "butt"))
    arc_tree <- grid::gTree(children = grid::gList(arcs, ticks),
                            cl = "ggpolsci_bracket_arc")
    # dotted arcs over the parties between the runs of one coalition
    gaps <- which(utils::head(data$tier, -1) == utils::tail(data$tier, -1))
    join <- grid::nullGrob()
    if (length(gaps) > 0) {
      jp <- do.call(rbind, lapply(gaps, function(i) {
        to_npc(data$r[i], seq(data$a1[i], data$a0[i + 1], length.out = n))
      }))
      join <- grid::gTree(children = grid::gList(grid::polylineGrob(
        jp$x, jp$y, id.lengths = rep(n, length(gaps)), default.units = "npc",
        gp = grid::gpar(col = ink[gaps], lwd = lwd[gaps], lty = 3,
                        lineend = "butt")
      )), cl = "ggpolsci_bracket_join")
    }
    if (isFALSE(label)) return(grid::grobTree(join, arc_tree))
    lab_rows <- which(data$longest %in% TRUE)
    lab <- data[lab_rows, , drop = FALSE]
    texts <- vapply(seq_len(nrow(lab)), function(i) {
      bracket_text(label, lab$bloc[i], lab$bloc_seats[i], lab$total[i], lab$need[i])
    }, character(1))
    # places the label may take on its run: the middle first, then steps
    # out toward either end
    steps <- c(0.5, 0.4, 0.6, 0.3, 0.7, 0.2, 0.8, 0.1, 0.9)
    spots <- lapply(seq_len(nrow(lab)), function(i) {
      to_npc(lab$r[i], lab$a0[i] + (lab$a1[i] - lab$a0[i]) * steps)
    })
    family <- lab$family
    family[is.na(family)] <- ""
    labels <- grid::gTree(
      labels = texts, spots = spots, col = ink[lab_rows],
      fontsize = lab$size * ggplot2::.pt, family = family,
      paper = paper_or_white(lab$paper), cl = "ggpolsci_bracket_labels"
    )
    grid::grobTree(join, arc_tree, labels)
  },

  draw_key = ggplot2::draw_key_blank
)

# The labels of the brackets, inner coalitions first. Each label sits on its
# own bracket, on a patch of the paper; a label that would overlap one
# placed before it moves along its bracket, away from the middle, to the
# first place where it fits (or stays in the middle when none does). Sizes
# are measured with grid when the chart is drawn, so this works at any size.
#' @exportS3Method grid::makeContent
makeContent.ggpolsci_bracket_labels <- function(x) {
  placed <- list()
  kids <- list()
  pad <- grid::unit(3, "pt")
  inch <- function(u, axis) {
    if (axis == "x") grid::convertX(u, "inches", valueOnly = TRUE)
    else grid::convertY(u, "inches", valueOnly = TRUE)
  }
  width <- inch(grid::unit(1, "npc"), "x")
  height <- inch(grid::unit(1, "npc"), "y")
  for (i in seq_along(x$labels)) {
    gp <- grid::gpar(col = x$col[i], fontsize = x$fontsize[i],
                     fontfamily = x$family[i])
    probe <- grid::textGrob(x$labels[i], gp = gp)
    # a little more room than the patch, so neighbors do not touch
    w <- inch(grid::grobWidth(probe) + 2 * pad, "x")
    h <- inch(grid::grobHeight(probe) + 2 * pad, "y")
    sx <- inch(grid::unit(x$spots[[i]]$x, "npc"), "x")
    sy <- inch(grid::unit(x$spots[[i]]$y, "npc"), "y")
    # places where the whole label is inside the panel; the middle when
    # there is none
    inside <- which(sx - w / 2 >= 0 & sx + w / 2 <= width &
                      sy - h / 2 >= 0 & sy + h / 2 <= height)
    if (length(inside) == 0) inside <- 1L
    pick <- inside[1]
    for (k in inside) {
      clear <- all(vapply(placed, function(b) {
        abs(sx[k] - b[1]) >= (w + b[3]) / 2 || abs(sy[k] - b[2]) >= (h + b[4]) / 2
      }, TRUE))
      if (clear) {
        pick <- k
        break
      }
    }
    placed[[length(placed) + 1]] <- c(sx[pick], sy[pick], w, h)
    at_x <- grid::unit(x$spots[[i]]$x[pick], "npc")
    at_y <- grid::unit(x$spots[[i]]$y[pick], "npc")
    tg <- grid::textGrob(x$labels[i], x = at_x, y = at_y, gp = gp)
    patch <- grid::rectGrob(x = at_x, y = at_y,
                            width = grid::grobWidth(tg) + pad,
                            height = grid::grobHeight(tg) + pad,
                            gp = grid::gpar(col = NA, fill = x$paper[i]))
    kids <- c(kids, list(patch, tg))
  }
  grid::setChildren(x, do.call(grid::gList, kids))
}
