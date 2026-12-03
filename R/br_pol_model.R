#' Estimate the female share among Brazilian candidates with a given first name
#'
#' Uses first and last letters, letter counts and adjacent letter pairs.
#' The reference population is Brazilian election candidates from 1998 to 2014.
#' @param names vector of first names
#' @return A data frame with normalized names and estimated female shares.
#'   Missing and blank names receive NA.
#' @export
#' @examples
#' br_pol_model(c("Maria", "Antonio"))
br_pol_model <- function(names = NULL) {
  names <- clean_names(names)
  valid <- !is.na(names) & nzchar(names)
  probability <- rep(NA_real_, length(names))
  if (any(valid)) {
    model <- namesex::brazil_lasso_model
    x <- spelling_matrix(names[valid], rownames(model$beta))
    probability[valid] <- as.numeric(stats::predict(model, x, type = "response"))
  }
  data.frame(names = names, pr_women = probability, stringsAsFactors = FALSE)
}
