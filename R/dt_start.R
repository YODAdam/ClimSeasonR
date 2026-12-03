#' Onset date of the rainy season
#'
#' Finds the start of the rainy season with a Sivakumar (1988) type rule: the
#' first day, from day `early` onward, on which at least `SumVdays` mm of rain
#' has fallen over `n_Vdays` consecutive days, provided that no dry spell
#' longer than `maxDrySpell_aft` days occurs in the following window of
#' `onMaxdays` days.
#'
#' `x` must hold one value per day starting on 1 January, so that the
#' position in `x` is the day of year.
#'
#' Sivakumar (1988) used 20 mm over 3 days after 1 May (day 121) with no dry
#' spell longer than 7 days in the next 30 days. The defaults here are less
#' strict (`early = 91`, `maxDrySpell_aft = 20`); set them explicitly to
#' reproduce the original definition.
#'
#' @param x A numeric vector of daily rainfall (mm) for one year, starting on
#'   1 January.
#' @param early First day of year at which an onset may occur.
#' @param limit Last day of year (excluded) at which an onset may occur.
#' @param SumVdays Rainfall total (mm) required over `n_Vdays` days.
#' @param n_Vdays Number of consecutive days over which `SumVdays` is summed.
#' @param maxDrySpell_aft Longest dry spell (days) allowed after the onset.
#' @param onMaxdays Length (days) of the window, counted from the first day
#'   of the wet spell, in which the dry spell condition is checked.
#' @return The onset as a day of year (integer), or `NA` if no onset is found
#'   before `limit` or if missing values prevent a decision.
#' @references Sivakumar, M. V. K. (1988). Predicting rainy season potential
#'   from the onset of rains in Southern Sahelian and Sudanian climatic zones
#'   of West Africa. *Agricultural and Forest Meteorology*, 42(4), 295-305.
#'   \doi{10.1016/0168-1923(88)90039-1}
#' @examples
#' rain <- rep(0, 365)
#' rain[150:152] <- c(8, 7, 9)            # 24 mm over 3 days
#' rain[seq(155, 200, by = 4)] <- 10      # regular rain afterwards
#' dt_start(rain)                         # 152
#'
#' # Sivakumar (1988) definition
#' dt_start(rain, early = 121, maxDrySpell_aft = 7)
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [season_onset()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
dt_start <- function(x, early = 91,
                     limit = length(x),
                     SumVdays = 20.0,
                     n_Vdays = 3,
                     maxDrySpell_aft = 20,
                     onMaxdays = 30) {
  if (length(x) == 0 || early >= limit) {
    return(NA)
  }

  for (i in early:limit) {
    if (i >= limit) {
      return(NA)
    }

    window <- x[i:(i + n_Vdays - 1)]
    sum_window <- sum(window, na.rm = TRUE)
    sum_with_na <- sum(window)

    if (sum_window >= SumVdays) {
      flag <- total_at(window, total = SumVdays)

      check_start <- i + flag + 1
      check_end <- min(i + onMaxdays - 1, length(x))
      if (check_start > check_end) {
        return(NA)
      }

      longest_dry <- dry_spell(x[check_start:check_end])
      if (is.na(longest_dry)) {
        return(NA)
      }

      if (longest_dry <= maxDrySpell_aft) {
        result <- i + flag
        if (result >= limit) {
          return(NA)
        }
        return(result)
      }
    }

    if (is.na(sum_with_na)) {
      return(NA)
    }
  }

  NA
}
