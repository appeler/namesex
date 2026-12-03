#' First-name patterns in Brazilian election candidate records
#'
#' Look up the recorded female share for a first name with
#' \code{\link{br_pol}}, or estimate it from spelling with
#' \code{\link{br_pol_model}}.
#' @name namesex-package
#' @aliases namesex
#' @import glmnet
#' @docType package
#' @author Gaurav Sood and Luke Sonnet
NULL

#' Brazilian candidate first-name spelling model
#'
#' Binomial lasso fitted to male and female candidate counts by first name
#' in the Brazilian candidate data from 1998 to 2014.
#' @format A fitted glmnet model. The response is the probability of the
#'   female category in these records.
#' @seealso \code{\link{br_pol_model}}
"brazil_lasso_model"
