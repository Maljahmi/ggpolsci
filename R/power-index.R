#' Voting power of each party: Banzhaf and Shapley-Shubik indices
#'
#' Treats the chamber as a weighted voting game: each party is a player with
#' its seats as weight, and a coalition wins when it holds at least `quota`
#' seats. The index of a party is how often it is pivotal: how often adding it
#' turns a losing coalition into a winning one. A party with a small seat share
#' can have a large index (a kingmaker), and a party with many seats can have
#' none (a dummy).
#'
#' @section Indices:
#' * `"banzhaf"` (the default; Banzhaf 1965): the share of all coalitions of
#'   the other players that the party turns from losing to winning (a swing).
#'   Every coalition counts equally, whatever its size. `value` is this share
#'   (the absolute Banzhaf index, from 0 to 1) and `normalized` divides each
#'   count of swings by the sum of all counts, so that the column adds up to 1
#'   (the normalized Banzhaf index).
#' * `"shapley"` (Shapley and Shubik 1954): the share of all orders in which
#'   the players could join in which the party is the one that takes the
#'   coalition over the quota. `value` and `normalized` are the same, and add
#'   up to 1.
#'
#' The index is computed exactly, by dynamic programming over seat counts: the
#' number of coalitions with each total of seats is built up one player at a
#' time, so the 2^n coalitions are never listed and the cost grows with the
#' number of parties and the size of the quota, not with 2^n. It is meant for
#' seats; with vote counts the quota is large and the table with it, so divide
#' them first (for example into thousands).
#'
#' @section Blocs and excluded parties:
#' `blocs` joins parties into one player that votes as one, as in
#' [coalition_options()]: `blocs = list("CDU/CSU" = c("CDU", "CSU"))` gives one
#' row for the bloc, with the seats of its members added up. `exclude` names
#' parties that no coalition includes (parties that others rule out as
#' partners, as `exclude = "AfD"` for the German parties that refuse to work
#' with it). They stay in the total, so the default quota is unchanged, but
#' they can never join: this is a restricted game, and the index measures
#' power among the parties left. Excluded parties show an index of 0, as
#' dummies. A party with 0 seats is not a player and gets no row. If the
#' parties left cannot reach the quota together, no party has any power: the
#' values are 0, `normalized` is `NA` and a message says so.
#'
#' @section What this does not do:
#' The index uses seats only. It does not know the left-right line, which
#' parties will talk to each other (except what you give in `exclude`), or that
#' parties have policy goals, so it says who could be pivotal, not who is
#' likely to be in government. It treats every coalition of the parties left
#' as equally possible (Banzhaf) or every order of joining as equally likely
#' (Shapley and Shubik). It is not a prediction.
#'
#' @param data A data frame with one row per party.
#' @param party,seats Bare column names of `data`: the party names and the seats
#'   of each party (whole numbers of 0 or more). Each party can appear once.
#' @param quota The seats a winning coalition needs: a whole number from 1 to
#'   the seats of all parties. The default is `floor(total / 2) + 1`, more than
#'   half of all seats, excluded parties included.
#' @param index `"banzhaf"` (the default) or `"shapley"`.
#' @param blocs A named list of party names: the parties of each bloc, joined
#'   into one player named after the list. A party can be in one bloc only.
#' @param exclude Party names that no coalition can include (a restricted
#'   game). A bloc is excluded as a whole, so give all of its members or none.
#' @return A data frame with one row per player (a party, or a bloc) in the
#'   order of `data`, with columns `party`, `seats`, `value` and `normalized`.
#'   The attributes `index`, `quota` and `total` say which index and quota were
#'   used and the seats of all parties.
#' @references
#' Banzhaf, J. F. (1965). Weighted voting doesn't work: a mathematical
#' analysis. *Rutgers Law Review* 19(2), 317-343.
#'
#' Shapley, L. S. and Shubik, M. (1954). A method for evaluating the
#' distribution of power in a committee system. *American Political Science
#' Review* 48(3), 787-792.
#' @family coalitions
#' @seealso [coalition_options()] for the coalitions themselves,
#'   [median_party()] for the party in the middle of the left-right line.
#' @examples
#' # Germany, 2025 federal election: the CDU and the CSU as one bloc, and the
#' # AfD left out by the other parties
#' de <- subset(elections_example, country == "DEU" & seats > 0)
#' bl <- list("CDU/CSU" = c("CDU", "CSU"))
#' power_index(de, party, seats, blocs = bl, exclude = "AfD")
#'
#' # The same game with Shapley-Shubik power
#' power_index(de, party, seats, blocs = bl, exclude = "AfD", index = "shapley")
#'
#' # Seats and power differ: with weights 4, 3, 2 and 1 and a quota of 6, the
#' # parties with 3 and with 2 seats have the same power (3/12 each)
#' game <- data.frame(p = c("A", "B", "C", "D"), s = c(4, 3, 2, 1))
#' power_index(game, p, s, quota = 6)
#' @export
power_index <- function(data, party, seats, quota = NULL,
                        index = c("banzhaf", "shapley"), blocs = NULL,
                        exclude = NULL) {
  fn <- "power_index"
  in_data <- party_seats_input(data, rlang::enquo(party), rlang::enquo(seats), fn)
  index <- check_power_index(index)
  lab <- check_party_column(in_data$party, in_data$cols[["party"]], fn)
  s <- check_seats_column(in_data$seats, in_data$cols[["seats"]], fn)
  blocs <- check_blocs(blocs, lab, fn)
  exclude <- check_party_names(exclude, lab, "exclude", fn)
  for (b in names(blocs)) {
    with_seats <- blocs[[b]][s[match(blocs[[b]], lab)] > 0]
    hit <- with_seats %in% exclude
    if (any(hit) && !all(hit)) {
      msg <- paste0(fn, "(): `exclude` has some members of the bloc ", b, " but not all.")
      cli::cli_abort(c("{msg}", i = "A bloc acts as one: exclude all of its members or none."),
                     call = NULL)
    }
  }
  total <- sum(s)
  quota <- check_power_quota(quota, total, fn)
  act <- coalition_actors(lab, s, blocs, exclude)

  # players in the order of `data` (a bloc where its first member stands)
  first <- vapply(act$members, function(p) min(match(p, lab)), numeric(1))
  o <- order(first)
  name <- act$name[o]
  w <- act$seats[o]
  excl <- act$excluded[o]
  raw <- numeric(length(name))
  active <- which(!excl)
  if (length(active) > 0) {
    raw[active] <- power_counts(w[active], quota, index)
  }
  m <- length(active)
  value <- raw
  if (index == "banzhaf") value <- raw / 2^max(m - 1, 0)
  norm <- if (sum(raw) > 0) raw / sum(raw) else rep(NA_real_, length(raw))
  if (index == "shapley") value <- raw
  if (sum(raw) == 0) {
    msg <- paste0(fn, "(): no coalition of the parties left reaches the quota (", quota,
                  " of ", total, " seats), so no party has any power.")
    if (length(exclude) > 0) {
      msg <- paste0(msg, " Excluded parties hold ", sum(s[lab %in% exclude]), " seats.")
    }
    inform_once(msg, class = "ggpolsci_no_power")
  }
  out <- data.frame(party = name, seats = w, value = value, normalized = norm,
                    stringsAsFactors = FALSE)
  attr(out, "index") <- index
  attr(out, "quota") <- quota
  attr(out, "total") <- total
  out
}

# Swing counts (Banzhaf) or Shapley-Shubik values for players of weights `w`.
# Dynamic programming over the sum of the other players' weights, capped at
# quota - 1: only coalitions that are still losing matter for a swing.
power_counts <- function(w, quota, index) {
  m <- length(w)
  cap <- quota
  out <- numeric(m)
  if (index == "banzhaf") {
    for (i in seq_len(m)) {
      v <- numeric(cap)
      v[1] <- 1
      for (x in w[-i]) {
        if (x < cap) {
          v[(x + 1):cap] <- v[(x + 1):cap] + v[1:(cap - x)]
        }
      }
      lo <- max(1, quota - w[i] + 1)
      out[i] <- sum(v[lo:cap])
    }
    return(out)
  }
  # Shapley and Shubik: counts by the size of the coalition too
  k <- 0:(m - 1)
  weight <- 1 / (m * choose(m - 1, k))
  for (i in seq_len(m)) {
    cm <- matrix(0, m, cap)
    cm[1, 1] <- 1
    for (x in w[-i]) {
      if (x < cap && m > 1) {
        add <- cm[1:(m - 1), 1:(cap - x), drop = FALSE]
        cm[2:m, (x + 1):cap] <- cm[2:m, (x + 1):cap] + add
      }
    }
    lo <- max(1, quota - w[i] + 1)
    out[i] <- sum(rowSums(cm[, lo:cap, drop = FALSE]) * weight)
  }
  out
}

check_power_index <- function(index) {
  ok <- c("banzhaf", "shapley")
  if (identical(index, ok)) return("banzhaf")
  if (is.character(index) && length(index) == 1L && !is.na(index) && index %in% ok) {
    return(index)
  }
  cli::cli_abort("power_index(): `index` must be \"banzhaf\" or \"shapley\".", call = NULL)
}

check_power_quota <- function(quota, total, fn) {
  if (is.null(quota)) return(floor(total / 2) + 1)
  ok <- is.numeric(quota) && length(quota) == 1L && is.finite(quota) &&
    abs(quota - round(quota)) < 1e-8 && quota >= 1 && quota <= total
  if (!ok) {
    msg <- paste0(fn, "(): `quota` must be a whole number of seats from 1 to ", total,
                  ", the seats of all parties.")
    cli::cli_abort(c("{msg}", i = "The default is more than half of all seats."), call = NULL)
  }
  round(quota)
}

# Reads the `party` and `seats` columns for the functions of this file, with
# the checks that coalition_options() makes
party_seats_input <- function(data, party_quo, seats_quo, fn) {
  if (!is.data.frame(data)) {
    msg <- paste0(fn, "(): `data` must be a data frame.")
    cli::cli_abort("{msg}", call = NULL)
  }
  for (arg in c("party", "seats")) {
    q <- if (arg == "party") party_quo else seats_quo
    if (rlang::quo_is_missing(q)) {
      msg <- paste0(fn, "(): `", arg, "` is missing.")
      cli::cli_abort(c("{msg}", i = "Give the column as a bare name, without quotes."),
                     call = NULL)
    }
    if (is.character(rlang::quo_get_expr(q))) {
      msg <- paste0(fn, "(): `", arg, "` is a string (\"", rlang::quo_get_expr(q)[1],
                    "\"), not a column.")
      cli::cli_abort(c("{msg}", i = "Give the column as a bare name, without quotes."),
                     call = NULL)
    }
  }
  x <- rlang::eval_tidy(party_quo, data)
  s <- rlang::eval_tidy(seats_quo, data)
  n <- nrow(data)
  for (arg in c("party", "seats")) {
    v <- if (arg == "party") x else s
    if (length(v) != n) {
      msg <- paste0(fn, "(): `", arg, "` must have one value per row of `data` (", n,
                    "), not ", length(v), ".")
      cli::cli_abort("{msg}", call = NULL)
    }
  }
  list(party = x, seats = s,
       cols = c(party = rlang::as_label(party_quo), seats = rlang::as_label(seats_quo)))
}

#' The median party: the party that holds the middle seat
#'
#' Puts the parties on the left-right line, counts seats from the left, and
#' returns the party that holds seat `ceiling((N + 1) / 2)`, where N is the
#' total of seats. Every simple majority made of neighbors on the line includes this
#' party, which is why it is central to one-dimensional models of
#' policy-seeking parties (Black 1948; Laver and Schofield 1990).
#'
#' With an even N, the two middle seats (`N / 2` and `N / 2 + 1`) can belong to
#' two parties. The result then has both, with `split = TRUE`. When both seats
#' are held by one party, the result has that party only.
#'
#' The order comes from the `left_right` scores in [party_table], for the
#' country given in `country`, or from `order =`, which lists the parties from
#' left to right. A party's score may be its family's value, not an expert
#' score (see `left_right_source` in [party_table]). When the median party has
#' such a score, or when moving any party that has one to either end of the
#' line would change the median party, `imputed` is `TRUE` and a message names
#' those parties, once per session (class `ggpolsci_message_imputed_left_right`).
#' In Germany, for example, ParlGov gives the AfD only a family-level score (its family's value, not an expert score): if the AfD
#' stood left of the CDU, the SPD would be the median party.
#'
#' @section What this does not do:
#' The median party depends on one line only. It ignores other policy
#' dimensions, the size of the gap between parties, parties that refuse to
#' work together, and the incentives of the parties. Parties on the same score
#' are put in order by name, and a message says so when this decides the
#' result. A party with no score (or not in `order`) is left out of the line, and a
#' message names it and its seats; N is then the seats of the parties that
#' have a place, so the median can differ from the median of the whole chamber.
#'
#' @inheritParams coalition_options
#' @param data A data frame with one row per party.
#' @param party,seats Bare column names of `data`: the party names and their
#'   seats (whole numbers of 0 or more). Each party can appear once; parties
#'   with 0 seats are ignored.
#' @return A data frame with one row for the median party, or two when the
#'   seats split, and the columns `party`, `seats` (the party's seats),
#'   `left_right` (its score, `NA` when `order` is used), `median_seat` (the
#'   middle seat the party holds, counted from the left), `split` and
#'   `imputed`.
#' @references
#' Black, D. (1948). On the rationale of group decision-making. *Journal of
#' Political Economy* 56(1), 23-34.
#'
#' Laver, M. and Schofield, N. (1990). *Multiparty Government: The Politics of
#' Coalition in Europe*. Oxford University Press.
#' @family coalitions
#' @seealso [coalition_options()], [power_index()]
#' @examples
#' # Germany, 2025: the party that holds the middle seat of the Bundestag
#' de <- subset(elections_example, country == "DEU" & seats > 0)
#' median_party(de, party, seats, country = "DEU")
#'
#' # Made-up parties placed with `order =`
#' four <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
#' median_party(four, p, s, order = c("L", "C", "R", "X"))
#' @export
median_party <- function(data, party, seats, country = NULL, order = NULL) {
  fn <- "median_party"
  in_data <- party_seats_input(data, rlang::enquo(party), rlang::enquo(seats), fn)
  country <- rlang::eval_tidy(rlang::enquo(country), data)
  n <- nrow(data)
  lab <- check_party_column(in_data$party, in_data$cols[["party"]], fn)
  s <- check_seats_column(in_data$seats, in_data$cols[["seats"]], fn)
  order <- check_party_names(order, lab, "order", fn)
  if (is.null(order)) country <- row_country(country, n, fn, what = "rows")
  keep <- which(s > 0)
  lab_k <- lab[keep]
  s_k <- s[keep]
  idx <- NULL
  if (is.null(order)) {
    key <- if (is.factor(in_data$party)) as.character(in_data$party) else in_data$party
    key <- key[keep]
    cty <- if (is.list(country)) country[keep] else country
    idx <- match_parties(key, country = cty, fn = fn, hint = function(same) {
      if (is.null(country) && !same) {
        "Pass `country =`, or give the parties from left to right with `order =`."
      } else {
        "Give the parties from left to right with `order =`, or use Party Facts IDs in `party`."
      }
    })
    inform_unmatched(unmatched_values(key, idx), fn, ids_hint = ids_hint(key, "auto"),
                     suggest = party_suggestions(key, idx, cty, "auto"))
    score <- pc_table()$left_right[idx]
  } else {
    pos <- match(lab_k, order)
    score <- as.numeric(pos)
  }
  # a party with no place is left out of the line, and a message names it
  lost <- which(is.na(score))
  if (length(lost) > 0) {
    what <- if (is.null(order)) "no left-right score" else "not in `order`"
    msg <- paste0(fn, "(): ", what, ", so left out of the line (", sum(s_k[lost]),
                  " of ", sum(s_k), " seats): ", paste(lab_k[lost], collapse = ", "),
                  ". The median is of the seats of the other parties.")
    inform_once(msg, class = "ggpolsci_unscored")
    lab_k <- lab_k[-lost]
    s_k <- s_k[-lost]
    score <- score[-lost]
    if (!is.null(idx)) idx <- idx[-lost]
  }
  if (length(lab_k) == 0) {
    msg <- paste0(fn, "(): no party has a place on the left-right line.")
    cli::cli_abort(c("{msg}",
                     i = "Give the parties from left to right with `order =`."),
                   class = "ggpolsci_error_median_unplaced", call = NULL)
  }
  o <- order(score, lab_k, method = "radix")
  nm <- lab_k[o]
  st <- s_k[o]
  sc <- score[o]
  cum <- cumsum(st)
  total <- sum(st)
  seat_a <- ceiling((total + 1) / 2)
  seat_b <- if (total %% 2 == 0) total / 2 else seat_a
  holder <- function(k) which(cum >= k)[1]
  ia <- holder(seat_a)
  ib <- holder(seat_b)
  rows <- unique(c(ib, ia))
  split <- length(rows) > 1L
  seat_of <- function(r) if (r == ib && split) seat_b else seat_a
  src <- pc_table()[["left_right_source"]]
  imputed <- rep(FALSE, length(rows))
  if (!is.null(idx) && !is.null(src)) {
    # a family-scored party could stand anywhere: move each one to either end
    # of the line and see whether the median party changes
    median_names <- function(score_v) {
      oo <- order(score_v, lab_k, method = "radix")
      cm <- cumsum(s_k[oo])
      N <- sum(s_k)
      a <- ceiling((N + 1) / 2)
      b <- if (N %% 2 == 0) N / 2 else a
      lab_k[oo][unique(c(which(cm >= b)[1], which(cm >= a)[1]))]
    }
    base <- median_names(score)
    fam <- which(!is.na(src[idx]) & src[idx] != "parlgov_expert")
    changed <- FALSE
    for (j in fam) {
      for (end in c(min(score) - 1, max(score) + 1)) {
        moved <- score
        moved[j] <- end
        if (!identical(sort(median_names(moved)), sort(base))) changed <- TRUE
      }
    }
    imputed <- rep(changed, length(rows))
    if (changed) inform_imputed_left_right(idx[fam])
  }
  tied <- vapply(rows, function(r) sum(sc == sc[r]) > 1L, logical(1))
  if (any(tied)) {
    groups <- vapply(rows[tied], function(r) paste(nm[sc == sc[r]], collapse = " = "),
                     character(1))
    what <- if (is.null(order)) "left-right score" else "place in `order`"
    msg <- paste0(fn, "(): same ", what, ": ", paste(unique(groups), collapse = "; "),
                  ". The tie is broken by name, which can change the median.")
    inform_once(msg, class = "ggpolsci_tied_scores")
  }
  data.frame(party = nm[rows], seats = st[rows],
             left_right = if (is.null(order)) sc[rows] else rep(NA_real_, length(rows)),
             median_seat = vapply(rows, seat_of, numeric(1)),
             split = rep(split, length(rows)), imputed = imputed,
             stringsAsFactors = FALSE)
}

