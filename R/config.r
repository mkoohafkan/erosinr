#' Configure USGS M2M API requests
#'
#' Constructs a service configuration object for USGS Machine-to-Machine (M2M)
#' requests and file downloads.
#'
#' @param api_base Base URL under `https://m2m.cr.usgs.gov`.
#' @param user_agent User-Agent string sent with API and file requests.
#' @param download_dir Default directory for planned download files.
#'
#' @return An object of class `m2m_config`.
#' @export
m2m_config <- function(
  api_base = "https://m2m.cr.usgs.gov/api/api/json/stable/",
  user_agent = "usgsreq",
  download_dir = "."
) {
  structure(
    list(
      api_base = nonempty_string(api_base, "api_base"),
      user_agent = nonempty_string(user_agent, "user_agent"),
      download_dir = nonempty_string(download_dir, "download_dir")
    ),
    class = "m2m_config"
  )
}

#' Configure USGS ESPA API requests
#'
#' Constructs a service configuration object for USGS ESPA API requests and
#' file downloads.
#'
#' @inheritParams m2m_config
#' @param max_api_tries Maximum retry attempts passed to [httr2::req_retry()].
#' @param max_api_wait_seconds Maximum total retry wait time in seconds.
#'
#' @return An object of class `espa_config`.
#' @export
espa_config <- function(
  api_base = "https://espa.cr.usgs.gov/api/v1/",
  user_agent = "usgsreq",
  download_dir = ".",
  max_api_tries = 5L,
  max_api_wait_seconds = 60
) {
  structure(
    list(
      api_base = nonempty_string(api_base, "api_base"),
      user_agent = nonempty_string(user_agent, "user_agent"),
      download_dir = nonempty_string(download_dir, "download_dir"),
      max_api_tries = max_api_tries,
      max_api_wait_seconds = max_api_wait_seconds
    ),
    class = "espa_config"
  )
}
