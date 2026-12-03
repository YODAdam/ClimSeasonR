# ClimSeasonR 0.3.0

## New date-based functions

* `season_onset()` and `season_cessation()` take rainfall and its dates and
  return `Date`s. Rows may be unsorted, missing dates count as missing days,
  leap years are handled, and `season_start` supports seasons that cross the
  new year (for example `season_start = "07-01"` in southern Africa). Windows
  are month-day strings such as `c("05-01", "07-31")`.
* `season_metrics()` computes onset, cessation, length, rainfall and dry
  spells for every station and season of a data frame in one call.
* `season_length()`, `season_rainfall()`, `early_dry_spell()`,
  `late_dry_spell()`, `dry_spells()` and `max_dry_spell()`.
* Consistent snake_case argument names: `rain_total`, `n_days`,
  `max_dry_days`, `check_days`, `wet_day`, `soil_capacity`, `pet`,
  `use_last_full`, `period`, `last_rain`, `missing`, `na_max`.
* Clear errors for unequal lengths, duplicated or missing dates, negative
  or non-numeric rain, and malformed windows or parameters.

## Missing data

* One policy for all new functions, set with `missing`:
  `"bounds"` (default) computes the result with missing days counted as dry
  and as very wet and keeps it only if both agree; `"dry"` counts missing
  days as 0 mm; `"strict"` returns `NA` when any day in the window is
  missing. `na_max` (default 10 %) caps the share of missing days.
  On `sahel_rain`, `"bounds"` returns 88 of 90 cessation dates where
  `end_season()` returns 69, and every date it returns is one the missing
  days cannot have changed.

## Differences from the older functions

* `season_cessation()` starts the water balance on 1 September
  (`window = c("09-01", "12-31")`). `end_season(from = 245)` starts on day
  245, which is 2 September in non-leap years.
* Onset windows are calendar dates, so 1 April is day 92 in leap years.
* With these two exceptions, the new functions give the same results as
  `dt_start()`, `end_season()`, `Dspell_start()` and `Dspell_end()` on
  complete years; a test checks this on every complete year of `sahel_rain`.

## Superseded

* `dt_start()`, `end_season()`, `Dspell_start()`, `Dspell_end()`,
  `begin_to_end()`, `dateoflastefull()`, `dry_spell()`, `dry_spell_2()` and
  `maxDrySpell()` are kept unchanged for existing scripts, and their help
  pages point to the new functions.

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
