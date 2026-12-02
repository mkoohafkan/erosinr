#' Build a JSON request for the USGS EROS M2M API
#'
#' @param endpoint Character scalar. M2M endpoint name.
#' @param body A list to serialize as the JSON request body.
#' @param session Character scalar or `NULL`. M2M session token.
#' @param config Named configuration list containing `api_base` and
#'   `user_agent`.
#'
#' @return An `httr2_request` object.
m2m_request = function(endpoint, body, session = NULL, config) {
  req = request(paste0(config$api_base, endpoint)) |>
    req_user_agent(config$user_agent) |>
    req_body_json(body, auto_unbox = TRUE)

  if (!is.null(session)) {
    req = req |>
      req_headers(`X-Auth-Token` = session)
  }

  req
}


#' Submit a JSON request to the USGS EROS M2M API
#'
#' @inheritParams m2m_request
#'
#' @return A raw `httr2_response` object.
m2m_post = function(endpoint, body, session = NULL, config) {
  m2m_request(
    endpoint = endpoint,
    body = body,
    session = session,
    config = config
  ) |>
    req_perform()
}

