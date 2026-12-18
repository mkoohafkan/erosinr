#' Assert a nonblank character scalar
#' @noRd
nonempty_string <- function(x, field) {
  if (
    !is.character(x) ||
      length(x) != 1L ||
      is.na(x) ||
      !nzchar(trimws(x))
  ) {
    stop(field, " must be a nonblank character scalar.", call. = FALSE)
  }
  x
}

#' Assert a nonnegative integer-valued numeric scalar
#' @noRd
is_nonneg_int <- function(x) {
  is.numeric(x) &&
    length(x) == 1L &&
    is.finite(x) &&
    x >= 0 &&
    x == floor(x)
}

#' Read the USGS ERS username from the environment
#' @noRd
ers_username <- function() {
  nonempty_string(Sys.getenv("USGS_M2M_USERNAME"), "USGS_M2M_USERNAME")
}

#' Read the USGS M2M token from the environment
#' @noRd
m2m_token <- function() {
  nonempty_string(Sys.getenv("USGS_M2M_TOKEN"), "USGS_M2M_TOKEN")
}


#' Validate API base origin and join a relative endpoint
#'
#' Checks the origin before constructing any request that will carry
#' credentials.
#' @noRd
api_endpoint_url <- function(endpoint, config, host) {
  base <- nonempty_string(config[["api_base"]], "config$api_base")
  endpoint <- nonempty_string(endpoint, "API endpoint")
  origin <- paste0("https://", host)
  base <- paste0(sub("/+$", "", base), "/")

  if (
    !startsWith(tolower(base), paste0(origin, "/")) ||
      grepl("[[:space:]?#]", base) ||
      grepl("\\", base, fixed = TRUE)
  ) {
    stop(
      "config$api_base must be an API base URL under ",
      origin,
      ".",
      call. = FALSE
    )
  }
  if (
    startsWith(endpoint, "/") || grepl("\\", endpoint, fixed = TRUE)
  ) {
    stop(
      "API endpoint must be a relative path without a leading slash.",
      call. = FALSE
    )
  }

  paste0(base, endpoint)
}

#' Check that download paths do not collide case-insensitively
#' @noRd
assert_unique_paths <- function(jobs, msg) {
  paths <- purrr::map_chr(jobs, "path")
  if (anyDuplicated(tolower(paths))) {
    stop(msg, call. = FALSE)
  }
  invisible(paths)
}
