#' Test whether a year is a leap year
#'
#' @param year An integer vector of years.
#' @return A logical vector, `TRUE` for leap years.
#' @examples
#' is_leapyear(2020) # TRUE
#' is_leapyear(2021) # FALSE
#' is_leapyear(c(1900, 2000)) # FALSE TRUE
#' @export
is_leapyear <- function(year = 2021) {
  ((year %% 4 == 0) & !(year %% 100 == 0)) | (year %% 400 == 0)
}
