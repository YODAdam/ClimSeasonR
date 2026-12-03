test_that("NAPercent returns a percentage", {
  expect_equal(NAPercent(c(0, 0.4, 45.2, NA, 21, NA, NA, NA)), 50)
  expect_equal(NAPercent(c(1, 2, 3)), 0)
  expect_true(is.na(NAPercent(numeric(0))))
})

test_that("is_leapyear follows the Gregorian rules", {
  expect_equal(is_leapyear(c(1900, 2000, 2020, 2021)),
               c(FALSE, TRUE, TRUE, FALSE))
})

test_that("doy handles leap years and strings", {
  expect_equal(doy(as.Date("2020-03-01")), 61L)
  expect_equal(doy("2021/03/01"), 60L)
  expect_equal(doy(c("2021/01/01", "2021/12/31")), c(1L, 365L))
})

test_that("julian_todate is vectorised and handles bad input", {
  expect_equal(julian_todate(178), "26/Jun")
  expect_equal(julian_todate(c(1, 60, 366)), c("1/Jan", "29/Feb", "31/Dec"))
  expect_equal(julian_todate(60, year = 2021), "1/Mar/2021")
  expect_warning(out <- julian_todate(c(-20, 10, 390)))
  expect_equal(out, c(NA, "10/Jan", NA))
  expect_true(is.na(julian_todate(NA)))
})

test_that("total_at returns a zero-based offset or NA", {
  expect_equal(total_at(c(5, 10, 8), total = 20), 2L)
  expect_equal(total_at(c(25, 0, 0), total = 20), 0L)
  expect_true(is.na(total_at(c(1, 1, 1), total = 20)))
})
