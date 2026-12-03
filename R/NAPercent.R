#' Percentage of missing values
#'
#' Computes the percentage of `NA` values in a numeric vector, for example a
#' daily rainfall series.
#'
#' @param x A numeric vector.
#' @return A single number between 0 and 100: the percentage of `NA` values in
#'   `x`. Returns `NA` for an empty vector.
#' @examples
#' NAPercent(c(0.0, 0.4, 45.2, NA, 21, NA, NA, NA)) # 50
#' NAPercent(c(rep(1, 75), rep(NA, 25)))            # 25
#' @export
NAPercent <- function(x) {
  if (length(x) == 0) {
    return(NA_real_)
  }
  sum(is.na(x)) / length(x) * 100
}
