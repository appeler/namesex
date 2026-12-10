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

test_that("pooled lookup recognizes recorded spellings and their dictionary aliases", {
  recorded <- c("sant\u00b4ana", "fc\u00aa", "d\u00b4jmar", "jose\u00b4carlos")
  aliases <- c("sant'ana", "fca", "d'jmar", "jose'carlos")
  inputs <- c(recorded, aliases, " S\u00c1NT\u00b4ANA ", recorded[2], NA, "")
  expected <- c(1, 1, 0, 0, 1, 1, 0, 0, 1, 1, NA, NA)
  expect_equal(br_pol(inputs, FALSE)$pr_women, expected)
  expect_equal(br_pol(recorded, TRUE)$pr_women, c(1, 1, 0, 0))
  expect_equal(nrow(br_pol(character(), FALSE)), 0L)
})

test_that("pooled shares use known-sex record counts across spellings", {
  records <- namesexdata::brazilian_pols
  keys <- clean_names(records$first_name)
  female <- tapply(records$female, keys, sum)
  known <- tapply(records$total_found, keys, sum)
  expected <- as.numeric(female / known)
  expected[known == 0] <- NA_real_
  expect_equal(br_pol(names(known), FALSE)$pr_women, expected, tolerance = 1e-10)
})
