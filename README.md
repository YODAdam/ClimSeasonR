# ClimSeasonR

[![R-CMD-check](https://github.com/YODAdam/ClimSeasonR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/YODAdam/ClimSeasonR/actions/workflows/R-CMD-check.yaml)

An R Package for Agroclimatic Analysis of the Rainy Season

## Introduction

This R package provides tools to estimate key agroclimatic characteristics of the rainy season based on Sivakumar's principle. It allows users to calculate:

- 📅 Start of the season (SOS)
- 📅 End of the season (EOS)
- 🌵 Dry spells at the beginning and end of the season
- 🌧️ Total rainfall during the season
- 📈 Other essential agroclimatic parameters
Designed for researchers, agronomists, and climatologists, this package helps analyze rainfall data to improve crop management and climate risk assessment.

## Method

- **Start of the season** (Sivakumar, 1988): the first day in a search window on which at least 20 mm of rain has fallen over 3 consecutive days, with no long dry spell in the following 30 days. Sivakumar used a window starting on 1 May and a 7-day dry spell limit. All values are arguments of `season_onset()`.
- **End of the season**: a daily soil water balance. The soil is assumed full (70 mm by default) on 1 September; each day rain is added and evapotranspiration (5 mm/day by default) is removed. The season ends on the first day the store is empty.
- **Dry spells**: runs of consecutive days with less than 0.85 mm of rain, early in the season (onset to about flowering, 50 days) and late in the season (from then to the end).

## Installation

```R
install.packages("remotes") # Install remotes if not already installed 
remotes::install_github("YODAdam/ClimSeasonR")

````
## Quick start

The package ships with `sahel_rain`, 30 years (1991 to 2020) of **simulated** daily rainfall for three stations in Burkina Faso, with columns `station`, `lon`, `lat`, `date`, `year`, `doy` and `rain`. The values are simulated, not observed: use your own station data for research.

### All stations and years at once

`season_metrics()` takes a data frame with one row per station and day and returns one row per station and season.

```r
library(ClimSeasonR)

res <- season_metrics(sahel_rain, date = "date", rain = "rain", by = "station")
head(res)
#>          station season      onset  cessation onset_doy cessation_doy length rainfall
#> 1 Bobo-Dioulasso   1991 1991-06-26 1991-10-06       177           279    102       NA
#> 2 Bobo-Dioulasso   1992 1992-05-21 1992-10-13       142           287    145   1197.4
#> ...
```

The result also has `early_dry_spell`, `late_dry_spell`, `max_dry_spell` and `missing_pct`. Every rule is an argument, for example the original Sivakumar (1988) onset:

```r
season_metrics(sahel_rain, by = "station",
               onset_window = c("05-01", "07-31"), max_dry_days = 7)
```

### One season

```r
ouaga <- subset(sahel_rain, station == "Ouagadougou" & year == 2010)

onset     <- season_onset(ouaga$rain, ouaga$date)
cessation <- season_cessation(ouaga$rain, ouaga$date, soil_capacity = 70, pet = 5)

season_length(onset, cessation)
season_rainfall(ouaga$rain, ouaga$date, onset, cessation)
early_dry_spell(ouaga$rain, ouaga$date, onset, period = 50)
late_dry_spell(ouaga$rain, ouaga$date, onset, cessation)
max_dry_spell(ouaga$rain, ouaga$date, from = onset, to = cessation)
dry_spells(ouaga$rain, ouaga$date)   # every dry spell in the year
```

### Dates, gaps and seasons crossing the new year

All functions take the dates of the rainfall values. Rows can be in any order, missing dates count as missing days, and leap years are handled. For a season that crosses the new year, start the season year with `season_start`:

```r
season_metrics(my_data, by = "station", season_start = "07-01",
               onset_window = c("10-01", "01-31"),
               cessation_window = c("03-01", "06-30"))
```

### Missing data

`missing = "bounds"` (the default) computes each date twice, with missing days counted as dry and as very wet, and keeps the result only if both agree. You never get a date that the missing data could have changed. `missing = "dry"` counts missing days as 0 mm, and `missing = "strict"` returns `NA` whenever a day in the window is missing. In every case, `NA` is returned when more than `na_max` (10 % by default) of the window is missing.

### Older functions

`dt_start()`, `end_season()`, `Dspell_start()`, `Dspell_end()`, `dry_spell()` and the other original functions still work as before. They take a vector holding one calendar year from 1 January and use positions as days of year. New code should use the functions above.

## References

1. **Sivakumar, M. V. K. (1988).** "Predicting rainy season potential from the onset of rains in southern Sahelian and Sudanian climatic zones of West Africa." *Agricultural and Forest Meteorology, 42(4), 295-305.*
2. **Ozer, P. (2001).** "Rainfall analysis in Niger." *Bulletin of the Geographic Society of Liège, 42, 49-59.* ([Link](https://orbi.uliege.be/bitstream/2268/16133/1/OZER_NIAMEY1.pdf))
3. **Sivakumar, M. V. K., & Awesso, Y. (1996).** "Agroclimatology of West Africa: Togo." *Information Bulletin No. 49, ICRISAT.* ([Link](https://climatology.edpsciences.org/articles/climat/full_html/2010/01/climat20107p89/climat20107p89.html))
4. **Marteau, R., et al. (2011).** "Start of the rainy season and millet sowing date in southwest Niger." *Sécheresse, 22(2), 87-97.* ([Link](https://horizon.documentation.ird.fr/exl-doc/pleins_textes/divers16-04/010051275.pdf))
5. **Balme, M., Galle, S., & Lebel, T. (2005).** "Onset of the rainy season in the Sahel." *Sécheresse, 16(1), 15-22.* ([Link](https://iri.columbia.edu/~ousmane/print/Onset/BalmeGalleLebel05_Secheresse.pdf))

## Contributions
Contributions are welcome! Please submit a pull request for any improvements or corrections.
