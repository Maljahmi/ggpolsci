# ParlGov-to-Party Facts links, shared by parlgov_elections.R and
# parlgov_cabinets.R. Needs read_chr() from data-raw/R/universe.R (source it
# first). Run from the package root.
#
# pf_link_ids(parlgov_ids, party_table): the Party Facts ID (integer, NA when
# there is none) of each ParlGov party ID in `parlgov_ids`. First the party
# table (the same ID the colors use), then the hand links, then the Party Facts
# external table (dataset "parlgov"; one party with several IDs: a
# non-technical one first, then the lowest). Stops if an ID is not in the core
# table. Pseudo-parties ("others" etc) are not handled here: the caller sets
# their ID to NA.
pf_link_ids <- function(pid, party_table, pf_dir = "data-raw/sources/2026-11-26",
                        manual_links = "data-raw/manual_links.csv") {
  core <- read_chr(file.path(pf_dir, "partyfacts_core.csv"))
  tech <- core$technical %in% c("1", "TRUE", "true")
  tech_of <- stats::setNames(tech, core$partyfacts_id)
  ex <- read_chr(file.path(pf_dir, "partyfacts_external.csv"))
  ex <- ex[ex$dataset_key == "parlgov", ]
  ex$partyfacts_id <- suppressWarnings(as.integer(ex$partyfacts_id))
  ex <- ex[!is.na(ex$partyfacts_id), ]
  ex$tech <- unname(tech_of[as.character(ex$partyfacts_id)])
  ex$tech[is.na(ex$tech)] <- FALSE
  ex <- ex[order(ex$tech, ex$partyfacts_id), ]
  ex <- ex[!duplicated(ex$dataset_party_id), ]
  lk <- read_chr(manual_links)
  lk_link <- lk[lk$action == "link", ]

  pf <- ex$partyfacts_id[match(pid, ex$dataset_party_id)]
  i <- match(pid, lk_link$parlgov_id)
  pf[!is.na(i)] <- as.integer(lk_link$partyfacts_id[i[!is.na(i)]])
  i <- match(pid, party_table$parlgov_id)
  pf[!is.na(i)] <- party_table$partyfacts_id[i[!is.na(i)]]
  if (!all(na.omit(pf) %in% as.integer(core$partyfacts_id))) {
    stop("pf_link_ids: a Party Facts ID is not in the core table", call. = FALSE)
  }
  pf
}
