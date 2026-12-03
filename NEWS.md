# namesex (development version)

* `br_pol_model()` fits the male and female candidate counts directly.
  Recompute estimates made with the original spelling model.
* `br_pol()` consistently pools accented spellings when requested and accepts
  empty input. Both estimators now require a character vector of first names.
* `ngram()` validates its width and returns an empty character vector for a
  string shorter than the requested width.

# namesex 0.1

* Added the Brazilian candidate first-name lookup and the original spelling model.
