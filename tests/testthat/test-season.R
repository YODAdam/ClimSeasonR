test_that("dt_start finds the onset day", {
  rain <- synthetic_year()
  expect_equal(dt_start(rain), 152)
  expect_equal(dt_start(rain, early = 121, maxDrySpell_aft = 7), 152)
})

test_that("dt_start rejects a false start followed by a long dry spell", {
  rain <- synthetic_year()
  rain[100:101] <- c(15, 10)            # false start, then dry until 150
  expect_equal(dt_start(rain, maxDrySpell_aft = 7), 152)
})

test_that("dt_start returns NA when there is no onset", {
  expect_true(is.na(dt_start(rep(0, 365))))
  expect_true(is.na(dt_start(synthetic_year(), early = 200, limit = 100)))
})

test_that("end_season returns the day the soil empties", {
  rain <- rep(0, 365)
  # Soil starts full (70 mm) on day 245 and loses 5 mm a day:
  # it reaches 0 on day 245 + 14 - 1 = 258.
  expect_equal(end_season(rain), 258L)
  rain[250] <- 20                        # adds 4 days
  expect_equal(end_season(rain), 262L)
})

test_that("end_season returns NA when the soil never empties", {
  rain <- rep(10, 365)
  expect_true(is.na(end_season(rain)))
})

test_that("end_season works with UseLastFull", {
  rain <- rep(0, 365)
  rain[c(200, 230)] <- 80
  expect_equal(dateoflastefull(rain), 230L)
  expect_equal(end_season(rain, UseLastFull = TRUE), 244L)
})

test_that("Dspell_start uses its threshold", {
  rain <- rep(0, 365)
  rain[c(150, 155, 170, 199, 210)] <- 10
  expect_equal(Dspell_start(rain, from = 150), 28)
  rain[185] <- 2
  expect_equal(Dspell_start(rain, from = 150, threshold = 1), 14)
  expect_equal(Dspell_start(rain, from = 150, threshold = 5), 28)
})

test_that("Dspell_end handles missing or inverted windows", {
  rain <- rep(0, 365)
  rain[c(150, 170, 199, 210, 240)] <- 10
  expect_equal(Dspell_end(rain, from = 150, to = 260), 29)
  expect_true(is.na(Dspell_end(rain, from = 150, to = NA)))
  expect_true(is.na(Dspell_end(rain, from = 150, to = 160)))
})

test_that("season functions combine on a synthetic year", {
  rain <- synthetic_year()
  sos <- dt_start(rain)
  eos <- end_season(rain)
  expect_true(eos > sos)
  expect_true(is.numeric(Dspell_start(rain)))
  expect_true(is.numeric(Dspell_end(rain)))
})
