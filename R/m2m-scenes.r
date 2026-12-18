#' Read a GeoJSON AOI polygon geometry
#'
#' Reads a GeoJSON file containing a `Polygon`, `MultiPolygon`, `Feature`, or
#' single-feature `FeatureCollection` and returns the geometry list.
#'
#' @param geojson_file Path to a GeoJSON file.
#'
#' @return A GeoJSON geometry list suitable for [m2m_search_scenes()].
#' @export
read_aoi_geometry <- function(geojson_file) {
  aoi <- jsonlite::read_json(geojson_file, simplifyVector = FALSE)

  if (identical(aoi$type, "FeatureCollection")) {
    if (length(aoi$features) != 1L) {
      stop(
        "GeoJSON FeatureCollections must contain one feature.",
        call. = FALSE
      )
    }
    aoi <- aoi$features[[1L]]
  }

  if (identical(aoi$type, "Feature")) {
    aoi <- aoi$geometry
  }

  if (
    !identical(aoi$type, "Polygon") &&
      !identical(aoi$type, "MultiPolygon")
  ) {
    stop(
      "AOI must be a GeoJSON Polygon or MultiPolygon.",
      call. = FALSE
    )
  }

  aoi
}

#' Build a paginated M2M scene-search request
#'
#' Builds a request for one page of scene results. Pass [m2m_next_scene_req()]
#' as `next_req` to [httr2::req_perform_iterative()] to fetch all pages.
#'
#' @inheritParams m2m_request
#' @param aoi_geometry GeoJSON geometry list from [read_aoi_geometry()].
#' @param dataset_name M2M dataset identifier (e.g., `"landsat_ot_c2_l2"`).
#' @param start_date,end_date Acquisition date bounds (e.g., `"2024-06-01"`).
#' @param max_cloud Optional maximum cloud cover percentage (`0` to `100`).
#' @param page_size Maximum number of scenes per page.
#' @param starting_number One-based starting record offset.
#'
#' @return An [httr2::request()] object carrying a `m2m_starting_number` attribute.
#' @export
m2m_search_scenes <- function(
  session,
  aoi_geometry,
  dataset_name,
  start_date,
  end_date,
  max_cloud = NULL,
  page_size = 100L,
  starting_number = 1L,
  config = m2m_config()
) {
  scene_filter <- list(
    spatialFilter = list(
      filterType = "geojson",
      geoJson = aoi_geometry
    ),
    acquisitionFilter = list(
      start = nonempty_string(start_date, "start_date"),
      end = nonempty_string(end_date, "end_date")
    )
  )

  if (!is.null(max_cloud)) {
    scene_filter$cloudCoverFilter <- list(min = 0, max = max_cloud)
  }

  req <- m2m_request(
    endpoint = "scene-search",
    body = list(
      datasetName = nonempty_string(dataset_name, "dataset_name"),
      maxResults = page_size,
      startingNumber = starting_number,
      sceneFilter = scene_filter
    ),
    session = session,
    config = config
  )

  attr(req, "m2m_starting_number") <- starting_number
  req
}

#' Build the next page request for M2M scene search
#'
#' Intended to be passed directly as `next_req` to
#' [httr2::req_perform_iterative()].
#'
#' @param resp Previous `httr2_response` from `scene-search`.
#' @param req Previous `httr2_request` created by [m2m_search_scenes()].
#'
#' @return An updated [httr2::request()] for the next page, or `NULL` when
#'   pagination is complete.
#' @export
m2m_next_scene_req <- function(resp, req) {
  starting_number <- attr(req, "m2m_starting_number", exact = TRUE)

  if (is.null(starting_number)) {
    stop(
      "Build the initial request with m2m_search_scenes().",
      call. = FALSE
    )
  }

  next_start <- next_scene_start(resp, starting_number)
  if (is.null(next_start)) {
    return(NULL)
  }

  req <- httr2::req_body_json_modify(req, startingNumber = next_start)
  attr(req, "m2m_starting_number") <- next_start
  req
}

#' Extract scene records from an M2M scene-search response
#'
#' @param resp An `httr2_response` from `scene-search`.
#'
#' @return A list of scene record lists.
#' @export
m2m_scene_records <- function(resp) {
  m2m_data(resp)[["results"]]
}

#' Compute the next one-based offset, or NULL on the last page
#' @noRd
next_scene_start <- function(resp, starting_number) {
  page <- m2m_data(resp)
  returned <- page[["recordsReturned"]]
  total <- page[["totalHits"]]

  if (!is_nonneg_int(returned) || !is_nonneg_int(total)) {
    stop(
      "Scene response has invalid or missing pagination counts.",
      call. = FALSE
    )
  }

  next_start <- as.double(starting_number) + returned
  if (returned == 0 || next_start > total) NULL else next_start
}
