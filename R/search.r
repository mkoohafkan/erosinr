
#' Retrieve the EarthExplorer M2M dataset catalog
#'
#' @param session Character scalar. M2M session token.
#' @param config Named configuration list passed to [m2m_post()].
#'
#' @return A raw `httr2_response` object.
search_datasets = function(session, config) {
  m2m_post(
    endpoint = "dataset-search",
    body = list(
      catalog = "EE"
    ),
    session = session,
    config = config
  )
}


#' Search all M2M scene-result pages intersecting an AOI
#'
#' Searches the configured M2M dataset and iterates through all result pages
#' using the M2M `startingNumber` pagination parameter.
#'
#' @param session Character scalar. M2M session token.
#' @param aoi_geometry GeoJSON geometry from [read_aoi_geometry()].
#' @param config Named configuration list containing `dataset_name`,
#'   `page_size`, `start_date`, `end_date`, and optionally `max_cloud`.
#'
#' @return A list of raw `httr2_response` objects, one per result page.
search_scenes = function(session, aoi_geometry, config) {
  scene_filter = compact(
    list(
      spatialFilter = list(
        filterType = "geojson",
        geoJson = aoi_geometry
      ),
      acquisitionFilter = list(
        start = config$start_date,
        end = config$end_date
      ),
      cloudCoverFilter = if (is.null(config$max_cloud)) {
        NULL
      } else {
        list(
          min = 0,
          max = config$max_cloud
        )
      }
    )
  )

  state = new.env(parent = emptyenv())
  state$starting_number = 1L

  m2m_request(
    endpoint = "scene-search",
    body = list(
      datasetName = config$dataset_name,
      maxResults = config$page_size,
      startingNumber = state$starting_number,
      sceneFilter = scene_filter
    ),
    session = session,
    config = config
  ) |>
    req_perform_iterative(
      next_req = function(resp, req) {
        page = resp_body_json(resp, simplifyVector = FALSE)$data

        next_start = state$starting_number + page$recordsReturned

        if (
          page$recordsReturned == 0 ||
            next_start > page$totalHits
        ) {
          NULL
        } else {
          state$starting_number = next_start

          req_body_json_modify(
            req,
            startingNumber = state$starting_number
          )
        }
      },
      max_reqs = Inf
    )
}


#' Get downloadable M2M products for a set of scenes
#'
#' Submits a `download-options` request for the scenes returned by
#' [search_scenes()].
#'
#' @param session Character scalar. M2M session token.
#' @param scenes List of scene records from `m2m_data(search_response)$results`.
#' @param config Named configuration list containing `dataset_name`.
#'
#' @return A raw `httr2_response` object.
get_download_options = function(session, scenes, config) {
  entity_ids = map_chr(
    scenes,
    function(scene) scene$entityId
  )

  m2m_post(
    endpoint = "download-options",
    body = list(
      datasetName = config$dataset_name,
      entityIds = entity_ids
    ),
    session = session,
    config = config
  )
}
