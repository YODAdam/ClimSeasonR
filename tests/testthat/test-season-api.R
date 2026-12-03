one_season <- function(st = "Ouagadougou", yr = 2010) {
  sahel_rain[sahel_rain$station == st & sahel_rain$year == yr, ]
}

test_that("new functions agree with the old ones on complete years", {
  keys <- unique(sahel_rain[c("station", "year")])
  n_compared <- 0
  for (k in seq_len(nrow(keys))) {
    d <- one_season(keys$station[k], keys$year[k])
    if (anyNA(d$rain) || nrow(d) == 366) next
    n_compared <- n_compared + 1
    on <- season_onset(d$rain, d$date)
    off <- season_cessation(d$rain, d$date, window = c("09-02", "12-31"))
    expect_equal(doy(on), dt_start(d$rain))
    expect_equal(doy(off), end_season(d$rain))
    expect_equal(early_dry_spell(d$rain, d$date, on),
                 Dspell_start(d$rain, from = doy(on)))
    if (!is.na(off)) {
      expect_equal(late_dry_spell(d$rain, d$date, on, off),
                   as.integer(Dspell_end(d$rain, from = doy(on),
                                         to = doy(off))))
    }
  }
  expect_gt(n_compared, 20)
})

test_that("onset and cessation return Dates", {
  d <- one_season()
  expect_s3_class(season_onset(d$rain, d$date), "Date")
  expect_s3_class(season_cessation(d$rain, d$date), "Date")
  expect_s3_class(season_onset(rep(0, 365), d$date[1:365]), "Date")
  expect_true(is.na(season_onset(rep(0, 365), d$date[1:365])))
})

test_that("unsorted input and character dates give the same result", {
  d <- one_season()
  shuffled <- d[sample(nrow(d)), ]
  expect_equal(season_onset(shuffled$rain, shuffled$date),
               season_onset(d$rain, d$date))
  expect_equal(season_onset(d$rain, format(d$date)),
               season_onset(d$rain, d$date))
})

test_that("leap years use calendar dates, not positions", {
  d <- one_season(yr = 2020)
  d$rain[is.na(d$rain)] <- 0
  expect_equal(nrow(d), 366)
  on <- season_onset(d$rain, d$date, window = c("04-01", "12-31"))
  expect_gte(on, as.Date("2020-04-01"))
  # The window starts on 1 April, which is day 92 in a leap year
  rain <- rep(0, 366)
  rain[92:94] <- 10
  rain[seq(96, 200, 3)] <- 5
  dates <- seq(as.Date("2020-01-01"), by = "day", length.out = 366)
  expect_equal(season_onset(rain, dates), as.Date("2020-04-02"))
  rain2 <- rain
  rain2[91] <- 30 # 31 March: outside the window
  expect_equal(season_onset(rain2, dates), as.Date("2020-04-02"))
})

test_that("gaps in the dates are treated as missing days", {
  d <- one_season()
  full <- season_onset(d$rain, d$date)
  # Remove a week of dry-season data far from the onset
  keep <- !(d$date >= as.Date("2010-02-01") & d$date <= as.Date("2010-02-07"))
  expect_equal(season_onset(d$rain[keep], d$date[keep]), full)
  # Remove the days around the onset: the answer is no longer known
  keep <- !(d$date >= full - 2 & d$date <= full)
  expect_true(is.na(season_onset(d$rain[keep], d$date[keep],
                                 missing = "bounds")))
})

test_that("seasons can cross the new year", {
  dates <- seq(as.Date("2015-07-01"), as.Date("2016-06-30"), by = "day")
  rain <- rep(0, length(dates))
  wet <- dates >= as.Date("2015-11-20") & dates <= as.Date("2016-03-15")
  rain[wet & as.integer(format(dates, "%d")) %% 3 == 0] <- 25
  on <- season_onset(rain, dates, window = c("10-01", "01-31"),
                     season_start = "07-01")
  off <- season_cessation(rain, dates, window = c("03-01", "06-30"),
                          season_start = "07-01")
  expect_equal(on, as.Date("2015-11-21"))
  expect_true(off > as.Date("2016-03-15"))
  expect_gt(season_length(on, off), 100)
  # Without season_start the data span two seasons
  expect_error(season_onset(rain, dates), "more than one season")
})

test_that("the missing-data policies behave as documented", {
  rain <- rep(0, 365)
  dates <- seq(as.Date("2021-01-01"), by = "day", length.out = 365)
  rain[seq(150, 260, 3)] <- 8
  base_off <- season_cessation(rain, dates)
  # A missing day after the cessation cannot change it...
  r1 <- rain
  r1[300] <- NA
  expect_equal(season_cessation(r1, dates), base_off)
  expect_true(is.na(season_cessation(r1, dates, missing = "strict")))
  expect_equal(season_cessation(r1, dates, missing = "dry"),
               season_cessation(replace(r1, 300, 0), dates))
  # ...but one while the soil is drying can: it might have refilled it
  r2 <- rain
  r2[252] <- NA
  expect_true(is.na(season_cessation(r2, dates)))
  # Too many missing days
  r3 <- rain
  r3[245:300] <- NA
  expect_true(is.na(season_cessation(r3, dates, missing = "dry")))
  expect_false(is.na(season_cessation(r3, dates, missing = "dry",
                                      na_max = 1)))
})

test_that("bounds give fewer NAs than the old functions on the example data", {
  res <- season_metrics(sahel_rain, by = "station")
  old_na <- sum(sapply(split(sahel_rain$rain, list(sahel_rain$station,
                                                   sahel_rain$year)),
                       function(r) is.na(end_season(r))))
  expect_lt(sum(is.na(res$cessation)), old_na)
})

test_that("dry_spells and max_dry_spell", {
  rain <- c(0, 0, 5, 0, 0, 0, 12, 0.5, 3)
  expect_equal(dry_spells(rain), c(2L, 3L, 1L))
  expect_equal(max_dry_spell(rain), 3L)
  expect_equal(dry_spells(c(5, 5)), integer(0))
  expect_equal(dry_spells(c(0, 0, 5, 0, NA, 0, 3), na_max = 0.2),
               c(2L, NA, NA))
  expect_equal(dry_spells(c(0, 0, 5, 0, NA, 0, 3), missing = "dry",
                          na_max = 0.2), c(2L, 3L))
  expect_equal(max_dry_spell(c(0, 0, 0, 5, 0, NA, 3), na_max = 0.2), 3L)
  expect_true(is.na(max_dry_spell(c(0, 0, 5, 0, NA, 0, 3), na_max = 0.2)))
  expect_equal(max_dry_spell(rain, from = 4, to = 6), 3L)
  dates <- as.Date("2020-01-01") + c(0, 1, 2, 5, 6)
  # Days 4 and 5 are missing, so both spells next to them are unknown
  expect_equal(dry_spells(c(0, 5, 0, 0, 5), dates, na_max = 1),
               c(1L, NA, NA))
})

test_that("inputs are validated with clear errors", {
  d <- one_season()
  expect_error(season_onset(d$rain, d$date[-1]), "same length")
  expect_error(season_onset(-d$rain, d$date), "negative")
  expect_error(season_onset(as.character(d$rain), d$date), "numeric")
  expect_error(season_onset(d$rain, rep(d$date[1], nrow(d))), "duplicates")
  expect_error(season_onset(d$rain, d$date, window = "04-01"), "two month-day")
  expect_error(season_onset(d$rain, d$date, window = c("04-31", "07-31")),
               "month-day")
  expect_error(season_onset(d$rain, d$date, window = c("07-31", "04-01")),
               "ends before")
  expect_error(season_onset(d$rain), "dates")
  expect_error(season_onset(d$rain, d$date, rain_total = -1), "rain_total")
  expect_error(season_onset(d$rain, d$date, missing = "zero"))
  expect_error(season_metrics(sahel_rain, by = "site"), "site")
  expect_error(season_metrics(list()), "data frame")
})

test_that("season_metrics returns one row per station and season", {
  res <- season_metrics(sahel_rain, by = "station")
  expect_equal(nrow(res), 90)
  expect_named(res, c("station", "season", "onset", "cessation", "onset_doy",
                      "cessation_doy", "length", "rainfall",
                      "early_dry_spell", "late_dry_spell", "max_dry_spell",
                      "missing_pct"))
  ok <- !is.na(res$onset) & !is.na(res$cessation)
  expect_true(all(res$cessation[ok] > res$onset[ok]))
  expect_true(all(res$max_dry_spell >= res$early_dry_spell, na.rm = TRUE))
  one <- season_metrics(one_season())
  expect_equal(nrow(one), 1)
  expect_equal(one$onset, season_onset(one_season()$rain, one_season()$date))
})

test_that("season_metrics on the example data do not change", {
  res <- season_metrics(sahel_rain, by = "station")
  expect_snapshot(print(res, row.names = FALSE))
})

test_that("season_rainfall and season_length", {
  d <- one_season()
  on <- as.Date("2010-06-01")
  off <- as.Date("2010-09-30")
  expect_equal(season_length(on, off), 121L)
  expect_true(is.na(season_length(as.Date(NA), off)))
  inside <- d$date >= on & d$date <= off
  expect_equal(season_rainfall(d$rain, d$date, on, off),
               sum(d$rain[inside]))
  expect_true(is.na(season_rainfall(d$rain, d$date, as.Date(NA), off)))
})
