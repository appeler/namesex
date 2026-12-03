#' Look up the recorded female share by Brazilian first name
#'
#' @param names Character vector of first names.
#' @param matchAccent If TRUE, match accented spellings separately. If FALSE,
#'   use counts pooled across spellings that differ only in accents.
#' @return A data frame with normalized names and the female share among
#'   candidate records with known sex. Unmatched names receive NA.
#' @export
#' @examples
#' br_pol(c("Maria", "Antonio"))
br_pol <- function(names = NULL, matchAccent = TRUE) { # nolint: object_name_linter.
  if (!rlang::is_bool(matchAccent)) {
    rlang::abort("Supply TRUE or FALSE for `matchAccent`.", class = "namesex_invalid_match")
  }
  counts <- namesexdata::brazilian_pols
  if (matchAccent) {
    key <- clean_names(names, encoding = NULL)
    share <- counts$pr_women[match(key, counts$first_name)]
  } else {
    key <- clean_names(names)
    share <- counts$pr_women_noaccent[match(key, counts$first_name_noaccent)]
  }
  data.frame(names = key, pr_women = share, stringsAsFactors = FALSE)
}
