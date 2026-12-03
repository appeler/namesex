#' Generate Features for ML model of classification
#'
#' Count first letters, last letters, individual letters and adjacent pairs after normalizing each name.
#'
#' @param names vector of names
#' 
#' @return matrix that is used in our basic ML classification model. May be have more columns than the fit model. Make sure to only keep columns found in the model.
#' @export
#' 

gen_features <- function(names = NULL) {
  x <- as.matrix(spelling_matrix(clean_names(names)))
  if (!ncol(x)) return(x)
  labels <- colnames(x)
  # Keep the public matrix layout: position indicators, letters, then pairs.
  layout <- c(sort(labels[startsWith(labels, "last_letter")]),
             sort(labels[startsWith(labels, "first_letter")]),
             labels[nchar(labels) == 1L], labels[nchar(labels) == 2L])
  x <- x[, layout, drop = FALSE]
  rownames(x) <- as.character(seq_len(nrow(x)))
  x
}

# Repeated sparse-matrix indices add up to the count of a letter or bigram.
# Passing the fitted vocabulary keeps prediction columns in training order.
spelling_matrix <- function(names, vocabulary = NULL) {
  letters <- strsplit(names, "", fixed = TRUE)
  tokens <- lapply(letters, function(chars) {
    n <- length(chars)
    if (n == 0L || anyNA(chars)) return(character())
    pairs <- if (n > 1L) paste0(chars[-n], chars[-1L])
    c(paste0("last_letter", chars[n]), paste0("first_letter", chars[1L]),
      chars, pairs)
  })
  terms <- unlist(tokens, use.names = FALSE)
  if (is.null(vocabulary)) vocabulary <- unique(terms)
  rows <- rep(seq_along(names), lengths(tokens))
  columns <- match(terms, vocabulary)
  keep <- !is.na(columns)
  Matrix::sparseMatrix(i = rows[keep], j = columns[keep], x = 1,
                       dims = c(length(names), length(vocabulary)),
                       dimnames = list(NULL, vocabulary))
}

#' Trim whitespace, lowercase names and optionally remove accents
#'
#' @param names vector of names
#' @param encoding target encoding, or NULL to retain accents
#' 
#' @return vector of cleaned names
#' @export
#' 
clean_names <- function(names=NULL,
                        encoding="ASCII//TRANSLIT"){
  
  c_names <- tolower(trimws(as.character(names)))
  
  if (identical(encoding, "ASCII//TRANSLIT")) {
    c_names <- stringi::stri_trans_general(c_names, "Latin-ASCII")
  } else if (!is.null(encoding)) {
    c_names <- iconv(c_names, to = encoding)
  }
  
  return(c_names)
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
  if (nchar(xs) >= n) {
    c(substr(xs, 1, n), ngram(substr(xs, 2, nchar(xs)), n))
  }
}
