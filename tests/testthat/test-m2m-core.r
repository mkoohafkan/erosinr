test_that("m2m_request builds a valid httr2 request", {
  cfg <- m2m_config(api_base = "https://m2m.cr.usgs.gov/api/")
  req <- m2m_request(
    endpoint = "test-endpoint",
    body = list(x = 1),
    config = cfg
  )

  expect_s3_class(req, "httr2_request")
  expect_equal(req$url, "https://m2m.cr.usgs.gov/api/test-endpoint")
  expect_equal(req$body$type, "json")
  expect_equal(req$body$data, list(x = 1))
})

test_that("m2m_request safeguards credentials by validating base URL host", {
  cfg <- m2m_config(api_base = "https://malicious-site.com/api/")
  expect_error(
    m2m_request(
      endpoint = "test-endpoint",
      body = list(),
      config = cfg
    ),
    "config\\$api_base must be an API base URL under https://m2m.cr.usgs.gov"
  )
})


test_that("m2m_data parses successful response envelopes", {
  mock_resp <- mock_m2m_resp(
    data = list(token = "secret_session_token")
  )

  res <- m2m_data(mock_resp)
  expect_equal(res$token, "secret_session_token")
})

test_that("m2m_data extracts error messages from failed response envelopes", {
  mock_resp <- mock_m2m_resp(
    error_code = "AUTH_FAILED",
    error_message = "Invalid credentials"
  )

  expect_error(
    m2m_data(mock_resp),
    "M2M error AUTH_FAILED: Invalid credentials"
  )
})
