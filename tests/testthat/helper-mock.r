skip_if_not_live <- function(env_vars) {
  testthat::skip_on_cran()
  testthat::skip_if_offline()
  missing <- env_vars[!nzchar(Sys.getenv(env_vars))]
  testthat::skip_if(
    length(missing) > 0L,
    paste("Missing env vars:", paste(missing, collapse = ", "))
  )
}

mock_m2m_resp <- function(
  data = NULL,
  error_code = NULL,
  error_message = NULL,
  status = 200L
) {
  payload <- list(
    errorCode = error_code,
    errorMessage = error_message,
    data = data
  )
  httr2::response(
    status_code = status,
    headers = list("Content-Type" = "application/json"),
    body = charToRaw(jsonlite::toJSON(
      payload,
      auto_unbox = TRUE,
      null = "null"
    ))
  )
}
