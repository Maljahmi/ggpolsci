#' Look up parties in the party table
#'
#' Finds the rows of the party table that match names or IDs. Names are
#' compared with the short, English and native names and with each alias,
#' first exactly and then after folding case, accents and punctuation. The
#' names in the table are in Latin letters (Party Facts romanizes other
#' scripts), so type the romanized name. Text in another script is compared
#' exactly, apart from case.
#'
#' With `by = "auto"`, numbers are read as Party Facts IDs and text (including
#' factors and digit strings such as `"9001"`) as names. For ParlGov or
#' Manifesto IDs, or for IDs stored as text, say so with `by`.
#'
#' If one value matches two or more parties, the function stops and names
#' each party. Pass `country` or use IDs to settle it. Common English words
#' such as "Democrats" or "Republicans" match the US parties unless `country`
#' is given, so pass `country` for other countries' parties.
#'
#' Some aliases name an older party that ParlGov counts as the same party as
#' a newer one, such as UMP for The Republicans (France) or PdL for Forza
#' Italia. The lookup then returns the newer party's row and Party Facts ID;
#' the notes on those rows give the older party's Party Facts ID.
#'
#' Values that match no party get an `NA` row, and one message lists them.
#' When a name is close to names in the table (of the same countries, or of
#' all countries without `country`), the message asks "Did you mean" and
#' gives up to three. A name that holds the value as a whole word is
#' suggested only when `country` is given. The same message is shown once
#' per session. A message hidden with `suppressMessages()` or the knitr chunk
#' option `message = FALSE` also counts as shown. To see the messages again,
#' set `options(rlib_message_verbosity = "verbose")`, which shows each
#' message every time.
#'
#' @param x Party names or IDs. A vector of text, a factor or numbers.
#' @param country Optional ISO 3166 alpha-3 country codes (for example
#'   `"GBR"`) that limit the search. One code applies to every value of `x`.
#'   A vector with one code per value applies each code to its own value (`NA`
#'   searches all countries), so a bare data frame column and `df$col` behave
#'   the same. To search a set of countries, give a `list()`: a list of length
#'   1 holds one set for every value, and a list with one entry per value
#'   holds one set per value, such as `list("GBR", c("DEU", "AUT"))`. Any other
#'   length is an error of class `ggpolsci_error_country_length`. The party
#'   scales ([scale_fill_party()] and [scale_color_party()]) and the labeller of
#'   [label_party()] work
#'   differently: there a vector of codes is a set for the whole plot.
#' @param by What `x` holds: `"auto"`, `"partyfacts"`, `"parlgov"`,
#'   `"manifesto"` or `"name"`.
#' @return A data frame with an `input` column (a copy of `x`) followed by the
#'   columns of the party table, one row per element of `x`. A value with no
#'   match gets a row of `NA`.
#' @seealso [party_colors()], [add_party_colors()], [party_factor()]
#' @examples
#' party_lookup(c("Lab", "Con"), country = "GBR")
#' party_lookup(c("CDU", "SPD"), country = "DEU")$name_english
#' @export
party_lookup <- function(x, country = NULL, by = "auto") {
  country <- row_country(country, length(x), "party_lookup")
  idx <- match_parties(x, country = country, by = by)
  inform_unmatched(unmatched_values(x, idx), "party_lookup",
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, idx, country, by))
  tbl <- pc_table()
  out <- tbl[idx, intersect(party_table_columns(), names(tbl)), drop = FALSE]
  rownames(out) <- NULL
  input <- if (is.null(x)) character() else if (is.factor(x)) as.character(x) else x
  data.frame(input = input, out, stringsAsFactors = FALSE)
}

#' Factor of parties ordered from left to right
#'
#' Turns party names or IDs into a factor whose levels run from the lowest
#' `left_right` score to the highest. Parties with no score, or with no match,
#' come last in alphabetical order. `NA` stays `NA`.
#'
#' When a party's score is its family's value, not an expert score (see
#' `left_right_source` in [party_table]), the order of that party may not be
#' meaningful, and a message says so once per session for each set of parties (class
#' `ggpolsci_message_imputed_left_right`). The party scales with
#' `order = "left_right"` and [coalition_options()] give the same message.
#'
#' The order follows the scores of [party_table], which are ParlGov's expert
#' scores for the parties it covers; parties within about 0.5 points of each
#' other are not meaningfully ordered (for example, the Liberal Democrats sit
#' just left of Labour in the UK).
#'
#' @inheritParams party_lookup
#' @return A factor with the same length as `x`. The levels are the values of
#'   `x` as text.
#' @seealso [party_lookup()]
#' @examples
#' party_factor(c("Con", "Lab", "LD"), country = "GBR")
#' @export
party_factor <- function(x, country = NULL, by = "auto") {
  country <- row_country(country, length(x), "party_factor")
  idx <- match_parties(x, country = country, by = by)
  inform_unmatched(unmatched_values(x, idx), "party_factor",
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, idx, country, by))
  lv <- order_left_right(x, country, by, idx = idx)
  factor(as.character(x), levels = lv)
}

#' Sort the distinct values of `x` by `left_right`, lowest first
#'
#' Values with no score or no match come last, in alphabetical order.
#' Returns the values as text. Gives no not-found message. `idx` can hold the
#' matched table rows of `x` (one per element, from match_parties()), so that
#' a country given per value is respected; a value that repeats takes the
#' score of its first row.
#' @noRd
order_left_right <- function(x, country = NULL, by = "auto", fn = NULL, idx = NULL) {
  if (is.factor(x)) x <- as.character(x)
  keep <- !is.na(x) & !duplicated(as.character(x))
  x <- x[keep]
  if (length(x) == 0) return(character())
  idx <- if (is.null(idx)) {
    match_parties(x, country = country, by = by, fn = fn)
  } else {
    idx[keep]
  }
  score <- pc_table()$left_right[idx]
  inform_imputed_left_right(idx)
  lab <- as.character(x)
  scored <- which(!is.na(score))
  scored <- scored[order(score[scored], lab[scored], method = "radix")]
  rest <- setdiff(seq_along(lab), scored)
  rest <- rest[order(lab[rest], method = "radix")]
  lab[c(scored, rest)]
}

# Message once per session when the order or the range rests on a left-right
# score that is not an expert score (`left_right_source` is "parlgov_family"
# or another source than "parlgov_expert"). `idx` holds the matched table
# rows; a row with no score does not count, it is not on the line.
inform_imputed_left_right <- function(idx) {
  tbl <- pc_table()
  src <- tbl[["left_right_source"]]
  if (is.null(src)) return(invisible(FALSE))
  idx <- unique(idx[!is.na(idx)])
  idx <- idx[!is.na(tbl$left_right[idx]) & !is.na(src[idx]) & src[idx] != "parlgov_expert"]
  if (length(idx) == 0) return(invisible(FALSE))
  nm <- tbl$name_short[idx]
  nm <- nm[order(nm, method = "radix")]
  shown <- if (length(nm) > 6) {
    paste0(paste(nm[1:6], collapse = ", "), " and ", length(nm) - 6, " more")
  } else {
    paste(nm, collapse = ", ")
  }
  msg <- if (length(idx) == 1) {
    paste0("1 party (", shown, ") has a family-level left-right score, not an expert ",
           "score; its order may not be meaningful.")
  } else {
    paste0(length(idx), " parties (", shown, ") have family-level left-right scores, ",
           "not expert scores; their order may not be meaningful.")
  }
  inform_once(msg, class = "ggpolsci_message_imputed_left_right")
}

# Values of `x` that found no party, as text (NA values are skipped)
unmatched_values <- function(x, idx) {
  ch <- as.character(x)
  ch[is.na(idx) & !is.na(x) & nzchar(trimws(ch))]
}

# Show the "look like IDs" hint only when digit text was read as names
ids_hint <- function(x, by) {
  identical(by, "auto") && !is.numeric(x)
}

#' Message once about values that matched no party
#'
#' The same message (same function and values) is shown once per session.
#'
#' @param values The unmatched values, as text.
#' @param fn The exported function the user called.
#' @param noun Singular and plural word for the count.
#' @param ids_hint Whether to suggest `by = "partyfacts"` when every value is
#'   all digits.
#' @param hint A closing sentence that replaces the default one, or `NULL`.
#' @param suggest A list from party_suggestions(): close names for some of
#'   the values.
#' @noRd
inform_unmatched <- function(values, fn, noun = c("party", "parties"),
                             ids_hint = TRUE, hint = NULL, suggest = list()) {
  values <- unique(values)
  n <- length(values)
  if (n == 0) return(invisible(NULL))
  word <- if (n == 1) noun[1] else noun[2]
  end <- if (!is.null(hint)) {
    hint
  } else if (ids_hint && all(grepl("^[0-9]+$", values))) {
    "They look like IDs; pass `by = \"partyfacts\"`."
  } else {
    "Check the spelling; ?party_table says which parties are included."
  }
  msg <- paste0(fn, "(): ", n, " ", word, " not found: ",
                paste(values, collapse = ", "), ". ",
                did_you_mean_text(values, suggest), end)
  # once per session for each distinct message; one line, so fixed phrases
  # such as `by = "partyfacts"` are not split
  inform_once(msg, class = "ggpolsci_unmatched")
  invisible(NULL)
}

# "Did you mean "Labour"? " for one value, "For Labor, did you mean "Labour"? "
# for each of several values; "" when there is nothing to suggest
did_you_mean_text <- function(values, suggest) {
  suggest <- suggest[intersect(values, names(suggest))]
  if (length(suggest) == 0) return("")
  quoted <- vapply(suggest, function(s) {
    s <- paste0("\"", s, "\"")
    if (length(s) == 1) s else paste(paste(s[-length(s)], collapse = ", "), "or", s[length(s)])
  }, character(1))
  if (length(values) == 1) return(paste0("Did you mean ", quoted, "? "))
  paste0(paste0("For ", names(suggest), ", did you mean ", quoted, "?",
                collapse = " "), " ")
}

#' Close names for values that matched no party
#'
#' Only for names (not IDs). Each value is compared with the names of the
#' parties in its own countries, or of all countries when it has none. Gives
#' up to `n` names per value, at most one per party. The whole-word rule of
#' close_names() is used only for values with a country: without one, a
#' generic word such as "Independent" or "Party" would bring up parties of
#' other countries. ParlGov's catch-all rows (short names that start with
#' "d-", such as France's "other left") are never suggested.
#' @return A named list: for each value text with suggestions, the names.
#' @noRd
party_suggestions <- function(x, idx, country = NULL, by = "auto", n = 3) {
  if (is.factor(x)) x <- as.character(x)
  names_used <- identical(by, "name") || (identical(by, "auto") && !is.numeric(x))
  if (!names_used) return(list())
  miss <- which(is.na(idx) & !is.na(x) & nzchar(trimws(as.character(x))))
  if (length(miss) == 0) return(list())
  tbl <- pc_table()
  cty <- country_per_row(country, length(x), tbl, "party_lookup")
  keys <- name_keys(tbl)
  keys <- keys[!catch_all_rows(tbl)[keys$row], , drop = FALSE]
  key_country <- tbl$country[keys$row]
  out <- list()
  seen <- character()
  for (i in miss) {
    v <- as.character(x[i])
    if (v %in% seen) next
    seen <- c(seen, v)
    set <- cty$sets[[cty$id[i]]]
    ok <- if (is.null(set)) rep(TRUE, nrow(keys)) else key_country %in% set
    s <- close_names(v, keys[ok, , drop = FALSE], n, words = !is.null(set))
    if (length(s) > 0) out[[v]] <- s
  }
  out
}

# ParlGov's catch-all rows, such as "other left": short names that start
# with "d-"
catch_all_rows <- function(tbl) {
  !is.na(tbl$name_short) & startsWith(tbl$name_short, "d-")
}

#' Names in `keys` (from name_keys()) close to `v`
#'
#' Close means an edit distance between the folded texts of at most one
#' change per 4 letters of the value, and at most 3: none for values of up to
#' 3 letters (short names are too close to many others), 1 for 4 to 7, 2 for 8
#' to 11. A name that holds the whole value as words (a value of 4 or more
#' letters) comes after those, when `words` is `TRUE`. Text of digits only
#' gets no suggestions.
#' @noRd
close_names <- function(v, keys, n = 3, words = TRUE) {
  f <- fold_text(v)
  if (is.na(f) || nchar(f) < 4 || grepl("^[0-9 ]+$", f) || nrow(keys) == 0) {
    return(character())
  }
  limit <- min(3, nchar(f) %/% 4)
  d <- drop(utils::adist(f, keys$folded))
  whole <- words & nchar(f) >= 4 &
    grepl(paste0(" ", f, " "), paste0(" ", keys$folded, " "), fixed = TRUE)
  score <- ifelse(d <= limit, d, ifelse(whole, limit + 1, NA))
  keep <- which(!is.na(score) & d > 0)
  if (length(keep) == 0) return(character())
  keep <- keep[order(score[keep], nchar(keys$text[keep]), keys$text[keep],
                     method = "radix")]
  keep <- keep[!duplicated(keys$row[keep])]
  utils::head(unique(keys$text[keep]), n)
}

#' Match names or IDs to rows of the party table
#'
#' `country` is `NULL` (search everywhere), a character vector (a set used
#' for every value) or a list with one entry per value (`NULL` or `NA` for
#' all countries). Gives no not-found message; stops on ambiguous matches and
#' unknown country codes (with `on_ambiguous = "mark"` an ambiguous match gives
#' `NA` and the rows go in the attribute `ambiguous`). `fn` names the exported function in errors (default:
#' the caller's name).
#' @return Integer row numbers in `pc_table()`, `NA` for no match.
#' @noRd
match_parties <- function(x, country = NULL, by = "auto",
                          call = rlang::caller_env(), fn = NULL, hint = NULL,
                          on_ambiguous = c("abort", "mark")) {
  on_ambiguous <- match.arg(on_ambiguous)
  if (is.null(fn)) fn <- call_fn_name(call)
  by <- check_by(by, fn)
  tbl <- pc_table()
  if (is.factor(x)) x <- as.character(x)
  n <- length(x)
  cty <- country_per_row(country, n, tbl, fn)

  id_col <- switch(by, partyfacts = "partyfacts_id", parlgov = "parlgov_id",
                   manifesto = "manifesto_id", NULL)
  if (is.null(id_col) && by == "auto" && is.numeric(x)) id_col <- "partyfacts_id"

  if (is.null(id_col)) {
    vals <- as.character(x)
    keys <- name_keys(tbl)
  } else {
    vals <- id_values(x)
  }

  key <- paste(vals, cty$id, sep = "\r")
  usable <- !is.na(vals) & nzchar(vals)
  first <- which(usable & !duplicated(key))

  found <- vector("list", length(first))
  ambiguous <- list()
  for (k in seq_along(first)) {
    i <- first[k]
    set <- cty$sets[[cty$id[i]]]
    in_country <- if (is.null(set)) rep(TRUE, nrow(tbl)) else tbl$country %in% set
    hits <- if (is.null(id_col)) {
      match_name(vals[i], keys, in_country)
    } else {
      which(in_country & !is.na(tbl[[id_col]]) & tbl[[id_col]] == vals[i])
    }
    if (length(hits) == 1) {
      found[[k]] <- hits
    } else if (length(hits) > 1) {
      ambiguous[[length(ambiguous) + 1]] <- list(value = as.character(x)[i], rows = hits,
                                                  key = key[i])
    }
  }
  if (length(ambiguous) > 0 && on_ambiguous == "abort") {
    abort_ambiguous(ambiguous, tbl, fn, hint = hint)
  }

  res <- vapply(found, function(h) if (is.null(h)) NA_integer_ else h, 1L)
  out <- res[match(key, key[first])]
  out[!usable] <- NA_integer_
  if (on_ambiguous == "mark") {
    # the table rows of an ambiguous match, for each element (else NULL)
    rows <- vector("list", n)
    for (a in ambiguous) rows[key == a$key & usable] <- list(a$rows)
    attr(out, "ambiguous") <- rows
  }
  out
}

# Name of the exported function that called match_parties(). Inside lapply()
# the caller is FUN, so later tasks pass `call =` explicitly.
call_fn_name <- function(call) {
  cl <- tryCatch(rlang::frame_call(call), error = function(e) NULL)
  nm <- if (is.null(cl)) NULL else tryCatch(rlang::call_name(cl), error = function(e) NULL)
  if (is.null(nm) || is.na(nm)) "party_lookup" else nm
}

check_by <- function(by, fn) {
  ok <- c("auto", "partyfacts", "parlgov", "manifesto", "name")
  if (!is.character(by) || length(by) != 1 || is.na(by) || !by %in% ok) {
    msg <- paste0(fn, "(): `by` must be one of ",
                  paste0("\"", ok, "\"", collapse = ", "), ".")
    cli::cli_abort("{msg}", call = NULL)
  }
  by
}

# The `country` argument of the row-wise functions, for `n` values. NULL stays
# NULL. One code (or a list of length 1) applies to every value; a vector or a
# list with one entry per value applies per value; any other length is an
# error. Returns what country_per_row() reads: NULL, a character vector (one
# set for every value) or a list with one entry per value.
row_country <- function(country, n, fn, what = "values") {
  if (is.null(country)) return(NULL)
  if (is.factor(country)) country <- as.character(country)
  len <- length(country)
  if (is.list(country)) {
    if (len == 1L) return(as.character(unlist(country[[1]], use.names = FALSE)))
    if (len == n) return(country)
  } else {
    if (len == 1L) return(country)
    if (len == n) return(as.list(clean_codes(country)))
  }
  msg <- paste0(fn, "(): `country` has length ", len, ", but there ",
                if (n == 1L) "is 1 value" else paste0("are ", n, " ", what), ".")
  cli::cli_abort(c("{msg}",
                   i = paste0("Give one code (for every value), one code per value, ",
                              "or a list() of country sets: one set for every ",
                              "value, or one per value.")),
                 class = "ggpolsci_error_country_length", call = NULL)
}

# Clean country codes: trimmed, upper case, blank becomes NA
clean_codes <- function(x) {
  x <- toupper(trimws(as.character(x)))
  x[!is.na(x) & !nzchar(x)] <- NA_character_
  x
}

# Country sets for the values of x. Returns the distinct sets and, for each
# value, the number of its set (a NULL set means all countries). `country` is
# NULL, a character vector (one shared set) or a list with one entry per value.
country_per_row <- function(country, n, tbl, fn) {
  if (is.null(country)) {
    out <- list(sets = list(NULL), id = rep(1L, n))
  } else if (is.list(country)) {
    if (length(country) != n) {
      msg <- paste0(fn, "(): `country` must have one entry per value.")
      cli::cli_abort("{msg}", call = NULL)
    }
    len <- lengths(country)
    if (all(len <= 1L)) {
      codes <- rep(NA_character_, n)
      one <- len == 1L
      codes[one] <- clean_codes(unlist(country[one], use.names = FALSE))
      u <- unique(codes)
      out <- list(sets = lapply(u, function(z) if (is.na(z)) NULL else z),
                  id = match(codes, u))
    } else {
      sets <- lapply(country, function(cs) {
        cs <- unique(clean_codes(cs))
        cs <- cs[!is.na(cs)]
        if (length(cs) == 0) NULL else cs
      })
      key <- vapply(sets, paste, "", collapse = ",")
      u <- which(!duplicated(key))
      out <- list(sets = sets[u], id = match(key, key[u]))
    }
  } else {
    cs <- unique(clean_codes(country))
    cs <- cs[!is.na(cs)]
    out <- list(sets = list(if (length(cs) == 0) NULL else cs), id = rep(1L, n))
  }
  check_countries(unique(unlist(out$sets)), tbl, fn)
  out
}

# Stop on a code that is not three letters, or not covered by the data
check_countries <- function(codes, tbl, fn) {
  known <- unique(c(v1_countries(), tbl$country))
  bad <- setdiff(codes, known)
  if (length(bad) == 0) return(invisible())
  badform <- bad[!grepl("^[A-Z]{3}$", bad)]
  if (length(badform) > 0) {
    msg <- paste0(fn, "(): unknown country code: ", paste(badform, collapse = ", "),
                  ". Use ISO 3166 alpha-3 codes, for example \"GBR\".")
  } else {
    msg <- paste0(fn, "(): no parties for country code ", paste(bad, collapse = ", "),
                  ". Codes are ISO 3166 alpha-3, such as \"DEU\" for Germany; ",
                  "?party_table lists the countries covered.")
  }
  cli::cli_abort("{msg}", call = NULL)
}

# One row per (party, name) pair over short, English and native names and
# aliases. The keys of the last table are kept for the session, because every
# lookup asks for them; a different table (for example in a test) builds its
# own.
name_keys_cache <- new.env(parent = emptyenv())
name_keys <- function(tbl) {
  if (!is.null(name_keys_cache$tbl) && identical(tbl, name_keys_cache$tbl)) {
    return(name_keys_cache$keys)
  }
  keys <- build_name_keys(tbl)
  name_keys_cache$tbl <- tbl
  name_keys_cache$keys <- keys
  keys
}

build_name_keys <- function(tbl) {
  parts <- list(tbl$name_short, tbl$name_english, tbl$name_native)
  rows <- rep(seq_len(nrow(tbl)), 3)
  text <- unlist(parts, use.names = FALSE)
  al <- strsplit(ifelse(is.na(tbl$aliases), "", tbl$aliases), " | ", fixed = TRUE)
  rows <- c(rows, rep(seq_len(nrow(tbl)), lengths(al)))
  text <- c(text, trimws(unlist(al, use.names = FALSE)))
  keep <- !is.na(text) & nzchar(text)
  rows <- rows[keep]
  text <- text[keep]
  data.frame(row = rows, text = text, folded = fold_text(text),
             stringsAsFactors = FALSE)
}

# Exact text first, then folded text; returns table row numbers
match_name <- function(v, keys, in_country) {
  ok <- in_country[keys$row]
  hit <- unique(keys$row[ok & keys$text == v])
  if (length(hit) > 0) return(hit)
  f <- fold_text(v)
  if (is.na(f) || !nzchar(f)) return(integer())
  unique(keys$row[ok & keys$folded == f])
}

# IDs as integers; text must be all digits, numbers must be whole
id_values <- function(x) {
  if (is.numeric(x)) {
    v <- ifelse(!is.na(x) & x == round(x), x, NA_real_)
  } else {
    s <- trimws(as.character(x))
    v <- suppressWarnings(as.numeric(ifelse(grepl("^[0-9]+$", s), s, NA_character_)))
  }
  out <- rep(NA_character_, length(v))
  out[!is.na(v)] <- format(v[!is.na(v)], scientific = FALSE, trim = TRUE)
  out
}

abort_ambiguous <- function(ambiguous, tbl, fn, hint = NULL) {
  # braces in names must not be read as glue
  esc <- function(s) gsub("}", "}}", gsub("{", "{{", s, fixed = TRUE), fixed = TRUE)
  # "PC: Communist Party of Chile (Partido Comunista de Chile), CHL, Party Facts ID 162"
  describe <- function(r) {
    ok <- function(v) !is.na(v) & nzchar(trimws(v))
    vapply(r, function(i) {
      eng <- tbl$name_english[i]
      nat <- tbl$name_native[i]
      nm <- if (ok(eng)) eng else NA_character_
      if (ok(nat) && !(ok(eng) && tolower(nat) == tolower(eng))) {
        nm <- if (is.na(nm)) nat else paste0(nm, " (", nat, ")")
      }
      first <- if (ok(tbl$name_short[i])) {
        if (is.na(nm)) tbl$name_short[i] else paste0(tbl$name_short[i], ": ", nm)
      } else nm
      parts <- c(first,
                 if (ok(tbl$country[i])) tbl$country[i],
                 if (!is.na(tbl$partyfacts_id[i])) paste("Party Facts ID", tbl$partyfacts_id[i]))
      paste(parts, collapse = ", ")
    }, character(1))
  }
  one <- length(ambiguous) == 1
  lines <- character()
  for (a in ambiguous) {
    head <- paste0("\"", a$value, "\" matches ", length(a$rows), " parties:")
    if (one) head <- paste0(fn, "(): ", head)
    lines <- c(lines, stats::setNames(esc(head), if (one) "" else "*"),
               stats::setNames(esc(describe(a$rows)), rep(" ", length(a$rows))))
  }
  if (!one) {
    top <- paste0(fn, "(): ", length(ambiguous), " values match more than one party.")
    lines <- c(stats::setNames(esc(top), ""), lines)
  }
  same <- all(vapply(ambiguous, function(a) length(unique(tbl$country[a$rows])) == 1, NA))
  # a caller can give its own hint, as a function of `same`
  hint <- if (is.function(hint)) {
    hint(same)
  } else if (same) {
    "Use IDs with `by = \"partyfacts\"`."
  } else {
    "Pass `country =`, or use IDs with `by = \"partyfacts\"`."
  }
  cli::cli_abort(c(lines, i = hint), call = NULL)
}
