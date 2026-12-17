test_that("m2m_config instantiates with correct defaults and classes", {
  cfg <- m2m_config()
  expect_s3_class(cfg, "m2m_config")
  expect_equal(cfg$download_dir, ".")
  expect_type(cfg$user_agent, "character")
})

test_that("espa_config instantiates with correct defaults and classes", {
  cfg <- espa_config()
  expect_s3_class(cfg, "espa_config")
  expect_equal(cfg$max_api_tries, 5L)
})

test_that("config constructors validate inputs", {
  expect_error(m2m_config(api_base = NULL))
  expect_error(m2m_config(download_dir = c("dir1", "dir2")))
})
