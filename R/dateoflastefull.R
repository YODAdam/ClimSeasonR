#' Last day on which the soil water store is full
#'
#' Runs a daily bucket water balance (rain minus a constant evapotranspiration,
#' bounded between 0 and `soil_cap`) from an empty soil and returns the last
#' day on which the store is full.
#'
#' @param x A numeric vector of daily rainfall (mm), starting on 1 January.
#' @param from,to First and last positions of `x` to use.
#' @param soil_cap Soil water holding capacity (mm). 70 mm is common in
#'   Burkina Faso.
#' @param daily_etp Daily evapotranspiration (mm/day).
#' @param replaceNA If `TRUE`, missing values are replaced by `NAValues`. If
#'   `FALSE`, any missing value gives `NA` with a warning.
#' @param NAValues Value used to replace missing data.
#' @return The last day of year (position in `x`) on which the store is full,
#'   or `NA` if it never fills.
#' @examples
#' rain <- rep(0, 365)
#' rain[c(200, 230)] <- 80
#' dateoflastefull(rain) # 230
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [season_cessation()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
dateoflastefull <- function(x, from = 1, to = length(x), soil_cap = 70.0,
                            daily_etp = 5.0, replaceNA = TRUE,
                            NAValues = 0.0) {
  if (length(x) == 0 || from > to) {
    return(NA)
  }

  if (replaceNA) {
    x[is.na(x)] <- NAValues
  } else if (any(is.na(x[from:to]))) {
    warning("Missing data in x and replaceNA = FALSE: NA returned")
    return(NA)
  }

  balance <- 0.0
  full_day <- NA_integer_

  for (day in from:to) {
    balance <- min(max(balance + x[day] - daily_etp, 0.0), soil_cap)
    if (balance >= soil_cap) {
      full_day <- day
    }
  }

  full_day
}
