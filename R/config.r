#' Configure USGS M2M API requests
#'
#' Constructs a configuration object containing service endpoints, credentials,
#' retry parameters, and default download directories for the USGS
#' Machine-to-Machine (M2M) API.
#'
#' @param api_base Base URL under `https://m2m.cr.usgs.gov`.
#' @param user_agent User-Agent string sent with API requests.
#' @param download_dir Default destination directory for planned file transfers.
#' @param catalog_id USGS catalog identifier (defaults to `"EE"` for EarthExplorer).
#' @param max_api_tries Maximum retry attempts passed to [httr2::req_retry()].
#' @param max_api_wait_seconds Maximum total retry wait time in seconds.
#' @param timeout_seconds Request timeout in seconds passed to [httr2::req_timeout()].
#'
#' @return An object of class `m2m_config`.
#' @export
m2m_config <- function(
  api_base = "https://m2m.cr.usgs.gov/api/api/json/stable/",
  user_agent = "erosinr",
  download_dir = ".",
  catalog_id = "EE",
  max_api_tries = 5L,
  max_api_wait_seconds = 60,
  timeout_seconds = 60
) {
  structure(
    list(
      api_base = nonempty_string(api_base, "api_base"),
      user_agent = nonempty_string(user_agent, "user_agent"),
      download_dir = nonempty_string(download_dir, "download_dir"),
      catalog_id = nonempty_string(catalog_id, "catalog_id"),
      max_api_tries = as.integer(max_api_tries),
      max_api_wait_seconds = as.numeric(max_api_wait_seconds),
      timeout_seconds = as.numeric(timeout_seconds)
    ),
    class = "m2m_config"
  )
}

#' Format an M2M configuration object
#'
#' Converts an `m2m_config` object into a formatted character vector
#' suitable for printing and logging.
#'
#' @param x An object of class `m2m_config`.
#' @param ... Unused.
#'
#' @return A character vector.
#' @export
format.m2m_config <- function(x, ...) {
  c(
    "<m2m_config>",
    paste0("  API base:     ", x$api_base),
    paste0("  Catalog:      ", x$catalog_id),
    paste0("  Download dir: ", x$download_dir),
    paste0("  User-Agent:   ", x$user_agent),
    paste0(
      "  Retries:      ",
      x$max_api_tries,
      " max (up to ",
      x$max_api_wait_seconds,
      "s)"
    ),
    paste0("  Timeout:      ", x$timeout_seconds, "s")
  )
}

#' Print an M2M configuration object
#'
#' @param x An object of class `m2m_config`.
#' @param ... Arguments passed to [format.m2m_config()].
#'
#' @return The input object `x`, invisibly.
#' @export
print.m2m_config <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}
