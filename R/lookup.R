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
#'   `"GBR"`). One or more codes limit the search to those countries for every
#'   value in `x`.
#' @param by What `x` holds: `"auto"`, `"partyfacts"`, `"parlgov"`,
#'   `"manifesto"` or `"name"`.
#' @return A data frame with an `input` column (a copy of `x`) followed by the
#'   columns of the party table, one row per element of `x`. A value with no
#'   match gets a row of `NA`.
#' @seealso [party_colors()], [add_party_colors()], [party_factor()]
#' @examplesIf exists("party_table")
#' party_lookup(c("Lab", "Con"), country = "GBR")
#' party_lookup(c("CDU", "SPD"), country = "DEU")$name_english
#' @export
party_lookup <- function(x, country = NULL, by = "auto") {
  idx <- match_parties(x, country = country, by = by)
  inform_unmatched(unmatched_values(x, idx), "party_lookup",
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, idx, country, by))
  tbl <- pc_table()
  out <- tbl[idx, party_columns(), drop = FALSE]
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
#' @inheritParams party_lookup
#' @return A factor with the same length as `x`. The levels are the values of
#'   `x` as text.
#' @seealso [party_lookup()]
#' @examplesIf exists("party_table")
#' party_factor(c("Con", "Lab", "LD"), country = "GBR")
#' @export
party_factor <- function(x, country = NULL, by = "auto") {
  idx <- match_parties(x, country = country, by = by)
  inform_unmatched(unmatched_values(x, idx), "party_factor",
                   ids_hint = ids_hint(x, by),
                   suggest = party_suggestions(x, idx, country, by))
  lv <- order_left_right(x, country, by)
  factor(as.character(x), levels = lv)
}

#' Sort the distinct values of `x` by `left_right`, lowest first
#'
#' Values with no score or no match come last, in alphabetical order.
#' Returns the values as text. Gives no not-found message.
#' @noRd
order_left_right <- function(x, country = NULL, by = "auto", fn = NULL) {
  if (is.factor(x)) x <- as.character(x)
  x <- x[!is.na(x)]
  x <- x[!duplicated(as.character(x))]
  if (length(x) == 0) return(character())
  idx <- match_parties(x, country = country, by = by, fn = fn)
  score <- pc_table()$left_right[idx]
  lab <- as.character(x)
  scored <- which(!is.na(score))
  scored <- scored[order(score[scored], lab[scored], method = "radix")]
  rest <- setdiff(seq_along(lab), scored)
  rest <- rest[order(lab[rest], method = "radix")]
  lab[c(scored, rest)]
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
#' unknown country codes. `fn` names the exported function in errors (default:
#' the caller's name).
#' @return Integer row numbers in `pc_table()`, `NA` for no match.
#' @noRd
match_parties <- function(x, country = NULL, by = "auto",
                          call = rlang::caller_env(), fn = NULL, hint = NULL) {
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
      ambiguous[[length(ambiguous) + 1]] <- list(value = as.character(x)[i], rows = hits)
    }
  }
  if (length(ambiguous) > 0) abort_ambiguous(ambiguous, tbl, fn, hint = hint)

  res <- vapply(found, function(h) if (is.null(h)) NA_integer_ else h, 1L)
  out <- res[match(key, key[first])]
  out[!usable] <- NA_integer_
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

# One row per (party, name) pair over short, English and native names and aliases
name_keys <- function(tbl) {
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
