# Helpers for the review sheet: fill rows, set flags, merge with Mohamed's
# checked rows, write swatches.html and the recent-elections prefill.
# Called from 02_build_review.R. Needs pkgload::load_all() first (color_problems,
# color_distance, simulate_cvd, fold_text, party_columns) and universe.R
# (read_chr, recent_cols, six_countries).

helper_cols <- c("flags", "wikidata_color", "wikipedia_color", "wikipedia_url",
                 "similar_to", "guide_family", "guide_left_right")
flag_names <- c("missing", "disagree", "similar", "pale", "unlinked", "new",
                "changed", "duplicate", "same_name", "relink")

is_blank <- function(x) is.na(x) | trimws(x) == ""

# ISO "2026-11-05" or Excel's US style "11/5/2026" -> Date. Blanks and text
# that is not a real date give NA.
parse_date_lenient <- function(x) {
  x <- trimws(as.character(x))
  out <- rep(as.Date(NA), length(x))
  iso <- !is.na(x) & grepl("^[0-9]{4}-[0-9]{1,2}-[0-9]{1,2}$", x)
  us <- !is.na(x) & grepl("^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$", x)
  out[iso] <- as.Date(x[iso], format = "%Y-%m-%d")
  out[us] <- as.Date(x[us], format = "%m/%d/%Y")
  out
}

# Uppercase #RRGGBB, or NA when the text is not a hex code.
norm_hex <- function(x) {
  x <- toupper(trimws(as.character(x)))
  ok <- !is.na(x) & grepl("^#[0-9A-F]{6}$", x)
  x[!ok] <- NA_character_
  x
}

# ParlGov left-right score as text with one decimal, rounding halves up
fmt1 <- function(x) {
  x <- suppressWarnings(as.numeric(x))
  ifelse(is.na(x), NA_character_, sprintf("%.1f", floor(x * 10 + 0.5) / 10))
}

html_escape <- function(x) {
  x <- as.character(x)
  x[is.na(x)] <- ""
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x <- gsub("\"", "&quot;", x, fixed = TRUE)
  gsub("'", "&#39;", x, fixed = TRUE)
}

# The newest dated folder under src_root that holds every file in `files`.
# A newer folder that lacks some of them gets a warning naming the missing files.
source_dir <- function(src_root, files) {
  d <- sort(list.dirs(src_root, recursive = FALSE, full.names = FALSE), decreasing = TRUE)
  d <- d[grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", d)]
  for (i in seq_along(d)) {
    miss <- files[!file.exists(file.path(src_root, d[i], files))]
    if (!length(miss)) return(file.path(src_root, d[i]))
    warning("Source folder ", file.path(src_root, d[i]), " is newer but lacks ",
            paste(miss, collapse = ", "), "; not used.", call. = FALSE)
  }
  stop("No folder under ", src_root, " holds all of: ", paste(files, collapse = ", "),
       ". Run 01_fetch.R first.", call. = FALSE)
}

# The pinned folder src_root/<pin> (a date), which must hold every file in `files`.
# Newer dated folders are not used; a message names them.
pinned_dir <- function(src_root, pin, files) {
  if (!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", pin)) {
    stop("A pinned source date is YYYY-MM-DD, not '", pin, "'.", call. = FALSE)
  }
  p <- file.path(src_root, pin)
  miss <- files[!file.exists(file.path(p, files))]
  if (length(miss)) {
    stop("The pinned folder ", p, " lacks ", paste(miss, collapse = ", "),
         ". Run 01_fetch.R ", pin, " first.", call. = FALSE)
  }
  d <- list.dirs(src_root, recursive = FALSE, full.names = FALSE)
  newer <- d[grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", d) & d > pin]
  if (length(newer)) {
    message("Pinned to ", p, "; newer folder(s) not used: ", paste(newer, collapse = ", "))
  }
  p
}

# ParlGov's last parliament election with seats since 2000, per party
parlgov_last_year <- function(election) {
  e <- election[election$election_type == "parliament", ]
  e$seats <- suppressWarnings(as.numeric(e$seats))
  e <- e[!is.na(e$seats) & e$seats > 0 & as.character(e$election_date) >= "2000-01-01", ]
  last <- tapply(as.character(e$election_date), as.character(e$party_id), max)
  stats::setNames(as.integer(substr(last, 1, 4)), names(last))
}

# --- Step 1: one draft row per universe row -------------------------------
# wd, wk: the Wikidata and Wikipedia color files (character columns).
build_draft <- function(uni, core, external, election, party, wd, wk) {
  n <- nrow(uni)
  core$partyfacts_id <- suppressWarnings(as.integer(core$partyfacts_id))
  ci <- match(uni$partyfacts_id, core$partyfacts_id)
  pgi <- match(uni$parlgov_id, as.character(party$party_id))
  pick <- function(vec, idx) ifelse(is.na(idx), NA_character_, vec[idx])

  name_short <- pick(core$name_short, ci)
  name_english <- pick(core$name_english, ci)
  name_native <- pick(core$name, ci)
  unl_pg <- is.na(uni$partyfacts_id) & !is.na(pgi)
  name_short[unl_pg] <- party$party_name_short[pgi[unl_pg]]
  name_english[unl_pg] <- party$party_name_english[pgi[unl_pg]]
  name_native[unl_pg] <- party$party_name[pgi[unl_pg]]
  # recent rows: the party text is all we know when core has no short name
  no_name <- is.na(name_short) & !is.na(uni$party)
  name_short[no_name] <- uni$party[no_name]

  family <- pick(party$family_name, pgi)
  family[family %in% "to be coded"] <- NA_character_
  left_right <- fmt1(pick(party$left_right, pgi))

  # Manifesto: smallest ID when Party Facts links several
  mf <- external[external$dataset_key == "manifesto", ]
  mf$partyfacts_id <- suppressWarnings(as.integer(mf$partyfacts_id))
  mf$mid <- suppressWarnings(as.numeric(mf$dataset_party_id))
  mf <- mf[!is.na(mf$partyfacts_id) & !is.na(mf$mid), ]
  mf_min <- tapply(mf$mid, mf$partyfacts_id, min)
  mf_n <- tapply(mf$mid, mf$partyfacts_id, function(v) length(unique(v)))
  manifesto_id <- unname(sprintf("%.0f", mf_min[as.character(uni$partyfacts_id)]))
  manifesto_id[is.na(uni$partyfacts_id) | !as.character(uni$partyfacts_id) %in% names(mf_min)] <-
    NA_character_

  # colors
  wd$partyfacts_id <- suppressWarnings(as.integer(wd$partyfacts_id))
  wk$partyfacts_id <- suppressWarnings(as.integer(wk$partyfacts_id))
  wdi <- match(uni$partyfacts_id, wd$partyfacts_id)
  wki <- match(uni$partyfacts_id, wk$partyfacts_id)
  wikidata_id <- pick(wd$wikidata_id, wdi)
  wd_col <- norm_hex(pick(wd$color, wdi))
  wk_col <- norm_hex(pick(wk$color, wki))
  wp_url <- pick(wd$wikipedia_url, wdi)
  wp_url <- ifelse(is.na(wp_url), pick(wk$wikipedia_url, wki), wp_url)

  use_wd <- !is.na(wd_col)
  use_wk <- !use_wd & !is.na(wk_col)
  color <- ifelse(use_wd, wd_col, ifelse(use_wk, wk_col, NA_character_))
  color_source <- ifelse(use_wd, "wikidata", ifelse(use_wk, "wikipedia", NA_character_))
  source_url <- ifelse(use_wd & !is.na(wikidata_id),
                       paste0("https://www.wikidata.org/wiki/", wikidata_id),
                       ifelse(use_wk, wp_url, NA_character_))

  na <- rep(NA_character_, n)
  out <- data.frame(
    partyfacts_id = as.character(uni$partyfacts_id), parlgov_id = uni$parlgov_id,
    manifesto_id = manifesto_id, wikidata_id = wikidata_id, country = uni$country,
    name_short = name_short, name_english = name_english, name_native = name_native,
    aliases = na, color = color, color_source = color_source,
    source_url = source_url, checked_on = na, checked_by = na, family = family,
    left_right = left_right, year_first = pick(core$year_first, ci),
    year_last = pick(core$year_last, ci), valid_from = na, valid_to = na,
    notes = na, stringsAsFactors = FALSE)
  out <- out[party_columns()]
  out$wikidata_color <- wd_col
  out$wikipedia_color <- wk_col
  out$wikipedia_url <- wp_url
  out$guide_family <- na
  out$guide_left_right <- na

  # internal columns, dropped before writing
  out$.new <- uni$origin == "recent" | (uni$origin == "unlinked" & is.na(uni$parlgov_id))
  last_yr <- parlgov_last_year(election)
  core_last <- suppressWarnings(as.integer(pick(core$year_last, ci)))
  out$.relink <- !is.na(uni$parlgov_id) & !is.na(uni$partyfacts_id) &
    !is.na(core_last) & !is.na(last_yr[uni$parlgov_id]) &
    core_last < last_yr[uni$parlgov_id]
  mids <- as.character(uni$partyfacts_id)
  attr(out, "manifesto_multi") <- sum(!duplicated(mids) & !is.na(uni$partyfacts_id) &
                                        mf_n[mids] %in% (2:1000))
  attr(out, "manifesto_missing") <- sum(is.na(manifesto_id))
  out
}

# --- Step 3: matching universe rows to checked baseline rows --------------
# Returns, per row of d, the row of b it matches (NA if none), one-to-one:
# Party Facts ID first, then ParlGov ID, then country plus folded name.
match_baseline <- function(d, b) {
  m <- rep(NA_integer_, nrow(d))
  if (!nrow(b) || !nrow(d)) return(m)
  nm_key <- function(x) {
    nm <- ifelse(is_blank(x$name_short), x$name_english, x$name_short)
    f <- fold_text(nm)
    ifelse(is.na(nm) | is.na(f) | f == "", NA_character_,
           paste(ifelse(is.na(x$country), "", x$country), f, sep = "|"))
  }
  keys <- list(
    function(x) ifelse(is_blank(x$partyfacts_id), NA_character_, trimws(x$partyfacts_id)),
    function(x) ifelse(is_blank(x$parlgov_id), NA_character_, trimws(x$parlgov_id)),
    nm_key)
  for (kf in keys) {
    kd <- kf(d)
    kb <- kf(b)
    idx <- which(is.na(m) & !is.na(kd))
    cand <- which(!seq_len(nrow(b)) %in% m[!is.na(m)] & !is.na(kb))
    if (!length(idx) || !length(cand)) next
    # the k-th row with a key pairs with the k-th baseline row with that key
    kd2 <- paste(kd[idx], stats::ave(seq_along(idx), kd[idx], FUN = seq_along), sep = "\r")
    kb2 <- paste(kb[cand], stats::ave(seq_along(cand), kb[cand], FUN = seq_along), sep = "\r")
    j <- match(kd2, kb2)
    m[idx[!is.na(j)]] <- cand[j[!is.na(j)]]
  }
  m
}

# --- Step 2: flags -------------------------------------------------------
# One label per row, unique within a country: name_short, else name_english,
# else a row key; " [id]" is added only when two labels collide.
row_labels <- function(s) {
  lab <- ifelse(!is_blank(s$name_short), s$name_short,
                ifelse(!is_blank(s$name_english), s$name_english,
                       paste0("row ", seq_len(nrow(s)))))
  id <- ifelse(!is_blank(s$partyfacts_id), s$partyfacts_id,
               ifelse(!is_blank(s$parlgov_id), paste0("ParlGov ", s$parlgov_id),
                      as.character(seq_len(nrow(s)))))
  clash <- duplicated(lab) | duplicated(lab, fromLast = TRUE)
  lab[clash] <- paste0(lab[clash], " [", id[clash], "]")
  make.unique(lab, sep = " #")
}

# similar, pale and similar_to from color_problems() within each country
color_checks <- function(s) {
  n <- nrow(s)
  col <- norm_hex(s$color)
  similar <- pale <- rep(FALSE, n)
  similar_to <- rep(NA_character_, n)
  pairs <- data.frame(a = integer(), b = integer(), vision = character(),
                      value = numeric(), stringsAsFactors = FALSE)
  grp <- ifelse(is.na(s$country), "", s$country)
  lab <- character(n)
  for (g in unique(grp)) lab[grp == g] <- row_labels(s[grp == g, , drop = FALSE])
  for (g in unique(grp)) {
    idx <- which(grp == g & !is.na(col))
    if (!length(idx)) next
    pr <- color_problems(stats::setNames(col[idx], lab[idx]))
    if (!nrow(pr)) next
    for (k in seq_len(nrow(pr))) {
      if (pr$type[k] == "pale") {
        pale[idx[match(pr$a[k], lab[idx])]] <- TRUE
      } else {
        ia <- idx[match(pr$a[k], lab[idx])]
        ib <- idx[match(pr$b[k], lab[idx])]
        val <- sprintf("%.1f", floor(pr$value[k] * 10) / 10)
        similar[c(ia, ib)] <- TRUE
        pairs[nrow(pairs) + 1L, ] <- list(ia, ib, pr$vision[k], pr$value[k])
        add <- function(i, other) {
          txt <- paste0(lab[other], " (", pr$vision[k], ", ", val, ")")
          similar_to[i] <<- if (is.na(similar_to[i])) txt else paste(similar_to[i], txt, sep = "; ")
        }
        add(ia, ib)
        add(ib, ia)
      }
    }
  }
  list(similar = similar, pale = pale, similar_to = similar_to, pairs = pairs, labels = lab)
}

# Rows whose Party Facts ID is on more than one row.
duplicate_flags <- function(s) {
  pf <- ifelse(is_blank(s$partyfacts_id), NA_character_, trimws(s$partyfacts_id))
  !is.na(pf) & (duplicated(pf) | duplicated(pf, fromLast = TRUE))
}

# Rows that share a name with another row of the same country. Uses the
# package's own matching keys (short, English and native names and aliases,
# folded), so the flag marks the names a lookup finds ambiguous. Two keys of
# one row never clash. A row whose notes say "same name" is left out.
same_name_flags <- function(s) {
  out <- rep(FALSE, nrow(s))
  if (nrow(s) == 0) return(out)
  k <- name_keys(s)
  # deferred rows (notes start with "defer:") are dropped by the freeze, so
  # they neither clash nor get flagged (same test as freeze.R)
  defer <- !is.na(s$notes) & grepl("^\\s*defer:", s$notes, ignore.case = TRUE)
  k <- k[!is.na(k$folded) & nzchar(k$folded) & !defer[k$row], , drop = FALSE]
  ctry <- ifelse(is.na(s$country), "", s$country)
  k <- unique(data.frame(row = k$row, key = paste(ctry[k$row], k$folded, sep = "|"),
                         stringsAsFactors = FALSE))
  out[unique(k$row[k$key %in% k$key[duplicated(k$key)]])] <- TRUE
  noted <- !is.na(s$notes) & grepl("same name", s$notes, ignore.case = TRUE)
  out & !noted
}

# Cell equality for edit detection: blanks match blanks, numbers match as
# numbers (Excel turns 5.0 into 5), everything else as trimmed text.
same_cell <- function(a, b) {
  a <- trimws(as.character(a))
  b <- trimws(as.character(b))
  ba <- is.na(a) | a == ""
  bb <- is.na(b) | b == ""
  na <- suppressWarnings(as.numeric(a))
  nb <- suppressWarnings(as.numeric(b))
  both_num <- !is.na(na) & !is.na(nb)
  (ba & bb) | (!ba & !bb & ifelse(both_num, na == nb, a == b))
}

# --- the merge -------------------------------------------------------------
# draft: build_draft() output. base: baseline sheet (or NULL). link_pg: ParlGov IDs
# that manual_links.csv links (to tell link fixes from other rebuilt rows). Returns
# the sheet with all columns, `.`-columns removed, unsorted flags set.
merge_review <- function(draft, base, wd, wk, today_note = NULL, link_pg = character()) {
  n <- nrow(draft)
  info <- list(checked_kept = 0L, checked_orphans = 0L, unchecked_dropped = 0L,
               bad_dates = character(), dates_normalized = 0L)
  base_has_helpers <- !is.null(base) && all(c("wikidata_color", "wikipedia_color") %in% names(base))
  chk <- NULL
  if (!is.null(base) && nrow(base)) {
    for (v in c(party_columns(), helper_cols)) if (!v %in% names(base)) base[[v]] <- NA_character_
    is_chk <- !is_blank(base$checked_on)
    info$unchecked_dropped <- sum(!is_chk)
    chk <- base[is_chk, , drop = FALSE]
    rownames(chk) <- NULL
    # dates: ISO when readable, else the text stays and is reported
    pd <- parse_date_lenient(chk$checked_on)
    ok <- !is.na(pd)
    info$dates_normalized <- sum(ok & trimws(chk$checked_on) != format(pd))
    chk$checked_on[ok] <- format(pd[ok], "%Y-%m-%d")
    if (any(!ok)) {
      info$bad_dates <- paste0(ifelse(is_blank(chk$name_short), chk$name_english, chk$name_short),
                               " (", chk$country, "): ", chk$checked_on)[!ok]
    }
  }
  m <- if (is.null(chk)) rep(NA_integer_, n) else match_baseline(draft, chk)

  # unchecked baseline rows are rebuilt; list the ones whose cells differ. Rows whose
  # Party Facts ID changed are listed apart: through a link in manual_links.csv
  # (relinked, expected) or because the sources now link them elsewhere (other_pf).
  info$lost <- info$relinked <- info$other_pf <- character()
  if (!is.null(base) && nrow(base) && any(!is_chk)) {
    unc <- base[!is_chk, , drop = FALSE]
    free <- which(is.na(m))
    m2 <- if (length(free)) match_baseline(draft[free, , drop = FALSE], unc) else integer()
    ii <- which(!is.na(m2))
    if (length(ii)) {
      diff_any <- rep(FALSE, length(ii))
      for (v in party_columns()) {
        diff_any <- diff_any | !same_cell(draft[[v]][free[ii]], unc[[v]][m2[ii]])
      }
      pf_new <- !same_cell(draft$partyfacts_id[free[ii]], unc$partyfacts_id[m2[ii]])
      by_link <- pf_new & !is.na(draft$parlgov_id[free[ii]]) &
        draft$parlgov_id[free[ii]] %in% as.character(link_pg)
      lab <- function(k) {
        d <- draft[free[ii][k], , drop = FALSE]
        paste(ifelse(is.na(d$country), "", d$country),
              ifelse(is_blank(d$name_short), d$name_english, d$name_short))
      }
      info$lost <- lab(diff_any & !pf_new)
      info$relinked <- lab(by_link)
      info$other_pf <- lab(pf_new & !by_link)
    }
  }

  s <- draft
  # old_src: the source color recorded at the last run; used for `changed`
  old_src <- rep(NA_character_, n)
  is_checked <- rep(FALSE, n)
  relink_chk <- rep(FALSE, n)
  hit <- which(!is.na(m))
  if (length(hit)) {
    for (v in party_columns()) s[[v]][hit] <- chk[[v]][m[hit]]
    is_checked[hit] <- TRUE
    a <- draft$partyfacts_id[hit]
    b <- chk$partyfacts_id[m[hit]]
    b[is_blank(b)] <- NA
    relink_chk[hit] <- is.na(a) != is.na(b) | (!is.na(a) & !is.na(b) & a != b)
    if (base_has_helpers) {
      o <- norm_hex(chk$wikidata_color[m[hit]])
      old_src[hit] <- ifelse(!is.na(o), o, norm_hex(chk$wikipedia_color[m[hit]]))
    } else {
      old_src[hit] <- norm_hex(chk$color[m[hit]])
    }
  }
  info$checked_kept <- length(hit)

  # checked rows whose party left the universe stay as they are
  orphan <- if (is.null(chk)) integer() else setdiff(seq_len(nrow(chk)), m[!is.na(m)])
  info$checked_orphans <- length(orphan)
  if (length(orphan)) {
    o <- chk[orphan, c(party_columns(), helper_cols), drop = FALSE]
    pf <- suppressWarnings(as.integer(o$partyfacts_id))
    wd$partyfacts_id <- suppressWarnings(as.integer(wd$partyfacts_id))
    wk$partyfacts_id <- suppressWarnings(as.integer(wk$partyfacts_id))
    wdc <- norm_hex(wd$color[match(pf, wd$partyfacts_id)])
    wkc <- norm_hex(wk$color[match(pf, wk$partyfacts_id)])
    wpu <- wd$wikipedia_url[match(pf, wd$partyfacts_id)]
    # new source colors when the files have the party, else what the sheet had
    have <- !is.na(pf) & (pf %in% wd$partyfacts_id | pf %in% wk$partyfacts_id)
    o$wikidata_color <- ifelse(have, wdc, norm_hex(o$wikidata_color))
    o$wikipedia_color <- ifelse(have, wkc, norm_hex(o$wikipedia_color))
    o$wikipedia_url <- ifelse(have & !is.na(wpu), wpu, o$wikipedia_url)
    o$.new <- FALSE
    o$.relink <- FALSE
    o_old <- if (base_has_helpers) {
      ob <- norm_hex(chk$wikidata_color[orphan])
      ifelse(!is.na(ob), ob, norm_hex(chk$wikipedia_color[orphan]))
    } else norm_hex(chk$color[orphan])
    s <- rbind(s, o[names(s)])
    old_src <- c(old_src, o_old)
    is_checked <- c(is_checked, rep(TRUE, length(orphan)))
    relink_chk <- c(relink_chk, rep(FALSE, length(orphan)))
  }

  # --- flags ---
  n2 <- nrow(s)
  chk_row <- is_checked
  new_src <- ifelse(!is.na(norm_hex(s$wikidata_color)), norm_hex(s$wikidata_color),
                    norm_hex(s$wikipedia_color))
  has_pf <- !is_blank(s$partyfacts_id)
  both <- !is.na(norm_hex(s$wikidata_color)) & !is.na(norm_hex(s$wikipedia_color))
  dis <- rep(FALSE, n2)
  if (any(both)) {
    dis[both] <- color_distance(norm_hex(s$wikidata_color[both]),
                                norm_hex(s$wikipedia_color[both])) >= 10
  }
  changed <- if (base_has_helpers) {
    chk_row & (is.na(old_src) != is.na(new_src) |
                 (!is.na(old_src) & !is.na(new_src) & old_src != new_src))
  } else {
    chk_row & !is.na(new_src) & (is.na(old_src) | old_src != new_src)
  }
  cc <- color_checks(s)
  fl <- cbind(
    missing = !chk_row & is.na(new_src),
    disagree = !chk_row & dis,
    similar = cc$similar,
    pale = cc$pale,
    unlinked = !chk_row & !has_pf,
    new = !chk_row & s$.new,
    changed = changed,
    duplicate = duplicate_flags(s),
    same_name = same_name_flags(s),
    relink = (!chk_row & s$.relink) | (chk_row & c(relink_chk)))
  fl[is.na(fl)] <- FALSE
  s$flags <- apply(fl, 1, function(r) paste(flag_names[r], collapse = ";"))
  s$flags[s$flags == ""] <- NA_character_
  s$similar_to <- cc$similar_to
  s$similar_to[is.na(cc$similar_to)] <- NA_character_
  s$.new <- NULL
  s$.relink <- NULL
  s <- s[c(party_columns(), helper_cols)]

  # row order: flagged first, then country, name_short, Party Facts ID, ParlGov ID
  num <- function(x) suppressWarnings(as.integer(x))
  o <- order(is.na(s$flags), s$country, s$name_short, num(s$partyfacts_id),
             num(s$parlgov_id), method = "radix")
  s <- s[o, , drop = FALSE]
  rownames(s) <- NULL
  attr(s, "info") <- info
  s
}

# --- Step 5: prefill for recent elections ----------------------------------
make_prefill <- function(core, election, verbose = TRUE) {
  core$partyfacts_id <- suppressWarnings(as.integer(core$partyfacts_id))
  core$share <- suppressWarnings(as.numeric(core$share))
  core$year_last <- suppressWarnings(as.integer(core$year_last))
  tech <- !(is.na(core$technical) | core$technical == "")
  e <- election[election$election_type == "parliament", ]
  want <- setdiff(v1_countries(), six_countries)
  rows <- list()
  say <- character()
  for (cc in sort(intersect(want, unique(e$country_name_short)), method = "radix")) {
    last <- max(as.character(e$election_date[e$country_name_short == cc]))
    yr <- as.integer(substr(last, 1, 4))
    k <- core[core$country == cc & !tech & !is.na(core$share) & core$share >= 1 &
                (is.na(core$year_last) | core$year_last >= yr), , drop = FALSE]
    nm <- ifelse(!is_blank(k$name_short), k$name_short, k$name_english)
    rows[[cc]] <- data.frame(country = rep(cc, nrow(k)), election_date = NA_character_,
                             party = nm, partyfacts_id = as.character(k$partyfacts_id),
                             seats = NA_character_, source_url = NA_character_,
                             entered_on = NA_character_, stringsAsFactors = FALSE)
    say <- c(say, sprintf("  %s: last ParlGov election %s, %d prefill rows", cc, last, nrow(k)))
  }
  out <- do.call(rbind, rows)
  out <- out[order(out$country, out$party, out$partyfacts_id, method = "radix"), recent_cols]
  rownames(out) <- NULL
  if (verbose) cat(say, sep = "\n")
  out
}

# --- Step 4: swatches.html -------------------------------------------------
swatch_span <- function(hex, cls = "sw") {
  if (is.na(hex)) return(sprintf("<span class=\"%s none\"></span>", cls))
  sprintf("<span class=\"%s\" style=\"background:%s\"></span>", cls, hex)
}

link_tag <- function(url, label) {
  if (is_blank(url) || !grepl("^https?://", url)) return("")
  sprintf("<a href=\"%s\">%s</a>", html_escape(url), label)
}

sim_html <- function(hex) {
  if (is.na(hex)) return("")
  d <- simulate_cvd(hex, "deutan")
  p <- simulate_cvd(hex, "protan")
  paste0("<span class=\"sim\">", swatch_span(d, "sw small"), "<code>", d, "</code> deutan ",
         swatch_span(p, "sw small"), "<code>", p, "</code> protan</span>")
}

row_html <- function(r) {
  hex <- norm_hex(r$color)
  qid <- if (!is_blank(r$wikidata_id) && grepl("^Q[0-9]+$", r$wikidata_id)) {
    paste0("https://www.wikidata.org/wiki/", r$wikidata_id) } else NA_character_
  links <- paste(Filter(nzchar, c(link_tag(qid, "Wikidata"),
                                  link_tag(r$wikipedia_url, "Wikipedia"),
                                  link_tag(r$source_url, "source"))), collapse = " ")
  flags <- if (is_blank(r$flags)) "" else
    paste0("<span class=\"flags\">", html_escape(gsub(";", " ", r$flags)), "</span>")
  chk <- if (is_blank(r$checked_on)) "" else
    paste0("<span class=\"chk\">checked ", html_escape(r$checked_on), "</span>")
  sim <- if (is_blank(r$similar_to)) "" else
    paste0("<div class=\"note\">close to ", html_escape(r$similar_to), "</div>")
  wdc <- norm_hex(r$wikidata_color)
  wkc <- norm_hex(r$wikipedia_color)
  both <- if (!is.na(wdc) && !is.na(wkc) && wdc != wkc) {
    paste0("<div class=\"note\">", swatch_span(wdc, "sw small"), "Wikidata ", wdc, " ",
           swatch_span(wkc, "sw small"), "Wikipedia ", wkc, "</div>")
  } else ""
  paste0("<div class=\"row\">", swatch_span(hex), "<code>",
         if (is.na(hex)) "no color" else hex, "</code> <b>", html_escape(r$name_short),
         "</b> ", html_escape(r$name_english), " ", flags, " ", chk,
         "<div class=\"links\">", links, " ", sim_html(hex), "</div>", both, sim, "</div>")
}

# ParlGov parliamentary elections since 2000 won by each sheet row, plus the
# recent_elections.csv elections it appears in (as "country|date").
election_sets <- function(sheet, election, recent) {
  e <- election[election$election_type == "parliament", ]
  e$seats <- suppressWarnings(as.numeric(e$seats))
  e <- e[!is.na(e$seats) & e$seats > 0 & as.character(e$election_date) >= "2000-01-01", ]
  pg <- split(paste0("pg", e$election_id), as.character(e$party_id))
  rc <- recent[!is.na(recent$election_date), , drop = FALSE]
  lapply(seq_len(nrow(sheet)), function(i) {
    out <- if (!is_blank(sheet$parlgov_id[i])) pg[[sheet$parlgov_id[i]]] else NULL
    if (nrow(rc)) {
      hit <- (!is.na(rc$partyfacts_id) & rc$partyfacts_id %in% sheet$partyfacts_id[i]) |
        (is.na(rc$partyfacts_id) & rc$country %in% sheet$country[i] &
           rc$party %in% sheet$name_short[i])
      out <- c(out, paste0("re", rc$country[hit], "|", rc$election_date[hit]))
    }
    out
  })
}

# one of "won seats together", "never won seats together", "no election data"
pair_tag <- function(sets, sheet, i, j) {
  if (length(intersect(sets[[i]], sets[[j]]))) return("won seats together")
  if (!is_blank(sheet$parlgov_id[i]) && !is_blank(sheet$parlgov_id[j])) {
    return("never won seats together")
  }
  "no election data"
}

# Pairs of close colors per row of the sheet, split by normal vs color-blind
close_pairs <- function(sheet, cc, sets) {
  p <- cc$pairs
  if (!nrow(p)) return(list(pairs = p, tag = character(), label = character()))
  col <- norm_hex(sheet$color)
  thr <- getOption("ggpolsci.min_distance", 10)
  p$normal <- color_distance(col[p$a], col[p$b], "normal") < thr
  p$tag <- vapply(seq_len(nrow(p)), function(k) pair_tag(sets, sheet, p$a[k], p$b[k]), character(1))
  p$label <- paste(cc$labels[p$a], cc$labels[p$b])
  p <- p[order(!p$normal, p$value, p$label, method = "radix"), , drop = FALSE]
  rownames(p) <- NULL
  p
}

pairs_block <- function(p, sheet, cc) {
  head <- paste0("<h3>Close pairs (", nrow(p), ")</h3>")
  lines <- vapply(seq_len(nrow(p)), function(k) {
    ca <- norm_hex(sheet$color[p$a[k]])
    cb <- norm_hex(sheet$color[p$b[k]])
    val <- sprintf("%.1f", floor(p$value[k] * 10) / 10)
    sim <- if (!p$normal[k] && p$vision[k] %in% c("deutan", "protan")) {
      sa <- simulate_cvd(ca, p$vision[k])
      sb <- simulate_cvd(cb, p$vision[k])
      paste0(" seen with ", p$vision[k], ": ", swatch_span(sa, "sw small"), "<code>", sa,
             "</code> ", swatch_span(sb, "sw small"), "<code>", sb, "</code>")
    } else ""
    paste0("<div class=\"pair\">", swatch_span(ca, "sw small"), html_escape(cc$labels[p$a[k]]),
           " ", swatch_span(cb, "sw small"), html_escape(cc$labels[p$b[k]]),
           " (", p$vision[k], ", ", val, ") <span class=\"tag\">", p$tag[k], "</span>", sim, "</div>")
  }, character(1))
  paste0("<div class=\"pairs\">", head, paste(lines, collapse = "\n"), "</div>")
}

small_table_html <- function(x, title, label_col, name_col) {
  rows <- vapply(seq_len(nrow(x)), function(i) {
    hex <- norm_hex(x$color[i])
    paste0("<div class=\"row\">", swatch_span(hex), "<code>",
           if (is.na(hex)) "no color" else hex, "</code> <b>", html_escape(x[[label_col]][i]),
           "</b> ", if (!is.null(name_col)) html_escape(x[[name_col]][i]) else "",
           "<div class=\"links\">", sim_html(hex), "</div></div>")
  }, character(1))
  paste0("<section><h2>", html_escape(title), "</h2>", paste(rows, collapse = "\n"), "</section>")
}

swatches_html <- function(sheet, fam, ep, election, recent) {
  ctry <- ifelse(is_blank(sheet$country), "(no country)", sheet$country)
  ccl <- color_checks(sheet)
  sets <- election_sets(sheet, election, recent)
  cp <- close_pairs(sheet, ccl, sets)
  pair_ctry <- if (nrow(cp)) ctry[cp$a] else character()
  n_norm <- sum(cp$normal)
  n_cvd <- sum(!cp$normal)
  never_norm <- sum(cp$normal & cp$tag == "never won seats together")
  never_cvd <- sum(!cp$normal & cp$tag == "never won seats together")
  cs <- sort(unique(ctry), method = "radix")
  css <- paste(
    "body{font-family:system-ui,Segoe UI,Arial,sans-serif;margin:1.5rem;color:#222;background:#fff}",
    "h1{font-size:1.4rem}h2{font-size:1.15rem;border-bottom:1px solid #ccc;margin-top:2rem}",
    ".row{margin:.5rem 0;padding:.3rem 0;border-bottom:1px solid #eee}",
    ".sw{display:inline-block;width:3.2rem;height:1.4rem;border:1px solid #888;vertical-align:middle;margin-right:.4rem}",
    ".sw.small{width:1.6rem;height:.9rem;margin-left:.6rem}.sw.none{background:#fff;background-image:linear-gradient(45deg,#ddd 25%,transparent 25%,transparent 50%,#ddd 50%,#ddd 75%,transparent 75%);background-size:8px 8px}",
    "code{font-size:.85rem}.flags{color:#a40;font-weight:600;margin-left:.4rem}.chk{color:#060;margin-left:.4rem;font-size:.85rem}",
    ".links{font-size:.85rem;margin-left:3.7rem}.links a{margin-right:.7rem}.note{font-size:.8rem;color:#555;margin-left:3.7rem}",
    ".sim{margin-left:.5rem}nav a{margin-right:.5rem}",
    ".pairs{background:#f6f6f6;padding:.4rem .7rem;margin:.5rem 0}.pairs h3{font-size:.95rem;margin:.2rem 0}",
    ".pair{font-size:.85rem;margin:.25rem 0}.tag{font-weight:600;color:#555}", sep = "\n")
  sec <- vapply(cs, function(cc) {
    rows <- sheet[ctry == cc, , drop = FALSE]
    body <- vapply(seq_len(nrow(rows)), function(i) row_html(rows[i, ]), character(1))
    pb <- pairs_block(cp[pair_ctry == cc, , drop = FALSE], sheet, ccl)
    paste0("<section id=\"", html_escape(cc), "\"><h2>", html_escape(cc), " (", nrow(rows),
           ")</h2>\n", pb, "\n", paste(body, collapse = "\n"), "</section>")
  }, character(1))
  nav <- paste0("<a href=\"#", html_escape(cs), "\">", html_escape(cs), "</a>", collapse = " ")
  paste0("<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n",
         "<title>Party color review swatches</title>\n<style>\n", css, "\n</style>\n</head>\n<body>\n",
         "<h1>Party color review swatches</h1>\n<p>", nrow(sheet),
         " parties. Each row shows the color in the sheet, then the same color as seen with ",
         "deuteranopia and protanopia. Flags are explained in data-raw/README.md.</p>\n",
         "<p>Close pairs, all countries: ", n_norm, " close in normal vision (", never_norm,
         " never won seats together); ", n_cvd, " close only for color-blind readers (", never_cvd,
         " never won seats together); ", never_norm + never_cvd,
         " of the ", n_norm + n_cvd, " never won seats together.</p>\n",
         "<nav>", nav, " <a href=\"#families\">families</a> <a href=\"#ep\">EP groups</a></nav>\n",
         paste(sec, collapse = "\n"), "\n",
         sub("<section>", "<section id=\"families\">",
             small_table_html(fam, "Family colors", "family", "family_short"), fixed = TRUE), "\n",
         sub("<section>", "<section id=\"ep\">",
             small_table_html(ep, "European Parliament group colors", "group", "name"), fixed = TRUE),
         "\n</body>\n</html>\n")
}

# Write text as UTF-8 with LF line ends, whatever the platform
write_text_lf <- function(txt, path) {
  txt <- gsub("\r\n", "\n", txt, fixed = TRUE)
  writeBin(charToRaw(enc2utf8(txt)), path)
}

# Excel-friendly CSV: UTF-8 with BOM, LF, empty fields for missing values
write_review_csv <- function(x, path) {
  x[] <- lapply(x, as.character)
  readr::write_excel_csv(x, path, na = "", eol = "\n")
}

# --- the whole run ---------------------------------------------------------
# Paths are arguments so tests can point at copies.
build_review <- function(src_root = "data-raw/sources",
                         review_dir = "data-raw/review",
                         recent_path = "data-raw/recent_elections.csv",
                         links_path = "data-raw/manual_links.csv",
                         fam_path = "data-raw/family_colors.csv",
                         ep_path = "data-raw/ep_group_colors.csv",
                         extdata_path = "inst/extdata/party_colors.csv",
                         verbose = TRUE, pin = NULL) {
  say <- function(...) if (verbose) cat(..., "\n", sep = "")
  need <- c("partyfacts_core.csv", "partyfacts_external.csv", "parlgov_election.csv",
            "parlgov_party.csv", "wikidata_colors.csv", "wikipedia_colors.csv")
  sdir <- if (is.null(pin)) source_dir(src_root, need) else pinned_dir(src_root, pin, need)
  say("Reading sources from ", sdir, if (is.null(pin)) " (the newest complete folder)" else " (pinned)")
  core <- read_chr(file.path(sdir, "partyfacts_core.csv"))
  external <- read_chr(file.path(sdir, "partyfacts_external.csv"))
  election <- read_chr(file.path(sdir, "parlgov_election.csv"))
  party <- read_chr(file.path(sdir, "parlgov_party.csv"))
  wd <- read_chr(file.path(sdir, "wikidata_colors.csv"))
  wk <- read_chr(file.path(sdir, "wikipedia_colors.csv"))
  recent <- read_recent(recent_path)
  links <- read_manual_links(links_path, party)
  uni <- build_universe(core, external, election, party, recent, links = links,
                        verbose = verbose)
  say("")

  draft <- build_draft(uni, core, external, election, party, wd, wk)
  if (file.exists(file.path(src_root, "vparty.csv"))) {
    say("Note: ", file.path(src_root, "vparty.csv"), " exists, but the V-Party variable ",
        "names are not confirmed, so guide_family and guide_left_right stay empty.")
  }

  sheet_path <- file.path(review_dir, "party_colors_review.csv")
  base <- NULL
  base_from <- "none"
  if (file.exists(sheet_path)) {
    base <- read_chr(sheet_path)
    base_from <- sheet_path
  } else if (file.exists(extdata_path)) {
    base <- read_chr(extdata_path)
    base_from <- extdata_path
  }
  sheet <- merge_review(draft, base, wd, wk,
                        link_pg = links$parlgov_id[links$action %in% "link"])
  info <- attr(sheet, "info")
  attr(sheet, "info") <- NULL
  if (length(info$bad_dates)) {
    warning("checked_on is not a date I can read in ", length(info$bad_dates),
            " row(s); the text was kept. Use 2026-11-05 or 11/5/2026: ",
            paste(info$bad_dates, collapse = "; "), call. = FALSE)
  }

  dir.create(review_dir, recursive = TRUE, showWarnings = FALSE)
  if (file.exists(sheet_path)) {   # byte-for-byte copy of the sheet about to be replaced
    file.copy(sheet_path, file.path(review_dir, "party_colors_review_previous.csv"),
              overwrite = TRUE)
  }
  write_review_csv(sheet, sheet_path)
  # which source folder the sheet was built from (apply_rows.R checks it)
  write_text_lf(paste0(basename(sdir), "\n"), file.path(src_root, "review_sources.txt"))
  if (length(info$relinked)) {
    k <- length(info$relinked)
    more <- if (k > 20) paste0(", and ", k - 20, " more") else ""
    message(k, " row(s) without checked_on now carry the Party Facts ID that manual_links.csv ",
            "gives them, with that party's names, years and Manifesto ID: ",
            paste(utils::head(info$relinked, 20), collapse = ", "), more,
            ". This is what a link fix does; nothing to do.")
  }
  if (length(info$other_pf)) {
    k <- length(info$other_pf)
    more <- if (k > 20) paste0(", and ", k - 20, " more") else ""
    warning(k, " row(s) without checked_on have another Party Facts ID than in the previous sheet, ",
            "although manual_links.csv does not link them: ",
            paste(utils::head(info$other_pf, 20), collapse = ", "), more,
            ". The sources link their ParlGov party elsewhere now; check these rows.", call. = FALSE)
  }
  if (length(info$lost)) {
    k <- length(info$lost)
    shown <- paste(utils::head(info$lost, 20), collapse = ", ")
    more <- if (k > 20) paste0(", and ", k - 20, " more") else ""
    warning(k, " rows without checked_on were rebuilt and lost edits: ", shown, more,
            ". The previous sheet is in party_colors_review_previous.csv; ",
            "copy it elsewhere before the next run, which replaces it. ",
            "Fill in checked_on to keep edits.", call. = FALSE)
  }
  fam <- read_chr(fam_path)
  ep <- read_chr(ep_path)
  write_text_lf(swatches_html(sheet, fam, ep, election, recent),
                file.path(review_dir, "swatches.html"))
  prefill <- make_prefill(core, election, verbose = verbose)
  write_review_csv(prefill, file.path(review_dir, "recent_elections_prefill.csv"))

  list(sheet = sheet, prefill = prefill, info = info, base_from = base_from,
       universe = uni, draft = draft, core = core, election = election)
}
