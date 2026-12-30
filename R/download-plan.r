#' Construct an M2M download plan object
#'
#' Internal constructor for creating an `m2m_download_plan` object to manage
#' the lifecycle of file transfers.
#'
#' @param ready List of ready [m2m_download_job()] objects.
#' @param pending List of pending download record lists.
#' @param completed List of completed job record lists.
#' @param label Optional character scalar tracking label or identifier.
#'
#' @return An object of class `m2m_download_plan`.
#' @noRd
new_download_plan <- function(
  ready = list(),
  pending = list(),
  completed = list(),
  label = NULL
) {
  plan <- list(
    ready = ready,
    pending = pending,
    completed = completed
  )
  if (!is.null(label)) {
    plan$label <- nonempty_string(label, "label")
  }
  plan <- structure(plan, class = "m2m_download_plan")
  validate_download_plan(plan)
}

#' Validate an M2M download plan object
#'
#' Performs minimal structural validation on an `m2m_download_plan` object:
#' confirms class inheritance, list structure, and presence of queue lists.
#'
#' @param plan An object to validate.
#'
#' @return The validated `plan` object, invisibly.
#' @noRd
validate_download_plan <- function(plan) {
  if (!inherits(plan, "m2m_download_plan") || !is.list(plan)) {
    stop(
      "plan must be an 'm2m_download_plan' list object.",
      call. = FALSE
    )
  }

  required_queues <- c("ready", "pending", "completed")
  if (!all(required_queues %in% names(plan))) {
    missing_queues <- setdiff(required_queues, names(plan))
    stop(
      "Download plan is missing required fields: ",
      paste(missing_queues, collapse = ", "),
      call. = FALSE
    )
  }

  for (field in required_queues) {
    if (!is.list(plan[[field]])) {
      stop(
        "Download plan queue '",
        field,
        "' must be a list.",
        call. = FALSE
      )
    }
  }

  invisible(plan)
}

#' Format an M2M download plan
#'
#' Converts an `m2m_download_plan` object into a character vector suitable
#' for printing and logging.
#'
#' @param x An object of class `m2m_download_plan`.
#' @param ... Unused.
#'
#' @return A character vector.
#' @export
format.m2m_download_plan <- function(x, ...) {
  id_tag <- x$label %||% x$order_id

  header <- if (!is.null(id_tag) && nzchar(trimws(id_tag))) {
    sprintf("<m2m_download_plan [%s]>", id_tag)
  } else {
    "<m2m_download_plan>"
  }

  status_line <- sprintf(
    "  ready: %d | pending: %d | completed: %d",
    length(x$ready),
    length(x$pending),
    length(x$completed)
  )

  c(header, status_line)
}

#' Print an M2M download plan
#'
#' @param x An object of class `m2m_download_plan`.
#' @param ... Arguments passed to [format.m2m_download_plan()].
#'
#' @return The input object `x`, invisibly.
#' @export
print.m2m_download_plan <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  cat("\n")
  invisible(x)
}

#' Build an unauthenticated file download job
#'
#' Creates a plain file download request without reusing any authenticated API
#' request headers.
#'
#' @param url Direct download URL.
#' @param filename Plain destination filename (no directory separators).
#' @param config Configuration object from [m2m_config()].
#' @param download_id Optional download identifier.
#' @param entity_id Optional USGS scene entity identifier.
#' @param product_id Optional USGS product identifier.
#'
#' @return A list with elements `download_id`, `entity_id`, `product_id`,
#'   `request`, and `path`.
#' @export
m2m_download_job <- function(
  url,
  filename,
  config,
  download_id = NULL,
  entity_id = NULL,
  product_id = NULL
) {
  url <- nonempty_string(url, "Download URL")
  filename <- nonempty_string(filename, "Download filename")
  download_dir <- nonempty_string(
    config[["download_dir"]],
    "config$download_dir"
  )

  if (
    filename %in%
      c(".", "..") ||
      grepl("/", filename, fixed = TRUE) ||
      grepl("\\", filename, fixed = TRUE) ||
      grepl(":", filename, fixed = TRUE)
  ) {
    stop("Download filenames must be plain filenames.", call. = FALSE)
  }

  job <- list(
    download_id = download_id,
    request = httr2::request(url) |>
      httr2::req_user_agent(config$user_agent),
    path = file.path(download_dir, filename)
  )

  if (!is.null(entity_id)) {
    job$entity_id <- entity_id
  }
  if (!is.null(product_id)) {
    job$product_id <- product_id
  }

  job
}

#' Check which job target paths exist as non-empty regular files on disk
#'
#' @param jobs List of [m2m_download_job()] objects.
#' @return Logical vector of the same length as `jobs`.
#' @noRd
verify_job_files <- function(jobs) {
  if (length(jobs) == 0L) {
    return(logical())
  }
  paths <- purrr::map_chr(jobs, "path")
  info <- file.info(paths)

  !is.na(info$size) & isFALSE_vec(info$isdir) & info$size > 0
}

#' Vectorized helper for checking FALSE without NA pitfalls
#' @noRd
isFALSE_vec <- function(x) {
  !is.na(x) & !x
}

#' Record completed file transfers in a download plan
#'
#' Checks transfer responses in the original `plan$ready` job order.
#' Verifies HTTP 200 status and that a non-empty regular file exists at each
#' job's planned destination `path`.
#'
#' @param plan An `m2m_download_plan` object.
#' @param responses List of transfer results matching `plan$ready` in order.
#'
#' @return An updated `m2m_download_plan` object.
#' @export
m2m_plan_complete <- function(plan, responses) {
  validate_download_plan(plan)
  jobs <- plan$ready

  if (length(responses) != length(jobs)) {
    stop(
      "Supply one result per ready job, in the original job order.",
      call. = FALSE
    )
  }
  if (length(jobs) == 0L) {
    return(plan)
  }

  file_ok <- verify_job_files(jobs)

  succeeded <- purrr::map_lgl(seq_along(jobs), function(i) {
    resp <- responses[[i]]
    inherits(resp, "httr2_response") &&
      httr2::resp_status(resp) == 200L &&
      file_ok[[i]]
  })

  completed <- purrr::map(which(succeeded), function(i) {
    job <- jobs[[i]]
    job[["response"]] <- responses[[i]]
    job
  })

  plan$completed <- c(plan$completed, completed)
  plan$ready <- jobs[!succeeded]
  validate_download_plan(plan)
}

#' Reconcile a download plan against existing files on disk
#'
#' Inspects the target `path` of each job in `plan$ready` and moves jobs to
#' `completed` (with `reconciled = TRUE`) when a non-empty regular file is
#' already present at the planned destination path.
#'
#' @param plan An `m2m_download_plan` object.
#'
#' @return An updated `m2m_download_plan` object.
#' @export
m2m_plan_reconcile <- function(plan) {
  validate_download_plan(plan)
  jobs <- plan$ready

  if (length(jobs) == 0L) {
    return(plan)
  }

  move <- verify_job_files(jobs)
  if (!any(move)) {
    return(plan)
  }

  completed <- purrr::map(which(move), function(i) {
    job <- jobs[[i]]
    job[["response"]] <- NULL
    job[["reconciled"]] <- TRUE
    job
  })

  plan$completed <- c(plan$completed, completed)
  plan$ready <- jobs[!move]
  validate_download_plan(plan)
}
