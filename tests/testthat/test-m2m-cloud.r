test_that("m2m_cloud_request extracts secondaryDownloads across single and multi-scene options", {
  cfg <- m2m_config()

  mock_opts_resp <- mock_m2m_resp(
    data = list(
      list(
        entityId = "scene_1",
        secondaryDownloads = list(
          list(
            id = "prod_b3_1",
            entityId = "scene_1",
            productName = "Surface Reflectance Band 3 (SR_B3) GeoTIFF"
          ),
          list(
            id = "prod_b5_1",
            entityId = "scene_1",
            productName = "Surface Reflectance Band 5 (SR_B5) GeoTIFF"
          )
        )
      ),
      list(
        entityId = "scene_2",
        secondaryDownloads = list(
          list(
            id = "prod_b3_2",
            entityId = "scene_2",
            productName = "Surface Reflectance Band 3 (SR_B3) GeoTIFF"
          ),
          list(
            id = "prod_b5_2",
            entityId = "scene_2",
            productName = "Surface Reflectance Band 5 (SR_B5) GeoTIFF"
          )
        )
      )
    )
  )

  # Test bands = NULL requests all secondary band items
  req_all <- m2m_cloud_request(
    session = "token-123",
    options_resp = mock_opts_resp,
    bands = NULL,
    label = "test-cloud-all",
    config = cfg
  )
  expect_s3_class(req_all, "httr2_request")
  expect_length(req_all$body$data$downloads, 4L)

  # Test error when secondaryDownloads missing
  empty_opts_resp <- mock_m2m_resp(
    data = list(list(entityId = "scene_1"))
  )
  expect_error(
    m2m_cloud_request("token", empty_opts_resp, config = cfg),
    "No secondaryDownloads found"
  )
})

test_that("m2m_cloud_urls groups assets by parent scene ID and applies /vsicurl/", {
  # Mock realistic USGS response with synthetic L2SR_ entityId per band
  mock_dl_resp <- mock_m2m_resp(
    data = list(
      availableDownloads = list(
        list(
          downloadId = "dl_1",
          entityId = "L2SR_LC08_L2SP_045028_20240624_20240708_02_T1_SR_B3_TIF",
          url = "https://landsatlook.usgs.gov/data/LC08_L2SP_045028_20240624_20240708_02_T1_SR_B3.TIF?Expires=123"
        ),
        list(
          downloadId = "dl_2",
          entityId = "L2SR_LC08_L2SP_045028_20240624_20240708_02_T1_SR_B5_TIF",
          url = "https://landsatlook.usgs.gov/data/LC08_L2SP_045028_20240624_20240708_02_T1_SR_B5.TIF?Expires=123"
        ),
        list(
          downloadId = "dl_3",
          entityId = "L2SR_LC08_L2SP_045028_20240624_20240708_02_T1_ST_B10_TIF",
          url = "https://landsatlook.usgs.gov/data/LC08_L2SP_045028_20240624_20240708_02_T1_ST_B10.TIF?Expires=123"
        ),
        list(
          downloadId = "dl_4",
          entityId = "L2SR_LC09_L2SP_045028_20240702_20240703_02_T1_SR_B3_TIF",
          url = "https://landsatlook.usgs.gov/data/LC09_L2SP_045028_20240702_20240703_02_T1_SR_B3.TIF?Expires=123"
        )
      )
    )
  )

  urls <- m2m_cloud_urls(mock_dl_resp, bands = c("SR_B3", "SR_B5"))

  # 4 assets across 2 scenes -> 2 scene entries
  expect_type(urls, "list")
  expect_length(urls, 2L)
  expect_named(
    urls,
    c(
      "LC08_L2SP_045028_20240624_20240708_02_T1",
      "LC09_L2SP_045028_20240702_20240703_02_T1"
    ),
    ignore.order = TRUE
  )

  # Check that scene 1 grouped both B3 and B5 while filtering out ST_B10
  scene_1 <- urls[["LC08_L2SP_045028_20240624_20240708_02_T1"]]
  expect_length(scene_1, 2L)
  expect_true(any(grepl("SR_B3", names(scene_1))))
  expect_true(any(grepl("SR_B5", names(scene_1))))
  expect_false(any(grepl("ST_B10", names(scene_1))))
  expect_true(all(startsWith(scene_1, "/vsicurl/https://")))
})

test_that("m2m_cloud_urls warns when downloads are still preparing", {
  mock_prep_resp <- mock_m2m_resp(
    data = list(
      availableDownloads = list(),
      preparingDownloads = list(list(downloadId = "dl_pending_1"))
    )
  )

  expect_warning(
    urls <- m2m_cloud_urls(mock_prep_resp),
    "1 download\\(s\\) are still in preparingDownloads"
  )
  expect_equal(urls, list())
})
