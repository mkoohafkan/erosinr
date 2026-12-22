test_that("m2m_next_scene_req calculates the next page offset correctly", {
  cfg <- m2m_config()
  req <- m2m_search_scenes(
    session = "token",
    aoi = list(type = "Polygon"),
    dataset_name = "landsat_ot_c2_l2",
    start_date = "2026-06-01",
    end_date = "2026-08-31",
    starting_number = 1L,
    config = cfg
  )

  mock_resp <- mock_m2m_resp(
    data = list(
      recordsReturned = 100L,
      totalHits = 250L,
      results = list()
    )
  )

  next_req <- m2m_next_scene_req(mock_resp, req)
  expect_s3_class(next_req, "httr2_request")
  expect_equal(attr(next_req, "m2m_starting_number"), 101L)
})

test_that("m2m_next_scene_req returns NULL when pagination is complete", {
  cfg <- m2m_config()
  req <- m2m_search_scenes(
    session = "token",
    aoi = list(type = "Polygon"),
    dataset_name = "landsat_ot_c2_l2",
    start_date = "2026-06-01",
    end_date = "2026-08-31",
    starting_number = 101L,
    config = cfg
  )

  mock_resp <- mock_m2m_resp(
    data = list(
      recordsReturned = 50L,
      totalHits = 150L,
      results = list()
    )
  )

  expect_null(m2m_next_scene_req(mock_resp, req))
})

test_that("m2m_search_scenes paginates end-to-end via req_perform_iterative", {
  cfg <- m2m_config()
  seen_offsets <- integer()

  mock_m2m <- function(req) {
    offset <- req$body$data$startingNumber
    seen_offsets <<- c(seen_offsets, offset)

    if (offset == 1L) {
      mock_m2m_resp(
        data = list(
          recordsReturned = 2L,
          totalHits = 3L,
          results = list(list(entityId = "s1"), list(entityId = "s2"))
        )
      )
    } else {
      mock_m2m_resp(
        data = list(
          recordsReturned = 1L,
          totalHits = 3L,
          results = list(list(entityId = "s3"))
        )
      )
    }
  }

  resps <- httr2::with_mocked_responses(mock_m2m, {
    m2m_search_scenes(
      session = "test-token",
      aoi = list(type = "Polygon"),
      dataset_name = "landsat_ot_c2_l2",
      start_date = "2024-06-01",
      end_date = "2024-08-31",
      page_size = 2L,
      config = cfg
    ) |>
      httr2::req_perform_iterative(next_req = m2m_next_scene_req)
  })

  expect_equal(seen_offsets, c(1L, 3L))
  expect_length(resps, 2L)
  expect_equal(
    unlist(purrr::map(resps, \(r) {
      purrr::map_chr(m2m_scene_records(r), "entityId")
    })),
    c("s1", "s2", "s3")
  )
})


test_that("m2m_scene_metadata builds a valid scene-metadata request", {
  cfg <- m2m_config()
  req <- m2m_scene_metadata(
    session = "token",
    dataset_name = "landsat_ot_c2_l2",
    entity_id = "LC80450282021167LGN00",
    config = cfg
  )

  expect_s3_class(req, "httr2_request")
  expect_match(req$url, "scene-metadata$")
  expect_equal(req$body$data$datasetName, "landsat_ot_c2_l2")
  expect_equal(req$body$data$entityId, "LC80450282021167LGN00")
})


test_that("m2m_scene_records extracts a single record from a metadata response", {
  mock_resp <- mock_m2m_resp(
    data = list(
      entityId = "LC80450282021167LGN00",
      displayId = "LC08_L2SP_045028_20210616_20210622_02_T1"
    )
  )

  records <- m2m_scene_records(mock_resp)

  expect_type(records, "list")
  expect_length(records, 1L)
  expect_equal(records[[1L]]$entityId, "LC80450282021167LGN00")
})


test_that("m2m_scene_metadata response flows cleanly into m2m_download_options", {
  cfg <- m2m_config()

  mock_m2m <- function(req) {
    mock_m2m_resp(
      data = list(
        entityId = req$body$data$entityId,
        displayId = "LC08_L2SP_045028_20210616_20210622_02_T1"
      )
    )
  }

  meta_resp <- httr2::with_mocked_responses(mock_m2m, {
    m2m_scene_metadata(
      session = "test-token",
      dataset_name = "landsat_ot_c2_l2",
      entity_id = "LC80450282021167LGN00",
      config = cfg
    ) |>
      httr2::req_perform()
  })

  opts_req <- m2m_download_options(
    session = "test-token",
    scene_responses = meta_resp,
    dataset_name = "landsat_ot_c2_l2",
    include_secondary = TRUE,
    config = cfg
  )

  expect_s3_class(opts_req, "httr2_request")
  expect_match(opts_req$url, "download-options$")
  expect_equal(opts_req$body$data$datasetName, "landsat_ot_c2_l2")
  expect_equal(opts_req$body$data$entityIds, I("LC80450282021167LGN00"))
  expect_true(opts_req$body$data$includeSecondaryFileGroups)
})
