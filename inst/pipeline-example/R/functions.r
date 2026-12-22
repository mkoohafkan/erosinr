get_session <- function(path) {
  if (file.exists(session)) {
    readLines(path, warn = FALSE)
  } else {
    session
  }
}

set_session <- function(path) {
  cfg <- erosinr::m2m_config(user_agent = "erosinr-pipeline")
  session <- erosinr::m2m_login(cfg) |>
    httr2::req_perform() |>
    erosinr::m2m_data()
  writeLines(session, path)
}

#' Discover scenes for a specific temporal interval
#'
#' Scopes authentication in memory and returns a character vector of unique
#' Landsat Product IDs matching the AOI, acquisition dates, and cloud filter.
#'
#' @param aoi_vect A `terra::SpatVector` representing the study area polygon.
#' @param start_date Character string acquisition start date (YYYY-MM-DD).
#' @param end_date Character string acquisition end date (YYYY-MM-DD).
#' @param max_cloud Maximum cloud cover percentage (0-100). Default is 15.
#'
#' @return Character vector of Landsat Product IDs.
fetch_interval_scenes <- function(
  aoi_vect,
  start_date,
  end_date,
  max_cloud = 15L,
  session = NULL
) {
  cfg <- erosinr::m2m_config(user_agent = "erosinr-pipeline")

  # 1. Authenticate (session token remains strictly in memory)
  if (is.null(session)) {
    session <- erosinr::m2m_login(cfg) |>
      httr2::req_perform() |>
      erosinr::m2m_data()

    on.exit(
      try(
        erosinr::m2m_logout(session, cfg) |> httr2::req_perform(),
        silent = TRUE
      ),
      add = TRUE
    )
  } else {
    session <- get_session(session)
  }

  # 2. Query scenes for this interval
  scene_pages <- erosinr::m2m_search_scenes(
    session = session,
    aoi = aoi_vect,
    dataset_name = "landsat_ot_c2_l2",
    start_date = as.character(start_date),
    end_date = as.character(end_date),
    max_cloud = max_cloud,
    page_size = 50L,
    config = cfg
  ) |>
    httr2::req_perform_iterative(
      next_req = erosinr::m2m_next_scene_req,
      max_reqs = Inf
    )

  if (length(scene_pages) == 0L) {
    return(character())
  }

  # 4. Extract unique scene display IDs
  records <- purrr::list_flatten(purrr::map(
    scene_pages,
    erosinr::m2m_scene_records
  ))
  purrr::map_chr(records, "displayId")
}

#' Acquire fresh signed URLs and stream all bands for a single scene
#'
#' Obtains current pre-signed cloud URLs for a stable scene ID, crops each
#' band asset to the AOI via GDAL /vsicurl/ HTTP range requests, and returns
#' a multi-band SpatRaster.
#'
#' @param scene_id Character scalar Landsat Product ID.
#' @param aoi_vect A `terra::SpatVector` representing the study area polygon.
#'
#' @return A multi-band `terra::SpatRaster` cropped to the AOI.
download_scene_bands <- function(scene_id, aoi_vect) {
  cfg <- erosinr::m2m_config(user_agent = "erosinr-pipeline")

  # 1. Obtain temporary signed URLs on-demand
  session <- erosinr::m2m_login(cfg) |>
    httr2::req_perform() |>
    erosinr::m2m_data()

  on.exit(
    try(
      erosinr::m2m_logout(session, cfg) |> httr2::req_perform(),
      silent = TRUE
    ),
    add = TRUE
  )

  # 2. Retrieve secondary download options for this specific scene ID
  opts_req <- erosinr::m2m_request(
    endpoint = "download-options",
    body = list(
      datasetName = "landsat_ot_c2_l2",
      entityIds = I(scene_id),
      includeSecondaryFileGroups = TRUE
    ),
    session = session,
    config = cfg
  )
  opts_resp <- httr2::req_perform(opts_req)

  # 3. Request unbundled band assets (bands = NULL requests all available bands)
  cloud_req <- erosinr::m2m_cloud_request(
    session = session,
    options_resp = opts_resp,
    bands = NULL,
    label = paste0("stream-", scene_id),
    config = cfg
  )
  cloud_resp <- httr2::req_perform(cloud_req)
  scene_urls <- erosinr::m2m_cloud_urls(cloud_resp, bands = NULL)[[1L]]

  # 4. Stream and crop bands using GDAL HTTP range requests
  terra::setGDALconfig("GDAL_DISABLE_READDIR_ON_OPEN", "EMPTY_DIR")
  terra::setGDALconfig("VSI_CACHE", "TRUE")

  band_labels <- sub(
    "^.*_(SR_B[0-9]|ST_B[0-9]+|QA_PIXEL|QA_RADSAT).*$",
    "\\1",
    names(scene_urls)
  )

  r_list <- lapply(unname(scene_urls), terra::rast)
  aoi_proj <- terra::project(aoi_vect, terra::crs(r_list[[1L]]))
  cropped_bands <- lapply(r_list, function(r) terra::crop(r, aoi_proj))

  scene_cube <- terra::rast(cropped_bands)
  names(scene_cube) <- band_labels

  scene_cube
}

#' Compute Normalized Difference Water Index (NDWI) from a cached scene cube
#'
#' Evaluates (Green - NIR) / (Green + NIR) using locally cached raster bands.
#'
#' @param cube A multi-band `terra::SpatRaster` containing bands `SR_B3` and `SR_B5`.
#'
#' @return A single-layer `terra::SpatRaster` of NDWI values.
compute_scene_ndwi <- function(cube) {
  green <- cube[["SR_B3"]]
  nir <- cube[["SR_B5"]]
  (green - nir) / (green + nir)
}
