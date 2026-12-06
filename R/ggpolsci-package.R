#' ggpolsci: Party Colors, Seat Charts and Figure Tools for Political Science
#'
#' A checked table of party colors keyed by Party Facts IDs, color scales for
#' ggplot2, seat charts, a figure theme, readability checks and citation text.
#'
#' @importFrom rlang .data
#' @importFrom stats ave
#' @keywords internal
"_PACKAGE"

# names used inside from_theme() in aes(), which ggplot2 evaluates against the theme
# and "party", the column name election_indices() reads in system_one()
utils::globalVariables(c("ink", "paper", "fontsize", "party"))
