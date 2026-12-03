#' Rainy season characteristics for many stations and years
#'
#' Computes onset, cessation, length, total rainfall and dry spells for every
#' station and season in a data frame of daily rainfall. This is the main
#' entry point of the package.
#'
#' Rows are grouped by the `by` columns and by season year (see
#' `season_start`), and each group is passed to [season_onset()],
#' [season_cessation()], [season_rainfall()], [early_dry_spell()],
#' [late_dry_spell()] and [max_dry_spell()].
#'
#' @inheritParams season_onset
#' @inheritSection season_onset Missing data
#' @param data A data frame with one row per station and day.
#' @param date,rain Names of the date and rainfall (mm) columns.
#' @param by Names of the columns that identify a series, such as
#'   `"station"`. `NULL` for a single series.
#' @param onset_window,cessation_window Windows passed as `window` to
#'   [season_onset()] and [season_cessation()].
#' @param rain_total,n_days,max_dry_days,check_days Onset rule, see
#'   [season_onset()].
#' @param soil_capacity,pet,use_last_full Cessation rule, see
#'   [season_cessation()].
#' @param period Days after the onset that separate early and late dry
#'   spells, see [early_dry_spell()].
#' @return A data frame with one row per series and season and the columns:
#'   the `by` columns, `season` (season year), `onset` and `cessation`
#'   (`Date`), `onset_doy` and `cessation_doy` (day of year), `length`
#'   (days), `rainfall` (mm from onset to cessation), `early_dry_spell`,
#'   `late_dry_spell` and `max_dry_spell` (days, onset to cessation) and
#'   `missing_pct` (percentage of days missing in the season).
#' @examples
#' res <- season_metrics(sahel_rain, by = "station")
#' head(res)
#'
#' # Mean onset day by station
#' aggregate(onset_doy ~ station, data = res, FUN = mean)
#'
#' # A season crossing the new year: start the season year on 1 July
#' # season_metrics(my_data, by = "station", season_start = "07-01",
#' #                onset_window = c("10-01", "01-31"),
#' #                cessation_window = c("03-01", "06-30"))
#' @export
season_metrics <- function(data, date = "date", rain = "rain", by = NULL,
                           season_start = "01-01",
                           onset_window = c("04-01", "12-31"),
                           rain_total = 20, n_days = 3, max_dry_days = 20,
                           check_days = 30,
                           cessation_window = c("09-01", "12-31"),
                           soil_capacity = 70, pet = 5,
                           use_last_full = FALSE,
                           period = 50, wet_day = 0.85,
                           missing = c("bounds", "dry", "strict"),
                           na_max = 0.1) {
  if (!is.data.frame(data)) {
    stop("`data` must be a data frame.", call. = FALSE)
  }
  needed <- c(date, rain, by)
  absent <- setdiff(needed, names(data))
  if (length(absent) > 0) {
    stop("Column(s) not found in `data`: ", paste(absent, collapse = ", "),
         ".", call. = FALSE)
  }
  check_md(season_start, "season_start")
  missing <- check_missing(missing)

  dates <- data[[date]]
  if (!inherits(dates, "Date")) {
    dates <- as.Date(dates)
  }
  seasons <- season_year(dates, season_start)
  keys <- c(lapply(by, function(b) data[[b]]), list(seasons))
  groups <- split(seq_len(nrow(data)), keys, drop = TRUE, sep = "\r")

  rows <- lapply(groups, function(idx) {
    r <- data[[rain]][idx]
    d <- dates[idx]
    on <- season_onset(r, d, window = onset_window, rain_total = rain_total,
                       n_days = n_days, max_dry_days = max_dry_days,
                       check_days = check_days, wet_day = wet_day,
                       season_start = season_start, missing = missing,
                       na_max = na_max)
    off <- season_cessation(r, d, window = cessation_window,
                            soil_capacity = soil_capacity, pet = pet,
                            use_last_full = use_last_full,
                            season_start = season_start, missing = missing,
                            na_max = na_max)
    fr <- season_frame(r, d, season_start)
    max_ds <- if (is.na(on) || is.na(off)) {
      NA_integer_
    } else {
      max_dry_spell(fr$x, from = frame_index(fr, on),
                    to = frame_index(fr, off), wet_day = wet_day,
                    missing = missing, na_max = na_max)
    }
    out <- data.frame(
      season = fr$year,
      onset = on,
      cessation = off,
      onset_doy = as.integer(format(on, "%j")),
      cessation_doy = as.integer(format(off, "%j")),
      length = season_length(on, off),
      rainfall = season_rainfall(r, d, on, off, season_start = season_start,
                                 missing = missing, na_max = na_max),
      early_dry_spell = early_dry_spell(r, d, on, period = period,
                                        wet_day = wet_day,
                                        season_start = season_start,
                                        missing = missing, na_max = na_max),
      late_dry_spell = late_dry_spell(r, d, on, off, period = period,
                                      wet_day = wet_day,
                                      season_start = season_start,
                                      missing = missing, na_max = na_max),
      max_dry_spell = max_ds,
      missing_pct = round(mean(is.na(fr$x)) * 100, 1)
    )
    if (length(by) > 0) {
      out <- cbind(data[idx[1], by, drop = FALSE], out)
    }
    out
  })

  res <- do.call(rbind, rows)
  ord <- do.call(order, c(lapply(by, function(b) res[[b]]), list(res$season)))
  res <- res[ord, , drop = FALSE]
  rownames(res) <- NULL
  res
}
