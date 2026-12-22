test_that("live M2M login, dataset-search, scene-search, and logout succeed", {
  skip_if_not_live(c("USGS_M2M_USERNAME", "USGS_M2M_TOKEN"))
  cfg <- m2m_config()

  session <- m2m_login(cfg) |> httr2::req_perform() |> m2m_data()
  on.exit(
    try(
      m2m_logout(session, cfg) |> httr2::req_perform(),
      silent = TRUE
    ),
    add = TRUE
  )
  expect_type(session, "character")

  datasets <- m2m_search_datasets(session, cfg) |>
    httr2::req_perform() |>
    m2m_data()
  expect_true(length(datasets) > 0L)

  # Small 1-page AOI query (Denver area) to verify real scene-search + pagination
  aoi <- terra::as.polygons(
    terra::ext(-105.1, -104.9, 39.6, 39.8),
    crs = "EPSG:4326"
  )

  resps <- m2m_search_scenes(
    session = session,
    aoi = aoi,
    dataset_name = "landsat_ot_c2_l2",
    start_date = "2024-06-01",
    end_date = "2024-08-31",
    page_size = 5L,
    config = cfg
  ) |>
    httr2::req_perform_iterative(
      next_req = m2m_next_scene_req,
      max_reqs = 2L
    )

  expect_true(length(resps) >= 1L)
  expect_true(length(m2m_scene_records(resps[[1L]])) > 0L)
})


test_that("live M2M scene-metadata query and record parsing succeed", {
  skip_if_not_live(c("USGS_M2M_USERNAME", "USGS_M2M_TOKEN"))
  cfg <- m2m_config()

  # 1. Login
  session <- m2m_login(cfg) |> httr2::req_perform() |> m2m_data()
  on.exit(
    try(
      m2m_logout(session, cfg) |> httr2::req_perform(),
      silent = TRUE
    ),
    add = TRUE
  )

  # 2. Query metadata for a single permanent Landsat Collection 2 scene
  # (Path 45, Row 28 - Columbia River Gorge / Hood River area)
  known_entity_id <- "LC80450282021167LGN00"

  meta_resp <- m2m_scene_metadata(
    session = session,
    dataset_name = "landsat_ot_c2_l2",
    entity_id = known_entity_id,
    config = cfg
  ) |>
    httr2::req_perform()

  expect_equal(httr2::resp_status(meta_resp), 200L)

  # 3. Verify m2m_scene_records unpacks the single live metadata record
  records <- m2m_scene_records(meta_resp)

  expect_type(records, "list")
  expect_length(records, 1L)
  expect_equal(records[[1L]]$entityId, known_entity_id)

  # 4. Verify the live response integrates with downstream request builders
  opts_req <- m2m_download_options(
    session = session,
    scene_responses = meta_resp,
    dataset_name = "landsat_ot_c2_l2",
    include_secondary = TRUE,
    config = cfg
  )

  expect_s3_class(opts_req, "httr2_request")
  expect_equal(opts_req$body$data$entityIds, I(known_entity_id))
})


test_that("live M2M cloud-native COG request and URL parsing succeed", {
  skip_if_not_live(c("USGS_M2M_USERNAME", "USGS_M2M_TOKEN"))
  cfg <- m2m_config()

  # 1. Login
  session <- m2m_login(cfg) |> httr2::req_perform() |> m2m_data()
  on.exit(
    try(
      m2m_logout(session, cfg) |> httr2::req_perform(),
      silent = TRUE
    ),
    add = TRUE
  )

  # 2. Query exactly ONE scene
  aoi_vect <- terra::as.polygons(
    terra::ext(-121.515, -121.498, 45.711, 45.724),
    crs = "EPSG:4326"
  )
  aoi_geom <- list(
    type = "Polygon",
    coordinates = list(terra::crds(aoi_vect))
  )

  scene_pages <- m2m_search_scenes(
    session,
    aoi_geom,
    dataset_name = "landsat_ot_c2_l2",
    start_date = "2024-06-01",
    end_date = "2024-08-31",
    max_cloud = 15,
    page_size = 1L, # <-- Keep to 1 scene for fast smoke testing
    config = cfg
  ) |>
    httr2::req_perform_iterative(
      next_req = m2m_next_scene_req,
      max_reqs = 1L
    )

  expect_true(length(scene_pages) >= 1L)

  # 3. Retrieve options for just that one scene
  opts_resp <- m2m_download_options(
    session = session,
    scene_responses = scene_pages,
    dataset_name = "landsat_ot_c2_l2",
    include_secondary = TRUE,
    config = cfg
  ) |>
    httr2::req_perform()

  # 4. Request ONLY Band 3 and Band 5 (avoids signing 12+ files on the USGS server)
  cloud_req <- m2m_cloud_request(
    session = session,
    options_resp = opts_resp,
    bands = NULL,
    label = "live-cloud-smoke",
    config = cfg
  )
  cloud_resp <- httr2::req_perform(cloud_req)

  # 5. Verify /vsicurl/ URLs
  cog_urls <- m2m_cloud_urls(cloud_resp, bands = c("SR_B3", "SR_B5"))

  expect_type(cog_urls, "list")
  expect_length(cog_urls, 1L) # Exactly 1 scene

  scene_assets <- cog_urls[[1L]]
  expect_type(scene_assets, "character")
  expect_length(scene_assets, 2L) # Exactly B3 and B5
  expect_true(all(startsWith(scene_assets, "/vsicurl/https://")))
})
