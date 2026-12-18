#' Build a USGS M2M API request
#'
#' @param endpoint Relative M2M API endpoint path (no leading slash).
#' @param body Named list serialized as a JSON request body.
#' @param session Optional M2M session token from [m2m_login()].
#' @param config Configuration object from [m2m_config()].
#'
#' @return An [httr2::request()] object.
#' @export
m2m_request <- function(
  endpoint,
  body,
  session = NULL,
  config = m2m_config()
) {
  req <- httr2::request(api_endpoint_url(
    endpoint,
    config,
    "m2m.cr.usgs.gov"
  )) |>
    httr2::req_user_agent(config$user_agent) |>
    httr2::req_body_json(body, auto_unbox = TRUE)

  if (!is.null(session)) {
    req <- httr2::req_headers_redacted(req, "X-Auth-Token" = session)
  }

  req
}

#' Extract data from an M2M API response
#'
#' Validates HTTP status and checks the M2M response envelope for `errorCode`.
#' A successful M2M response may return `NULL` data (for example, `logout`).
#'
#' @param resp An `httr2_response` object returned by performing an M2M request.
#'
#' @return The `data` element of the decoded JSON response envelope.
#' @export
m2m_data <- function(resp) {
  httr2::resp_check_status(resp)
  envelope <- httr2::resp_body_json(resp, simplifyVector = FALSE)

  if (!is.null(envelope[["errorCode"]])) {
    detail <- envelope[["errorMessage"]]
    if (is.null(detail)) {
      detail <- "No error message supplied."
    }
    stop(
      "M2M error ",
      envelope[["errorCode"]],
      ": ",
      detail,
      call. = FALSE
    )
  }

  envelope[["data"]]
}

#' Build an M2M login-token request
#'
#' Reads credentials from the `USGS_M2M_USERNAME` and `USGS_M2M_TOKEN`
#' environment variables. Do not serialize the returned request to disk.
#'
#' @inheritParams m2m_request
#'
#' @return An [httr2::request()] object.
#' @export
m2m_login <- function(config = m2m_config()) {
  m2m_request(
    endpoint = "login-token",
    body = list(
      username = ers_username(),
      token = m2m_token(),
      catalogId = "EE"
    ),
    config = config
  )
}

#' Build an M2M logout request
#'
#' @inheritParams m2m_request
#'
#' @return An [httr2::request()] object.
#' @export
m2m_logout <- function(session, config = m2m_config()) {
  m2m_request("logout", list(), session = session, config = config)
}

#' Build an M2M dataset-search request
#'
#' @inheritParams m2m_request
#'
#' @return An [httr2::request()] object.
#' @export
m2m_search_datasets <- function(session, config = m2m_config()) {
  m2m_request(
    endpoint = "dataset-search",
    body = list(catalog = "EE"),
    session = session,
    config = config
  )
}
