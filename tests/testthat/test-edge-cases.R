test_that("stress_spell tracks gaps in the data", {
  expect_equal(stress_spell(c(10, 0, 0, NA, 0, 20, 0, 0)), c(2, NA, 1))
  expect_equal(stress_spell(c(NA, 0, 0, 10)), c(NA, 2))
  expect_equal(stress_spell(c(0, 0, 10, 0, NA)), c(2, 1, NA))
})

test_that("stress_spell missing-data options", {
  expect_equal(stress_spell(c(0, 0, NA, 0, 10), dropNA = TRUE), 3)
  expect_equal(stress_spell(c(0, NA, 0, 0), replaceNA = TRUE, setNA = 10),
               c(1, 2))
  expect_true(is.na(stress_spell(c(NA, NA, 0))))
  expect_true(is.na(stress_spell(rep(10, 5))))
  expect_true(is.na(stress_spell(numeric(0))))
})

test_that("dry_spell_2 edge cases", {
  expect_equal(dry_spell_2(c(0, NA, 0, 5), DropNA = TRUE)$maximum, 2)
  expect_true(is.na(dry_spell_2(c(NA, NA, 0))))
  expect_warning(out <- dry_spell_2(numeric(0)))
  expect_true(is.na(out))
  expect_warning(dry_spell_2(c(0, 0, 1), from = 3, to = 1))
})

test_that("begin_to_end edge cases", {
  expect_true(is.na(begin_to_end(rep(0, 100), from = NA)))
  expect_true(is.na(begin_to_end(rep(0, 100), from = 10)))
})

test_that("dateoflastefull edge cases", {
  expect_true(is.na(dateoflastefull(numeric(0))))
  expect_warning(out <- dateoflastefull(c(NA, 80), replaceNA = FALSE))
  expect_true(is.na(out))
  expect_true(is.na(dateoflastefull(rep(0, 10))))
})

test_that("end_season missing-data options", {
  rain <- rep(0, 365)
  expect_true(is.na(end_season(rain, UseLastFull = TRUE)))
  rain[250] <- NA
  expect_true(is.na(end_season(rain)))
  expect_equal(end_season(rain, replaceNA = TRUE), 258L)
})

test_that("dt_start edge cases", {
  expect_true(is.na(dt_start(numeric(0))))
  # A missing day before the onset stops the search (strict by design)
  rain <- rep(0, 365)
  rain[150:152] <- 10
  rain[100] <- NA
  expect_true(is.na(dt_start(rain)))
  # The check window is cut at the end of the data
  rain <- rep(0, 365)
  rain[360:361] <- 10
  expect_equal(dt_start(rain), 361)
})

test_that("maxDrySpell handles empty input", {
  expect_true(is.na(maxDrySpell(numeric(0))))
})
