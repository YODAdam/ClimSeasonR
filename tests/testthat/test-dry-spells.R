test_that("dry_spell finds the longest run and all runs", {
  rain <- c(0, 0, 5, 0, 0, 0, 12, 0.5, 3)
  expect_equal(dry_spell(rain), 3)
  res <- dry_spell(rain, return_max = FALSE)
  expect_equal(res$maximum, 3)
  expect_equal(res$all_spells, c(2, 3, 1))
})

test_that("dry_spell handles edge cases", {
  expect_equal(dry_spell(c(5, 5, 5)), 0)
  expect_equal(dry_spell(rep(0, 10)), 10)
  expect_warning(out <- dry_spell(numeric(0)))
  expect_true(is.na(out))
})

test_that("dry_spell MaxNAPercent is a fraction", {
  rain <- c(0, 0, NA, 5, 0, 0, 0, 5, 0, 0) # 10 % missing
  expect_equal(dry_spell(rain, replaceNA = FALSE, MaxNAPercent = 0.25), 3)
  expect_warning(out <- dry_spell(rain, replaceNA = FALSE, MaxNAPercent = 0.05))
  expect_true(is.na(out))
})

test_that("dry_spell_2 runs and marks gaps", {
  rain <- c(0, 0, 5, 0, NA, 0, 0, 12, 0, 3)
  res <- dry_spell_2(rain, NaMaxPercent = 0.25)
  expect_equal(res$maximum, 2)
  expect_true(anyNA(res$dry_spls))
  res2 <- dry_spell_2(rain, IncludeNA = FALSE)
  expect_equal(res2$maximum, 4)
  expect_warning(dry_spell_2(c("a", "b")))
})

test_that("maxDrySpell returns NA only when missing data matter", {
  expect_equal(maxDrySpell(c(0, 0, 0, 5, 0, NA, 3)), 3)
  expect_true(is.na(maxDrySpell(c(0, 0, 5, 0, NA, 0, 3))))
  expect_equal(maxDrySpell(c(0, 0, 0, 0, 5, 0, 3), from = 5), 1)
})

test_that("stress_spell runs without error", {
  rain <- c(10, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0)
  out <- stress_spell(rain)
  expect_type(out, "double")
  expect_true(all(out > 0))
})
