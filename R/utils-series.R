# Internal helpers: input validation, season calendars and missing data.

# Validate a rainfall series and its dates, and return them sorted by date.
check_series <- function(rain, dates, call_name = "function") {
  if (missing(dates) || is.null(dates)) {
    stop("`dates` is required: give one date per rainfall value.", call. = FALSE)
  }
  if (!(is.numeric(rain) || (is.logical(rain) && all(is.na(rain))))) {
    stop("`rain` must be numeric (daily rainfall in mm).", call. = FALSE)
  }
  rain <- as.numeric(rain)
  if (!inherits(dates, "Date")) {
    dates <- tryCatch(as.Date(dates), error = function(e) NULL)
    if (is.null(dates)) {
      stop("`dates` could not be converted to Date.", call. = FALSE)
    }
  }
  if (length(rain) != length(dates)) {
    stop("`rain` and `dates` must have the same length (", length(rain),
         " and ", length(dates), ").", call. = FALSE)
  }
  if (length(rain) == 0) {
    stop("`rain` is empty.", call. = FALSE)
  }
  if (anyNA(dates)) {
    stop("`dates` contains missing values.", call. = FALSE)
  }
  if (anyDuplicated(dates)) {
    dup <- dates[duplicated(dates)][1]
    stop("`dates` contains duplicates, for example ", format(dup), ".",
         call. = FALSE)
  }
  if (any(rain < 0, na.rm = TRUE)) {
    stop("`rain` contains negative values.", call. = FALSE)
  }
  o <- order(dates)
  list(rain = rain[o], dates = dates[o])
}

# Validate a "MM-DD" string.
check_md <- function(md, arg) {
  ok <- is.character(md) && length(md) == 1 && !is.na(md) &&
    grepl("^[0-9]{2}-[0-9]{2}$", md) &&
    !is.na(as.Date(paste0("2001-", md), format = "%Y-%m-%d"))
  if (!ok) {
    stop("`", arg, "` must be a month-day string such as \"04-01\" ",
         "(29 February is not allowed).", call. = FALSE)
  }
  md
}

check_window <- function(window, arg) {
  if (!is.character(window) || length(window) != 2) {
    stop("`", arg, "` must be two month-day strings, such as ",
         "c(\"04-01\", \"07-31\").", call. = FALSE)
  }
  check_md(window[1], arg)
  check_md(window[2], arg)
  window
}

check_number <- function(x, arg, min = 0) {
  if (!is.numeric(x) || length(x) != 1 || is.na(x) || x < min) {
    stop("`", arg, "` must be a single number >= ", min, ".", call. = FALSE)
  }
  x
}

# Season year of each date: the calendar year in which its season starts.
season_year <- function(dates, season_start = "01-01") {
  y <- as.integer(format(dates, "%Y"))
  y - as.integer(format(dates, "%m-%d") < season_start)
}

# Date of a month-day within the season that starts on season_start of year.
md_date <- function(md, year, season_start = "01-01") {
  y <- year + as.integer(md < season_start)
  as.Date(sprintf("%d-%s", y, md))
}

# Put one season of data on a complete daily calendar running from
# season_start to the day before the next season_start. Days with no data
# become NA.
season_frame <- function(rain, dates, season_start = "01-01") {
  s <- check_series(rain, dates)
  check_md(season_start, "season_start")
  sy <- unique(season_year(s$dates, season_start))
  if (length(sy) > 1) {
    stop("The data cover more than one season (", paste(range(sy),
         collapse = " to "), "). Pass one season at a time, or use ",
         "season_metrics() for many seasons.", call. = FALSE)
  }
  first <- md_date(season_start, sy, season_start)
  last <- md_date(season_start, sy + 1L, season_start) - 1L
  all_dates <- seq(first, last, by = "day")
  x <- rep(NA_real_, length(all_dates))
  x[match(s$dates, all_dates)] <- s$rain
  list(x = x, dates = all_dates, year = sy, season_start = season_start)
}

# Position of a date (or month-day) in a season frame.
frame_index <- function(frame, when) {
  if (is.character(when)) {
    when <- md_date(when, frame$year, frame$season_start)
  }
  as.integer(when - frame$dates[1]) + 1L
}

# Very wet fill value for the upper bound of the missing-data policy.
.wet_fill <- 1e6

# Apply a missing-data policy to an algorithm `f` that takes a complete
# (NA-free) series and returns a single value.
#   region: positions of x that f depends on
#   "bounds": compute with missing days dry and very wet, keep the result
#             only if both agree
#   "dry":    missing days count as 0 mm
#   "strict": any missing day in region gives NA
apply_missing <- function(x, region, f, missing = "bounds", na_max = 0.1) {
  region <- region[region >= 1 & region <= length(x)]
  if (length(region) == 0) {
    return(NA)
  }
  na_share <- mean(is.na(x[region]))
  if (na_share > na_max) {
    return(NA)
  }
  if (!anyNA(x[region])) {
    x[is.na(x)] <- 0
    return(f(x))
  }
  switch(missing,
    strict = NA,
    dry = {
      x[is.na(x)] <- 0
      f(x)
    },
    bounds = {
      dry <- x
      dry[is.na(dry)] <- 0
      wet <- x
      wet[is.na(wet)] <- .wet_fill
      a <- f(dry)
      b <- f(wet)
      if (identical(a, b)) a else NA
    }
  )
}

check_missing <- function(missing) {
  match.arg(missing, c("bounds", "dry", "strict"))
}

# Longest run of days below wet_day in a complete series.
longest_dry <- function(x, wet_day) {
  if (length(x) == 0) {
    return(0L)
  }
  r <- rle(x < wet_day)
  spells <- r$lengths[r$values]
  if (length(spells) == 0) 0L else as.integer(max(spells))
}
