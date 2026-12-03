# ClimSeasonR 0.2.0

First release that passes `R CMD check`.

## Bug fixes

* `dateoflastefull()`, `dry_spell_2()` and `stress_spell()` no longer fail
  with "object not found" errors. `dateoflastefull()` gains a `daily_etp`
  argument and now returns the day of year rather than a position relative
  to `from`.
* `end_season()` now returns the day the soil water store empties. It
  previously returned the following day, so **cessation dates are one day
  earlier than in 0.1.0**. It also returns `NA`, instead of a day past the
  end of the data, when the store never empties.
* `end_season(UseLastFull = TRUE)` works and passes `soil_cap` and
  `daily_etp` on to `dateoflastefull()`.
* `dry_spell()`, `dry_spell_2()` and `stress_spell()` now read the missing
  data limit (`MaxNAPercent`, `NaMaxPercent`) as a fraction: `0.25` means
  25 %. It was previously compared with a percentage, so the limit was
  0.25 %.
* `Dspell_start()` now passes `threshold` on to `begin_to_end()` and
  `dry_spell()`.
* `Dspell_end()` returns `NA` when the cessation date is missing or the window
  is empty, instead of failing or reading the window backwards.
* `dt_start()` returns `NA` when `early >= limit` and no longer reads past
  the end of `x`.
* `maxDrySpell()` now uses its `from` and `to` arguments and compares
  missing-as-dry with missing-as-rainy as intended.
* `julian_todate()` is vectorised and handles `NA`.
* `total_at()` returns `NA` instead of `NULL` when the total is never
  reached.
* `doy()` is implemented and vectorised.

## Package infrastructure

* Complete DESCRIPTION, roxygen-generated NAMESPACE (only documented
  functions are exported), runnable examples for every function.
* Removed unfinished or template code: `hello()`, `gregoire()`,
  `clim_dataset()` (to come back in a later release).
* Added testthat tests and a GitHub Actions R-CMD-check workflow.
* New example dataset `sahel_rain`: 30 years of simulated daily rainfall
  for three stations in Burkina Faso, with realistic gaps. The data are
  simulated, not observed; `data-raw/sahel_rain.R` builds them.
* Tests cover every exported function (97 % line coverage), including
  snapshot tests that pin the season metrics for `sahel_rain` so later
  refactoring cannot change results silently.
* Added a test-coverage GitHub Actions workflow (Codecov upload once a
  `CODECOV_TOKEN` secret is set).
* Moved the paper draft to `paper/` and added `CITATION.cff`.
