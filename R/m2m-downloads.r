#' Build an M2M download-options request
#'
#' @inheritParams m2m_request
#' @param scene_responses A single `httr2_response` from `scene-search` or a
#'   list of page responses from [httr2::req_perform_iterative()].
#' @param dataset_name M2M dataset identifier.
#' @param include_secondary Logical scalar. If `TRUE`, includes individual band
#'   files in the `secondaryDownloads` array. Default is `FALSE`.
#'
#' @return An [httr2::request()] object.
#' @export
m2m_download_options <- function(
  session,
  scene_responses,
  dataset_name,
  include_secondary = FALSE,
  config = m2m_config()
) {
  if (inherits(scene_responses, "httr2_response")) {
    scene_responses <- list(scene_responses)
  }

  entity_ids <- unique(unlist(
    purrr::map(scene_responses, function(resp) {
      purrr::map_chr(m2m_scene_records(resp), "entityId")
    }),
    use.names = FALSE
  ))

  if (length(entity_ids) == 0L) {
    stop("No scenes found in the supplied responses.", call. = FALSE)
  }

  body <- list(
    datasetName = nonempty_string(dataset_name, "dataset_name"),
    entityIds = I(entity_ids)
  )

  if (isTRUE(include_secondary)) {
    body$includeSecondaryFileGroups <- TRUE
  }

  m2m_request(
    endpoint = "download-options",
    body = body,
    session = session,
    config = config
  )
}


#' Select available products from an M2M download-options response
#'
#' Filters for available options matching `product_name` and/or `product_id` and
#' requires at most one nonidentical matching option per `entityId`.
#'
#' @param resp An `httr2_response` from `download-options`.
#' @param product_name Optional product name filter.
#' @param product_id Optional product ID filter.
#'
#' @return A list of selected product option records.
#' @export
m2m_select_products <- function(
  resp,
  product_name = NULL,
  product_id = NULL
) {
  if (is.null(product_name) && is.null(product_id)) {
    stop("Supply product_name or product_id.", call. = FALSE)
  }

  if (!is.null(product_name)) {
    product_name <- nonempty_string(product_name, "product_name")
  }
  if (!is.null(product_id)) {
    product_id <- nonempty_string(product_id, "product_id")
  }

  products <- purrr::keep(m2m_data(resp), function(option) {
    isTRUE(option[["available"]]) &&
      (is.null(product_name) ||
        identical(option[["productName"]], product_name)) &&
      (is.null(product_id) || identical(option[["id"]], product_id))
  })

  products <- products[!duplicated(products)]

  entity_ids <- purrr::map_chr(products, function(product) {
    nonempty_string(product[["entityId"]], "Selected product entityId")
  })
  purrr::walk(products, function(product) {
    nonempty_string(product[["id"]], "Selected product id")
  })

  ambiguous <- unique(entity_ids[duplicated(entity_ids)])
  if (length(ambiguous) > 0L) {
    stop(
      "Multiple nonidentical product options matched entityId(s): ",
      paste(ambiguous, collapse = ", "),
      ". Use product_id to disambiguate different products; ",
      "inspect the response if records for the same product disagree.",
      call. = FALSE
    )
  }

  products
}

#' Build an M2M download-request call
#'
#' @inheritParams m2m_request
#' @param products Selected product records from [m2m_select_products()].
#' @param label Download label used to group and later retrieve pending items.
#'
#' @return An [httr2::request()] object.
#' @export
m2m_request_downloads <- function(
  session,
  products,
  label,
  config = m2m_config()
) {
  if (length(products) == 0L) {
    stop("No products selected.", call. = FALSE)
  }

  downloads <- purrr::map(unname(products), function(product) {
    list(entityId = product$entityId, productId = product$id)
  })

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

#' Build an M2M download-retrieve request for pending downloads
#'
#' @inheritParams m2m_request_downloads
#' @inheritParams m2m_plan_update
#'
#' @return An [httr2::request()] object.
#' @export
m2m_retrieve_downloads <- function(
  session,
  plan,
  config = m2m_config()
) {
  # Strict type validation
  if (!inherits(plan, "m2m_download_plan")) {
    stop(
      "'plan' must be a valid m2m_download_plan object.",
      call. = FALSE
    )
  }
  label <- plan$label
  m2m_request(
    endpoint = "download-retrieve",
    body = list(label = nonempty_string(label, "label")),
    session = session,
    config = config
  )
}

#' Initialize a download plan from an M2M download-request response
#'
#' Parses the response without performing any file or network I/O.
#'
#' @param resp An `httr2_response` from `download-request`.
#' @param products Selected product records from [m2m_select_products()].
#' @param config Configuration object from [m2m_config()].
#'
#' @return A `m2m_download_plan` object with `service = "m2m"`.
#' @export
m2m_download_plan <- function(
  resp,
  products,
  config = m2m_config()
) {
  data <- m2m_data(resp)

  # Extract label from original request body if present
  req_body_data <- resp[["request"]][["body"]][["data"]]
  if (!is.list(req_body_data) || !("label" %in% names(req_body_data))) {
    stop(
      "Failed to extract transaction label from the download response. ",
      "Ensure the response was generated by m2m_request_downloads().",
      call. = FALSE
    )
  }
  server_label <- nonempty_string(req_body_data[["label"]], "label")

  pending <- data[["preparingDownloads"]]
  if (is.null(pending)) {
    pending <- list()
  }

  new_download_plan(
    ready = plan_ready_downloads(
      data[["availableDownloads"]],
      products,
      config
    ),
    pending = pending,
    completed = list(),
    label = server_label
  )
}

#' Apply an M2M download-retrieve response to a download plan
#'
#' Moves newly available downloads from `pending` to `ready`.
#'
#' @param plan A `m2m_download_plan` object created by [m2m_download_plan()].
#' @param resp An `httr2_response` from `download-retrieve`.
#' @param products Selected product records from [m2m_select_products()].
#' @param config Configuration object from [m2m_config()].
#'
#' @return An updated `m2m_download_plan` object.
#' @export
m2m_plan_update <- function(
  plan,
  resp,
  products,
  config = m2m_config()
) {
  validate_download_plan(plan)

  available <- m2m_data(resp)[["available"]]
  if (length(plan$pending) == 0L || length(available) == 0L) {
    return(plan)
  }

  extract_download_ids <- function(records) {
    purrr::map_chr(records, function(record) {
      id <- record[["downloadId"]]
      if (is.numeric(id) && length(id) == 1L && is.finite(id)) {
        id <- as.character(id)
      }
      nonempty_string(id, "downloadId")
    })
  }

  pending_ids <- extract_download_ids(plan$pending)
  available_ids <- extract_download_ids(available)

  if (
    anyDuplicated(pending_ids) ||
      anyDuplicated(available_ids[available_ids %in% pending_ids])
  ) {
    stop(
      "Duplicate downloadId in pending or matching ready records.",
      call. = FALSE
    )
  }

  indices <- match(pending_ids, available_ids)
  is_ready <- !is.na(indices)
  if (!any(is_ready)) {
    return(plan)
  }

  ready_records <- purrr::map(which(is_ready), function(i) {
    record <- available[[indices[[i]]]]
    original <- plan$pending[[i]]

    for (field in c("entityId", "productId")) {
      old <- original[[field]]
      new <- record[[field]]
      if (!is.null(old) && !is.null(new) && !identical(old, new)) {
        stop(
          "Conflicting ",
          field,
          " for downloadId ",
          pending_ids[[i]],
          call. = FALSE
        )
      }
      if (!(field %in% names(record)) && !is.null(old)) {
        record[[field]] <- old
      }
    }

    record
  })

  added <- plan_ready_downloads(ready_records, products, config)
  assert_unique_paths(
    c(plan$ready, added, plan$completed),
    "Download paths collide with ready or completed jobs."
  )

  plan$ready <- c(plan$ready, added)
  plan$pending <- plan$pending[!is_ready]
  plan
}

#' Derive a filename extension from a download URL or product downloadSystem
#'
#' Attempts to extract a known archive/raster extension from the signed URL path
#' first, then falls back to mapping `product$downloadSystem`.
#'
#' @param product Selected product option record.
#' @param url Optional download URL string.
#' @return Character scalar file extension including leading dot (e.g. `".zip"`).
#' @noRd
get_download_extension <- function(product, url = NULL) {
  # 1. Try extracting an explicit file extension from the URL path (before ? or #)
  if (
    !is.null(url) &&
      is.character(url) &&
      length(url) == 1L &&
      nzchar(url)
  ) {
    clean_path <- sub("[?#].*$", "", url)
    url_base <- basename(clean_path)
    ext_match <- regmatches(
      url_base,
      regexpr(
        "\\.(tar\\.gz|tgz|tar\\.bz2|tar|zip|tif|tiff|nc|hdf|h5|jp2)$",
        url_base,
        ignore.case = TRUE
      )
    )
    if (length(ext_match) == 1L && nzchar(ext_match)) {
      return(tolower(ext_match))
    }
  }

  # 2. Fall back to product$downloadSystem mapping across USGS collections
  system <- tolower(trimws(product$downloadSystem %||% ""))

  if (system %in% c("ls_zip", "dds", "dds_ms", "zip")) {
    return(".zip")
  }
  if (system %in% c("tgz", "tar.gz", "ls_tar", "dds_tar")) {
    return(".tar.gz")
  }
  if (system %in% c("tar", "folder")) {
    return(".tar")
  }
  if (system %in% c("tif", "tiff", "geotiff", "cog")) {
    return(".tif")
  }

  stop(
    "No filename extension defined for download system: '",
    product$downloadSystem %||% "NULL",
    "'.",
    call. = FALSE
  )
}

#' Derive and validate unique filenames for ready M2M downloads
#' @noRd
build_download_filenames <- function(downloads, products) {
  if (length(downloads) == 0L) {
    return(character())
  }

  product_entity_ids <- purrr::map_chr(products, function(product) {
    nonempty_string(product[["entityId"]], "Selected product entityId")
  })
  if (anyDuplicated(product_entity_ids)) {
    stop("Selected products must have unique entityIds.", call. = FALSE)
  }

  product_ids <- purrr::map_chr(products, function(product) {
    nonempty_string(product[["id"]], "Selected product id")
  })
  download_entity_ids <- purrr::map_chr(downloads, function(download) {
    nonempty_string(download[["entityId"]], "Download entityId")
  })
  if (anyDuplicated(download_entity_ids)) {
    stop(
      "Ready download records must have unique entityIds.",
      call. = FALSE
    )
  }

  indices <- match(download_entity_ids, product_entity_ids)
  if (anyNA(indices)) {
    stop(
      "No selected product for download entityId(s): ",
      paste(download_entity_ids[is.na(indices)], collapse = ", "),
      call. = FALSE
    )
  }

  filenames <- purrr::map_chr(seq_along(downloads), function(i) {
    download <- downloads[[i]]
    product <- products[[indices[[i]]]]

    if ("productId" %in% names(download)) {
      returned_id <- nonempty_string(
        download[["productId"]],
        "Download productId"
      )
      if (!identical(returned_id, product_ids[[indices[[i]]]])) {
        stop(
          "Download productId does not match selected product for entityId: ",
          download_entity_ids[[i]],
          call. = FALSE
        )
      }
    }

    if (!is.null(product[["downloadName"]])) {
      return(nonempty_string(product[["downloadName"]], "downloadName"))
    }

    display_id <- nonempty_string(product[["displayId"]], "displayId")
    ext <- get_download_extension(product, url = download[["url"]])

    # Avoid doubling the extension if displayId already ends with it
    if (endsWith(tolower(display_id), tolower(ext))) {
      display_id
    } else {
      paste0(display_id, ext)
    }
  })

  if (anyDuplicated(tolower(filenames))) {
    stop(
      "Download filenames collide when compared case-insensitively.",
      call. = FALSE
    )
  }

  filenames
}

#' Convert ready M2M download records into m2m_download_job() entries
#' @noRd
plan_ready_downloads <- function(downloads, products, config) {
  if (length(downloads) == 0L) {
    return(list())
  }
  if (!is.null(downloads[["url"]])) {
    downloads <- list(downloads)
  }

  filenames <- build_download_filenames(downloads, products)

  purrr::map2(downloads, filenames, function(download, filename) {
    m2m_download_job(
      url = download[["url"]],
      filename = filename,
      config = config,
      download_id = download[["downloadId"]],
      entity_id = download[["entityId"]],
      product_id = download[["productId"]]
    )
  })
}
