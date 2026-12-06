# Which parties are in the v1.0 table (spec 4.2).
# Called from 01_fetch.R. Inputs are data frames read as character columns.

six_countries <- c("USA", "MEX", "CHL", "COL", "CRI", "KOR", "BRA", "IDN", "ZAF", "TWN", "URY", "GHA", "IND", "PHL",
                   "TUN", "LBN", "IRQ", "MAR", "JOR", "EGY",
                   "UKR", "SRB", "MKD", "MNE", "ALB", "MDA", "GEO",
                   "ARG", "PER", "BOL", "ECU", "KEN", "SEN", "ZMB", "NGA",
                   "MYS", "THA", "LKA", "PAK", "ARM", "BIH", "XKX")

recent_cols <- c("country", "election_date", "party", "partyfacts_id",
                 "seats", "source_url", "entered_on")

# Read a CSV with every column as character; works for plain UTF-8 and for
# Excel's "CSV UTF-8" (byte-order mark). Only empty fields are missing: the
# text "NA" is a real value (for example Latvia's National Alliance). Columns
# turned into numbers later treat "NA" as missing there.
read_chr <- function(path) {
  utils::read.csv(path, colClasses = "character", na.strings = "",
                  fileEncoding = "UTF-8-BOM", stringsAsFactors = FALSE,
                  check.names = FALSE)
}

# ParlGov comes from the ParlGov 2024 Release on Harvard Dataverse (Holger
# Doring and Philip Manow, CC0 1.0, doi:10.7910/DVN/2VZ5ZC), not from the
# changing development files on parlgov.org. The two files are kept in
# data-raw/sources/releases/ and checked by md5, so every build reads the
# same release.
parlgov_release <- data.frame(
  which = c("party", "election"),
  file = c("parlgov2024_view_party.tab", "parlgov2024_view_election.tab"),
  url = c("https://dataverse.harvard.edu/api/access/datafile/10437089",
          "https://dataverse.harvard.edu/api/access/datafile/10437092"),
  md5 = c("ec07a5d77624ebe6e2415289ba65c315", "a2d77d71d69b9e6a3adecc7dd700a5bc"),
  stringsAsFactors = FALSE
)

# Read one ParlGov release file ("party" or "election") with every column as
# character. Dataverse writes tab-separated text with \" inside quotes. Only
# empty fields are missing, as in read_chr().
read_parlgov <- function(which, src_root = "data-raw/sources") {
  r <- parlgov_release[parlgov_release$which == which, ]
  path <- file.path(src_root, "releases", r$file)
  if (!file.exists(path)) {
    stop("Missing ", path, ". Download it from ", r$url,
         " (ParlGov 2024 Release, doi:10.7910/DVN/2VZ5ZC).", call. = FALSE)
  }
  if (!identical(unname(tools::md5sum(path)), r$md5)) {
    stop(path, " is not the ParlGov 2024 Release file (its md5 differs).",
         call. = FALSE)
  }
  x <- readr::read_delim(path, delim = "\t", na = "", trim_ws = FALSE,
                         col_types = readr::cols(.default = "c"),
                         escape_backslash = TRUE, escape_double = FALSE,
                         progress = FALSE)
  as.data.frame(x, stringsAsFactors = FALSE)
}

# Read recent_elections.csv; a header-only file gives a zero-row frame.
read_recent <- function(path) {
  x <- read_chr(path)
  miss <- setdiff(recent_cols, names(x))
  if (length(miss)) {
    stop("recent_elections.csv lacks column(s): ", paste(miss, collapse = ", "),
         call. = FALSE)
  }
  x[recent_cols]
}

manual_link_cols <- c("parlgov_id", "action", "partyfacts_id", "note")

# Read and check data-raw/manual_links.csv. `party` is the ParlGov party table
# (its party_id column lists the known ParlGov IDs). A missing file gives no
# links. Stops with a message that names the rows to fix.
read_manual_links <- function(path, party) {
  empty <- data.frame(parlgov_id = character(), action = character(),
                      partyfacts_id = integer(), note = character(),
                      stringsAsFactors = FALSE)
  if (!file.exists(path)) return(empty)
  x <- read_chr(path)
  miss <- setdiff(manual_link_cols, names(x))
  if (length(miss)) {
    stop("manual_links.csv lacks column(s): ", paste(miss, collapse = ", "),
         ". Columns are parlgov_id, action, partyfacts_id, note.", call. = FALSE)
  }
  x <- x[manual_link_cols]
  for (v in manual_link_cols) {
    x[[v]] <- trimws(x[[v]])
    x[[v]][!is.na(x[[v]]) & x[[v]] == ""] <- NA
  }
  x$action <- tolower(x$action)
  blank <- is.na(x$parlgov_id) & is.na(x$action) & is.na(x$partyfacts_id)
  row_no <- seq_len(nrow(x)) + 1L   # spreadsheet row number, header is row 1
  x <- x[!blank, , drop = FALSE]
  row_no <- row_no[!blank]
  if (!nrow(x)) return(empty)
  problems <- character()
  bad_id <- is.na(x$parlgov_id) | !x$parlgov_id %in% as.character(party$party_id)
  if (any(bad_id)) {
    problems <- c(problems, paste0("unknown or empty parlgov_id in row(s) ",
                                   paste(row_no[bad_id], collapse = ", ")))
  }
  bad_act <- is.na(x$action) | !x$action %in% c("link", "drop")
  if (any(bad_act)) {
    problems <- c(problems, paste0("action must be link or drop in row(s) ",
                                   paste(row_no[bad_act], collapse = ", ")))
  }
  bad_pf <- x$action %in% "link" &
    (is.na(x$partyfacts_id) | !grepl("^[0-9]+$", x$partyfacts_id))
  if (any(bad_pf)) {
    problems <- c(problems, paste0("a link needs a whole-number partyfacts_id in row(s) ",
                                   paste(row_no[bad_pf], collapse = ", ")))
  }
  twice <- !is.na(x$parlgov_id) & x$parlgov_id %in% x$parlgov_id[duplicated(x$parlgov_id)]
  if (any(twice)) {
    problems <- c(problems, paste0("parlgov_id listed more than once in row(s) ",
                                   paste(row_no[twice], collapse = ", ")))
  }
  if (length(problems)) {
    stop("manual_links.csv: ", paste(problems, collapse = "; "),
         ". Fix the file and rerun.", call. = FALSE)
  }
  x$partyfacts_id <- ifelse(x$action == "link",
                            suppressWarnings(as.integer(x$partyfacts_id)), NA_integer_)
  rownames(x) <- NULL
  x
}

# One row per dropped ParlGov party, for universe_drops.csv.
mk_drops <- function(reason, d) {
  data.frame(reason = rep(reason, nrow(d)), country = d$country,
             parlgov_id = d$parlgov_id, partyfacts_id = d$partyfacts_id,
             name = d$name, stringsAsFactors = FALSE)
}

# core, external, election, party, recent: data frames (any column type).
# links: the checked table from read_manual_links() (default: none).
# Returns data.frame(partyfacts_id, parlgov_id, country, origin), with the
# drop counts in attr(, "counts") and printed when verbose.
build_universe <- function(core, external, election, party, recent,
                           links = NULL, verbose = TRUE) {
  say <- function(...) if (verbose) cat(..., "\n", sep = "")
  counts <- list()

  core$partyfacts_id <- suppressWarnings(as.integer(core$partyfacts_id))
  core$share <- suppressWarnings(as.numeric(core$share))
  core$year_last <- suppressWarnings(as.integer(core$year_last))
  is_tech <- !(is.na(core$technical) | core$technical == "")
  tech_of <- stats::setNames(is_tech, core$partyfacts_id)

  # --- ParlGov seat-winners since 2000 ---
  e <- election[election$election_type == "parliament", ]
  e$seats <- suppressWarnings(as.numeric(e$seats))
  e <- e[!is.na(e$seats) & e$seats > 0 &
           as.character(e$election_date) >= "2000-01-01", ]
  e$party_id <- as.character(e$party_id)
  pg_ids <- unique(e$party_id)
  counts$parlgov_seat_winners <- length(pg_ids)
  counts$parlgov_countries <- length(unique(e$country_name_short))

  last_el <- tapply(as.character(e$election_date), e$party_id, max)
  tot_seats <- tapply(e$seats, e$party_id, sum)
  ctry <- e$country_name_short[match(pg_ids, e$party_id)]
  p <- data.frame(parlgov_id = pg_ids, country = ctry,
                  last_el = unname(last_el[pg_ids]),
                  tot_seats = unname(tot_seats[pg_ids]),
                  stringsAsFactors = FALSE)
  p$name <- party$party_name_english[match(p$parlgov_id,
                                           as.character(party$party_id))]
  nm2 <- e$party_name_english[match(p$parlgov_id, e$party_id)]
  p$name <- ifelse(is.na(p$name), nm2, p$name)

  # link through the external table
  ex <- external[external$dataset_key == "parlgov", ]
  ex$partyfacts_id <- suppressWarnings(as.integer(ex$partyfacts_id))
  ex$dataset_party_id <- as.character(ex$dataset_party_id)
  # one ParlGov party to several IDs: prefer a non-technical one, then lowest
  ex$tech <- unname(tech_of[as.character(ex$partyfacts_id)])
  ex$tech[is.na(ex$tech)] <- FALSE
  ex <- ex[order(ex$tech, ex$partyfacts_id), ]
  multi <- sum(duplicated(ex$dataset_party_id[ex$dataset_party_id %in% pg_ids]))
  counts$parlgov_to_many_pf <- multi
  ex <- ex[!duplicated(ex$dataset_party_id), ]
  p$partyfacts_id <- ex$partyfacts_id[match(p$parlgov_id, ex$dataset_party_id)]
  counts$parlgov_linked <- sum(!is.na(p$partyfacts_id))
  counts$parlgov_unlinked <- sum(is.na(p$partyfacts_id))

  # hand links and hand drops (data-raw/manual_links.csv), applied before the
  # drop rules so a linked party meets the other routes to its Party Facts ID
  counts$links_applied <- 0L
  counts$manual_drops <- 0L
  counts$links_unused <- 0L
  man_drop <- rep(FALSE, nrow(p))
  if (!is.null(links) && nrow(links)) {
    lk <- links[links$action == "link", , drop = FALSE]
    unknown_pf <- lk$partyfacts_id[!lk$partyfacts_id %in% core$partyfacts_id]
    if (length(unknown_pf)) {
      stop("manual_links.csv: partyfacts_id ", paste(unknown_pf, collapse = ", "),
           " is not in Party Facts core. Fix the file and rerun.", call. = FALSE)
    }
    hit <- match(lk$parlgov_id, p$parlgov_id)
    p$partyfacts_id[hit[!is.na(hit)]] <- lk$partyfacts_id[!is.na(hit)]
    counts$links_applied <- sum(!is.na(hit))
    dr <- links[links$action == "drop", , drop = FALSE]
    man_drop <- p$parlgov_id %in% dr$parlgov_id
    counts$manual_drops <- sum(man_drop)
    counts$links_unused <- nrow(links) - counts$links_applied - counts$manual_drops
  }
  drops <- list(mk_drops("manual", p[man_drop, ]))
  p <- p[!man_drop, ]

  # drop rule 1: technical Party Facts entry
  tech_drop <- !is.na(p$partyfacts_id) &
    unname(tech_of[as.character(p$partyfacts_id)]) %in% TRUE
  counts$drop_technical <- sum(tech_drop)
  drops[[2]] <- mk_drops("technical", p[tech_drop, ])
  p <- p[!tech_drop, ]
  # drop rule 2: unlinked independents/others by English name, plus ParlGov's
  # non-party rows "one seat" and "no party affiliation"
  nm_drop <- is.na(p$partyfacts_id) &
    grepl("^(independents?|others?)\\b|^(one seat|no party affiliation)\\s*$",
          p$name, ignore.case = TRUE, perl = TRUE)
  counts$drop_unlinked_name <- sum(nm_drop)
  drops[[3]] <- mk_drops("independent_or_other", p[nm_drop, ])
  p <- p[!nm_drop, ]
  # drop rule 3: several ParlGov parties on one Party Facts ID; keep the one
  # with the latest seat-winning election, then more seats, then lower ParlGov ID
  p <- p[order(p$last_el, p$tot_seats, -as.numeric(p$parlgov_id),
               decreasing = TRUE), ]
  dup <- !is.na(p$partyfacts_id) & duplicated(p$partyfacts_id)
  counts$drop_shared_pf_id <- sum(dup)
  if (any(dup) && verbose) {
    for (i in which(dup)) {
      keep <- p[!is.na(p$partyfacts_id) & p$partyfacts_id == p$partyfacts_id[i] &
                  !dup, ]
      say("  shared Party Facts ID ", p$partyfacts_id[i], ": dropped ParlGov ",
          p$parlgov_id[i], " (", p$name[i], "), kept ParlGov ",
          keep$parlgov_id[1], " (", keep$name[1], ")")
    }
  }
  drops[[4]] <- mk_drops("shared_partyfacts_id", p[dup, ])
  # a linked party that still ends up dropped is probably a mistake in the file
  if (!is.null(links) && any(links$action == "link")) {
    gone <- do.call(rbind, drops)
    gone <- gone[gone$reason %in% c("technical", "shared_partyfacts_id") &
                   gone$parlgov_id %in% links$parlgov_id[links$action == "link"], , drop = FALSE]
    for (k in seq_len(nrow(gone))) {
      warning("manual_links.csv: ParlGov ", gone$parlgov_id[k], " is linked to Party Facts ",
              links$partyfacts_id[match(gone$parlgov_id[k], links$parlgov_id)],
              " but is still dropped (reason: ", gone$reason[k], "). Check the link.",
              call. = FALSE)
    }
  }
  p <- p[!dup, ]
  parl <- data.frame(partyfacts_id = p$partyfacts_id, parlgov_id = p$parlgov_id,
                     country = p$country,
                     origin = ifelse(is.na(p$partyfacts_id), "unlinked", "parlgov"),
                     party = NA_character_,
                     stringsAsFactors = FALSE)

  # --- the 14 countries outside ParlGov (six_countries) ---
  six <- core[core$country %in% six_countries & !is_tech &
                (is.na(core$year_last) | core$year_last >= 2000) &
                !is.na(core$share) & core$share >= 1, ]
  counts$six_total <- nrow(six)
  counts$six_by_country <- table(factor(six$country, levels = six_countries))
  six <- data.frame(partyfacts_id = six$partyfacts_id, parlgov_id = NA_character_, party = NA_character_,
                    country = six$country, origin = rep("partyfacts", nrow(six)),
                    stringsAsFactors = FALSE)

  # --- recent elections ---
  r <- recent
  r$partyfacts_id <- suppressWarnings(as.integer(r$partyfacts_id))
  r_linked <- r[!is.na(r$partyfacts_id), ]
  empty <- is.na(r$partyfacts_id) & is.na(r$party)
  if (any(empty)) {
    warning("recent_elections.csv: ", sum(empty), " row(s) have neither a ",
            "partyfacts_id nor a party name and were skipped: data row(s) ",
            paste(which(empty), collapse = ", "), call. = FALSE)
  }
  r_unl <- r[is.na(r$partyfacts_id) & !is.na(r$party), ]
  r_unl <- r_unl[!duplicated(r_unl[c("country", "party")]), ]
  rec <- rbind(
    data.frame(partyfacts_id = r_linked$partyfacts_id,
               parlgov_id = rep(NA_character_, nrow(r_linked)),
               country = r_linked$country,
               party = r_linked$party,
               origin = rep("recent", nrow(r_linked)), stringsAsFactors = FALSE),
    data.frame(partyfacts_id = rep(NA_integer_, nrow(r_unl)),
               parlgov_id = rep(NA_character_, nrow(r_unl)),
               country = r_unl$country,
               party = r_unl$party,
               origin = rep("unlinked", nrow(r_unl)), stringsAsFactors = FALSE))
  counts$recent_rows <- nrow(rec)

  out <- rbind(parl, six, rec)
  # a Party Facts ID that came in twice keeps its first origin
  # (parlgov, then partyfacts, then recent)
  dup_pf <- !is.na(out$partyfacts_id) & duplicated(out$partyfacts_id)
  counts$drop_repeat_across_sources <- sum(dup_pf)
  out <- out[!dup_pf, ]
  # a country missing from a recent row's own column falls back to core
  miss <- is.na(out$country) & !is.na(out$partyfacts_id)
  out$country[miss] <- core$country[match(out$partyfacts_id[miss], core$partyfacts_id)]
  rownames(out) <- NULL
  counts$universe <- nrow(out)
  counts$origin <- table(factor(out$origin,
                                levels = c("parlgov", "partyfacts", "recent", "unlinked")))
  attr(out, "counts") <- counts
  attr(out, "drops") <- do.call(rbind, drops)

  say("ParlGov seat-winners since 2000: ", counts$parlgov_seat_winners,
      " in ", counts$parlgov_countries, " countries; linked to Party Facts: ",
      counts$parlgov_linked, ", unlinked: ", counts$parlgov_unlinked)
  say("ParlGov parties linking to several Party Facts IDs: ", multi)
  say("Manual links applied: ", counts$links_applied, ", manual drops applied: ", counts$manual_drops,
      if (counts$links_unused) paste0(" (", counts$links_unused, " row(s) in manual_links.csv matched no seat-winner)") else "")
  say("Dropped, technical Party Facts entry: ", counts$drop_technical)
  say("Dropped, unlinked 'independent'/'other'/'one seat'/'no party affiliation' by name: ", counts$drop_unlinked_name)
  say("Dropped, ParlGov party sharing a Party Facts ID: ", counts$drop_shared_pf_id)
  say("Six other countries: ", counts$six_total, " (",
      paste(names(counts$six_by_country), counts$six_by_country, collapse = ", "), ")")
  say("Recent-election rows: ", counts$recent_rows)
  say("Dropped, Party Facts ID repeated across sources: ", counts$drop_repeat_across_sources)
  say("Universe: ", counts$universe, " (",
      paste(names(counts$origin), counts$origin, collapse = ", "), ")")
  out
}
