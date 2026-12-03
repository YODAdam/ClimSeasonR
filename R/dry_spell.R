#' Dry spells in a rainfall series
#'
#' Counts runs of consecutive dry days, that is days with rainfall below
#' `threshold`, and returns the longest run or all runs.
#'
#' @param x A numeric vector of daily rainfall (mm).
#' @param threshold Rainfall (mm) at or above which a day counts as rainy.
#' @param replaceNA If `TRUE`, missing values are replaced by `NAvalues`
#'   before counting. If `FALSE`, `NA` is returned when the share of missing
#'   values exceeds `MaxNAPercent`.
#' @param NAvalues Value used to replace missing data when `replaceNA = TRUE`.
#' @param MaxNAPercent Maximum share of missing values allowed when
#'   `replaceNA = FALSE`, as a fraction between 0 and 1 (`0.25` means 25 %).
#' @param return_max If `TRUE`, return only the longest dry spell. If `FALSE`,
#'   return a list with the maximum and all dry spells.
#' @return If `return_max = TRUE`, a single integer: the length in days of the
#'   longest dry spell (0 if there is none). Otherwise a list with elements
#'   `maximum` and `all_spells` (lengths of all dry spells, in order).
#'   `NA` is returned, with a warning, for an empty vector or too many
#'   missing values.
#' @examples
#' rain <- c(0, 0, 5, 0, 0, 0, 12, 0.5, 3)
#' dry_spell(rain)                     # 3
#' dry_spell(rain, return_max = FALSE) # maximum 3, spells 2 3 1
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [dry_spells()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
dry_spell <- function(x, threshold = 0.85, replaceNA = TRUE, NAvalues = 0.0,
                      MaxNAPercent = 0.25, return_max = TRUE) {
  x <- suppressWarnings(as.numeric(x))

  if (length(x) == 0) {
    warning("Empty vector, NA returned")
    return(NA)
  }

  if (replaceNA) {
    x[is.na(x)] <- NAvalues
  } else if (NAPercent(x) / 100 > MaxNAPercent) {
    warning("Share of missing values exceeds MaxNAPercent. NA returned")
    return(NA)
  }

  runs <- rle(x < threshold)
  spells <- runs$lengths[!is.na(runs$values) & runs$values]
  maximum <- if (length(spells) == 0) 0L else max(spells)

  if (return_max) {
    return(maximum)
  }
  list(maximum = maximum, all_spells = spells)
}
