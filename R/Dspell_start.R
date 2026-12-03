#' Longest dry spell at the beginning of the rainy season
#'
#' Longest dry spell between the onset and the end of the early season
#' (`period` days after the onset, or the last rainy day before it).
#'
#' @param x A numeric vector of daily rainfall (mm), starting on 1 January.
#' @param from Onset day of year, by default computed with [dt_start()].
#' @param period Number of days after the onset that the early season lasts,
#'   for example until flowering.
#' @param threshold Rainfall (mm) at or above which a day counts as rainy.
#' @param Tolastrain If `TRUE`, the window ends on the last rainy day before
#'   `from + period` (see [begin_to_end()]), so a dry spell still running at
#'   that date is not counted.
#' @return The longest dry spell in days (integer), or `NA` if there is no
#'   onset.
#' @examples
#' rain <- rep(0, 365)
#' rain[c(150, 155, 170, 199, 210)] <- 10
#' Dspell_start(rain, from = 150) # 28: days 171 to 198
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [early_dry_spell()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
Dspell_start <- function(x, from = dt_start(x), period = 50, threshold = 0.85,
                         Tolastrain = TRUE) {
  if (is.na(from)) {
    return(NA)
  }

  to <- min(from + period, length(x))
  if (Tolastrain) {
    to <- begin_to_end(x, from = from, period = period, threshold = threshold)
  }

  dry_spell(x[from:to], threshold = threshold)
}
