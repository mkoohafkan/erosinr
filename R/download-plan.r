#' Construct a download plan object
#' @noRd
new_download_plan <- function(
  service,
  ready = list(),
  pending = list(),
  completed = list(),
  order_id = NULL
) {
  plan <- list(
    service = nonempty_string(service, "service"),
    ready = ready,
    pending = pending,
    completed = completed
  )
  if (!is.null(order_id)) {
    plan$order_id <- nonempty_string(order_id, "order_id")
  }
  structure(plan, class = "usgs_download_plan")
}

#' Validate a download plan object
#' @noRd
validate_download_plan <- function(plan, service = NULL) {
  if (!inherits(plan, "usgs_download_plan")) {
    stop("plan must be a 'usgs_download_plan' object.", call. = FALSE)
  }
  if (!is.null(service) && !identical(plan$service, service)) {
    stop("Expected a ", service, " download plan, got '", plan$service, "'.",
         call. = FALSE)
  }
  invisible(plan)
}

#' @export
print.usgs_download_plan <- function(x, ...) {
  header <- paste0("<usgs_download_plan [", x$service, "]>")
  if (!is.null(x$order_id)) {
    header <- paste0(header, " order_id: ", x$order_id)
  }
  cat(header, "\n", sep = "")
  cat(sprintf(
    "  ready: %d | pending: %d | completed: %d\n",
    length(x$ready), length(x$pending), length(x$completed)
  ))
  invisible(x)
}

#' Build an unauthenticated file download job
#'
#' Creates a plain file download request without reusing any authenticated API
#' request headers.
#'
#' @param url Direct download URL.
#' @param filename Plain destination filename (no directory separators).
#' @param config Configuration object from [m2m_config()] or [espa_config()].
#' @param download_id Optional service-specific download or item identifier.
#'
#' @return A list with elements `download_id`, `request`, and `path`.
#' @export
download_job <- function(url, filename, config, download_id = NULL) {
  url <- nonempty_string(url, "Download URL")
  filename <- nonempty_string(filename, "Download filename")
  download_dir <- nonempty_string(config[["download_dir"]], "config$download_dir")

  if (filename %in% c(".", "..") ||
      grepl("/", filename, fixed = TRUE) ||
      grepl("\\", filename, fixed = TRUE) ||
      grepl(":", filename, fixed = TRUE)) {
    stop("Download filenames must be plain filenames.", call. = FALSE)
  }

  list(
    download_id = download_id,
    request = httr2::request(url) |> httr2::req_user_agent(config$user_agent),
    path = file.path(download_dir, filename)
  )
}

#' Record completed file transfers in a download plan
#'
#' Pass every transfer result (including error objects from
#' [httr2::req_perform_parallel()]) in the original `plan$ready` job order.
#' Verifies HTTP 200 status and a non-empty regular file on disk, not archive
#' integrity.
#'
#' @param plan A `usgs_download_plan` object.
#' @param responses List of transfer results matching `plan$ready` in order.
#'
#' @return An updated `usgs_download_plan` object.
#' @export
check_completed_downloads <- function(plan, responses) {
  validate_download_plan(plan)
  jobs <- plan$ready

  if (length(responses) != length(jobs)) {
    stop("Supply one result per ready job, in the original job order.",
         call. = FALSE)
  }
  if (length(jobs) == 0L) return(plan)

  paths <- purrr::map_chr(jobs, "path")
  files <- file.info(paths)

  succeeded <- purrr::map_lgl(seq_along(jobs), function(i) {
    resp <- responses[[i]]
    inherits(resp, "httr2_response") &&
      httr2::resp_status(resp) == 200L &&
      isFALSE(files$isdir[[i]]) &&
      !is.na(files$size[[i]]) &&
      files$size[[i]] > 0
  })

  completed <- purrr::map(which(succeeded), function(i) {
    job <- jobs[[i]]
    job[["response"]] <- responses[[i]]
    job
  })

  plan$completed <- c(plan$completed, completed)
  plan$ready <- jobs[!succeeded]
  plan
}

#' Reconcile independently verified files already on disk
#'
#' Moves ready jobs to `completed` only when the caller has independently
#' verified the final file paths; file existence alone is not sufficient
#' verification.
#'
#' @param plan A `usgs_download_plan` object.
#' @param verified_paths Character vector of existing, verified file paths.
#'
#' @return An updated `usgs_download_plan` object.
#' @export
reconcile_existing_downloads <- function(plan, verified_paths) {
  validate_download_plan(plan)

  verified_paths <- normalizePath(verified_paths, mustWork = TRUE, winslash = "/")
  ready_paths <- purrr::map_chr(plan$ready, function(job) {
    normalizePath(job[["path"]], mustWork = FALSE, winslash = "/")
  })

  move <- ready_paths %in% verified_paths
  if (!any(move)) return(plan)

  completed <- purrr::map(which(move), function(i) {
    job <- plan$ready[[i]]
    job[["response"]] <- NULL
    job[["reconciled"]] <- TRUE
    job
  })

  plan$completed <- c(plan$completed, completed)
  plan$ready <- plan$ready[!move]
  plan
}
