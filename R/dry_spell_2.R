#' Dry spells with explicit handling of missing values
#'
#' A variant of [dry_spell()] that can keep track of missing values: with
#' `IncludeNA = TRUE`, a missing day ends the current dry spell and an `NA` is
#' placed in the output where the gap was, so a spell interrupted by missing
#' data is not mistaken for two complete spells.
#'
#' @param x A numeric vector of daily rainfall (mm).
#' @param threshold Rainfall (mm) at or above which a day counts as rainy.
#' @param NAValues Value used to replace missing data when both `IncludeNA`
#'   and `DropNA` are `FALSE`.
#' @param from,to First and last positions of `x` to use.
#' @param IncludeNA If `TRUE`, missing values break dry spells and are marked
#'   with `NA` in the output.
#' @param DropNA If `TRUE`, missing values are removed before counting. Takes
#'   priority over `IncludeNA`.
#' @param NaMaxPercent Maximum share of missing values allowed, as a fraction
#'   between 0 and 1 (`0.25` means 25 %).
#' @return A list with `maximum`, the longest dry spell in days, and
#'   `dry_spls`, all dry spells in order (with `NA` marking gaps when
#'   `IncludeNA = TRUE`). `NA` is returned, with a warning, for non-numeric
#'   or empty input, and without a warning when too many values are missing.
#' @examples
#' rain <- c(0, 0, 5, 0, NA, 0, 0, 12, 0, 3)
#' dry_spell_2(rain)
#' dry_spell_2(rain, IncludeNA = FALSE) # NA replaced by 0
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [dry_spells()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
dry_spell_2 <- function(x, threshold = 0.85, NAValues = 0.0, from = 1,
                        to = length(x), IncludeNA = TRUE, DropNA = FALSE,
                        NaMaxPercent = 0.25) {
  if (!is.numeric(x)) {
    warning("Non numeric values: check the vector data type. NA returned")
    return(NA)
  }

  if (length(x) == 0 || from > to) {
    warning("Empty vector: NA returned")
    return(NA)
  }

  x <- x[from:to]

  if (NAPercent(x) / 100 > NaMaxPercent) {
    return(NA)
  }

  if (DropNA) {
    IncludeNA <- FALSE
    x <- x[!is.na(x)]
  } else if (!IncludeNA) {
    x[is.na(x)] <- NAValues
  }

  count <- 0
  ss <- 0
  is_na <- FALSE

  for (i in seq_along(x)) {
    if (is.na(x[i])) {
      ss <- c(ss, count)
      count <- 0
      is_na <- TRUE
    } else if (x[i] < threshold) {
      count <- count + 1
    } else {
      if (is_na) {
        ss <- c(ss, NA)
        is_na <- FALSE
      }
      ss <- c(ss, count)
      count <- 0
    }
  }
  ss <- c(ss, count)

  list(maximum = max(ss, na.rm = TRUE), dry_spls = ss[is.na(ss) | ss != 0])
}
