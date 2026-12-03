# Season metrics for every station-year of the example data.
season_table <- function() {
  keys <- unique(sahel_rain[c("station", "year")])
  rows <- lapply(seq_len(nrow(keys)), function(i) {
    r <- sahel_rain$rain[sahel_rain$station == keys$station[i] &
                           sahel_rain$year == keys$year[i]]
    data.frame(station = keys$station[i], year = keys$year[i],
               onset = dt_start(r), cessation = end_season(r),
               dry_early = Dspell_start(r), dry_late = Dspell_end(r))
  })
  do.call(rbind, rows)
}

test_that("example data has the documented shape", {
  expect_equal(dim(sahel_rain), c(32874L, 7L))
  expect_setequal(unique(sahel_rain$station),
                  c("Dori", "Ouagadougou", "Bobo-Dioulasso"))
  expect_equal(range(sahel_rain$year), c(1991L, 2020L))
  expect_true(all(sahel_rain$rain >= 0, na.rm = TRUE))
  expect_equal(sahel_rain$doy, as.integer(format(sahel_rain$date, "%j")))
})

test_that("season metrics are internally consistent", {
  s <- season_table()
  both <- !is.na(s$onset) & !is.na(s$cessation)
  expect_true(all(s$onset >= 91, na.rm = TRUE))
  expect_true(all(s$cessation >= 245, na.rm = TRUE))
  expect_true(all(s$cessation[both] > s$onset[both]))
  expect_true(all(s$dry_early >= 0, na.rm = TRUE))
  expect_true(all(s$dry_late >= 0, na.rm = TRUE))
  # Dry-spell metrics exist only when the onset exists
  expect_true(all(is.na(s$dry_early[is.na(s$onset)])))
})

test_that("the northern station has a later, shorter season", {
  s <- season_table()
  med <- function(st, col) stats::median(s[s$station == st, col], na.rm = TRUE)
  expect_gt(med("Dori", "onset"), med("Bobo-Dioulasso", "onset"))
  expect_lt(med("Dori", "cessation"), med("Bobo-Dioulasso", "cessation"))
})

test_that("season metrics on the example data do not change", {
  # Guards against silent changes in results during refactoring.
  # If a change is intended, review the diff and run
  # testthat::snapshot_accept("sahel-rain").
  expect_snapshot(print(season_table(), row.names = FALSE))
})

test_that("a missing month gives NA rather than a wrong date", {
  r <- sahel_rain$rain[sahel_rain$station == "Dori" & sahel_rain$year == 2005]
  expect_true(any(is.na(r[182:212])))
  expect_true(is.na(end_season(r[1:200], from = 182)))
})

test_that("functions accept leap years (366 values)", {
  r <- sahel_rain$rain[sahel_rain$station == "Ouagadougou" &
                         sahel_rain$year == 2020]
  expect_length(r, 366)
  r[is.na(r)] <- 0
  expect_type(dt_start(r), "integer")
  expect_true(is.numeric(end_season(r)))
})
