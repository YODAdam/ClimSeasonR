#' Last rainy day of the early season
#'
#' Returns the last rainy day (rain at or above `threshold`) on or before day
#' `from + period`. It closes the window used by [Dspell_start()] and opens
#' the window used by [Dspell_end()].
#'
#' @param x A numeric vector of daily rainfall (mm), starting on 1 January.
#' @param from Onset day of year, by default computed with [dt_start()].
#' @param period Number of days after the onset that the early season lasts,
#'   for example until flowering.
#' @param threshold Rainfall (mm) at or above which a day counts as rainy.
#' @return A day of year (integer), or `NA` if `from` is `NA` or no rainy day
#'   is found.
#' @examples
#' rain <- rep(0, 365)
#' rain[c(150, 170, 199, 210)] <- 10
#' begin_to_end(rain, from = 150, period = 50) # 199
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [early_dry_spell()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
begin_to_end <- function(x, from = dt_start(x), period = 50, threshold = 0.85) {
  if (is.na(from)) {
    return(NA)
  }
  last <- min(from + period, length(x))
  rainy <- which(x[seq_len(last)] >= threshold)
  if (length(rainy) == 0) {
    return(NA)
  }
  max(rainy)
}
