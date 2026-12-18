test_that("m2m_next_scene_req calculates the next page offset correctly", {
  cfg <- m2m_config()
  req <- m2m_search_scenes(
    session = "token",
    aoi_geometry = list(type = "Polygon"),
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
    aoi_geometry = list(type = "Polygon"),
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
      aoi_geometry = list(type = "Polygon"),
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
