test_that("lookup preserves accents or pools them on request", {
  expect_equal(br_pol("maria")$pr_women, 76057 / 76440)
  spellings <- c("Jo\u00e3o", "joao")
  expect_equal(length(unique(br_pol(spellings, FALSE)$pr_women)), 1L)
  expect_false(anyNA(br_pol(spellings, FALSE)$pr_women))
  expect_true(is.na(br_pol(NA_character_)$pr_women))
  expect_equal(nrow(br_pol(character())), 0L)
  expect_error(br_pol("ana", NA), class = "namesex_invalid_match")
  expect_error(br_pol_model(1:2), class = "namesex_invalid_names")
})

test_that("adjacent letter sequences preserve repeated occurrences", {
  expect_identical(ngram("anna"), c("an", "nn", "na"))
  expect_identical(ngram("a"), character())
  expect_error(ngram("abc", 0), class = "namesex_invalid_width")
  expect_error(ngram(NA_character_), class = "namesex_invalid_string")
  expect_equal(unname(gen_features("anna")[1, c("n", "nn")]), c(2, 1))
})
