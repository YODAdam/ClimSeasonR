#' Water stress spells from a daily water balance
#'
#' Runs a daily bucket water balance (rain minus a constant evapotranspiration,
#' bounded between 0 and `soilFull`) and returns the lengths of runs of days
#' on which the store is empty, i.e. days of water stress.
#'
#' @param x A numeric vector of daily rainfall (mm).
#' @param from,to First and last positions of `x` to use.
#' @param setNA Value used to replace missing data when `replaceNA = TRUE`.
#' @param replaceNA If `TRUE`, missing values are replaced by `setNA`.
#' @param dropNA If `TRUE`, missing values are removed before computing.
#'   Takes priority over `replaceNA`.
#' @param dailyPET Daily potential evapotranspiration (mm/day).
#' @param soilFull Soil water holding capacity (mm).
#' @param NaMaxPercent Maximum share of missing values allowed, as a fraction
#'   between 0 and 1 (`0.25` means 25 %).
#' @return An integer vector of stress spell lengths in days, in order. When
#'   missing values are kept, a gap resets the balance and is marked by `NA`.
#'   Returns `NA` if there is no stress spell or too many missing values.
#' @examples
#' rain <- c(10, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0)
#' stress_spell(rain)
#' @export
stress_spell <- function(x, from = 1, to = length(x), setNA = 0.0,
                         replaceNA = FALSE, dropNA = FALSE, dailyPET = 5.0,
                         soilFull = 70.0, NaMaxPercent = 0.25) {
  if (length(x) == 0 || from > to) {
    return(NA)
  }

  x <- x[from:to]

  if (NAPercent(x) / 100 > NaMaxPercent) {
    return(NA)
  }

  if (dropNA) {
    x <- x[!is.na(x)]
  } else if (replaceNA) {
    x[is.na(x)] <- setNA
  }

  if (length(x) == 0) {
    return(NA)
  }

  last_was_na <- FALSE
  balance <- 0.0
  stress_count <- 0
  stress_vect <- c()

  for (step in seq_along(x)) {
    i <- x[step]

    if (is.na(i) && step == 1) {
      last_was_na <- TRUE
      next
    }

    if (is.na(i)) {
      balance <- 0.0
      if (!last_was_na) {
        stress_vect <- c(stress_vect, stress_count)
        stress_count <- 0
        last_was_na <- TRUE
      }
      next
    }

    if (last_was_na) {
      stress_vect <- c(stress_vect, NA)
      last_was_na <- FALSE
    }

    balance <- balance + i - dailyPET
    if (balance <= 0.0) {
      stress_count <- stress_count + 1
      balance <- 0.0
    } else {
      stress_vect <- c(stress_vect, stress_count)
      stress_count <- 0
    }
    if (balance >= soilFull) {
      balance <- soilFull
    }
  }

  if (is.na(x[length(x)])) {
    stress_vect <- c(stress_vect, NA)
  } else {
    stress_vect <- c(stress_vect, stress_count)
  }

  stress_vect <- stress_vect[is.na(stress_vect) | stress_vect != 0]
  if (length(stress_vect) == 0) {
    return(NA)
  }
  stress_vect
}
