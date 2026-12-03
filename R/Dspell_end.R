#' Longest dry spell at the end of the rainy season
#'
#' Longest dry spell between the end of the early season (`Fromstart` days
#' after the onset, or the last rainy day before it) and the cessation date.
#'
#' @param x A numeric vector of daily rainfall (mm), starting on 1 January.
#' @param from Onset day of year, by default computed with [dt_start()].
#' @param to Cessation day of year, by default computed with [end_season()].
#' @param Fromstart Number of days after the onset at which the late season
#'   starts.
#' @param threshold Rainfall (mm) at or above which a day counts as rainy.
#' @param Fromlastrain If `TRUE`, the window starts on the last rainy day
#'   before `from + Fromstart` (see [begin_to_end()]).
#' @return The longest dry spell in days (integer), or `NA` if the onset or
#'   cessation is missing or the window is empty.
#' @examples
#' rain <- rep(0, 365)
#' rain[c(150, 170, 199, 210, 240)] <- 10
#' Dspell_end(rain, from = 150, to = 260) # 29: days 211 to 239
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [late_dry_spell()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
Dspell_end <- function(x, from = dt_start(x), to = end_season(x),
                       Fromstart = 50, threshold = 0.85, Fromlastrain = TRUE) {
  if (is.na(from) || is.na(to)) {
    return(NA)
  }

  start <- from + Fromstart
  if (Fromlastrain) {
    start <- begin_to_end(x, from = from, period = Fromstart,
                          threshold = threshold)
  }

  if (is.na(start) || start > to) {
    return(NA)
  }

  dry_spell(x[start:to], threshold = threshold, return_max = TRUE)
}
