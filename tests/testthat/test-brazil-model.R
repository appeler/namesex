test_that("the fitted model scores spelling consistently", {
  sample_names <- c("Maria", "Ana", "Antonio")
  observed <- br_pol(sample_names)$pr_women
  estimated <- br_pol_model(sample_names)$pr_women
  # These frequent names have near-unanimous recorded sex. The old fit gave
  # both Maria and Ana a probability below 0.5.
  expect_lt(max(abs(observed - estimated)), 0.15)
  expect_identical(estimated[1], br_pol_model("Maria")$pr_women)
  accented <- br_pol_model(c("Jo\u00e3o", "Joao", NA, ""))
  expect_identical(accented$pr_women[1], accented$pr_women[2])
  expect_true(all(is.na(accented$pr_women[3:4])))
})

test_that("candidate-weighted scores reproduce the training share", {
  # The unpenalized logistic intercept should reproduce the observed overall
  # female share when predictions are weighted by the original record counts.
  records <- namesexdata::brazilian_pols
  observed_share <- sum(records$female) / sum(records$total_found)
  scores <- br_pol_model(records$first_name)$pr_women
  expect_lt(abs(weighted.mean(scores, records$total_found) - observed_share), 1e-4)
})
