#' Build an M2M download request for secondary band assets (COGs)
#'
#' Extracts individual band file records from the `secondaryDownloads` arrays
#' of an M2M download-options response and constructs a `download-request`.
#'
#' @inheritParams m2m_request
#' @param options_resp An `httr2_response` from [m2m_download_options()]
#'   called with `include_secondary = TRUE`.
#' @param bands Optional character vector of regex patterns to match against
#'   the secondary product titles (e.g., `c("Band 3", "Band 5")` or
#'   `c("SR_B3", "SR_B5")`). If `NULL` (default), all secondary band products
#'   are requested.
#' @param label Character scalar download label.
#'
#' @return An [httr2::request()] object.
#' @export
m2m_cloud_request <- function(
  session,
  options_resp,
  bands = NULL,
  label = "cloud-bands",
  config = m2m_config()
) {
  options_data <- m2m_data(options_resp)

  # Support both single-scene list and multi-scene list envelopes
  if (!is.null(options_data[["secondaryDownloads"]])) {
    options_data <- list(options_data)
  }

  # Extract and collect secondaryDownloads across all scenes
  secondary_items <- purrr::map(options_data, function(opt) {
    sec <- opt[["secondaryDownloads"]]
    if (is.null(sec) || !is.list(sec) || length(sec) == 0L) {
      return(list())
    }
    sec
  })
  secondary_items <- unlist(secondary_items, recursive = FALSE)

  if (length(secondary_items) == 0L) {
    stop(
      "No secondaryDownloads found in the response. ",
      "Did you call m2m_download_options(..., include_secondary = TRUE)?",
      call. = FALSE
    )
  }

  # Filter by band name/pattern if provided
  if (!is.null(bands) && length(bands) > 0L) {
    pattern <- paste(bands, collapse = "|")
    secondary_items <- purrr::keep(secondary_items, function(item) {
      prod_name <- item[["productName"]] %||% ""
      grepl(pattern, prod_name, ignore.case = TRUE)
    })
  }

  if (length(secondary_items) == 0L) {
    stop(
      "No secondary band products matched the requested bands pattern: '",
      paste(bands, collapse = ", "),
      "'.",
      call. = FALSE
    )
  }

  # Build the download request payload
  downloads <- purrr::map(secondary_items, function(item) {
    list(
      entityId = nonempty_string(
        item[["entityId"]],
        "secondary entityId"
      ),
      productId = nonempty_string(item[["id"]], "secondary productId")
    )
  })

  # De-duplicate any identical product requests
  downloads <- downloads[!duplicated(downloads)]

  m2m_request(
    endpoint = "download-request",
    body = list(
      downloads = downloads,
      label = nonempty_string(label, "label")
    ),
    session = session,
    config = config
  )
}

#' Extract streaming COG URLs from an M2M download response
#'
#' Extracts individual band file URLs from an M2M download-request or
#' download-retrieve response and formats them with the `/vsicurl/` prefix,
#' grouped by parent scene ID.
#'
#' @param resp An `httr2_response` from performing a request built by
#'   [m2m_cloud_request()] or [m2m_retrieve_downloads()].
#' @param bands Optional character vector of band suffixes/patterns to keep
#'   (e.g., `c("SR_B3", "SR_B5")`). If `NULL`, returns all available band files.
#'
#' @return A named list of character vectors grouped by scene identifier, where
#'   each element contains `/vsicurl/` prefix-adjusted URLs for that scene.
#' @export
m2m_cloud_urls <- function(resp, bands = NULL) {
  data <- m2m_data(resp)
  downloads <- data[["availableDownloads"]]

  if (is.null(downloads) || length(downloads) == 0L) {
    prep_count <- length(data[["preparingDownloads"]])
    if (prep_count > 0L) {
      warning(
        prep_count,
        " download(s) are still in preparingDownloads. ",
        "Use m2m_retrieve_downloads() to poll until they are available.",
        call. = FALSE
      )
    }
    return(list())
  }

  # Extract raw URLs and clean filenames
  records <- purrr::map(downloads, function(dl) {
    url <- nonempty_string(dl[["url"]], "download URL")
    filename <- basename(sub("[?#].*$", "", url))

    # Extract the core Landsat 8/9 Level-2 Product ID:
    # e.g., LC08_L2SP_045028_20240624_20240708_02_T1
    scene_id <- sub(
      "^.*(LC0[89]_L2[A-Z]{2}_[0-9]{6}_[0-9]{8}_[0-9]{8}_02_T[12]).*$",
      "\\1",
      filename
    )
    if (identical(scene_id, filename) && !is.null(dl[["entityId"]])) {
      scene_id <- sub(
        "^.*(LC0[89]_L2[A-Z]{2}_[0-9]{6}_[0-9]{8}_[0-9]{8}_02_T[12]).*$",
        "\\1",
        dl[["entityId"]]
      )
    }

    list(
      scene_id = scene_id,
      filename = filename,
      url = paste0("/vsicurl/", url)
    )
  })

  # Optional filtering by band pattern in the filename (e.g. "SR_B3", "SR_B5")
  if (!is.null(bands) && length(bands) > 0L) {
    pattern <- paste(bands, collapse = "|")
    records <- purrr::keep(records, function(rec) {
      grepl(pattern, rec$filename, ignore.case = TRUE)
    })
  }

  if (length(records) == 0L) {
    return(list())
  }

  # Group by scene_id
  group_keys <- purrr::map_chr(records, "scene_id")
  split(records, group_keys) |>
    purrr::map(function(scene_records) {
      urls <- purrr::map_chr(scene_records, "url")
      names(urls) <- purrr::map_chr(scene_records, "filename")
      urls
    })
}
