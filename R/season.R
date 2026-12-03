#' Onset date of the rainy season
#'
#' Finds the start of the rainy season from daily rainfall and dates, with a
#' Sivakumar (1988) type rule: the first day in `window` on which at least
#' `rain_total` mm has fallen over `n_days` consecutive days, provided no dry
#' spell longer than `max_dry_days` days follows within `check_days` days.
#'
#' The data must cover one season. A season runs from `season_start` to the
#' day before the next `season_start`, so seasons that cross the new year
#' (for example in southern Africa) are handled by setting
#' `season_start = "07-01"`. Days with no data inside the season are treated
#' as missing.
#'
#' Sivakumar (1988) used `window = c("05-01", "07-31")`, `rain_total = 20`,
#' `n_days = 3`, `max_dry_days = 7` and `check_days = 30`. The defaults here
#' keep the less strict values of [dt_start()] so results do not change
#' silently; set them explicitly to reproduce the original definition.
#'
#' @section Missing data:
#' `missing` controls what happens when days in the search window are
#' missing:
#' * `"bounds"` (default): the onset is computed twice, once with missing
#'   days counted as dry and once as very wet. A date is returned only when
#'   both agree, that is when the missing days cannot have changed it.
#' * `"dry"`: missing days count as 0 mm. A date is always returned (within
#'   `na_max`) but onsets can come out late.
#' * `"strict"`: any missing day in the window gives `NA`.
#'
#' In every case, `NA` is returned when more than `na_max` of the days in the
#' window are missing.
#'
#' @param rain Numeric vector of daily rainfall (mm).
#' @param dates Dates of `rain`, as `Date` or a string `as.Date()` can read.
#'   Need not be sorted or complete, but must not contain duplicates.
#' @param window Two month-day strings, the first and last days on which an
#'   onset may occur.
#' @param rain_total Rainfall (mm) required over `n_days` days.
#' @param n_days Number of consecutive days over which `rain_total` is summed.
#' @param max_dry_days Longest dry spell (days) allowed after the onset.
#' @param check_days Length (days) of the window, counted from the first day
#'   of the wet spell, in which the dry spell condition is checked.
#' @param wet_day Rainfall (mm) at or above which a day counts as rainy.
#' @param season_start Month-day on which the season year starts.
#' @param missing Missing-data policy: `"bounds"`, `"dry"` or `"strict"`. See
#'   the Missing data section.
#' @param na_max Largest share of missing days (0 to 1) allowed in the window.
#' @return The onset as a `Date`, or `NA` if there is none in the window or
#'   missing data prevent a decision.
#' @references Sivakumar, M. V. K. (1988). Predicting rainy season potential
#'   from the onset of rains in Southern Sahelian and Sudanian climatic zones
#'   of West Africa. *Agricultural and Forest Meteorology*, 42(4), 295-305.
#'   \doi{10.1016/0168-1923(88)90039-1}
#' @seealso [season_cessation()], [season_metrics()] for many stations and
#'   years.
#' @examples
#' ouaga <- sahel_rain[sahel_rain$station == "Ouagadougou" &
#'                       sahel_rain$year == 2010, ]
#' season_onset(ouaga$rain, ouaga$date)
#'
#' # Sivakumar (1988) definition
#' season_onset(ouaga$rain, ouaga$date, window = c("05-01", "07-31"),
#'              max_dry_days = 7)
#' @export
season_onset <- function(rain, dates, window = c("04-01", "12-31"),
                         rain_total = 20, n_days = 3, max_dry_days = 20,
                         check_days = 30, wet_day = 0.85,
                         season_start = "01-01",
                         missing = c("bounds", "dry", "strict"),
                         na_max = 0.1) {
  check_window(window, "window")
  check_number(rain_total, "rain_total")
  check_number(n_days, "n_days", min = 1)
  check_number(max_dry_days, "max_dry_days")
  check_number(check_days, "check_days", min = 1)
  check_number(wet_day, "wet_day")
  check_number(na_max, "na_max")
  missing <- check_missing(missing)

  fr <- season_frame(rain, dates, season_start)
  start <- frame_index(fr, window[1])
  end <- frame_index(fr, window[2])
  if (start > end) {
    stop("`window` ends before it starts within the season. Check ",
         "`season_start`.", call. = FALSE)
  }

  f <- function(x) {
    onset_core(x, start, end, rain_total, n_days, max_dry_days, check_days,
               wet_day)
  }
  region <- start:min(end + check_days - 1, length(fr$x))
  i <- apply_missing(fr$x, region, f, missing, na_max)
  if (is.na(i)) {
    return(as.Date(NA))
  }
  fr$dates[i]
}

onset_core <- function(x, start, end, rain_total, n_days, max_dry_days,
                       check_days, wet_day) {
  n <- length(x)
  for (i in start:end) {
    last <- i + n_days - 1
    if (last > n) {
      return(NA_integer_)
    }
    window <- x[i:last]
    if (sum(window) >= rain_total) {
      onset <- i + which(cumsum(window) >= rain_total)[1] - 1L
      if (onset > end) {
        return(NA_integer_)
      }
      check_start <- onset + 1
      check_end <- min(i + check_days - 1, n)
      if (check_start > check_end) {
        return(NA_integer_)
      }
      if (longest_dry(x[check_start:check_end], wet_day) <= max_dry_days) {
        return(as.integer(onset))
      }
    }
  }
  NA_integer_
}

#' Cessation date of the rainy season
#'
#' Finds the end of the rainy season from daily rainfall and dates with a
#' daily bucket water balance. The soil is assumed full (`soil_capacity`) on
#' the first day of `window`; each day the rain is added and `pet` is
#' removed, and the store is capped at `soil_capacity`. The season ends on
#' the first day the store is empty.
#'
#' The data must cover one season; see [season_onset()] for how seasons and
#' `season_start` work.
#'
#' @inheritParams season_onset
#' @inheritSection season_onset Missing data
#' @param window Two month-day strings: the day the water balance starts and
#'   the last day on which the season may end.
#' @param soil_capacity Soil water holding capacity (mm). 70 mm is common in
#'   Burkina Faso.
#' @param pet Daily potential evapotranspiration (mm/day).
#' @param use_last_full If `TRUE`, start the balance on the last day the soil
#'   is full (running the balance from the start of the season from an empty
#'   soil) instead of on the first day of `window`.
#' @return The cessation as a `Date`, or `NA` if the soil does not empty
#'   within the window or missing data prevent a decision.
#' @examples
#' ouaga <- sahel_rain[sahel_rain$station == "Ouagadougou" &
#'                       sahel_rain$year == 2010, ]
#' season_cessation(ouaga$rain, ouaga$date)
#' season_cessation(ouaga$rain, ouaga$date, soil_capacity = 100)
#' @export
season_cessation <- function(rain, dates, window = c("09-01", "12-31"),
                             soil_capacity = 70, pet = 5,
                             use_last_full = FALSE,
                             season_start = "01-01",
                             missing = c("bounds", "dry", "strict"),
                             na_max = 0.1) {
  check_window(window, "window")
  check_number(soil_capacity, "soil_capacity")
  check_number(pet, "pet")
  check_number(na_max, "na_max")
  missing <- check_missing(missing)

  fr <- season_frame(rain, dates, season_start)
  from <- frame_index(fr, window[1])
  to <- frame_index(fr, window[2])
  if (from > to) {
    stop("`window` ends before it starts within the season. Check ",
         "`season_start`.", call. = FALSE)
  }

  f <- function(x) {
    start <- from
    if (use_last_full) {
      start <- last_full_core(x, 1L, to, soil_capacity, pet)
      if (is.na(start)) {
        return(NA_integer_)
      }
    }
    cessation_core(x, start, to, soil_capacity, pet)
  }
  region <- if (use_last_full) seq_len(to) else from:to
  i <- apply_missing(fr$x, region, f, missing, na_max)
  if (is.na(i)) {
    return(as.Date(NA))
  }
  fr$dates[i]
}

cessation_core <- function(x, from, to, soil_capacity, pet) {
  balance <- soil_capacity
  for (k in from:to) {
    balance <- min(balance + x[k] - pet, soil_capacity)
    if (balance <= 0) {
      return(as.integer(k))
    }
  }
  NA_integer_
}

last_full_core <- function(x, from, to, soil_capacity, pet) {
  balance <- 0
  full <- NA_integer_
  for (k in from:to) {
    balance <- min(max(balance + x[k] - pet, 0), soil_capacity)
    if (balance >= soil_capacity) {
      full <- as.integer(k)
    }
  }
  full
}

#' Length and rainfall of the rainy season
#'
#' `season_length()` gives the number of days from onset to cessation.
#' `season_rainfall()` gives the total rainfall from onset to cessation,
#' both days included.
#'
#' @inheritParams season_onset
#' @param onset,cessation Onset and cessation dates, for example from
#'   [season_onset()] and [season_cessation()].
#' @param missing For `season_rainfall()`, `"dry"` counts missing days as
#'   0 mm. `"bounds"` and `"strict"` return `NA` when any day is missing,
#'   since a missing day always changes a total.
#' @return `season_length()`: integer number of days (`cessation - onset`).
#'   `season_rainfall()`: total rainfall in mm. Both are `NA` when either
#'   date is `NA`.
#' @examples
#' ouaga <- sahel_rain[sahel_rain$station == "Ouagadougou" &
#'                       sahel_rain$year == 2010, ]
#' on <- season_onset(ouaga$rain, ouaga$date)
#' off <- season_cessation(ouaga$rain, ouaga$date)
#' season_length(on, off)
#' season_rainfall(ouaga$rain, ouaga$date, on, off)
#' @export
season_length <- function(onset, cessation) {
  as.integer(as.Date(cessation) - as.Date(onset))
}

#' @rdname season_length
#' @export
season_rainfall <- function(rain, dates, onset, cessation,
                            season_start = "01-01",
                            missing = c("bounds", "dry", "strict"),
                            na_max = 0.1) {
  missing <- check_missing(missing)
  if (is.na(onset) || is.na(cessation)) {
    return(NA_real_)
  }
  fr <- season_frame(rain, dates, season_start)
  region <- frame_index(fr, as.Date(onset)):frame_index(fr, as.Date(cessation))
  if (missing == "bounds") {
    missing <- "strict"
  }
  apply_missing(fr$x, region, function(x) sum(x[region]), missing, na_max)
}
