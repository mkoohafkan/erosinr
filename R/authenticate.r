#' Log in to the USGS EROS M2M API
#'
#' Authenticates with the M2M `login-token` endpoint using an EROS username
#' and M2M application token stored in environment variables.
#'
#' @param config Named configuration list passed to [m2m_post()].
#'
#' @return A raw `httr2_response` object.
#'
#' @section Environment variables:
#' - `USGS_M2M_USERNAME`: EROS Registration System username.
#' - `USGS_M2M_TOKEN`: M2M application token.
m2m_login = function(config) {
  username = Sys.getenv("USGS_M2M_USERNAME")
  token = Sys.getenv("USGS_M2M_TOKEN")

  if (!nzchar(username) || !nzchar(token)) {
    stop(
      "Set USGS_M2M_USERNAME and USGS_M2M_TOKEN before running.",
      call. = FALSE
    )
  }

  m2m_post(
    endpoint = "login-token",
    body = list(
      username = username,
      token = token,
      catalogID = "EE"
    ),
    config = config
  )
}

#' Log out of the USGS EROS M2M API
#'
#' Ends an active M2M session.
#'
#' @param session Character scalar. M2M session token.
#' @param config Named configuration list passed to [m2m_post()].
#'
#' @return A raw `httr2_response` object.
m2m_logout = function(session, config) {
  m2m_post(
    endpoint = "logout",
    body = list(),
    session = session,
    config = config
  )
}
