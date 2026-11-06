# Helpers that fetch party colors from Wikipedia, Wikidata and partycoloR.
# Called from 01_fetch.R. Needs httr2 and jsonlite; partycoloR for infoboxes.

ua <- "ggpolsci-data-build (https://github.com/Maljahmi/ggpolsci)"

write_csv_lf <- function(x, path) readr::write_csv(x, path, na = "", eol = "\n")

# Download to a temporary file next to `path`, check status and size, then
# rename. Nothing is left at `path` (or the temporary name) after a failure.
download_file <- function(url, path, min_bytes = 1000) {
  tmp <- paste0(path, ".part")
  unlink(tmp)
  on.exit(unlink(tmp), add = TRUE)
  status <- tryCatch({
    resp <- httr2::request(url) |>
      httr2::req_user_agent(ua) |>
      httr2::req_retry(max_tries = 5, retry_on_failure = TRUE) |>
      httr2::req_timeout(300) |>
      httr2::req_perform(path = tmp)
    Sys.sleep(1)
    httr2::resp_status(resp)
  }, error = function(e) {
    message("  ", conditionMessage(e))
    NA_integer_
  })
  size <- if (file.exists(tmp)) file.size(tmp) else 0
  if (is.na(status) || status != 200 || size < min_bytes) {
    stop("Download of ", url, " failed (status ", status, ", ", size, " bytes).",
         call. = FALSE)
  }
  unlink(path)
  if (!file.rename(tmp, path)) stop("Could not move the download to ", path, call. = FALSE)
  invisible(path)
}

# One polite API call: user agent, up to 5 tries, one second of rest after.
api_get <- function(url, query) {
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, ua)
  req <- httr2::req_url_query(req, !!!query)
  req <- httr2::req_retry(req, max_tries = 5, retry_on_failure = TRUE)
  resp <- httr2::req_perform(req)
  Sys.sleep(1)
  jsonlite::fromJSON(httr2::resp_body_string(resp), simplifyVector = FALSE)
}

# Split Wikipedia URLs into host and title: host from the URL, title
# URL-decoded with the #fragment removed. Unparseable URLs give NA.
parse_wiki_url <- function(urls) {
  urls <- as.character(urls)
  host <- sub("^https?://([^/]+)/.*$", "\\1", urls)
  host[!grepl("^https?://[^/]+/", urls)] <- NA_character_
  path <- sub("^https?://[^/]+/", "", urls)
  title <- rep(NA_character_, length(urls))
  is_wiki <- !is.na(host) & grepl("^wiki/", path)
  title[is_wiki] <- sub("^wiki/", "", path[is_wiki])
  is_q <- !is.na(host) & !is_wiki & grepl("title=", path)
  title[is_q] <- sub("^.*[?&]title=([^&#]*).*$", "\\1", path[is_q])
  title <- sub("#.*$", "", title)
  title <- vapply(title, function(t) {
    if (is.na(t)) return(NA_character_)
    d <- tryCatch(utils::URLdecode(t), error = function(e) t)
    Encoding(d) <- "UTF-8"
    d
  }, character(1), USE.NAMES = FALSE)
  title[!is.na(title) & title == ""] <- NA_character_
  data.frame(url = urls, host = host, title = title, stringsAsFactors = FALSE)
}

# Follow normalized/converted/redirect maps (lists of from/to) from a title.
follow_maps <- function(t, maps) {
  for (i in 1:4) {
    changed <- FALSE
    for (m in maps) {
      hit <- match(t, names(m))
      if (!is.na(hit)) {
        t <- m[[hit]]
        changed <- TRUE
      }
    }
    if (!changed) break
  }
  t
}

# URLs -> Wikidata item IDs (NA when the page has none). Calls the API of each
# URL's own host, 50 titles per call.
wikipedia_items <- function(urls) {
  pu <- parse_wiki_url(urls)
  out <- rep(NA_character_, length(urls))
  ok <- !is.na(pu$host) & !is.na(pu$title)
  for (h in unique(pu$host[ok])) {
    idx <- which(ok & pu$host == h)
    ut <- unique(pu$title[idx])
    item_of <- list()
    for (ch in split(ut, ceiling(seq_along(ut) / 50))) {
      res <- api_get(paste0("https://", h, "/w/api.php"),
                     list(action = "query", prop = "pageprops",
                          ppprop = "wikibase_item", redirects = 1,
                          format = "json", formatversion = 2,
                          titles = paste(ch, collapse = "|")))
      q <- res$query
      mk <- function(lst) {
        m <- lapply(lst, function(z) z$to)
        names(m) <- vapply(lst, function(z) z$from, "")
        m
      }
      maps <- list(mk(q$normalized), mk(q$converted), mk(q$redirects))
      pages <- q$pages
      pt <- vapply(pages, function(p) p$title, "")
      pitem <- vapply(pages, function(p) {
        if (isTRUE(p$missing) || is.null(p$pageprops$wikibase_item)) NA_character_
        else p$pageprops$wikibase_item
      }, "")
      for (t in ch) {
        final <- follow_maps(t, maps)
        item_of[[t]] <- pitem[match(final, pt)]
      }
    }
    out[idx] <- unlist(item_of[pu$title[idx]], use.names = FALSE)
  }
  out
}

# Pick the P465 color of one entity: not deprecated, preferred first, else the
# first normal one. Returns list(color, n) with "#RRGGBB" uppercase.
pick_p465 <- function(claims) {
  st <- claims$P465
  if (is.null(st)) return(list(color = NA_character_, n = 0L))
  vals <- character(0); ranks <- character(0)
  for (s in st) {
    if (identical(s$rank, "deprecated")) next
    v <- s$mainsnak$datavalue$value
    if (!identical(s$mainsnak$snaktype, "value") || !is.character(v) ||
        length(v) != 1 || !grepl("^#?[0-9A-Fa-f]{6}$", v)) next
    vals <- c(vals, toupper(paste0("#", sub("^#", "", v))))
    ranks <- c(ranks, s$rank)
  }
  if (!length(vals)) return(list(color = NA_character_, n = 0L))
  pick <- if (any(ranks == "preferred")) vals[ranks == "preferred"][1] else vals[1]
  list(color = pick, n = length(vals))
}

# Wikidata IDs -> data.frame(wikidata_id, color, n_colors); 50 IDs per call.
wikidata_colors <- function(ids) {
  ids <- unique(ids[!is.na(ids)])
  res <- data.frame(wikidata_id = character(0), color = character(0),
                    n_colors = integer(0), stringsAsFactors = FALSE)
  for (ch in split(ids, ceiling(seq_along(ids) / 50))) {
    r <- api_get("https://www.wikidata.org/w/api.php",
                 list(action = "wbgetentities", ids = paste(ch, collapse = "|"),
                      props = "claims", format = "json"))
    got <- list()
    for (ent in r$entities) {
      pk <- pick_p465(ent$claims)
      for (id in c(ent$id, ent$redirects$from)) {
        got[[id]] <- pk
      }
    }
    for (id in ch) {
      pk <- got[[id]]
      if (is.null(pk)) pk <- list(color = NA_character_, n = 0L)
      res[nrow(res) + 1, ] <- list(id, pk$color, as.integer(pk$n))
    }
  }
  res
}

# Infobox colors from partycoloR in chunks of 25 (NA when none or on failure).
wikipedia_infobox_colors <- function(urls, rest = 1) {
  out <- rep(NA_character_, length(urls))
  for (ix in split(seq_along(urls), ceiling(seq_along(urls) / 25))) {
    out[ix] <- partycoloR::get_party_color(urls[ix], all_colors = FALSE,
                                           normalize = TRUE)
    Sys.sleep(rest)
  }
  out
}

# Wikipedia stage. `todo`: partyfacts_id and wikipedia_url still to fetch;
# `prev`: rows kept from earlier files (or NULL); `keep`: keys of rows still
# wanted. Saves after each finished block, and only rows from finished blocks
# (plus `prev`) are written, so an interrupted run asks again for the rest.
# `fetch` is the function that turns a vector of URLs into colors.
wikipedia_stage <- function(todo, prev, keep, path, today,
                            fetch = wikipedia_infobox_colors, block = 100) {
  cols <- c("partyfacts_id", "wikipedia_url", "color", "fetched_on")
  key <- function(x) paste(x$partyfacts_id, x$wikipedia_url)
  urls <- unique(todo$wikipedia_url)
  got <- stats::setNames(rep(NA_character_, length(urls)), urls)
  done <- character(0)
  save_now <- function() {
    cur <- todo[todo$wikipedia_url %in% done, ]
    cur$color <- unname(got[cur$wikipedia_url])
    cur$fetched_on <- today
    all <- rbind(prev, cur[cols])
    all <- all[key(all) %in% keep, ]
    write_csv_lf(all[order(all$partyfacts_id), ], path)
    all
  }
  blocks <- split(urls, ceiling(seq_along(urls) / block))
  for (b in seq_along(blocks)) {
    got[blocks[[b]]] <- fetch(blocks[[b]])
    done <- c(done, blocks[[b]])
    save_now()
    cat("  Wikipedia block ", b, " of ", length(blocks), "\n", sep = "")
  }
  # partycoloR returns NA both for "no color" and for a failed request, so
  # try the English pages without a color once more
  again <- urls[is.na(got) & grepl("^https?://(en\\.)?wikipedia\\.org/wiki/", urls)]
  if (length(again)) {
    got[again] <- fetch(again)
    cat("  Second try for ", length(again), " English pages with no color: ",
        sum(!is.na(got[again])), " now have one\n", sep = "")
  }
  save_now()
}
