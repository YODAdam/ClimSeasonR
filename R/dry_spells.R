#' Dry spells in a daily rainfall series
#'
#' `dry_spells()` returns the length of every run of consecutive dry days
#' (rain below `wet_day`). `max_dry_spell()` returns the longest one.
#'
#' When `dates` are given, gaps in the dates are treated as missing days.
#'
#' Missing days are handled by `missing`:
#' * `"bounds"` (default): `max_dry_spell()` returns a value only when the
#'   missing days cannot change it. In `dry_spells()`, a spell that touches a
#'   missing day has an unknown length and is reported as `NA`.
#' * `"dry"`: missing days count as 0 mm.
#' * `"strict"`: any missing day gives `NA`.
#'
#' @inheritParams season_onset
#' @param dates Optional dates of `rain`. When given, the series is sorted and
#'   missing dates become missing days.
#' @param na_max Largest share of missing days (0 to 1) allowed.
#' @return `dry_spells()`: an integer vector of spell lengths in time order
#'   (empty if there is no dry day). `max_dry_spell()`: a single integer, or
#'   `NA`.
#' @examples
#' rain <- c(0, 0, 5, 0, 0, 0, 12, 0.5, 3)
#' dry_spells(rain)    # 2 3 1
#' max_dry_spell(rain) # 3
#'
#' # A missing day: the spells next to it have unknown length
#' dry_spells(c(0, 0, 5, 0, NA, 0, 3), na_max = 0.2)
#' max_dry_spell(c(0, 0, 0, 5, 0, NA, 3), na_max = 0.2) # 3 in any case
#' @export
dry_spells <- function(rain, dates = NULL, wet_day = 0.85,
                       missing = c("bounds", "dry", "strict"),
                       na_max = 0.1) {
  missing <- check_missing(missing)
  x <- prepare_rain(rain, dates)
  if (length(x) == 0 || mean(is.na(x)) > na_max) {
    return(NA_integer_)
  }
  if (missing == "strict" && anyNA(x)) {
    return(NA_integer_)
  }
  if (missing == "dry") {
    x[is.na(x)] <- 0
  }

  state <- ifelse(is.na(x), NA, x < wet_day)
  r <- rle(state)
  values <- r$values
  lengths <- r$lengths
  out <- integer(0)
  for (k in seq_along(values)) {
    if (!is.na(values[k]) && values[k]) {
      touches_gap <- (k > 1 && is.na(values[k - 1])) ||
        (k < length(values) && is.na(values[k + 1]))
      out <- c(out, if (touches_gap) NA_integer_ else lengths[k])
    }
  }
  out
}

#' @rdname dry_spells
#' @param from,to Optional first and last positions (or dates, when `dates`
#'   is given) of the part of the series to use.
#' @export
max_dry_spell <- function(rain, dates = NULL, wet_day = 0.85,
                          missing = c("bounds", "dry", "strict"),
                          na_max = 0.1, from = NULL, to = NULL) {
  missing <- check_missing(missing)
  x <- prepare_rain(rain, dates, from, to)
  if (length(x) == 0) {
    return(NA_integer_)
  }
  apply_missing(x, seq_along(x), function(x) longest_dry(x, wet_day),
                missing, na_max)
}

# Rainfall as a complete daily vector, optionally restricted to from..to.
prepare_rain <- function(rain, dates = NULL, from = NULL, to = NULL) {
  if (is.null(dates)) {
    if (!(is.numeric(rain) || (is.logical(rain) && all(is.na(rain))))) {
      stop("`rain` must be numeric (daily rainfall in mm).", call. = FALSE)
    }
    if (any(rain < 0, na.rm = TRUE)) {
      stop("`rain` contains negative values.", call. = FALSE)
    }
    x <- as.numeric(rain)
    from <- if (is.null(from)) 1L else from
    to <- if (is.null(to)) length(x) else to
  } else {
    s <- check_series(rain, dates)
    from <- if (is.null(from)) s$dates[1] else as.Date(from)
    to <- if (is.null(to)) s$dates[length(s$dates)] else as.Date(to)
    all_dates <- seq(min(from, s$dates[1]), max(to, s$dates[length(s$dates)]),
                     by = "day")
    x <- rep(NA_real_, length(all_dates))
    x[match(s$dates, all_dates)] <- s$rain
    from <- match(from, all_dates)
    to <- match(to, all_dates)
  }
  if (from > to) {
    return(numeric(0))
  }
  x[from:to]
}

#' Longest dry spell early and late in the season
#'
#' `early_dry_spell()` gives the longest dry spell from the onset to
#' `period` days after it (often the flowering stage).
#' `late_dry_spell()` gives the longest dry spell from that point to the
#' cessation.
#'
#' With `last_rain = TRUE` (the default) the boundary between the two parts
#' is moved back to the last rainy day before `onset + period`, so a dry
#' spell running across the boundary is counted in the late part only. This
#' matches [Dspell_start()] and [Dspell_end()].
#'
#' @inheritParams season_onset
#' @inheritParams season_length
#' @param period Days after the onset at which the early part of the season
#'   ends.
#' @param last_rain Whether to move the boundary to the last rainy day before
#'   `onset + period`.
#' @return A single integer (days), or `NA` when a date is missing or missing
#'   rainfall prevents a decision.
#' @examples
#' ouaga <- sahel_rain[sahel_rain$station == "Ouagadougou" &
#'                       sahel_rain$year == 2010, ]
#' on <- season_onset(ouaga$rain, ouaga$date)
#' off <- season_cessation(ouaga$rain, ouaga$date)
#' early_dry_spell(ouaga$rain, ouaga$date, on)
#' late_dry_spell(ouaga$rain, ouaga$date, on, off)
#' @export
early_dry_spell <- function(rain, dates, onset, period = 50, wet_day = 0.85,
                            last_rain = TRUE, season_start = "01-01",
                            missing = c("bounds", "dry", "strict"),
                            na_max = 0.1) {
  missing <- check_missing(missing)
  check_number(period, "period")
  if (is.na(onset)) {
    return(NA_integer_)
  }
  fr <- season_frame(rain, dates, season_start)
  on <- frame_index(fr, as.Date(onset))
  end <- min(on + period, length(fr$x))
  f <- function(x) {
    to <- if (last_rain) boundary_core(x, on, end, wet_day) else end
    longest_dry(x[on:to], wet_day)
  }
  apply_missing(fr$x, on:end, f, missing, na_max)
}

#' @rdname early_dry_spell
#' @export
late_dry_spell <- function(rain, dates, onset, cessation, period = 50,
                           wet_day = 0.85, last_rain = TRUE,
                           season_start = "01-01",
                           missing = c("bounds", "dry", "strict"),
                           na_max = 0.1) {
  missing <- check_missing(missing)
  check_number(period, "period")
  if (is.na(onset) || is.na(cessation)) {
    return(NA_integer_)
  }
  fr <- season_frame(rain, dates, season_start)
  on <- frame_index(fr, as.Date(onset))
  off <- frame_index(fr, as.Date(cessation))
  end <- min(on + period, length(fr$x))
  f <- function(x) {
    start <- if (last_rain) boundary_core(x, on, end, wet_day) else end
    if (start > off) {
      return(NA_integer_)
    }
    longest_dry(x[start:off], wet_day)
  }
  apply_missing(fr$x, on:max(off, end), f, missing, na_max)
}

# Last rainy day on or before `end`, but not before `onset`.
boundary_core <- function(x, onset, end, wet_day) {
  rainy <- which(x[seq_len(end)] >= wet_day)
  if (length(rainy) == 0) {
    return(onset)
  }
  max(max(rainy), onset)
}
