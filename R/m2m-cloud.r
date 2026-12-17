#' Get Cloud-Optimized GeoTIFF (COG) URLs for specific bands
#'
#' Queries the M2M API for individual band assets rather than bulk ZIP packages.
#' This allows streaming data directly into spatial packages like `terra`.
#'
#' @inheritParams m2m_request
#' @param scene_responses A single `httr2_response` from `scene-search` or a
#'   list of page responses.
#' @param dataset_name M2M dataset identifier (e.g., `"landsat_ot_c2_l2"`).
#'
#' @return An [httr2::request()] object.
#' @export
m2m_cloud_request <- function(
  session,
  scene_responses,
  dataset_name,
  config = m2m_config()
) {
  # Reuses your existing download options query, which contains individual band assets
  m2m_download_options(
    session = session,
    scene_responses = scene_responses,
    dataset_name = dataset_name,
    config = config
  )
}

#' Extract streaming COG URLs from an M2M response
#'
#' Parses the M2M response and formats the asset URLs for GDAL's `/vsicurl/`
#' virtual file system.
#'
#' @param resp An `httr2_response` from [m2m_cloud_request()].
#' @param bands Character vector of bands to keep (e.g., `c("SR_B4", "SR_B5")`).
#'   If `NULL`, returns all available bands.
#'
#' @return A named list of character vectors where each element contains
#'   `/vsicurl/` prefix-adjusted URLs for streaming.
#' @export
m2m_cloud_urls <- function(resp, bands = NULL) {
  options_data <- m2m_data(resp)
  
  # Filter for individual COG assets (usually downloadSystem == "cog" or "wms")
  cog_options <- purrr::keep(options_data, function(option) {
    isTRUE(option[["available"]]) && 
      !identical(option[["downloadSystem"]], "dds") # Exclude bulk ZIP
  })
  
  if (!is.null(bands)) {
    cog_options <- purrr::keep(cog_options, function(option) {
      option[["productName"]] %in% bands
    })
  }
  
  # Format URLs for GDAL virtual file system (/vsicurl/https://...)
  urls <- purrr::map(cog_options, function(option) {
    raw_url <- nonempty_string(option[["url"]], "product url")
    list(
      entityId = option[["entityId"]],
      band = option[["productName"]],
      url = paste0("/vsicurl/", raw_url)
    )
  })
  
  # Group by scene (entityId) for easy multi-band raster stack creation
  purrr::split(urls, purrr::map_chr(urls, "entityId")) |>
    purrr::map(function(scene_assets) {
      names(scene_assets) <- purrr::map_chr(scene_assets, "band")
      purrr::map_chr(scene_assets, "url")
    })
}
