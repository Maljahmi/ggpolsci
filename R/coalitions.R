#' Coalitions that could form a majority
#'
#' Lists the coalitions of parties that reach a majority of seats, by one of
#' three rules from coalition theory. The result has one row per coalition and
#' member party, ready to plot with [geom_seatbar()].
#'
#' @section Types:
#' Every coalition listed is winning: it holds at least the seats that
#' `majority` asks for. A party that wins a majority alone counts as a
#' coalition of one.
#' * `"minimal"` (the default): minimal winning coalitions (von Neumann and
#'   Morgenstern 1944; Riker 1962). Every member is needed: if any one party
#'   leaves, the coalition loses its majority.
#' * `"connected"`: minimal connected winning coalitions (Axelrod 1970). The
#'   members are neighbors on the left-right line, with no party skipped
#'   between them, and the coalition loses its majority if either end party
#'   leaves. Parties in the middle need not be needed, so these are not
#'   always minimal winning coalitions. With seats of 45, 2, 10 and 43 for
#'   parties L, C, R and X (from left to right), L + C + R is connected but
#'   not minimal, because C could leave. This search goes over runs of
#'   neighbors, so it is fast and has no cap on the number of parties. Its
#'   `is_minimum` column needs a table as long as the seats of the chamber,
#'   which is small for seats; with vote counts, divide them first (for
#'   example into thousands).
#'   The `left_right` scores of the DUP, Sinn Fein, Alliance, Reform UK and
#'   the AfD are their party family's value, not expert-survey scores, so
#'   which coalitions count as connected for them comes from the family; see
#'   the section on the left-right order. `left_right_source` in
#'   [party_table] says which parties these are, and a message names the ones
#'   in your data, once per session for each set of parties (class
#'   `ggpolsci_message_imputed_left_right`); `range` rests on the same scores.
#' * `"winning"`: every coalition that reaches the majority. With many
#'   parties this gives very many rows: 15 parties can give more than 16,000
#'   coalitions, each with one row per member. `max_coalitions` stops a search
#'   that would give too many.
#'
#' `"minimal"` and `"winning"` try every set of parties (2^n sets for n
#' parties), so they stop with an error above `max_parties` parties. The
#' count is of the parties searched: a bloc counts as one, and excluded
#' parties and parties with 0 seats do not count. Every type also stops with an
#' error when it finds more than `max_coalitions` coalitions; the count is made
#' before any row is built.
#'
#' @section Columns:
#' * `coalition`: the coalition, as a factor whose values are the labels. Its
#'   levels run from the smallest coalition to the largest (equal sizes in
#'   label order), so on a discrete `y` axis the largest is at the top. The
#'   rows come in the same order.
#' * `label`: the members from left to right, such as `"SPD + CDU/CSU"`.
#' * `party`: the member party of the row, as a factor in left-right order.
#'   The members of a bloc sit together, in the order given in `blocs`.
#'   Parties with no left-right place come last, by name.
#' * `seats`: the party's seats.
#' * `total_seats`: the coalition's seats; `chamber_seats`: the seats of all
#'   parties in `data`, excluded ones too.
#' * `need`: the seats needed; `seats_over_majority`: `total_seats - need`.
#' * `oversized`: `TRUE` when some member could leave and the coalition would
#'   still win.
#' * `n_parties`: the number of members, with a bloc counted as one.
#'   Leiserson's (1968) bargaining proposition expects the minimal winning
#'   coalition with the fewest members.
#' * `range`: the left-right distance between the end parties (minimal range
#'   theory, Leiserson 1966; closed minimal range theory, de Swaan 1973), the
#'   highest minus the lowest score of the member
#'   parties, in ParlGov points (0 to 10). It uses the score of each party in
#'   a bloc, not the bloc's mean, so a bloc's own spread counts: SPD +
#'   CDU/CSU is 7.3 (CSU) - 3.6 (SPD) = 3.7. To score a bloc as one party,
#'   give it one row in `data` instead of using `blocs`. `NA` when a member
#'   has no score, and always `NA` with `order =`, which gives places rather
#'   than scores.
#' * `is_minimal_winning`: every member is needed.
#' * `is_connected`: the members are neighbors on the left-right line.
#'   Excluded parties stay on the line, so they keep apart the parties on
#'   either side. Parties with no left-right place are not on the line, so
#'   they do not keep parties apart. `NA` when a member has no left-right
#'   place.
#' * `is_minimum`: the coalition has the fewest seats of all winning
#'   coalitions of the parties searched, whichever `type` is listed (Riker's
#'   size principle; Gamson 1961). Ties are all `TRUE`.
#'
#' @section Left-right order:
#' By default, parties are placed by their `left_right` score in
#' [party_table], found with `country` (see [party_lookup()] for the matching
#' rules). `order =` gives the order instead, as party names from left to
#' right; the party table is then not used. A party missing from `order`, or
#' with no score in the table, has no place. A name that matches no party in
#' the table gets the usual not-found message and also has no place. The
#' labels and the `party` factor put such parties last, by name. They can
#' still be in `"minimal"` and `"winning"` coalitions, but not in
#' `"connected"` ones, because they cannot be put on the line; one message
#' names them (apart from names already in the not-found message). They
#' still count in `chamber_seats`.
#'
#' A bloc's place is the seat-weighted mean of its members' places. A bloc
#' with a member that has no place has no place.
#'
#' The scores are ParlGov's, from 0 (left) to 10 (right): one long-run average
#' per party, not a score for the election year, and comparable only within
#' a country. ParlGov gives parties without expert-survey data their family's
#' value; 186 parties of the table carry such a family value (see
#' [party_table]). For those parties, the place on the line, `range` and
#' whether a coalition is connected come from the party family, not the
#' party. Among them are the DUP, Sinn Fein, the Alliance Party, Reform UK and
#' the AfD. For research, give your own order with `order =`, for example from
#' the Chapel Hill Expert Survey of the election year.
#'
#' Parties with the same place (in [party_table], the Conservatives and the
#' DUP of the United Kingdom both score 7.4) are put in name order,
#' with one message. Which of them sits next to a third party then depends on
#' their names, and so can whether a coalition counts as connected.
#'
#' @section Theory, not a forecast:
#' These are the sets that coalition theories pick out, not predictions of
#' the next government:
#' * minority governments and oversized coalitions are common;
#' * investiture and confidence rules differ from country to country;
#' * adjacency uses one left-right score (ParlGov's long-run average, filled
#'   with the family value for some parties), while parties compete on more
#'   than one dimension.
#'
#' @param data A data frame with one row per party. It must hold every
#'   party in the chamber, because the majority is counted from the sum of
#'   `seats`. Give each independent their own row; one "Independent" row is
#'   searched as one party. Members who do not vote, such as the Speaker or
#'   abstaining Sinn Fein MPs, can be put in `exclude` (their seats still
#'   count in the chamber) or left out of `data` (the majority is then counted
#'   without them).
#' @param party The column with party names (or Party Facts IDs), as a bare
#'   column name (no quotes). Each party must have one row; a factor is read
#'   as text.
#' @param seats The column with each party's seats, as a bare column name:
#'   whole numbers of 0 or more. Parties with 0 seats are left out of every
#'   coalition. Vote counts are whole numbers too, so they can be passed as
#'   `seats`, for example to see which sets of parties won most votes; the
#'   result then counts votes, not seats, and coalitions form in parliament.
#'   With large counts, see the note on `"connected"` in the section Types.
#' @param country Optional ISO 3166 alpha-3 country codes (for example
#'   `"DEU"`; a column of `data` or `data$col`), used to find the left-right scores in [party_table]. Without
#'   it, names are matched in every country of the table: a short name such
#'   as "SPD" can then match parties of several countries (an error), and one
#'   message names the countries the scores come from. Not used with
#'   `order =`.
#' @param majority `TRUE` (the default) for more than half of the seats. A
#'   whole number of seats, or a share between 0 and 1 (not 1) such as `2/3`,
#'   sets another threshold, as in [geom_parliament()]. With a threshold of
#'   half the seats or fewer, two coalitions with no party in common can
#'   both win.
#' @param type `"minimal"` (the default), `"connected"` or `"winning"`. See
#'   the section Types.
#' @param order Optional party names from left to right, to use instead of
#'   the scores in [party_table].
#' @param exclude Optional party names that no coalition may include, as in
#'   a cordon sanitaire. Their seats still count in the chamber.
#' @param blocs Optional named list of parties that always act together,
#'   such as `list("CDU/CSU" = c("CDU", "CSU"))`. Each bloc counts as one
#'   member, under its name, in every search and label; the output keeps one
#'   row per member party, so each keeps its own color. To exclude a bloc,
#'   list all of its members in `exclude`. Use it for parties that sit as one
#'   group in parliament, such as the CDU and the CSU in the Bundestag
#'   (separate rows in [elections_example] and [party_table]). Without it
#'   they are separate actors, searched as rivals, and the German data then
#'   gives "CDU + AfD" as a minimum winning coalition (tied with SPD + CSU +
#'   AfD).
#' @param max_parties The most parties `"minimal"` and `"winning"` search
#'   (20 by default, at most 25). The search holds one value for each of the 2^n
#'   sets of parties, so its memory doubles with each party searched.
#'   `"connected"` has no cap.
#' @param max_coalitions The most coalitions the function will build (5000 by
#'   default; `Inf` for no cap). The coalitions are counted before any row is built, and a search
#'   that finds more stops with an error that gives the count. Each coalition
#'   takes one row for each of its members, so the result can be much larger
#'   than the count: 20 parties of one seat each with `type = "winning"` give
#'   431,910 coalitions and 5,242,880 rows. Raise the cap only when you need
#'   all of them; `type = "minimal"`, fewer parties or `blocs` make the result
#'   smaller.
#' @return A data frame (class `ggpolsci_coalitions`, which adds a one-line
#'   summary when printed) with one row per coalition and member party, and the
#'   columns `coalition`, `label`, `party`, `seats`, `total_seats`,
#'   `chamber_seats`, `need`, `seats_over_majority`, `oversized`,
#'   `n_parties`, `range`, `is_minimal_winning`, `is_connected` and
#'   `is_minimum` (see the section Columns). When no coalition can win, the
#'   data frame has these columns and no rows, and one message says so.
#' @references
#' Axelrod, R. (1970). *Conflict of Interest: A Theory of Divergent Goals
#' with Applications to Politics*. Markham.
#'
#' de Swaan, A. (1973). *Coalition Theories and Cabinet Formations*.
#' Elsevier.
#'
#' Gamson, W. A. (1961). A theory of coalition formation. *American
#' Sociological Review* 26(3), 373-382.
#'
#' Leiserson, M. (1966). *Coalitions in Politics: A Theoretical and Empirical
#' Study*. PhD thesis, Yale University.
#'
#' Leiserson, M. (1968). Factions and coalitions in one-party Japan: An
#' interpretation based on the theory of games. *American Political Science
#' Review* 62(3), 770-787.
#'
#' Riker, W. H. (1962). *The Theory of Political Coalitions*. Yale University
#' Press.
#'
#' von Neumann, J. and Morgenstern, O. (1944). *Theory of Games and Economic
#' Behavior*. Princeton University Press.
#' @family coalitions
#' @seealso [geom_seatbar()] to plot the result, [ggplot2::autoplot()] for a
#'   matrix or bar chart of it ([autoplot.ggpolsci_coalitions()]),
#'   [party_factor()], [power_index()], [median_party()]
#' @examples
#' # Germany, 2025 federal election: the CDU and the CSU as one bloc, and the
#' # AfD left out by the other parties
#' de <- subset(elections_example, country == "DEU" & seats > 0)
#' co <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
#'                         blocs = list("CDU/CSU" = c("CDU", "CSU")))
#' co[, c("label", "party", "seats", "total_seats", "need", "is_minimum")]
#'
#' ggplot2::ggplot(co, ggplot2::aes(seats = seats, fill = party, y = coalition,
#'                                  total = chamber_seats)) +
#'   geom_seatbar(majority = TRUE) +
#'   scale_fill_party(country = "DEU", check = FALSE)
#'
#' # Without `blocs`, the CDU and the CSU are separate actors, and the
#' # smallest winning coalitions split the CDU/CSU group
#' sep <- coalition_options(de, party, seats, country = "DEU")
#' unique(sep$label[sep$is_minimum])
#'
#' # Minimal connected winning: the SSW has no left-right score, so a message
#' # says it is left out
#' cn <- coalition_options(de, party, seats, country = "DEU", exclude = "AfD",
#'                         blocs = list("CDU/CSU" = c("CDU", "CSU")),
#'                         type = "connected")
#' unique(cn$label)
#'
#' # Made-up parties placed with `order =`
#' four <- data.frame(p = c("L", "C", "R", "X"), s = c(45, 2, 10, 43))
#' unique(coalition_options(four, p, s, type = "connected",
#'                          order = c("L", "C", "R", "X"))$label)
#' @export
coalition_options <- function(data, party, seats, country = NULL,
                              majority = TRUE,
                              type = c("minimal", "connected", "winning"),
                              order = NULL, exclude = NULL, blocs = NULL,
                              max_parties = 20, max_coalitions = 5000) {
  fn <- "coalition_options"
  if (!is.data.frame(data)) {
    cli::cli_abort("coalition_options(): `data` must be a data frame.", call = NULL)
  }
  party_quo <- rlang::enquo(party)
  seats_quo <- rlang::enquo(seats)
  for (arg in c("party", "seats")) {
    q <- if (arg == "party") party_quo else seats_quo
    if (rlang::quo_is_missing(q)) {
      msg <- paste0("coalition_options(): `", arg, "` is missing.")
      cli::cli_abort(c("{msg}", i = "Give the column as a bare name, without quotes."),
                     call = NULL)
    }
    if (is.character(rlang::quo_get_expr(q))) {
      msg <- paste0("coalition_options(): `", arg, "` is a string (\"",
                    rlang::quo_get_expr(q)[1], "\"), not a column.")
      cli::cli_abort(c("{msg}", i = "Give the column as a bare name, without quotes."),
                     call = NULL)
    }
  }
  x <- rlang::eval_tidy(party_quo, data)
  s <- rlang::eval_tidy(seats_quo, data)
  # `country` may be a column of `data`, as in add_party_colors()
  country <- rlang::eval_tidy(rlang::enquo(country), data)
  n <- nrow(data)
  cols <- c(party = rlang::as_label(party_quo), seats = rlang::as_label(seats_quo))
  for (arg in c("party", "seats")) {
    v <- if (arg == "party") x else s
    if (length(v) != n) {
      msg <- paste0("coalition_options(): `", arg, "` must have one value per row of `data` (",
                    n, "), not ", length(v), ".")
      cli::cli_abort("{msg}", call = NULL)
    }
  }
  type <- check_coalition_type(type)
  # FALSE and other bad values are caught here, so the shared text of
  # check_majority() (which offers FALSE) is never shown
  if (isFALSE(majority)) {
    cli::cli_abort(c("coalition_options(): `majority` cannot be FALSE.",
                     i = "Use `majority = TRUE`, a number of seats or a share such as `2/3`."),
                   call = NULL)
  }
  ok <- isTRUE(majority) ||
    (is.numeric(majority) && length(majority) == 1L && is.finite(majority) &&
       majority > 0 && (majority < 1 || abs(majority - round(majority)) < 1e-8))
  if (!ok) {
    cli::cli_abort(c(paste0("coalition_options(): `majority` must be TRUE, a number of ",
                            "seats or a share between 0 and 1 (not 1)."),
                     i = "For a two-thirds majority, use `majority = 2/3`."),
                   call = NULL)
  }
  majority <- check_majority(majority, fn = fn)
  max_parties <- check_max_parties(max_parties)
  max_coalitions <- check_max_coalitions(max_coalitions)
  # `country` is read like that of party_lookup(), for the rows of `data`
  country_raw <- country
  if (is.null(order)) country <- row_country(country, n, fn, what = "rows")

  # 1. column checks
  lab <- check_party_column(x, cols[["party"]])
  country_kept <- keep_country(country_raw, n, lab)
  s <- check_seats_column(s, cols[["seats"]])
  blocs <- check_blocs(blocs, lab)
  exclude <- check_party_names(exclude, lab, "exclude")
  order <- check_party_names(order, lab, "order")
  for (b in names(blocs)) {
    # members with 0 seats take no part in the search, so they do not count
    with_seats <- blocs[[b]][s[match(blocs[[b]], lab)] > 0]
    hit <- with_seats %in% exclude
    if (any(hit) && !all(hit)) {
      msg <- paste0("coalition_options(): `exclude` has some members of the bloc ",
                    b, " but not all.")
      cli::cli_abort(c("{msg}", i = "A bloc acts as one: exclude all of its members or none."),
                     call = NULL)
    }
  }
  chamber <- sum(s)
  need <- majority_seats(majority, chamber)
  if (need > chamber) {
    msg <- paste0("coalition_options(): `majority` is ", need, " seats, more than the ",
                  chamber, " seats of all parties in `data`.")
    cli::cli_abort("{msg}", call = NULL)
  }

  # 2. the actors: blocs and single parties with seats
  act <- coalition_actors(lab, s, blocs, exclude)
  searched <- sum(!act$excluded)
  if (type != "connected" && searched > max_parties) {
    msg <- paste0("coalition_options(): ", searched, " parties to search, more than ",
                  "`max_parties` (", max_parties, ").")
    cli::cli_abort(c("{msg}",
                     i = paste0("\"", type, "\" tries all 2^n sets of parties, and memory ",
                                "doubles with each party. Raise `max_parties` (up to 25), ",
                                "join parties in `blocs`, or use `type = \"connected\"`, ",
                                "which has no cap.")),
                   call = NULL)
  }

  # 3. places on the left-right line
  in_act <- unlist(act$members, use.names = FALSE)
  if (is.null(order)) {
    key <- if (is.factor(x)) as.character(x) else x
    key <- key[match(in_act, lab)]
    # a country given per row follows the parties of the search
    country <- if (is.list(country)) country[match(in_act, lab)] else country
    idx <- match_parties(key, country = country, fn = fn, hint = function(same) {
      if (is.null(country) && !same) {
        "Pass `country =`, or give the parties from left to right with `order =`."
      } else {
        "Give the parties from left to right with `order =`, or use Party Facts IDs in `party`."
      }
    })
    # names not in the table get the package's not-found message and count
    # as unscored
    inform_unmatched(unmatched_values(key, idx), fn, ids_hint = ids_hint(key, "auto"),
                     suggest = party_suggestions(key, idx, country, "auto"))
    # without `country`, a name can match a party of any country; say which
    if (is.null(country) && any(!is.na(idx))) {
      from <- sort(unique(pc_table()$country[idx[!is.na(idx)]]), method = "radix")
      msg <- paste0("coalition_options(): no `country`, so the left-right scores are those of ",
                    "the matching parties of ", paste(from, collapse = ", "), " in the party ",
                    "table. Scores compare only within one country: pass `country =`, or give ",
                    "the order with `order =`.")
      inform_once(msg, class = "ggpolsci_score_countries")
    }
    unmatched <- in_act[is.na(idx)]
    score <- pc_table()$left_right[idx]
    # the places, the connected search and `range` rest on these scores
    inform_imputed_left_right(idx)
  } else {
    unmatched <- character()
    score <- as.numeric(match(in_act, order))
  }
  names(score) <- in_act
  act <- place_actors(act, score)

  # messages about places
  inform_tied_places(act, scores = is.null(order))
  if (type == "connected") {
    # a party already named in the not-found message is not named again
    lost <- act$name[!act$excluded & is.na(act$place) & !act$name %in% unmatched]
    if (length(lost) > 0) {
      msg <- if (is.null(order)) {
        paste0("coalition_options(): no left-right score, so left out of connected ",
               "coalitions: ", paste(lost, collapse = ", "), ". To place them, give the ",
               "parties from left to right with `order =`.")
      } else {
        paste0("coalition_options(): not in `order`, so left out of connected ",
               "coalitions: ", paste(lost, collapse = ", "), ". To place them, add them ",
               "to `order`.")
      }
      inform_once(msg, class = "ggpolsci_unscored")
    }
  }

  # 4. the search
  m <- if (type == "connected") {
    search_connected(act, need, max_coalitions)
  } else {
    search_subsets(act, need, minimal = type == "minimal", max_coalitions, type)
  }
  # the smallest winning total (Ruling 12): from the coalitions found for
  # "minimal" and "winning", which hold every minimum one; from the
  # subset-sum table for "connected", which does not see the others
  min_total <- if (type == "connected") {
    smallest_winning_total(act, need)
  } else if (nrow(m) > 0) {
    min(m %*% act$seats)
  } else {
    Inf
  }
  if (nrow(m) == 0) {
    what <- if (type == "connected") "connected coalition" else "coalition of the parties searched"
    msg <- paste0("coalition_options(): no ", what, " reaches the majority (", need, " of ",
                  chamber, " seats), so the result has no rows.")
    if (type == "connected" && is.finite(min_total)) {
      msg <- paste0(msg, " Coalitions that are not connected can win; see `type = \"minimal\"`.")
    }
    if (length(exclude) > 0) {
      msg <- paste0(msg, " Excluded parties hold ", sum(s[lab %in% exclude]), " seats.")
    }
    inform_once(msg, class = "ggpolsci_no_coalition")
  }
  out <- coalition_rows(m, act, need, chamber, scores = is.null(order),
                        min_total = min_total)
  # kept so that autoplot() finds the party colors
  attr(out, "country") <- country_kept
  out
}

# The country as given, for autoplot(): one set for all parties, or one per
# party (a list named by the party)
keep_country <- function(country, n, lab) {
  cty <- tryCatch(row_country(country, n, "coalition_options", what = "rows"),
                  error = function(e) NULL)
  if (is.list(cty) && length(cty) == n && n > 1L) {
    # one code for every row, given for each row, is kept as that one code
    if (length(unique(cty)) == 1L) return(as.character(unlist(cty[[1]], use.names = FALSE)))
    names(cty) <- lab
  }
  cty
}

# "minimal" (the default, when the whole choice vector is passed), "connected"
# or "winning"
check_coalition_type <- function(type) {
  ok <- c("minimal", "connected", "winning")
  if (identical(type, ok)) return("minimal")
  if (is.character(type) && length(type) == 1L && !is.na(type) && type %in% ok) {
    return(type)
  }
  cli::cli_abort(paste0("coalition_options(): `type` must be \"minimal\", ",
                        "\"connected\" or \"winning\"."), call = NULL)
}

# A whole number of 1 or more, or Inf for no cap
check_max_coalitions <- function(x) {
  ok <- is.numeric(x) && length(x) == 1L && !is.na(x) &&
    (is.infinite(x) && x > 0 || (is.finite(x) && abs(x - round(x)) < 1e-8 && x >= 1))
  if (!ok) {
    cli::cli_abort(c("coalition_options(): `max_coalitions` must be a whole number of 1 or more, or Inf.",
                     i = "The default is 5000; Inf means no cap."),
                   class = "ggpolsci_error_max_coalitions", call = NULL)
  }
  if (is.infinite(x)) x else as.numeric(round(x))
}

# Stop when a search found more coalitions than `max`. Called before any row
# is built.
check_coalition_count <- function(n, max, type) {
  if (n <= max) return(invisible(n))
  count <- format(n, big.mark = ",", scientific = FALSE, trim = TRUE)
  cap <- format(max, big.mark = ",", scientific = FALSE, trim = TRUE)
  msg <- paste0("coalition_options(): type \"", type, "\" gives ", count,
                " coalitions, more than `max_coalitions` (", cap, ").")
  use <- if (type == "winning") "Use `type = \"minimal\"`, " else ""
  advice <- paste0(use, if (nzchar(use)) "search " else "Search ",
                   "fewer parties (join some in `blocs` or list them in `exclude`), ",
                   "or raise `max_coalitions`. Each coalition takes one row for each of ",
                   "its members.")
  cli::cli_abort(c("{msg}", i = "{advice}"),
                 class = "ggpolsci_error_too_many_coalitions", call = NULL)
}

# A whole number from 1 to 25 (the search holds one value for each of 2^n sets)
check_max_parties <- function(max_parties) {
  ok <- is.numeric(max_parties) && length(max_parties) == 1L &&
    is.finite(max_parties) && abs(max_parties - round(max_parties)) < 1e-8 &&
    max_parties >= 1 && max_parties <= 25
  if (!ok) {
    cli::cli_abort(c("coalition_options(): `max_parties` must be a whole number from 1 to 25.",
                     i = "Memory doubles with each party searched."),
                   call = NULL)
  }
  as.integer(round(max_parties))
}

# The party column as text: no NA or empty names, each party once
check_party_column <- function(x, col, fn = "coalition_options") {
  pre <- paste0(fn, "(): ")
  if (!(is.character(x) || is.factor(x) || is.numeric(x))) {
    msg <- paste0(pre, "`party` (column `", col, "`) must be text, ",
                  "a factor or numbers.")
    cli::cli_abort("{msg}", call = NULL)
  }
  lab <- as.character(x)
  bad <- which(is.na(lab) | !nzchar(trimws(lab)))
  if (length(bad) > 0) {
    msg <- paste0(pre, "`party` has NA or empty names (column `", col,
                  "`, ", rows_text(bad), ").")
    cli::cli_abort(c("{msg}", i = "Give every party a name."), call = NULL)
  }
  check_no_plus(lab, "`party`", fn)
  dup <- unique(lab[duplicated(lab)])
  if (length(dup) > 0) {
    msg <- paste0(pre, "each party must be listed once in `party` (column `",
                  col, "`); listed more than once: ", paste(dup, collapse = ", "), ".")
    cli::cli_abort(c("{msg}",
                     i = paste0("Add up the seats first, or call ", fn, "() once per election.")),
                   call = NULL)
  }
  lab
}

# The seats column: whole numbers of 0 or more, no NA, at least one seat
check_seats_column <- function(s, col, fn = "coalition_options") {
  pre <- paste0(fn, "(): ")
  if (!is.numeric(s)) {
    msg <- paste0(pre, "`seats` (column `", col, "`) must be numbers.")
    cli::cli_abort("{msg}", call = NULL)
  }
  bad <- which(is.na(s))
  if (length(bad) > 0) {
    msg <- paste0(pre, "`seats` has NA (column `", col, "`, ",
                  rows_text(bad), ").")
    cli::cli_abort(c("{msg}", i = "Give every party its seats; use 0 for none."),
                   call = NULL)
  }
  if (!all(is.finite(s) & s >= 0 & abs(s - round(s)) < 1e-8)) {
    msg <- paste0(pre, "`seats` (column `", col, "`) must be whole ",
                  "numbers of 0 or more.")
    cli::cli_abort(c("{msg}", i = "Pass seat counts, not vote shares."), call = NULL)
  }
  as.numeric(check_seats(s, fn))
}

# Labels join names with " + ", so a name may not contain it
check_no_plus <- function(nm, what, fn = "coalition_options") {
  pre <- paste0(fn, "(): ")
  bad <- unique(nm[grepl(" + ", nm, fixed = TRUE)])
  if (length(bad) > 0) {
    msg <- paste0(pre, "names in ", what, " cannot contain \" + \", ",
                  "which joins names in the labels: ", paste(bad, collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "Rename them, for example with \"/\" or \"-\"."),
                   call = NULL)
  }
  invisible(NULL)
}

# "row 2" or "rows 2, 5 and 7"
rows_text <- function(i) {
  if (length(i) == 1) return(paste0("row ", i))
  shown <- utils::head(i, 5)
  more <- if (length(i) > 5) paste0(" and ", length(i) - 5, " more") else ""
  paste0("rows ", paste(shown, collapse = ", "), more)
}

# Names in `exclude` or `order`: text, no NA, each once, all in the data
check_party_names <- function(v, lab, arg, fn = "coalition_options") {
  pre <- paste0(fn, "(): ")
  if (is.null(v)) return(NULL)
  if (is.factor(v)) v <- as.character(v)
  if (!is.character(v) && !is.numeric(v)) {
    msg <- paste0(pre, "`", arg, "` must be party names.")
    cli::cli_abort("{msg}", call = NULL)
  }
  v <- as.character(v)
  if (anyNA(v)) {
    msg <- paste0(pre, "`", arg, "` has NA.")
    cli::cli_abort("{msg}", call = NULL)
  }
  dup <- unique(v[duplicated(v)])
  if (length(dup) > 0) {
    msg <- paste0(pre, "`", arg, "` lists a party more than once: ",
                  paste(dup, collapse = ", "), ".")
    cli::cli_abort("{msg}", call = NULL)
  }
  miss <- setdiff(v, lab)
  if (length(miss) > 0) {
    msg <- paste0(pre, "`", arg, "` has parties not in `party`: ",
                  paste(miss, collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "Use the party names as they are written in `data`."),
                   call = NULL)
  }
  v
}

# A named list of party names; each member in the data and in one bloc only;
# a bloc name is not the name of a party outside the bloc
check_blocs <- function(blocs, lab, fn = "coalition_options") {
  pre <- paste0(fn, "(): ")
  if (is.null(blocs)) return(list())
  nm <- names(blocs)
  ok <- is.list(blocs) && length(blocs) > 0 && !is.null(nm) && !anyNA(nm) &&
    all(nzchar(trimws(nm))) && !anyDuplicated(nm) &&
    all(vapply(blocs, function(b) {
      (is.character(b) || is.factor(b)) && length(b) > 0 && !anyNA(b)
    }, logical(1)))
  if (!ok) {
    cli::cli_abort(c(paste0(pre, "`blocs` must be a list of party names ",
                            "with a different name for each bloc."),
                     i = "For example, `blocs = list(\"CDU/CSU\" = c(\"CDU\", \"CSU\"))`."),
                   call = NULL)
  }
  check_no_plus(nm, "`blocs`", fn)
  blocs <- lapply(blocs, function(b) unique(as.character(b)))
  members <- unlist(blocs, use.names = FALSE)
  miss <- setdiff(members, lab)
  if (length(miss) > 0) {
    msg <- paste0(pre, "`blocs` has parties not in `party`: ",
                  paste(miss, collapse = ", "), ".")
    cli::cli_abort(c("{msg}", i = "Use the party names as they are written in `data`."),
                   call = NULL)
  }
  twice <- unique(members[duplicated(members)])
  if (length(twice) > 0) {
    msg <- paste0(pre, "a party can be in one bloc only: ",
                  paste(twice, collapse = ", "), ".")
    cli::cli_abort("{msg}", call = NULL)
  }
  for (b in nm) {
    if (b %in% setdiff(lab, blocs[[b]])) {
      msg <- paste0(pre, "the bloc name ", b, " is the name of a ",
                    "party outside the bloc.")
      cli::cli_abort(c("{msg}", i = "Give the bloc another name."), call = NULL)
    }
  }
  blocs
}

# The members of the search: one per bloc (named after it) and one per party
# outside a bloc. Parties with 0 seats are dropped, and so is a bloc with no
# seats.
coalition_actors <- function(lab, s, blocs, exclude) {
  members <- blocs
  rest <- setdiff(lab, unlist(blocs, use.names = FALSE))
  members <- c(members, stats::setNames(as.list(rest), rest))
  members <- lapply(members, function(p) p[s[match(p, lab)] > 0])
  members <- members[lengths(members) > 0]
  seats <- vapply(members, function(p) sum(s[match(p, lab)]), numeric(1))
  excluded <- vapply(members, function(p) all(p %in% exclude), logical(1))
  list(name = names(members), members = unname(members),
       member_seats = unname(lapply(members, function(p) s[match(p, lab)])),
       seats = unname(seats), excluded = unname(excluded))
}

# Give each actor its place (a bloc: the seat-weighted mean of its members'
# places; NA when a member has none) and the lowest and highest score of its
# member parties, then sort the actors: placed ones by place and then name,
# the rest by name. `line` is the position on the left-right line.
place_actors <- function(act, score) {
  place <- vapply(seq_along(act$members), function(k) {
    v <- score[act$members[[k]]]
    w <- act$member_seats[[k]]
    if (anyNA(v)) NA_real_ else round(sum(v * w) / sum(w), 10)
  }, numeric(1))
  lo <- vapply(act$members, function(p) min(score[p]), numeric(1))
  hi <- vapply(act$members, function(p) max(score[p]), numeric(1))
  o <- order(is.na(place), place, act$name, method = "radix")
  act <- lapply(act, function(v) v[o])
  act$place <- place[o]
  act$lo <- lo[o]
  act$hi <- hi[o]
  act$line <- ifelse(is.na(act$place), NA_integer_, cumsum(!is.na(act$place)))
  act
}

# One message naming parties (or blocs) on the same place
inform_tied_places <- function(act, scores) {
  ok <- !is.na(act$place)
  if (sum(ok) < 2) return(invisible(NULL))
  p <- act$place[ok]
  nm <- act$name[ok]
  tied <- unique(p[duplicated(p)])
  if (length(tied) == 0) return(invisible(NULL))
  groups <- vapply(tied, function(v) {
    paste0(paste(nm[p == v], collapse = " = "), " (", format(v), ")")
  }, character(1))
  what <- if (scores) "left-right score" else "place in `order`"
  msg <- paste0("coalition_options(): same ", what, ": ", paste(groups, collapse = "; "),
                ". The tie is broken by name, which sets the order in labels and the ",
                "neighbors for \"connected\".")
  inform_once(msg, class = "ggpolsci_tied_scores")
  invisible(NULL)
}

# Coalitions as a logical matrix, one row per coalition and one column per
# actor. "minimal" and "winning": every set of the actors not excluded, as
# bit masks.
search_subsets <- function(act, need, minimal, max_coalitions = Inf, type = "winning") {
  ids <- which(!act$excluded)
  k <- length(ids)
  out <- matrix(FALSE, 0, length(act$name))
  if (k == 0) return(out)
  masks <- seq_len(2^k - 1)
  tot <- numeric(length(masks))
  low <- rep(Inf, length(masks))
  for (j in seq_len(k)) {
    has <- bitwAnd(masks, bitwShiftL(1L, j - 1L)) != 0
    st <- act$seats[ids[j]]
    tot <- tot + st * has
    low[has] <- pmin(low[has], st)
  }
  keep <- tot >= need
  if (minimal) keep <- keep & tot - low < need
  check_coalition_count(sum(keep), max_coalitions, type)
  masks <- masks[keep]
  out <- matrix(FALSE, length(masks), length(act$name))
  for (j in seq_len(k)) {
    out[, ids[j]] <- bitwAnd(masks, bitwShiftL(1L, j - 1L)) != 0
  }
  out
}

# "connected": runs of neighbors on the line (placed actors, in place order).
# Excluded actors stay on the line and split it. A run is kept when it wins
# and dropping either end loses.
search_connected <- function(act, need, max_coalitions = Inf) {
  line <- which(!is.na(act$line))
  na <- length(act$name)
  runs <- list()
  seg_id <- cumsum(act$excluded[line])
  for (g in unique(seg_id[!act$excluded[line]])) {
    seg <- line[seg_id == g & !act$excluded[line]]
    st <- act$seats[seg]
    for (i in seq_along(seg)) {
      tot <- cumsum(st[i:length(seg)])
      j <- i - 1L + seq_along(tot)
      ok <- tot >= need & tot - st[i] < need & tot - st[j] < need
      for (jj in j[ok]) runs[[length(runs) + 1]] <- seg[i:jj]
    }
  }
  check_coalition_count(length(runs), max_coalitions, "connected")
  out <- matrix(FALSE, length(runs), na)
  for (r in seq_along(runs)) out[r, runs[[r]]] <- TRUE
  out
}

# The smallest number of seats that some set of the actors not excluded holds
# and that reaches `need` (a subset-sum table over all those actors, placed or
# not); Inf when none
smallest_winning_total <- function(act, need) {
  st <- act$seats[!act$excluded]
  if (sum(st) < need) return(Inf)
  # every total is a multiple of the gcd g of the seats, so work in units of
  # g: a total reaches `need` exactly when it reaches ceiling(need / g) units
  g <- Reduce(gcd_whole, st)
  st <- st / g
  need_g <- need %/% g + (need %% g > 0)
  top <- sum(st)
  reach <- logical(top + 1)
  reach[1] <- TRUE
  for (v in st) {
    reach <- reach | c(rep(FALSE, v), reach[seq_len(top + 1 - v)])
  }
  (min(which(reach[(need_g + 1):(top + 1)])) + need_g - 1) * g
}

# Greatest common divisor of two whole numbers (stored as doubles, exact up
# to 2^53)
gcd_whole <- function(a, b) {
  while (b > 0) {
    r <- a %% b
    a <- b
    b <- r
  }
  a
}

# The output: one row per coalition and member party
coalition_rows <- function(m, act, need, chamber, scores, min_total) {
  nc <- nrow(m)
  tot <- numeric(nc)
  low <- rep(Inf, nc)
  first <- rep(Inf, nc)
  last <- rep(-Inf, nc)
  unplaced <- logical(nc)
  lo <- rep(Inf, nc)
  hi <- rep(-Inf, nc)
  for (j in seq_along(act$name)) {
    has <- m[, j]
    if (!any(has)) next
    tot[has] <- tot[has] + act$seats[j]
    low[has] <- pmin(low[has], act$seats[j])
    if (is.na(act$line[j])) {
      unplaced[has] <- TRUE
    } else {
      first[has] <- pmin(first[has], act$line[j])
      last[has] <- pmax(last[has], act$line[j])
    }
    lo[has] <- pmin(lo[has], act$lo[j])
    hi[has] <- pmax(hi[has], act$hi[j])
  }
  n_parties <- as.integer(rowSums(m))
  minimal <- tot - low < need
  connected <- ifelse(unplaced, NA, last - first + 1 == n_parties)
  rng <- if (scores) hi - lo else rep(NA_real_, nc)
  is_min <- minimal & tot == min_total

  cells <- which(m, arr.ind = TRUE)
  cells <- cells[order(cells[, 1], cells[, 2], method = "radix"), , drop = FALSE]
  label <- character(nc)
  if (nc > 0) {
    parts <- split(act$name[cells[, 2]], factor(cells[, 1], levels = seq_len(nc)))
    label <- vapply(parts, paste, character(1), collapse = " + ", USE.NAMES = FALSE)
  }
  co_order <- order(tot, label, method = "radix")
  rank <- integer(nc)
  rank[co_order] <- seq_len(nc)
  cells <- cells[order(rank[cells[, 1]], cells[, 2], method = "radix"), , drop = FALSE]

  per <- lengths(act$members)[cells[, 2]]
  row_co <- rep(cells[, 1], per)
  party <- as.character(unlist(act$members[cells[, 2]], use.names = FALSE))
  seats <- as.numeric(unlist(act$member_seats[cells[, 2]], use.names = FALSE))
  party_levels <- as.character(unlist(act$members[!act$excluded], use.names = FALSE))
  out <- data.frame(
    coalition = factor(label[row_co], levels = label[co_order]),
    label = label[row_co],
    party = factor(party, levels = party_levels),
    seats = seats,
    total_seats = tot[row_co],
    chamber_seats = rep(as.numeric(chamber), length(row_co)),
    need = rep(as.numeric(need), length(row_co)),
    seats_over_majority = tot[row_co] - need,
    oversized = !minimal[row_co],
    n_parties = n_parties[row_co],
    range = rng[row_co],
    is_minimal_winning = minimal[row_co],
    is_connected = connected[row_co],
    is_minimum = is_min[row_co],
    stringsAsFactors = FALSE
  )
  rownames(out) <- NULL
  class(out) <- c("ggpolsci_coalitions", "data.frame")
  out
}

# Prints a one-line summary (the number of coalitions and the smallest
# winning one) above the table. Without the coalition columns, for example
# after `[` or a dplyr verb dropped them, the table prints as a data frame.
#' @rdname coalition_options
#' @param x A result of `coalition_options()`, to print. It prints a one-line
#'   summary, such as "2 coalitions; minimum: SPD + CDU/CSU (328 seats)", above
#'   the table. `as.data.frame()`, `[`, `nrow()` and dplyr verbs work on it as
#'   on any data frame.
#' @param ... Passed on to the data frame print method.
#' @export
print.ggpolsci_coalitions <- function(x, ...) {
  need <- c("coalition", "label", "total_seats", "is_minimum")
  if (all(need %in% names(x))) {
    plain <- as.data.frame(x)
    n <- length(unique(as.character(plain$coalition)))
    line <- paste0(n, if (n == 1) " coalition" else " coalitions")
    low <- plain[plain$is_minimum %in% TRUE, , drop = FALSE]
    if (nrow(low) > 0) {
      lab <- unique(as.character(low$label))
      seats <- format(low$total_seats[1], big.mark = ",", trim = TRUE)
      line <- paste0(line, "; minimum: ", paste(lab, collapse = "; "),
                     " (", seats, " seats)")
    }
    cat(line, "\n", sep = "")
  }
  NextMethod()
}
