#' Position at which a cumulative total is reached
#'
#' Finds the first position at which the running sum of `x` reaches `total`.
#' Used by [dt_start()] to find the exact onset day within the first window.
#'
#' @param x A numeric vector of daily rainfall (mm). `NA` values count as 0.
#' @param total The total to reach (mm).
#' @return The zero-based offset of the first element at which the running
#'   total reaches `total` (0 means the first element), or `NA` if the total
#'   is never reached.
#' @examples
#' total_at(c(5, 10, 8), total = 20) # 2: reached on the third day
#' total_at(c(25, 0, 0), total = 20) # 0: reached on the first day
#' total_at(c(1, 1, 1), total = 20)  # NA
#' @export
total_at <- function(x, total = 20.0) {
  reached <- which(cumsum(ifelse(is.na(x), 0, x)) >= total)
  if (length(reached) == 0) {
    return(NA_integer_)
  }
  reached[1] - 1L
}
