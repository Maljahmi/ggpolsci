#' Seats after a swing in the votes, district by district
#'
#' Moves the votes of one party (or of two parties against each other) by the
#' same amount in every district, and counts the seats each party wins at each
#' swing. It is a mechanical what-if on the district results you give it, for
#' example [districts_votes] for the United Kingdom in 2024. It is not a
#' forecast.
#'
#' `data` has one row per candidate, with a district id (`ons_code`, or
#' `constituency` if there is no `ons_code`), `party`, and the candidate's
#' `votes` (or, if there are no votes, the `share` in percent). A swing is in
#' percentage points of the valid votes of the district, and a positive swing
#' is towards `party`. The seats at a swing of 0 are the seats the data
#' already gives, because a district goes to its current winner when two
#' candidates tie.
#'
#' The `type` says how the votes move:
#' * `"margin"`: the lead of `party` over its best rival in the district
#'   changes by `swing` points, in every district. It is the what-if of the
#'   gallery cushion: with `swing = -8.62`, every lead falls by 8.62 points.
#'   Only the seats of `party` are counted, and the swing is the change in the
#'   *lead*, so it is twice the swing of the two-party types below.
#' * `"uniform"`: the share of `party` changes by `swing` points in every
#'   district (never below 0 or above 100). The other candidates share the
#'   opposite change in proportion to their own votes. With two parties, the
#'   first gains `swing` points and the second loses `swing` points in every
#'   district, and the other candidates stay where they are; this is the
#'   uniform two-party (Butler) swing.
#' * `"proportional"`: the share of `party` is multiplied by the same factor in
#'   every district, the factor that moves the party's national share by
#'   `swing` points. The other candidates share the rest in proportion. With
#'   two parties, each is multiplied by its own factor (the first gains
#'   `swing` points nationally, the second loses `swing` points).
#'
#' @section One row per district:
#' With `by = "district"` the result has the columns `swing`, the district id
#' (named as in `data`, `ons_code` for [districts_votes]), `winner`,
#' `runner_up`, `margin` (the winner's lead over the runner-up, in points of
#' the valid votes, after the swing) and `changed` (`TRUE` where `winner` is
#' not the winner at a swing of 0). The rows are in the order of the districts
#' in `data`, so the district id is a stable key for [geom_parliament()] (map
#' it to `aes(id = )`). With `type = "margin"` only `party` is moved: the
#' winner is `party` or its best rival. Counting `winner` gives the same seats
#' as `by = "party"`. `by_region` is not used with `by = "district"`.
#'
#' Under `"uniform"` and `"proportional"` with one party, the other candidates
#' are rescaled to fill the votes `party` gives up or takes, so a small party
#' can win a seat at a large swing that it never won and never was runner-up
#' in. With two parties the others stay where they are, and a third party that
#' was within `swing` points of the losing party wins the seat (in
#' [districts_votes], Workers Party of Britain wins 3 seats at -5 for Labour
#' against the Conservatives, seats where it was runner-up to Labour by under
#' 5 points). A seat count at a swing is a count of the data under that
#' assumption.
#'
#' @section What this does not show:
#' A uniform swing is a mechanical what-if, not a forecast. Real swings differ
#' between districts and regions, tactical voting and incumbency move them
#' further, and candidates who did not stand are not replaced. A seat count at
#' a large swing is a count of the data under an extreme assumption.
#'
#' @param data A data frame of candidates, one row per district and party. See
#'   Details.
#' @param party One party name (not a column, unlike `party` in
#'   [largest_party()] and [coalition_options()]), or two for a swing between two parties (not
#'   with `type = "margin"`). The names are those of the `party` column.
#' @param swing A number, or a vector of numbers, in percentage points. Positive
#'   is towards `party` (towards the first of two parties).
#' @param type `"margin"`, `"uniform"` or `"proportional"`.
#' @param by `"party"` (the default) counts the seats of each party at each
#'   swing. `"district"` returns one row per district and swing instead: who
#'   wins, who is runner-up, the margin and whether the winner differs from
#'   the winner at a swing of 0. See the section "One row per district".
#' @param id The name of the column of `data` that holds the district id, for
#'   example `"district"` for a House file. By default `ons_code`, or
#'   `constituency` if there is no `ons_code`.
#' @param hold Districts that do not move: they keep the winner and the
#'   runner-up they have at a swing of 0. `NULL` (the default) holds none. Use
#'   it for a district where no candidate of one of the swung parties stood
#'   (an uncontested seat, or two Republicans against each other): a uniform
#'   swing would otherwise give that party a share it never had. Give either a
#'   logical vector with one value per row of `data` (the same for every row of
#'   a district, for example a column of `data`), or a character vector of
#'   district ids. In the result a held district has `margin = NA` and
#'   `changed = FALSE`, and under `by = "party"` it counts for its winner at
#'   every swing.
#' @param by_region `NULL`, or the name of a column of `data` (for example
#'   `"nation"` or `"region"`) that holds the same value for all candidates of a
#'   district. The seats are then counted for each value of the column, with
#'   the swing still applied to the whole country.
#' @return With `by = "district"`, see the section "One row per district".
#'   Otherwise a data frame with one row per swing and party (and region): `swing`,
#'   `party`, `seats` and, if `by_region` is set, the region column, and
#'   `type`, which names the type of swing. With `type = "margin"` only the
#'   seats of `party` are given. The attributes `type`, `party`, `total` (the
#'   number of districts) and `need` (`total %/% 2 + 1`) record the setting.
#'   Parties that win no seat at any swing are left out, unless you named them.
#' @seealso [swing_bands()], which turns the result into the bands of a
#'   swingometer, and [swing()] for the swing between two elections.
#' @examples
#' # Labour's seats if its lead fell by 5 or by 10 points in every seat
#' seats_at_swing(districts_votes, "Lab", c(-5, -10), type = "margin")
#'
#' # Labour against the Conservatives, a 3-point swing to the Conservatives
#' s <- seats_at_swing(districts_votes, c("Lab", "Con"), -3, type = "uniform")
#' s[s$party %in% c("Lab", "Con"), ]
#'
#' # Who wins each district at a swing of 5 points from Labour to the
#' # Conservatives, and which seats change hands
#' d <- seats_at_swing(districts_votes, c("Lab", "Con"), -5, type = "uniform",
#'                     by = "district")
#' table(d$winner[d$changed])
#' @export
seats_at_swing <- function(data, party, swing,
                           type = c("margin", "uniform", "proportional"),
                           by = c("party", "district"), id = NULL,
                           by_region = NULL, hold = NULL) {
  fn <- "seats_at_swing"
  type <- pick_option(type, c("margin", "uniform", "proportional"), "type", fn)
  by <- pick_option(by, c("party", "district"), "by", fn)
  if (!is.character(party) || !length(party) %in% 1:2 || anyNA(party) ||
      anyDuplicated(party)) {
    cli::cli_abort(c(paste0(fn, "(): `party` must be one party name, or two different names."),
                     i = "For example, `\"Lab\"` or `c(\"Lab\", \"Con\")`."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  if (type == "margin" && length(party) == 2L) {
    cli::cli_abort(c(paste0(fn, "(): `type = \"margin\"` takes one party."),
                     i = "Use `type = \"uniform\"` or `\"proportional\"` for a swing between two parties."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  if (!is.numeric(swing) || length(swing) < 1L || anyNA(swing) || any(!is.finite(swing))) {
    cli::cli_abort(paste0(fn, "(): `swing` must be finite numbers, in percentage points."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  if (by == "district" && !is.null(by_region)) {
    cli::cli_abort(paste0(fn, "(): `by_region` is not used with `by = \"district\"`."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  m <- swing_matrix(data, fn, by_region, id)
  missing_party <- setdiff(party, m$col_party)
  if (length(missing_party) > 0) {
    msg <- paste0(fn, "(): the party \"", missing_party[1], "\" is not in `data`.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_swing_party", call = NULL)
  }
  ip <- match(party, m$cols)
  multi <- party[vapply(party, function(q) sum(m$col_party == q) > 1L, NA)]
  if (length(multi) > 0) {
    msg <- paste0(fn, "(): \"", multi[1], "\" has more than one candidate in a district, ",
                  "so its votes cannot be moved as one party.")
    cli::cli_abort("{msg}", class = "ggpolsci_error_duplicate_party", call = NULL)
  }
  n <- nrow(m$S)
  hd <- swing_hold(hold, data, m, fn)
  if (by == "district") return(swing_districts(m, ip, party, swing, type, hd))

  # the winner's column in each district at each swing
  winners <- function(s) {
    M <- swing_shares(m, ip, s, type)
    M[cbind(seq_len(n), m$incumbent)] <- M[cbind(seq_len(n), m$incumbent)] + 1e-9
    w <- max.col(M, ties.method = "first")
    w[hd] <- m$incumbent[hd]
    w
  }
  groups <- if (is.null(m$region)) factor(rep("all", n)) else factor(m$region)
  rows <- list()
  if (type == "margin") {
    S <- m$S
    lead <- S[, ip] - suppressWarnings(apply(S[, -ip, drop = FALSE], 1, max))
    lead[!is.finite(lead)] <- S[!is.finite(lead), ip]
    held <- m$incumbent == ip
    for (s in swing) {
      nl <- lead + s
      won <- ifelse(held, nl >= -1e-9, nl > 1e-9)
      won[hd] <- held[hd]
      cnt <- tapply(won, groups, sum)
      rows[[length(rows) + 1L]] <- data.frame(swing = s, party = party,
                                             grp = names(cnt), seats = as.integer(cnt),
                                             stringsAsFactors = FALSE)
    }
    keep <- party
  } else {
    wins <- list()
    for (s in swing) {
      w <- winners(s)
      tab <- table(factor(m$col_party[w], levels = m$parties), groups)
      wins[[length(wins) + 1L]] <- data.frame(swing = s,
        party = rep(m$parties, times = ncol(tab)),
        grp = rep(colnames(tab), each = nrow(tab)),
        seats = as.integer(tab), stringsAsFactors = FALSE)
    }
    rows <- wins
    # the parties that win at least one seat at some swing, biggest first at 0
    allw <- do.call(rbind, rows)
    any_win <- tapply(allw$seats, allw$party, sum)
    base <- table(factor(m$col_party[m$incumbent], levels = m$parties))
    keep <- unique(c(party, names(any_win)[any_win > 0]))
    keep <- keep[order(!keep %in% party, -base[keep], keep, method = "radix")]
  }
  out <- do.call(rbind, rows)
  out <- out[out$party %in% keep, , drop = FALSE]
  out <- out[order(match(out$swing, unique(swing)), match(out$party, keep), out$grp,
                   method = "radix"), , drop = FALSE]
  if (!is.null(by_region)) out[[by_region]] <- out$grp
  out$grp <- NULL
  out$type <- type
  rownames(out) <- NULL
  attr(out, "type") <- type
  attr(out, "party") <- party
  attr(out, "total") <- n
  attr(out, "need") <- n %/% 2L + 1L
  out
}

# One row per district: shares (percent of the district's votes), the parties
# in alphabetical order, the incumbent and the national shares
swing_matrix <- function(data, fn, by_region = NULL, id = NULL) {
  if (!is.data.frame(data)) {
    cli::cli_abort(paste0(fn, "(): `data` must be a data frame."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  if (!is.null(id) && (!is.character(id) || length(id) != 1L || is.na(id) ||
                       !id %in% names(data))) {
    cli::cli_abort(paste0(fn, "(): `id` must be the name of a column of `data`."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  id_col <- if (!is.null(id)) id else if ("ons_code" %in% names(data)) "ons_code" else
    if ("constituency" %in% names(data)) "constituency" else NA_character_
  val_col <- if ("votes" %in% names(data)) "votes" else
    if ("share" %in% names(data)) "share" else NA_character_
  if (is.na(id_col) || !"party" %in% names(data) || is.na(val_col)) {
    cli::cli_abort(c(paste0(fn, "(): `data` needs the columns `ons_code` (or `constituency`), `party`, and `votes` (or `share`)."),
                     i = "`districts_votes` has them."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  v <- data[[val_col]]
  if (!is.numeric(v) || anyNA(v) || any(v < 0)) {
    cli::cli_abort(paste0(fn, "(): `", val_col, "` must be numbers that are not missing or negative."),
                   class = "ggpolsci_error_votes", call = NULL)
  }
  seat <- factor(as.character(data[[id_col]]), levels = unique(as.character(data[[id_col]])))
  p <- as.character(data$party)
  if (anyNA(p)) {
    cli::cli_abort(paste0(fn, "(): `party` has missing names."),
                   class = "ggpolsci_error_duplicate_party", call = NULL)
  }
  # two candidates of one party in a district (independents, for example) get
  # their own columns, so that they are never added up into one candidate
  k <- ave(seq_along(p), seat, p, FUN = seq_along)
  lab <- ifelse(k == 1L, p, paste0(p, "\r", k))
  cols <- sort(unique(lab), method = "radix")
  parties <- sort(unique(p), method = "radix")
  S <- matrix(0, nlevels(seat), length(cols))
  S[cbind(as.integer(seat), match(lab, cols))] <- v
  w <- rowSums(S)
  if (any(w <= 0)) {
    cli::cli_abort(paste0(fn, "(): a district has no votes."),
                   class = "ggpolsci_error_votes", call = NULL)
  }
  S <- S / w * 100
  region <- NULL
  if (!is.null(by_region)) {
    if (!is.character(by_region) || length(by_region) != 1L || !by_region %in% names(data)) {
      cli::cli_abort(paste0(fn, "(): `by_region` must be the name of a column of `data`."),
                     class = "ggpolsci_error_swing_args", call = NULL)
    }
    r <- as.character(data[[by_region]])
    first <- match(levels(seat), as.character(seat))
    region <- r[first]
    if (anyNA(region) || !all(r == region[as.integer(seat)])) {
      cli::cli_abort(paste0(fn, "(): `", by_region, "` must be the same for all candidates of a district."),
                     class = "ggpolsci_error_swing_args", call = NULL)
    }
  }
  list(S = S, w = w, ids = levels(seat), id_name = id_col, cols = cols, col_party = sub("\r.*$", "", cols), parties = parties,
       incumbent = max.col(S, ties.method = "first"),
       nat = colSums(S * w) / sum(w), region = region)
}

# Which districts are held fixed (`hold`): a logical for each district of `m`
swing_hold <- function(hold, data, m, fn) {
  n <- length(m$ids)
  if (is.null(hold)) return(rep(FALSE, n))
  bad <- function(msg) {
    cli::cli_abort(paste0(fn, "(): ", msg), class = "ggpolsci_error_swing_args", call = NULL)
  }
  if (is.logical(hold)) {
    if (length(hold) != nrow(data) || anyNA(hold)) {
      bad("a logical `hold` needs one value (not missing) for each row of `data`.")
    }
    seat <- factor(as.character(data[[m$id_name]]), levels = m$ids)
    k <- tapply(hold, seat, function(v) c(any(v), all(v)))
    some <- vapply(k, function(v) v[1], NA)
    all_ <- vapply(k, function(v) v[2], NA)
    if (any(some & !all_)) bad("`hold` must be the same for every row of a district.")
    return(unname(all_))
  }
  if (is.character(hold) && !anyNA(hold)) {
    unknown <- setdiff(hold, m$ids)
    if (length(unknown) > 0) bad(paste0("`hold` names the district \"", unknown[1], "\", which is not in `data`."))
    return(m$ids %in% hold)
  }
  bad("`hold` must be a logical vector (one value per row of `data`), district ids, or NULL.")
}

# One row per district and swing (seats_at_swing(by = "district")): the
# winner, the runner-up, the margin in points and whether the winner differs
# from the winner at a swing of 0
swing_districts <- function(m, ip, party, swing, type, hd = rep(FALSE, nrow(m$S))) {
  n <- nrow(m$S)
  i <- seq_len(n)
  cp <- m$col_party
  one <- function(s) {
    if (type == "margin") {
      Sx <- m$S
      Sx[, ip] <- -Inf
      rv <- max.col(Sx, ties.method = "first")
      rshare <- Sx[cbind(i, rv)]
      rshare[!is.finite(rshare)] <- 0
      nl <- m$S[, ip] - rshare + s
      won <- ifelse(m$incumbent == ip, nl >= -1e-9, nl > 1e-9)
      return(data.frame(winner = ifelse(won, party, cp[rv]),
                        runner_up = ifelse(won, cp[rv], party),
                        margin = abs(nl), stringsAsFactors = FALSE))
    }
    M0 <- swing_shares(m, ip, s, type)
    M <- M0
    M[cbind(i, m$incumbent)] <- M[cbind(i, m$incumbent)] + 1e-9
    w <- max.col(M, ties.method = "first")
    M2 <- M
    M2[cbind(i, w)] <- -Inf
    r <- max.col(M2, ties.method = "first")
    data.frame(winner = cp[w], runner_up = cp[r],
               margin = pmax(M0[cbind(i, w)] - M0[cbind(i, r)], 0),
               stringsAsFactors = FALSE)
  }
  b0 <- one(0)
  base <- b0$winner
  rows <- lapply(swing, function(s) {
    d <- one(s)
    # a held district keeps its winner and runner-up of swing 0, with no margin
    d$winner[hd] <- b0$winner[hd]
    d$runner_up[hd] <- b0$runner_up[hd]
    d$margin[hd] <- NA_real_
    out <- data.frame(swing = s, id = m$ids, stringsAsFactors = FALSE)
    names(out)[2] <- m$id_name
    out$winner <- d$winner
    out$runner_up <- d$runner_up
    out$margin <- d$margin
    out$changed <- d$winner != base
    out
  })
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  attr(out, "type") <- type
  attr(out, "party") <- party
  attr(out, "total") <- n
  attr(out, "need") <- n %/% 2L + 1L
  attr(out, "held") <- sum(hd)
  out
}

# The shares after a swing of `s` points
swing_shares <- function(m, ip, s, type) {
  S <- m$S
  if (length(ip) == 2L) {
    a <- ip[1]
    b <- ip[2]
    if (type == "uniform") {
      S[, a] <- pmax(S[, a] + s, 0)
      S[, b] <- pmax(S[, b] - s, 0)
    } else {
      fa <- max(m$nat[a] + s, 0) / m$nat[a]
      fb <- max(m$nat[b] - s, 0) / m$nat[b]
      S[, a] <- S[, a] * fa
      S[, b] <- S[, b] * fb
    }
    return(S)
  }
  p <- ip
  old <- S[, p]
  new <- if (type == "uniform") old + s else old * (max(m$nat[p] + s, 0) / m$nat[p])
  new <- pmin(pmax(new, 0), 100)
  scale <- ifelse(old < 100, (100 - new) / (100 - old), 0)
  S <- S * scale
  S[, p] <- new
  S
}

#' The bands of a swingometer: who has a majority, who is largest
#'
#' For each swing, says which of two parties has a majority of the seats, or,
#' if none has, which is the larger. It is built on [seats_at_swing()] and
#' feeds the swingometer recipe in the articles of the package website.
#'
#' The four bands are "A majority", "A largest (hung)", "B largest (hung)" and
#' "B majority", with A and B replaced by the names of `party_a` and `party_b`.
#' A party has a majority if its seats are at least the `need` of that swing:
#' half of the voting seats, plus one. The voting seats are all the seats
#' minus `non_voting` minus the seats of the parties in `exclude` (for
#' example Sinn Fein, whose MPs do not take their seats, and the Speaker). A
#' party is "largest" if it has more seats than the other of the two, and at
#' least as many as every other party. `band` is `NA` where the two are level
#' or where a third party is the largest.
#'
#' The needle is the swing of the data you give, which is 0 by definition: the
#' seats there are the seats the data already holds. To compare the model with
#' an earlier result, call the function at the observed swing (see the
#' swingometer article).
#'
#' @section What this does not show:
#' Uniform two-party swing is a mechanical what-if, not a forecast. In 2024
#' Reform UK was runner-up in 98 seats, which the two-party models cannot
#' see, and no swing here moves votes to or from third parties, except under
#' `"proportional"`, which scales only the two parties.
#'
#' @param data Candidates of each district, as for [seats_at_swing()].
#' @param party_a,party_b Two different party names. A positive swing is
#'   towards `party_a`.
#' @param swing The swings, in percentage points of the vote. The default runs
#'   from -15 to 15 in steps of 0.25.
#' @param type `"uniform"` or `"proportional"`, as in [seats_at_swing()].
#' @param non_voting A number of seats whose holders do not vote, and are not
#'   in `exclude`. They come off the seats that count for a majority.
#' @param exclude Party names whose seats do not count for a majority.
#' @return A data frame with one row per swing: `swing`, `seats_a`, `seats_b`,
#'   `seats_other`, `need`, `band` (a factor with the four levels, in the order
#'   above) and `type`. The attributes `type`, `party_a`, `party_b`, `total`
#'   and `needle` (0, the swing of the data) record the setting.
#' @seealso [seats_at_swing()]
#' @examples
#' b <- swing_bands(districts_votes, "Lab", "Con", swing = seq(-10, 10, 2.5),
#'                  exclude = c("SF", "Speaker"))
#' b[, c("swing", "seats_a", "seats_b", "need", "band")]
#' @export
swing_bands <- function(data, party_a, party_b, swing = seq(-15, 15, 0.25),
                        type = c("uniform", "proportional"), non_voting = 0,
                        exclude = NULL) {
  fn <- "swing_bands"
  type <- pick_option(type, c("uniform", "proportional"), "type", fn)
  for (arg in c("party_a", "party_b")) {
    v <- get(arg)
    if (!is.character(v) || length(v) != 1L || is.na(v)) {
      cli::cli_abort(paste0(fn, "(): `", arg, "` must be one party name."),
                     class = "ggpolsci_error_swing_args", call = NULL)
    }
  }
  if (identical(party_a, party_b)) {
    cli::cli_abort(paste0(fn, "(): `party_a` and `party_b` must be two different parties."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  if (!is.numeric(non_voting) || length(non_voting) != 1L || is.na(non_voting) ||
      non_voting < 0 || abs(non_voting - round(non_voting)) > 1e-8) {
    cli::cli_abort(paste0(fn, "(): `non_voting` must be one whole number, 0 or more."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  if (!is.null(exclude) && (!is.character(exclude) || anyNA(exclude))) {
    cli::cli_abort(paste0(fn, "(): `exclude` must be party names."),
                   class = "ggpolsci_error_swing_args", call = NULL)
  }
  s <- seats_at_swing(data, c(party_a, party_b), swing, type)
  total <- attr(s, "total")
  unknown <- setdiff(exclude, s$party)
  if (length(unknown) > 0L) {
    cli::cli_abort(c(paste0(fn, "(): `exclude` names ", paste0("\"", unknown, "\"", collapse = ", "),
                            ", which ", if (length(unknown) == 1L) "is" else "are",
                            " not in the data."),
                     i = paste0("The parties are ", paste0("\"", unique(s$party), "\"", collapse = ", "), ".")),
                   class = "ggpolsci_error_swing_party", call = NULL)
  }
  idx <- match(s$swing, unique(s$swing))
  n <- length(unique(s$swing))
  seats_of <- function(who) {
    r <- s$party %in% who
    v <- tapply(s$seats[r], idx[r], sum)
    out <- numeric(n)
    out[as.integer(names(v))] <- v
    out
  }
  sa <- seats_of(party_a)
  sb <- seats_of(party_b)
  sx <- if (length(exclude) == 0L) numeric(n) else seats_of(exclude)
  top <- tapply(s$seats, idx, max)
  top <- as.numeric(top[as.character(seq_len(n))])
  voting <- total - non_voting - sx
  need <- voting %/% 2 + 1
  lev <- c(paste(party_a, "majority"), paste(party_a, "largest (hung)"),
           paste(party_b, "largest (hung)"), paste(party_b, "majority"))
  band <- rep(NA_character_, n)
  a_big <- sa > sb & sa >= top
  b_big <- sb > sa & sb >= top
  band[a_big] <- lev[2]
  band[b_big] <- lev[3]
  band[sa >= need] <- lev[1]
  band[sb >= need] <- lev[4]
  out <- data.frame(swing = unique(s$swing), seats_a = as.integer(sa), seats_b = as.integer(sb),
                    seats_other = as.integer(total - sa - sb), need = as.integer(need),
                    band = factor(band, levels = lev), type = type,
                    stringsAsFactors = FALSE)
  attr(out, "type") <- type
  attr(out, "party_a") <- party_a
  attr(out, "party_b") <- party_b
  attr(out, "total") <- total
  attr(out, "needle") <- 0
  out
}
