test_that("live M2M login, dataset-search, scene-search, and logout succeed", {
  skip_if_not_live(c("USGS_ERS_USERNAME", "USGS_M2M_TOKEN"))
  cfg <- m2m_config()

  session <- m2m_login(cfg) |> httr2::req_perform() |> m2m_data()
  on.exit(
    try(m2m_logout(session, cfg) |> httr2::req_perform(), silent = TRUE),
    add = TRUE
  )
  expect_type(session, "character")

  datasets <- m2m_search_datasets(session, cfg) |>
    httr2::req_perform() |>
    m2m_data()
  expect_true(length(datasets) > 0L)

  # Small 1-page AOI query (Denver area) to verify real scene-search + pagination
  aoi <- list(
    type = "Polygon",
    coordinates = list(list(
      c(-105.1, 39.6), c(-104.9, 39.6),
      c(-104.9, 39.8), c(-105.1, 39.8),
      c(-105.1, 39.6)
    ))
  )

  resps <- m2m_search_scenes(
    session = session,
    aoi_geometry = aoi,
    dataset_name = "landsat_ot_c2_l2",
    start_date = "2024-06-01",
    end_date = "2024-08-31",
    page_size = 5L,
    config = cfg
  ) |>
    httr2::req_perform_iterative(next_req = m2m_next_scene_req, max_reqs = 2L)

  expect_true(length(resps) >= 1L)
  expect_true(length(m2m_scene_records(resps[[1L]])) > 0L)
})
