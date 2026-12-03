#' Convert days of year to day and month labels
#'
#' Converts days of year (1 to 366) to labels such as `"26/Jun"`, or
#' `"26/Jun/2020"` when `year` is given.
#'
#' @param julian An integer vector of days of year.
#' @param year Optional year, or vector of years the same length as `julian`.
#'   When given, it decides whether the year is a leap year and is appended to
#'   the label.
#' @param leap Used only when `year` is `NULL`: whether to count days as in a
#'   leap year. Note that the default `TRUE` makes day 60 `"29/Feb"`.
#' @param format Currently ignored; kept for backward compatibility.
#' @return A character vector of the same length as `julian`. Values outside
#'   1 to 366 (or 365 in a non-leap year) give `NA` with a warning.
#' @examples
#' julian_todate(178)                     # "26/Jun"
#' julian_todate(c(1, 60, 366))           # "1/Jan" "29/Feb" "31/Dec"
#' julian_todate(60, year = 2021)         # "1/Mar/2021"
#' @export
julian_todate <- function(julian, year = NULL, leap = TRUE,
                          format = "%yyyy/%mm/%dd") {
  julian <- suppressWarnings(as.integer(julian))

  if (is.null(year)) {
    ref_year <- rep(if (leap) 2000L else 2001L, length(julian))
  } else {
    ref_year <- rep_len(as.integer(year), length(julian))
  }

  n_days <- ifelse(is_leapyear(ref_year), 366L, 365L)
  bad <- !is.na(julian) & (julian < 1 | julian > n_days)
  if (any(bad)) {
    warning("Day of year outside the year or not positive. NA returned for those values")
    julian[bad] <- NA_integer_
  }

  dates <- as.Date(paste0(ref_year, "-01-01")) + (julian - 1L)
  out <- paste0(as.integer(format(dates, "%d")), "/",
                month.abb[as.integer(format(dates, "%m"))])
  if (!is.null(year)) {
    out <- paste0(out, "/", ref_year)
  }
  out[is.na(julian)] <- NA_character_
  out
}
