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

#' Derive a parent scene identifier from a secondary download record
#'
#' Supports Landsat Collection 2 product IDs across all missions (Landsat 1-9)
#' as well as general USGS datasets by stripping secondary band/file suffixes.
#'
#' @param filename Clean basename extracted from the download URL.
#' @param entity_id Optional `entityId` from the download record.
#' @return Character scalar parent scene identifier.
#' @noRd
derive_parent_scene_id <- function(filename, entity_id = NULL) {
  # 1. Standard Landsat Collection 1 / 2 Product ID pattern (Landsat 1-9: LC, LE, LT, LM)
  landsat_regex <- "^.*(L[CETM]0[1-9]_L[12][A-Z]{2}_[0-9]{6}_[0-9]{8}_[0-9]{8}_0[12]_T[12]|L[CETM]0[1-9]_L[12][A-Z]{2}_[0-9]{6}_[0-9]{8}_[0-9]{8}_0[12]_RT).*$"

  if (grepl(landsat_regex, filename)) {
    return(sub(landsat_regex, "\\1", filename))
  }
  if (
    !is.null(entity_id) &&
      nzchar(entity_id) &&
      grepl(landsat_regex, entity_id)
  ) {
    return(sub(landsat_regex, "\\1", entity_id))
  }

  # 2. Generic secondary asset stripping on entityId (if present)
  if (!is.null(entity_id) && nzchar(entity_id)) {
    cleaned_entity <- entity_id
    # Strip known M2M secondary prefixes (e.g., L2SR_, L2ST_, L1TP_)
    cleaned_entity <- sub("^(L[12][A-Z]{2}_)", "", cleaned_entity)
    # Strip trailing band/asset suffixes and format tokens (e.g., _SR_B3_TIF, _B10_TIF, _MTL_TXT)
    cleaned_entity <- sub(
      "_(SR_B[0-9A-Z]+|ST_B[0-9A-Z]+|QA_[A-Z0-9]+|B[0-9A-Z]+|MTL|ANG|MD5|THUMB)_[A-Z0-9]+$",
      "",
      cleaned_entity,
      ignore.case = TRUE
    )
    if (nzchar(cleaned_entity)) {
      return(cleaned_entity)
    }
  }

  # 3. Fallback: strip extension and common band suffixes from filename
  base_no_ext <- sub("\\.[A-Za-z0-9]+(\\.gz)?$", "", filename)
  sub(
    "_(SR_B[0-9A-Z]+|ST_B[0-9A-Z]+|QA_[A-Z0-9]+|B[0-9A-Z]+|MTL|ANG)$",
    "",
    base_no_ext,
    ignore.case = TRUE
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
    scene_id <- derive_parent_scene_id(filename, dl[["entityId"]])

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
