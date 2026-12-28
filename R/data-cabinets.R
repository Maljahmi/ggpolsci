#' Cabinets of 37 parliamentary democracies, from ParlGov
#'
#' One row per party in each cabinet of the 37 countries of
#' [parlgov_elections], from ParlGov's 2024 Release. Use it with
#' [cabinet_timeline()] and `autoplot()` for a timeline of who governed.
#'
#' @section Source and license:
#' The table is the `view_cabinet` table of the ParlGov 2024 Release (Doring
#' and Manow 2024, Harvard Dataverse,
#' \doi{10.7910/DVN/2VZ5ZC}), which is
#' released under CC0 1.0. Only the rows of the parties that are in the cabinet
#' (`cabinet_party == 1`) are kept, for the countries of [parlgov_elections].
#' Party Facts IDs are linked the same way as in [parlgov_elections]. It is
#' built by `data-raw/parlgov_cabinets.R`.
#'
#' @section The end of the data:
#' The release ends in mid-2024: the last cabinet of each country has
#' `last_in_release = TRUE`, and its `end_date` is 2024-08-12, the end of the
#' release, not the day the cabinet really ended. Cabinets formed after the
#' release are not in the table.
#'
#' @section Dates and seats:
#' `end_date` of a cabinet is the `start_date` of the next cabinet of the
#' country (ParlGov does not give an end date). Six cabinets came before years
#' of war, dictatorship or colonial rule that ParlGov leaves out, so they have
#' the date they really ended: Dollfuss (Austria), Hitler (Germany), Stauning V
#' (Denmark), Cajander III (Finland), Mintoff I (Malta) and De Geer II
#' (Netherlands). `seats` is the party's seats in
#' the election before the cabinet, not its seats on the day the cabinet was
#' formed. A cabinet has no prime minister's party when ParlGov marks none
#' (37 cabinets).
#'
#' @format A data frame with one row per cabinet party and these columns:
#' \describe{
#'   \item{country}{Country code, as in [parlgov_elections].}
#'   \item{cabinet_id}{ParlGov's cabinet ID.}
#'   \item{cabinet_name}{ParlGov's cabinet name, such as "Merkel V".}
#'   \item{start_date}{The day the cabinet took office.}
#'   \item{end_date}{The day the next cabinet took office, or the day the
#'     cabinet ended for the six above; 2024-08-12 for the last cabinet of each
#'     country.}
#'   \item{last_in_release}{`TRUE` for the last cabinet of each country in the
#'     release, whose `end_date` is the end of the release.}
#'   \item{caretaker}{`TRUE` for a caretaker cabinet.}
#'   \item{prime_minister}{`TRUE` for the party of the prime minister.}
#'   \item{party_id_parlgov}{ParlGov's party ID.}
#'   \item{partyfacts_id}{Party Facts ID, or `NA` when ParlGov's party has none.}
#'   \item{party_name_short}{ParlGov's short party name.}
#'   \item{seats}{The party's seats in the election before the cabinet.}
#' }
#' @source ParlGov 2024 Release, Harvard Dataverse,
#'   \doi{10.7910/DVN/2VZ5ZC}.
#' @references
#' Doring, H. and Manow, P. (2024). Parliaments and governments database
#' (ParlGov): Information on parties, elections and cabinets in established
#' democracies. 2024 Release. Harvard Dataverse.
#' \doi{10.7910/DVN/2VZ5ZC}
#' @family cabinets
#' @seealso [cabinet_timeline()]
#' @examples
#' head(parlgov_cabinets)
"parlgov_cabinets"
