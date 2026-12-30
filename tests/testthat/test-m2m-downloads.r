test_that("m2m_select_products filters available records and flags duplicate collisions", {
  mock_resp <- mock_m2m_resp(
    data = list(
      list(
        id = "prod_A",
        entityId = "scene_1",
        available = TRUE,
        productName = "Product 1"
      ),
      list(
        id = "prod_B",
        entityId = "scene_1",
        available = TRUE,
        productName = "Product 1"
      )
    )
  )

  res <- m2m_select_products(mock_resp, product_id = "prod_A")
  expect_length(res, 1L)

  expect_error(
    m2m_select_products(mock_resp, product_name = "Product 1"),
    "Multiple nonidentical product options matched entityId\\(s\\)"
  )
})

test_that("m2m_download_plan correctly parses preparing and available items", {
  cfg <- m2m_config(download_dir = "downloads")
  products <- list(
    list(
      id = "prod_1",
      entityId = "scene_1",
      displayId = "LC08_001",
      downloadSystem = "dds"
    )
  )

  mock_resp <- mock_m2m_resp(
    data = list(
      availableDownloads = list(
        list(
          downloadId = "dl_1",
          entityId = "scene_1",
          productId = "prod_1",
          url = "https://example.com/file.zip"
        )
      ),
      preparingDownloads = list(
        list(
          downloadId = "dl_2",
          entityId = "scene_2",
          productId = "prod_1"
        )
      )
    ),
    request = list(label = "mock-download")
  )

  plan <- m2m_download_plan(mock_resp, products, cfg)
  expect_s3_class(plan, "m2m_download_plan")
  expect_length(plan$ready, 1L)
  expect_length(plan$pending, 1L)
  expect_equal(plan$ready[[1]][["path"]], "downloads/LC08_001.zip")
})

test_that("m2m_plan_update processes newly available pending items", {
  cfg <- m2m_config(download_dir = "downloads")
  products <- list(
    list(
      id = "prod_1",
      entityId = "scene_1",
      displayId = "LC08_001",
      downloadSystem = "dds"
    ),
    list(
      id = "prod_1",
      entityId = "scene_2",
      displayId = "LC08_002",
      downloadSystem = "dds"
    )
  )

  plan <- new_download_plan(
    ready = list(),
    pending = list(list(
      downloadId = "dl_2",
      entityId = "scene_2",
      productId = "prod_1"
    )),
    completed = list()
  )

  mock_resp <- mock_m2m_resp(
    data = list(
      available = list(
        list(
          downloadId = "dl_2",
          entityId = "scene_2",
          url = "https://example.com/file2.zip"
        )
      )
    )
  )

  updated_plan <- m2m_plan_update(plan, mock_resp, products, cfg)
  expect_length(updated_plan$pending, 0L)
  expect_length(updated_plan$ready, 1L)
  expect_equal(
    updated_plan$ready[[1]][["path"]],
    "downloads/LC08_002.zip"
  )
})

test_that("m2m_download_plan infers extensions from URLs and diverse downloadSystems", {
  cfg <- m2m_config(download_dir = "downloads")
  products <- list(
    list(
      id = "prod_tar",
      entityId = "scene_tar",
      displayId = "LE07_001",
      downloadSystem = "folder"
    ),
    list(
      id = "prod_tif",
      entityId = "scene_srtm",
      displayId = "SRTM_N45W122",
      downloadSystem = "unknown_sys"
    )
  )

  mock_resp <- mock_m2m_resp(
    data = list(
      availableDownloads = list(
        list(
          downloadId = "dl_1",
          entityId = "scene_tar",
          productId = "prod_tar",
          url = "https://example.com/stream?id=123"
        ),
        list(
          downloadId = "dl_2",
          entityId = "scene_srtm",
          productId = "prod_tif",
          url = "https://example.com/data/n45_w122_1arc_v3.tif?token=abc"
        )
      ),
      preparingDownloads = list()
    ),
    request = list(label = "multi-format-test")
  )

  plan <- m2m_download_plan(mock_resp, products, cfg)
  expect_equal(plan$ready[[1L]]$path, "downloads/LE07_001.tar")
  expect_equal(plan$ready[[2L]]$path, "downloads/SRTM_N45W122.tif")
})
