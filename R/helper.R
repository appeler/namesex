#' Generate Features for ML model of classification
#'
#' Count first letters, last letters, individual letters and adjacent pairs
#' after normalizing each name.
#'
#' @param names vector of names
#'
#' @return A matrix with one row per name and one column per observed feature.
#' @export
#'

gen_features <- function(names = NULL) {
  x <- as.matrix(spelling_matrix(clean_names(names)))
  if (!ncol(x)) {
    return(x)
  }
  labels <- colnames(x)
  # Keep the public matrix layout: position indicators, letters, then pairs.
  feature_order <- c(
    sort(labels[startsWith(labels, "last_letter")]),
    sort(labels[startsWith(labels, "first_letter")]),
    labels[nchar(labels) == 1L], labels[nchar(labels) == 2L]
  )
  x <- x[, feature_order, drop = FALSE]
  rownames(x) <- as.character(seq_len(nrow(x)))
  x
}

# Repeated sparse-matrix indices add up to the count of a letter or bigram.
# Passing the fitted vocabulary keeps prediction columns in training order.
spelling_matrix <- function(names, vocabulary = NULL) {
  letters <- strsplit(names, "", fixed = TRUE)
  tokens <- lapply(letters, function(chars) {
    n <- length(chars)
    if (n == 0L || anyNA(chars)) {
      return(character())
    }
    pairs <- if (n > 1L) paste0(chars[-n], chars[-1L])
    c(
      paste0("last_letter", chars[n]), paste0("first_letter", chars[1L]),
      chars, pairs
    )
  })
  terms <- unlist(tokens, use.names = FALSE)
  if (is.null(vocabulary)) vocabulary <- unique(terms)
  rows <- rep(seq_along(names), lengths(tokens))
  columns <- match(terms, vocabulary)
  keep <- !is.na(columns)
  Matrix::sparseMatrix(
    i = rows[keep], j = columns[keep], x = 1,
    dims = c(length(names), length(vocabulary)),
    dimnames = list(NULL, vocabulary)
  )
}

#' Trim whitespace, lowercase names and optionally remove accents
#'
#' @param names vector of names
#' @param encoding target encoding, or NULL to retain accents
#'
#' @return vector of cleaned names
#' @export
#'
clean_names <- function(names = NULL,
                        encoding = "ASCII//TRANSLIT") {
  if (!is.null(names) && !(is.character(names) && is.null(dim(names)))) {
    rlang::abort("Supply a character vector of names.", class = "namesex_invalid_names")
  }
  c_names <- tolower(trimws(as.character(names)))

  if (identical(encoding, "ASCII//TRANSLIT")) {
    c_names <- stringi::stri_trans_general(c_names, "Latin-ASCII")
  } else if (!is.null(encoding)) {
    c_names <- iconv(c_names, to = encoding)
  }

  c_names
}

#' Generates ngrams of characters
#'
#' @param xs string to be chunked
#' @param n 'n'-grams to generate
#'
#' @return character vector of all ngrans
#' @export
#'
ngram <- function(xs, n = 2) {
  if (!rlang::is_string(xs)) {
    rlang::abort("Supply one non-missing string for `xs`.", class = "namesex_invalid_string")
  }
  if (!is.numeric(n) || length(n) != 1L || !is.finite(n) || n < 1 || n != floor(n)) {
    rlang::abort("Supply one positive integer for `n`.", class = "namesex_invalid_width")
  }
  if (n > nchar(xs)) {
    return(character())
  }
  starts <- seq_len(nchar(xs) - n + 1L)
  substring(xs, starts, starts + n - 1L)
}
