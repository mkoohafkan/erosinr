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


test_that("m2m_cloud_urls groups non-Landsat 8/9 and generic secondary assets by scene", {
  mock_dl_resp <- mock_m2m_resp(
    data = list(
      availableDownloads = list(
        list(
          downloadId = "dl_le7_b1",
          entityId = "L2SR_LE07_L2SP_045028_20050710_20200914_02_T1_SR_B1_TIF",
          url = "https://landsatlook.usgs.gov/data/LE07_L2SP_045028_20050710_20200914_02_T1_SR_B1.TIF"
        ),
        list(
          downloadId = "dl_le7_b2",
          entityId = "L2SR_LE07_L2SP_045028_20050710_20200914_02_T1_SR_B2_TIF",
          url = "https://landsatlook.usgs.gov/data/LE07_L2SP_045028_20050710_20200914_02_T1_SR_B2.TIF"
        ),
        list(
          downloadId = "dl_generic_1",
          entityId = "NAIP_OR_2022_TILE100_B1_TIF",
          url = "https://example.com/naip/m_45121_ne_10_060_20220715_B1.tif"
        ),
        list(
          downloadId = "dl_generic_2",
          entityId = "NAIP_OR_2022_TILE100_B2_TIF",
          url = "https://example.com/naip/m_45121_ne_10_060_20220715_B2.tif"
        )
      )
    )
  )

  urls <- m2m_cloud_urls(mock_dl_resp)
  expect_length(urls, 2L)
  expect_named(
    urls,
    c(
      "LE07_L2SP_045028_20050710_20200914_02_T1",
      "NAIP_OR_2022_TILE100"
    ),
    ignore.order = TRUE
  )
  expect_length(urls[["LE07_L2SP_045028_20050710_20200914_02_T1"]], 2L)
  expect_length(urls[["NAIP_OR_2022_TILE100"]], 2L)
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
