#' Convert an AOI input into an M2M spatialFilter
#'
#' Accepts a `terra::SpatVector`, an `sf`/`sfc` object, a native GeoJSON
#' geometry list, or `NULL`.
#'
#' @param aoi Spatial object, GeoJSON geometry list, or `NULL`.
#'
#' @return An M2M spatialFilter list, or `NULL`.
#' @noRd
to_spatial_filter <- function(aoi) {
  if (is.null(aoi)) {
    return(NULL)
  }

  # 1. Native GeoJSON geometry list: list(type = "Polygon", coordinates = ...)
  if (is.list(aoi) && "type" %in% names(aoi)) {
    return(list(
      filterType = "geojson",
      geoJson = aoi
    ))
  }

  # 2. sf / sfc: convert to terra SpatVector for uniform handling
  if (inherits(aoi, c("sf", "sfc"))) {
    aoi <- terra::vect(aoi)
  }

  # 3. SpatVector: reproject to WGS84 if needed and extract coordinates
  if (inherits(aoi, "SpatVector")) {
    if (!terra::is.lonlat(aoi)) {
      aoi <- terra::project(aoi, "EPSG:4326")
    }
    coords <- terra::crds(aoi)
    return(list(
      filterType = "geojson",
      geoJson = list(type = "Polygon", coordinates = list(coords))
    ))
  }

  stop(
    "'aoi' must be a SpatVector, sf object, GeoJSON list, or NULL.",
    call. = FALSE
  )
}

#' Build a paginated M2M scene-search request
#'
#' Constructs a request for one page of scene discovery results.
#' Pass [m2m_next_scene_req()] as `next_req` to [httr2::req_perform_iterative()]
#' to fetch all pages.
#'
#' @inheritParams m2m_request
#' @param aoi Optional Area of Interest. Can be a `terra::SpatVector`, an `sf`
#'   polygon, a GeoJSON geometry list, or `NULL` (for attribute-only search).
#' @param dataset_name M2M dataset identifier (e.g., `"landsat_ot_c2_l2"`).
#' @param start_date,end_date Acquisition date bounds formatted as `"YYYY-MM-DD"`.
#' @param max_cloud Optional maximum cloud cover percentage (`0` to `100`).
#' @param page_size Maximum number of scenes per page.
#' @param starting_number One-based starting record offset.
#'
#' @return An [httr2::request()] object carrying an `m2m_starting_number` attribute.
#' @export
m2m_search_scenes <- function(
  session,
  aoi = NULL,
  dataset_name,
  start_date,
  end_date,
  max_cloud = NULL,
  page_size = 100L,
  starting_number = 1L,
  config = m2m_config()
) {
  scene_filter <- list(
    acquisitionFilter = list(
      start = nonempty_string(start_date, "start_date"),
      end = nonempty_string(end_date, "end_date")
    )
  )

  spatial_filter <- to_spatial_filter(aoi)
  if (!is.null(spatial_filter)) {
    scene_filter$spatialFilter <- spatial_filter
  }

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


#' Extract scene records from an M2M response
#'
#' Extracts the list of scene records from either a paginated `scene-search`
#' response or a single-record `scene-metadata` response.
#'
#' @param resp An `httr2_response` object returned by an M2M request.
#'
#' @return A list of scene record lists.
#' @export
m2m_scene_records <- function(resp) {
  data <- m2m_data(resp)

  if ("results" %in% names(data)) {
    # Case 1: scene-search response
    if (is.null(data$results)) list() else data$results
  } else if ("entityId" %in% names(data)) {
    # Case 2: scene-metadata response
    list(data)
  } else {
    # Case 3: Unrecognized payload structure
    stop(
      "Unrecognized M2M response payload structure. ",
      "Expected fields 'results' (search) or 'entityId' (metadata). ",
      "Found fields: ",
      paste(encodeString(names(data)), collapse = ", "),
      call. = FALSE
    )
  }
}


#' Build an M2M scene-metadata request
#'
#' @inheritParams m2m_request
#' @param dataset_name M2M dataset identifier (e.g., "landsat_ot_c2_l2").
#' @param entity_id Character scalar USGS entity ID.
#'
#' @return An [httr2::request()] object.
#' @export
m2m_scene_metadata <- function(
  session,
  dataset_name,
  entity_id,
  config = m2m_config()
) {
  m2m_request(
    endpoint = "scene-metadata",
    body = list(
      datasetName = nonempty_string(dataset_name, "dataset_name"),
      entityId = nonempty_string(entity_id, "entity_id")
    ),
    session = session,
    config = config
  )
}
