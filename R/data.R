#' Simulated daily rainfall for three Sahelian stations
#'
#' Thirty years (1991 to 2020) of **simulated** daily rainfall for three
#' locations in Burkina Faso, used in examples and tests. The values are not
#' observations: station names and coordinates only set a realistic climate
#' for each series (a shorter, drier rainy season further north). Use real
#' station data for research.
#'
#' The series come from a two-state Markov chain for rain occurrence with a
#' seasonal cycle shifted at random each year, and gamma-distributed amounts
#' on wet days. About 0.2 % of days are missing at random, and July 2005 is
#' missing at Dori. The script that builds the data is `data-raw/sahel_rain.R`
#' in the source repository.
#'
#' @format A data frame with 32,874 rows and 7 columns:
#' \describe{
#'   \item{station}{Station name: `"Dori"`, `"Ouagadougou"` or
#'     `"Bobo-Dioulasso"`.}
#'   \item{lon, lat}{Station longitude and latitude (decimal degrees).}
#'   \item{date}{Date.}
#'   \item{year}{Year.}
#'   \item{doy}{Day of year, 1 to 366.}
#'   \item{rain}{Daily rainfall (mm), `NA` when missing.}
#' }
#' @examples
#' ouaga_2020 <- sahel_rain$rain[sahel_rain$station == "Ouagadougou" &
#'                                 sahel_rain$year == 2020]
#' dt_start(ouaga_2020)
#' end_season(ouaga_2020)
#'
#' # All stations and years at once
#' by_year <- split(sahel_rain$rain, list(sahel_rain$station, sahel_rain$year))
#' head(sapply(by_year, dt_start))
"sahel_rain"
