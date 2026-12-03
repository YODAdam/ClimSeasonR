#' Cessation date of the rainy season
#'
#' Finds the end of the rainy season with a daily bucket water balance. The
#' soil is assumed full (`soil_cap`) on day `from`; each day the rainfall is
#' added and `daily_etp` is removed, and the store is capped at `soil_cap`.
#' The season ends on the first day the store is empty.
#'
#' `x` must hold one value per day starting on 1 January, so that the
#' position in `x` is the day of year.
#'
#' @param x A numeric vector of daily rainfall (mm) for one year, starting on
#'   1 January.
#' @param from Day of year from which the water balance starts (245 is
#'   2 September in a non-leap year and 1 September in a leap year).
#' @param to Last day of year used.
#' @param replaceNA If `TRUE`, missing values are replaced by `NAValues`. If
#'   `FALSE`, any missing value gives `NA`.
#' @param NAValues Value used to replace missing data.
#' @param soil_cap Soil water holding capacity (mm). 70 mm is common in
#'   Burkina Faso.
#' @param UseLastFull If `TRUE`, start from the last day the soil was full
#'   (see [dateoflastefull()]) instead of `from`.
#' @param daily_etp Daily evapotranspiration (mm/day).
#' @return The cessation as a day of year (integer), or `NA` if the soil does
#'   not empty before `to` or missing values prevent a decision.
#' @examples
#' rain <- rep(0, 365)
#' rain[c(250, 260, 270)] <- 20
#' end_season(rain) # 266
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [season_cessation()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
end_season <- function(x, from = 245, to = length(x), replaceNA = FALSE,
                       NAValues = 0.0, soil_cap = 70.0, UseLastFull = FALSE,
                       daily_etp = 5.0) {
  start <- from
  if (UseLastFull) {
    start <- dateoflastefull(x, soil_cap = soil_cap, daily_etp = daily_etp)
  }

  if (is.na(start) || start > to) {
    return(NA)
  }

  x <- x[start:to]

  if (replaceNA) {
    x[is.na(x)] <- NAValues
  } else if (any(is.na(x))) {
    return(NA)
  }

  balance <- soil_cap
  for (k in seq_along(x)) {
    balance <- min(balance + x[k] - daily_etp, soil_cap)
    if (balance <= 0.0) {
      return(as.integer(start + k - 1))
    }
  }

  NA
}
