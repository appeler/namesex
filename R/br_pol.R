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
  if (matchAccent) {
    counts <- namesexdata::brazilian_pols
    key <- clean_names(names, encoding = NULL)
    share <- counts$pr_women[match(key, counts$first_name)]
  } else {
    key <- clean_names(names)
    share <- unname(pooled_shares()[key])
  }
  data.frame(names = key, pr_women = share, stringsAsFactors = FALSE)
}

# Build the pooled lookup once per session using the same keys as the caller.
pooled_shares <- local({
  shares <- NULL
  function() {
    if (is.null(shares)) {
      counts <- namesexdata::brazilian_pols
      key <- clean_names(counts$first_name)
      totals <- rowsum(counts[c("female", "total_found")], key, reorder = FALSE)
      share <- totals$female / totals$total_found
      share[totals$total_found == 0] <- NA_real_
      names(share) <- rownames(totals)

      # Some published ASCII aliases (e.g. "fca") occur only in the old index.
      aliases <- setdiff(counts$first_name_noaccent, names(share))
      legacy <- counts$pr_women_noaccent[match(aliases, counts$first_name_noaccent)]
      names(legacy) <- aliases
      shares <<- c(share, legacy)
    }
    shares
  }
})
