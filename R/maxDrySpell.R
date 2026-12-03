#' Longest dry spell, robust to missing values
#'
#' Computes the longest dry spell twice: once treating missing days as dry
#' and once treating them as rainy. If both agree, missing data cannot have
#' changed the answer and it is returned; otherwise `NA` is returned.
#'
#' @param x A numeric vector of daily rainfall (mm).
#' @param threshold Rainfall (mm) at or above which a day counts as rainy.
#' @param from,to First and last positions of `x` to use.
#' @return A single integer, the longest dry spell in days, or `NA` when
#'   missing values make the answer uncertain.
#' @examples
#' maxDrySpell(c(0, 0, 0, 5, 0, NA, 3)) # 3: the NA cannot change the result
#' maxDrySpell(c(0, 0, 5, 0, NA, 0, 3)) # NA: the NA could join two spells
#' @section Superseded:
#' This function works on vector positions, so it assumes `x` holds one
#' complete calendar year starting on 1 January. It is kept for existing
#' scripts. New code should use [max_dry_spell()], which works with dates, handles
#' gaps, leap years and seasons crossing the new year, and has a
#' documented missing-data policy.
#' @export
maxDrySpell <- function(x, threshold = 0.85, from = 1, to = length(x)) {
  if (length(x) == 0 || from > to) {
    return(NA)
  }
  x <- x[from:to]
  dry_1 <- dry_spell(x, threshold = threshold, replaceNA = TRUE,
                     NAvalues = 0.0, return_max = TRUE)
  dry_2 <- dry_spell(x, threshold = threshold, replaceNA = TRUE,
                     NAvalues = threshold + 2.0, return_max = TRUE)

  if (any(is.na(c(dry_1, dry_2))) || dry_1 != dry_2) {
    return(NA)
  }
  dry_1
}
