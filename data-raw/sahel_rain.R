# Builds the `sahel_rain` example dataset.
#
# The series are SIMULATED. They are not observations from the stations they
# are named after: station names and coordinates are only used to give each
# series a realistic climate (a shorter, drier season further north). Replace
# them with real station data (for example from ANAM, or CHIRPS extracted at
# the station locations) before using the package for research.
#
# Model: a two-state Markov chain for rain occurrence whose wet-day
# probabilities follow a Gaussian seasonal cycle shifted by a random amount
# each year, and gamma-distributed amounts on wet days.

set.seed(20241216)

stations <- data.frame(
  station    = c("Dori", "Ouagadougou", "Bobo-Dioulasso"),
  lon        = c(-0.03, -1.52, -4.31),
  lat        = c(14.03, 12.37, 11.16),
  peak_doy   = c(222, 220, 215),   # day of maximum wet-day probability
  width      = c(32, 40, 48),      # season half-width (days)
  p_max      = c(0.55, 0.62, 0.68),# maximum wet-day probability
  mean_wet   = c(13.5, 14, 14.5)     # mean rain on a wet day (mm)
)

years <- 1991:2020

simulate_year <- function(year, st) {
  dates <- seq(as.Date(paste0(year, "-01-01")), as.Date(paste0(year, "-12-31")),
               by = "day")
  doy <- as.integer(format(dates, "%j"))
  shift <- stats::rnorm(1, 0, 10)
  width <- st$width * stats::runif(1, 0.85, 1.15)
  p <- st$p_max * exp(-((doy - st$peak_doy - shift) / width)^2) + 0.005
  wet <- logical(length(doy))
  for (d in seq_along(doy)) {
    # persistence: wet days are more likely after a wet day
    prob <- if (d > 1 && wet[d - 1]) min(1, p[d] * 1.35) else p[d] * 0.85
    wet[d] <- stats::runif(1) < prob
  }
  shape <- 0.75
  rain <- ifelse(wet, stats::rgamma(length(doy), shape = shape,
                                    scale = st$mean_wet / shape), 0)
  data.frame(station = st$station, lon = st$lon, lat = st$lat,
             date = dates, year = year, doy = doy, rain = round(rain, 1))
}

sahel_rain <- do.call(rbind, lapply(seq_len(nrow(stations)), function(i) {
  do.call(rbind, lapply(years, simulate_year, st = stations[i, ]))
}))

# Realistic gaps: 0.2 % of days missing at random, and July 2005 missing
# at Dori.
gaps <- sample(nrow(sahel_rain), round(0.002 * nrow(sahel_rain)))
sahel_rain$rain[gaps] <- NA
sahel_rain$rain[sahel_rain$station == "Dori" &
                  format(sahel_rain$date, "%Y-%m") == "2005-07"] <- NA

rownames(sahel_rain) <- NULL

save(sahel_rain, file = "data/sahel_rain.rda", compress = "xz")
