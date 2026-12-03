# A synthetic year: dry until a 24 mm wet spell on days 150-152,
# then 10 mm every 4 days until day 255, then dry.
synthetic_year <- function() {
  rain <- rep(0, 365)
  rain[150:152] <- c(8, 7, 9)
  rain[seq(155, 255, by = 4)] <- 10
  rain
}
