# From the repository root: Rscript data-raw/models/brazil_model.R
library(glmnet)
source("R/helper.R")

data("brazilian_pols", package = "namesexdata")
records <- brazilian_pols[brazilian_pols$total_found > 0, ]
stopifnot(all(records$male + records$female == records$total_found))
Sys.setlocale("LC_COLLATE", "C")
counts <- aggregate(records[c("male", "female")],
                    list(name = clean_names(records$first_name)), sum)
stopifnot(sum(counts$male + counts$female) == sum(records$total_found),
          all(nzchar(counts$name)))

x <- spelling_matrix(counts$name)
# glmnet predicts the second column. Counts already weight each candidate once.
y <- as.matrix(counts[c("male", "female")])

features_for <- function(train) {
  # Keep the original minimum frequency for adjacent letter pairs.
  nchar(colnames(x)) != 2L | Matrix::colSums(x[train, , drop = FALSE]) > 500
}

fit_model <- function(features, outcome, fold) {
  cv <- cv.glmnet(features, outcome, family = "binomial", foldid = fold,
                  nlambda = 20)
  glmnet(features, outcome, family = "binomial", lambda = cv$lambda.min)
}

set.seed(20160720)
test <- sample.int(nrow(y), floor(nrow(y) / 5))
train <- setdiff(seq_len(nrow(y)), test)
columns <- features_for(train)
folds <- sample(rep(1:5, length.out = length(train)))
train_x <- x[train, columns]
test_x <- x[test, columns]

fit <- fit_model(train_x, y[train, ], folds)
corrected <- as.numeric(predict(fit, test_x, type = "response"))
# Equivalent to the original (female share, 1) weighted by the total count.
legacy_y <- cbind(counts$female, rowSums(y))
legacy <- fit_model(train_x, legacy_y[train, ], folds)
old <- 1 - as.numeric(predict(legacy, test_x, type = "response"))
brier <- function(p) {
  sum(y[test, "female"] * (1 - p)^2 + y[test, "male"] * p^2) / sum(y[test, ])
}
cat("Held-out names:", length(test), "candidate records:", sum(y[test, ]), "\n")
print(c(observed_female_share = sum(y[test, "female"]) / sum(y[test, ]),
        old_mean = weighted.mean(old, rowSums(y[test, ])),
        corrected_mean = weighted.mean(corrected, rowSums(y[test, ])),
        old_brier = brier(old), corrected_brier = brier(corrected)))
stopifnot(brier(corrected) < brier(old))

all_rows <- seq_len(nrow(y))
folds <- sample(rep(1:5, length.out = nrow(y)))
brazil_lasso_model <- fit_model(x[, features_for(all_rows)], y, folds)
save(brazil_lasso_model, file = "data/brazil_lasso_model.rda", version = 2)
