#' Select one downloadable product per scene
#'
#' Retains available products whose product name exactly matches the specified
#' product name, then retains only the first matching product for each scene.
#'
#' @param options List of product-option records.
#' @param config Named configuration list containing `product_name`.
#'
#' @return A list of selected M2M product records.
select_products = function(options, config) {
  products = keep(
    options,
    function(option) {
      isTRUE(option$available) &&
        identical(option$productName, config$product_name)
    }
  )

  entity_ids = map_chr(
    products,
    function(product) product$entityId
  )

  products[!duplicated(entity_ids)]
}

#' Request M2M download URLs for selected products
#'
#' Submits a `download-request` request for one selected product per scene.
#'
#' @param session Character scalar. M2M session token.
#' @param products List of product records returned by [select_products()].
#' @param config Named configuration list containing `download_label`.
#'
#' @return A raw `httr2_response` object. The body contains
#'   `availableDownloads` and `preparingDownloads`.
request_downloads = function(session, products, config) {
  downloads = map(
    products,
    function(product) {
      list(
        entityId = product$entityId,
        productId = product$id
      )
    }
  )

  m2m_post(
    endpoint = "download-request",
    body = list(
      downloads = downloads,
      label = config$download_label
    ),
    session = session,
    config = config
  )
}


get_download_extension = function(product) {
  switch(product$downloadSystem,
    ls_zip = ".zip",
    dds = ".zip",
    stop(
      "No filename extension is defined for download system: ",
      product$downloadSystem,
      call. = FALSE
    )
  )
}

#' Build filenames for M2M download records
#'
#' Uses `downloadName` when M2M provides it. Otherwise, constructs a filename
#' from the selected product display ID and its download-system extension.
#'
#' @param downloads List of M2M download records.
#' @param products List of selected M2M product records.
#'
#' @return Character vector of filenames, one per download record.
build_download_filenames = function(downloads, products) {
  product_entity_ids = map_chr(products, "entityId")

  product_filenames = map_chr(products, function(product) {
    if (!is.null(product$downloadName)) {
      product$downloadName
    } else {
      paste0(product$displayId, get_download_extension(product))
    }
  })

  filenames_by_entity = set_names(product_filenames,
    product_entity_ids)

  download_entity_ids = map_chr(downloads, "entityId")

  filenames = unname(filenames_by_entity[download_entity_ids])

  if (anyNA(filenames)) {
    stop(
      "Could not match one or more download records to selected products.",
      call. = FALSE
    )
  }

  filenames
}



#' Download M2M files in parallel
#'
#' Performs a parallel file download for each M2M download record.
#'
#' @param downloads List of M2M download records containing `url` elements.
#' @param filenames Character vector of local filenames, one per download.
#' @param config Named configuration list containing `download_dir`,
#'   `user_agent`, and `max_active_downloads`.
#'
#' @return A list of raw `httr2_response` objects.
download_files = function(downloads, products, config) {
  if (length(downloads) == 0) {
    stop("No downloads supplied.", call. = FALSE)
  }

  if (!is.null(downloads$url)) {
    downloads = list(downloads)
  }

  filenames = build_download_filenames(
    downloads = downloads,
    products = products,
    config = config
  )

  if (length(downloads) != length(filenames)) {
    stop(
      "downloads and filenames must have the same length.",
      call. = FALSE
    )
  }

  if (anyDuplicated(filenames)) {
    stop(
      "filenames must be unique.",
      call. = FALSE
    )
  }

  dir.create(
    config$download_dir,
    recursive = TRUE,
    showWarnings = FALSE
  )

  paths = file.path(
    config$download_dir,
    filenames
  )

  requests = map(
    downloads,
    function(download) {
      request(download$url) |>
        req_user_agent(config$user_agent) |>
        req_retry(
          max_tries = config$max_download_tries,
          max_seconds = config$max_download_wait_seconds,
          retry_on_failure = TRUE
        )
    }
  )

  req_perform_parallel(
    requests,
    paths = paths,
    max_active = min(
      config$max_active_downloads,
      length(requests)
    ),
    on_error = "stop"
  )
}
