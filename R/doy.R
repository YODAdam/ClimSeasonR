#' Day of year of a date
#'
#' Returns the day of year (1 to 366), often called the Julian day in
#' agroclimatology, for each date.
#'
#' @param date A `Date` vector, or a character vector parsed with `format`.
#' @param format Format used to parse `date` when it is not already a `Date`.
#' @return An integer vector of days of year. Dates that cannot be parsed give
#'   `NA`.
#' @examples
#' doy(as.Date("2020-03-01")) # 61, leap year
#' doy("2021/03/01")          # 60
#' doy(c("2021/01/01", "2021/12/31"))
#' @export
doy <- function(date, format = "%Y/%m/%d") {
  if (!inherits(date, "Date")) {
    date <- as.Date(date, format = format)
  }
  as.integer(format(date, "%j"))
}
