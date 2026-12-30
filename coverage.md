# erosinr coverage - 69.48%

| File | Lines | Covered | Coverage |
| --- | ---: | ---: | ---: |
| [R/config.r](#rconfigr) | 25 | 10 | 40.00% |
| [R/download-plan.r](#rdownload-planr) | 103 | 81 | 78.64% |
| [R/m2m-cloud.r](#rm2m-cloudr) | 83 | 63 | 75.90% |
| [R/m2m-core.r](#rm2m-corer) | 49 | 30 | 61.22% |
| [R/m2m-downloads.r](#rm2m-downloadsr) | 211 | 143 | 67.77% |
| [R/m2m-scenes.r](#rm2m-scenesr) | 76 | 49 | 64.47% |
| [R/utils.r](#rutilsr) | 33 | 27 | 81.82% |
| Total | 580 | 403 | 69.48% |

## R/config.r

| Line | Coverage | Source |
| ---: | :--- | :--- |
| 1 |  | *`#' Configure USGS M2M API requests`* |
| 2 |  | *`#'`* |
| 3 |  | *`#' Constructs a configuration object containing service endpoints, credentials,`* |
| 4 |  | *`#' retry parameters, and default download directories for the USGS`* |
| 5 |  | *`#' Machine-to-Machine (M2M) API.`* |
| 6 |  | *`#'`* |
| 7 |  | *``#' @param api_base Base URL under `https://m2m.cr.usgs.gov`.``* |
| 8 |  | *`#' @param user_agent User-Agent string sent with API requests.`* |
| 9 |  | *`#' @param download_dir Default destination directory for planned file transfers.`* |
| 10 |  | *``#' @param catalog_id USGS catalog identifier (defaults to `"EE"` for EarthExplorer).``* |
| 11 |  | *`#' @param max_api_tries Maximum retry attempts passed to [httr2::req_retry()].`* |
| 12 |  | *`#' @param max_api_wait_seconds Maximum total retry wait time in seconds.`* |
| 13 |  | *`#' @param timeout_seconds Request timeout in seconds passed to [httr2::req_timeout()].`* |
| 14 |  | *`#'`* |
| 15 |  | *``#' @return An object of class `m2m_config`.``* |
| 16 |  | *`#' @export`* |
| 17 |  | `m2m_config <- function(` |
| 18 |  | `api_base = "https://m2m.cr.usgs.gov/api/api/json/stable/",` |
| 19 |  | `user_agent = "erosinr",` |
| 20 |  | `download_dir = ".",` |
| 21 |  | `catalog_id = "EE",` |
| 22 |  | `max_api_tries = 5L,` |
| 23 |  | `max_api_wait_seconds = 60,` |
| 24 |  | `timeout_seconds = 60` |
| 25 |  | `) {` |
| 26 | 16x | `structure(` |
| 27 | 16x | `list(` |
| 28 | 16x | `api_base = nonempty_string(api_base, "api_base"),` |
| 29 | 16x | `user_agent = nonempty_string(user_agent, "user_agent"),` |
| 30 | 16x | `download_dir = nonempty_string(download_dir, "download_dir"),` |
| 31 | 16x | `catalog_id = nonempty_string(catalog_id, "catalog_id"),` |
| 32 | 16x | `max_api_tries = as.integer(max_api_tries),` |
| 33 | 16x | `max_api_wait_seconds = as.numeric(max_api_wait_seconds),` |
| 34 | 16x | `timeout_seconds = as.numeric(timeout_seconds)` |
| 35 |  | `),` |
| 36 | 16x | `class = "m2m_config"` |
| 37 |  | `)` |
| 38 |  | `}` |
| 39 |  |  |
| 40 |  | *`#' Format an M2M configuration object`* |
| 41 |  | *`#'`* |
| 42 |  | *``#' Converts an `m2m_config` object into a formatted character vector``* |
| 43 |  | *`#' suitable for printing and logging.`* |
| 44 |  | *`#'`* |
| 45 |  | *``#' @param x An object of class `m2m_config`.``* |
| 46 |  | *`#' @param ... Unused.`* |
| 47 |  | *`#'`* |
| 48 |  | *`#' @return A character vector.`* |
| 49 |  | *`#' @export`* |
| 50 |  | `format.m2m_config <- function(x, ...) {` |
| **51** | **!** | **`c(`** |
| **52** | **!** | **`"<m2m_config>",`** |
| **53** | **!** | **`paste0("  API base:     ", x$api_base),`** |
| **54** | **!** | **`paste0("  Catalog:      ", x$catalog_id),`** |
| **55** | **!** | **`paste0("  Download dir: ", x$download_dir),`** |
| **56** | **!** | **`paste0("  User-Agent:   ", x$user_agent),`** |
| **57** | **!** | **`paste0(`** |
| **58** | **!** | **`"  Retries:      ",`** |
| **59** | **!** | **`x$max_api_tries,`** |
| **60** | **!** | **`" max (up to ",`** |
| **61** | **!** | **`x$max_api_wait_seconds,`** |
| **62** | **!** | **`"s)"`** |
| 63 |  | `),` |
| **64** | **!** | **`paste0("  Timeout:      ", x$timeout_seconds, "s")`** |
| 65 |  | `)` |
| 66 |  | `}` |
| 67 |  |  |
| 68 |  | *`#' Print an M2M configuration object`* |
| 69 |  | *`#'`* |
| 70 |  | *``#' @param x An object of class `m2m_config`.``* |
| 71 |  | *`#' @param ... Arguments passed to [format.m2m_config()].`* |
| 72 |  | *`#'`* |
| 73 |  | *``#' @return The input object `x`, invisibly.``* |
| 74 |  | *`#' @export`* |
| 75 |  | `print.m2m_config <- function(x, ...) {` |
| **76** | **!** | **`cat(format(x, ...), sep = "\n")`** |
| **77** | **!** | **`invisible(x)`** |
| 78 |  | `}` |

## R/download-plan.r

| Line | Coverage | Source |
| ---: | :--- | :--- |
| 1 |  | *`#' Construct an M2M download plan object`* |
| 2 |  | *`#'`* |
| 3 |  | *``#' Internal constructor for creating an `m2m_download_plan` object to manage``* |
| 4 |  | *`#' the lifecycle of file transfers.`* |
| 5 |  | *`#'`* |
| 6 |  | *`#' @param ready List of ready [m2m_download_job()] objects.`* |
| 7 |  | *`#' @param pending List of pending download record lists.`* |
| 8 |  | *`#' @param completed List of completed job record lists.`* |
| 9 |  | *`#' @param label Optional character scalar tracking label or identifier.`* |
| 10 |  | *`#'`* |
| 11 |  | *``#' @return An object of class `m2m_download_plan`.``* |
| 12 |  | *`#' @noRd`* |
| 13 |  | `new_download_plan <- function(` |
| 14 |  | `ready = list(),` |
| 15 |  | `pending = list(),` |
| 16 |  | `completed = list(),` |
| 17 |  | `label = NULL` |
| 18 |  | `) {` |
| 19 | 6x | `plan <- list(` |
| 20 | 6x | `ready = ready,` |
| 21 | 6x | `pending = pending,` |
| 22 | 6x | `completed = completed` |
| 23 |  | `)` |
| 24 | 6x | `if (!is.null(label)) {` |
| 25 | 3x | `plan$label <- nonempty_string(label, "label")` |
| 26 |  | `}` |
| 27 | 6x | `plan <- structure(plan, class = "m2m_download_plan")` |
| 28 | 6x | `validate_download_plan(plan)` |
| 29 |  | `}` |
| 30 |  |  |
| 31 |  | *`#' Validate an M2M download plan object`* |
| 32 |  | *`#'`* |
| 33 |  | *``#' Performs minimal structural validation on an `m2m_download_plan` object:``* |
| 34 |  | *`#' confirms class inheritance, list structure, and presence of queue lists.`* |
| 35 |  | *`#'`* |
| 36 |  | *`#' @param plan An object to validate.`* |
| 37 |  | *`#'`* |
| 38 |  | *``#' @return The validated `plan` object, invisibly.``* |
| 39 |  | *`#' @noRd`* |
| 40 |  | `validate_download_plan <- function(plan) {` |
| 41 | 11x | `if (!inherits(plan, "m2m_download_plan") \|\| !is.list(plan)) {` |
| **42** | **!** | **`stop(`** |
| **43** | **!** | **`"plan must be an 'm2m_download_plan' list object.",`** |
| **44** | **!** | **`call. = FALSE`** |
| 45 |  | `)` |
| 46 |  | `}` |
| 47 |  |  |
| 48 | 11x | `required_queues <- c("ready", "pending", "completed")` |
| 49 | 11x | `if (!all(required_queues %in% names(plan))) {` |
| **50** | **!** | **`missing_queues <- setdiff(required_queues, names(plan))`** |
| **51** | **!** | **`stop(`** |
| **52** | **!** | **`"Download plan is missing required fields: ",`** |
| **53** | **!** | **`paste(missing_queues, collapse = ", "),`** |
| **54** | **!** | **`call. = FALSE`** |
| 55 |  | `)` |
| 56 |  | `}` |
| 57 |  |  |
| 58 | 11x | `for (field in required_queues) {` |
| 59 | 33x | `if (!is.list(plan[[field]])) {` |
| **60** | **!** | **`stop(`** |
| **61** | **!** | **`"Download plan queue '",`** |
| **62** | **!** | **`field,`** |
| **63** | **!** | **`"' must be a list.",`** |
| **64** | **!** | **`call. = FALSE`** |
| 65 |  | `)` |
| 66 |  | `}` |
| 67 |  | `}` |
| 68 |  |  |
| 69 | 11x | `invisible(plan)` |
| 70 |  | `}` |
| 71 |  |  |
| 72 |  | *`#' Format an M2M download plan`* |
| 73 |  | *`#'`* |
| 74 |  | *``#' Converts an `m2m_download_plan` object into a character vector suitable``* |
| 75 |  | *`#' for printing and logging.`* |
| 76 |  | *`#'`* |
| 77 |  | *``#' @param x An object of class `m2m_download_plan`.``* |
| 78 |  | *`#' @param ... Unused.`* |
| 79 |  | *`#'`* |
| 80 |  | *`#' @return A character vector.`* |
| 81 |  | *`#' @export`* |
| 82 |  | `format.m2m_download_plan <- function(x, ...) {` |
| 83 | 1x | `id_tag <- x$label %\|\|% x$order_id` |
| 84 |  |  |
| 85 | 1x | `header <- if (!is.null(id_tag) && nzchar(trimws(id_tag))) {` |
| 86 | 1x | `sprintf("<m2m_download_plan [%s]>", id_tag)` |
| 87 |  | `} else {` |
| **88** | **!** | **`"<m2m_download_plan>"`** |
| 89 |  | `}` |
| 90 |  |  |
| 91 | 1x | `status_line <- sprintf(` |
| 92 | 1x | `"  ready: %d \| pending: %d \| completed: %d",` |
| 93 | 1x | `length(x$ready),` |
| 94 | 1x | `length(x$pending),` |
| 95 | 1x | `length(x$completed)` |
| 96 |  | `)` |
| 97 |  |  |
| 98 | 1x | `c(header, status_line)` |
| 99 |  | `}` |
| 100 |  |  |
| 101 |  | *`#' Print an M2M download plan`* |
| 102 |  | *`#'`* |
| 103 |  | *``#' @param x An object of class `m2m_download_plan`.``* |
| 104 |  | *`#' @param ... Arguments passed to [format.m2m_download_plan()].`* |
| 105 |  | *`#'`* |
| 106 |  | *``#' @return The input object `x`, invisibly.``* |
| 107 |  | *`#' @export`* |
| 108 |  | `print.m2m_download_plan <- function(x, ...) {` |
| 109 | 1x | `cat(format(x, ...), sep = "\n")` |
| 110 | 1x | `cat("\n")` |
| 111 | 1x | `invisible(x)` |
| 112 |  | `}` |
| 113 |  |  |
| 114 |  | *`#' Build an unauthenticated file download job`* |
| 115 |  | *`#'`* |
| 116 |  | *`#' Creates a plain file download request without reusing any authenticated API`* |
| 117 |  | *`#' request headers.`* |
| 118 |  | *`#'`* |
| 119 |  | *`#' @param url Direct download URL.`* |
| 120 |  | *`#' @param filename Plain destination filename (no directory separators).`* |
| 121 |  | *`#' @param config Configuration object from [m2m_config()].`* |
| 122 |  | *`#' @param download_id Optional download identifier.`* |
| 123 |  | *`#' @param entity_id Optional USGS scene entity identifier.`* |
| 124 |  | *`#' @param product_id Optional USGS product identifier.`* |
| 125 |  | *`#'`* |
| 126 |  | *``#' @return A list with elements `download_id`, `entity_id`, `product_id`,``* |
| 127 |  | *``#'   `request`, and `path`.``* |
| 128 |  | *`#' @export`* |
| 129 |  | `m2m_download_job <- function(` |
| 130 |  | `url,` |
| 131 |  | `filename,` |
| 132 |  | `config,` |
| 133 |  | `download_id = NULL,` |
| 134 |  | `entity_id = NULL,` |
| 135 |  | `product_id = NULL` |
| 136 |  | `) {` |
| 137 | 9x | `url <- nonempty_string(url, "Download URL")` |
| 138 | 9x | `filename <- nonempty_string(filename, "Download filename")` |
| 139 | 9x | `download_dir <- nonempty_string(` |
| 140 | 9x | `config[["download_dir"]],` |
| 141 | 9x | `"config$download_dir"` |
| 142 |  | `)` |
| 143 |  |  |
| 144 |  | `if (` |
| 145 | 9x | `filename %in%` |
| 146 | 9x | `c(".", "..") \|\|` |
| 147 | 9x | `grepl("/", filename, fixed = TRUE) \|\|` |
| 148 | 9x | `grepl("\\", filename, fixed = TRUE) \|\|` |
| 149 | 9x | `grepl(":", filename, fixed = TRUE)` |
| 150 |  | `) {` |
| **151** | **!** | **`stop("Download filenames must be plain filenames.", call. = FALSE)`** |
| 152 |  | `}` |
| 153 |  |  |
| 154 | 9x | `job <- list(` |
| 155 | 9x | `download_id = download_id,` |
| 156 | 9x | `request = httr2::request(url) \|>` |
| 157 | 9x | `m2m_config_apply(config),` |
| 158 | 9x | `path = file.path(download_dir, filename)` |
| 159 |  | `)` |
| 160 |  |  |
| 161 | 9x | `if (!is.null(entity_id)) {` |
| 162 | 4x | `job$entity_id <- entity_id` |
| 163 |  | `}` |
| 164 | 9x | `if (!is.null(product_id)) {` |
| 165 | 4x | `job$product_id <- product_id` |
| 166 |  | `}` |
| 167 |  |  |
| 168 | 9x | `job` |
| 169 |  | `}` |
| 170 |  |  |
| 171 |  | *`#' Check which job target paths exist as non-empty regular files on disk`* |
| 172 |  | *`#'`* |
| 173 |  | *`#' @param jobs List of [m2m_download_job()] objects.`* |
| 174 |  | *``#' @return Logical vector of the same length as `jobs`.``* |
| 175 |  | *`#' @noRd`* |
| 176 |  | `verify_job_files <- function(jobs) {` |
| 177 | 2x | `if (length(jobs) == 0L) {` |
| **178** | **!** | **`return(logical())`** |
| 179 |  | `}` |
| 180 | 2x | `paths <- purrr::map_chr(jobs, "path")` |
| 181 | 2x | `info <- file.info(paths)` |
| 182 |  |  |
| 183 | 2x | `!is.na(info$size) & isFALSE_vec(info$isdir) & info$size > 0` |
| 184 |  | `}` |
| 185 |  |  |
| 186 |  | *`#' Vectorized helper for checking FALSE without NA pitfalls`* |
| 187 |  | *`#' @noRd`* |
| 188 |  | `isFALSE_vec <- function(x) {` |
| 189 | 2x | `!is.na(x) & !x` |
| 190 |  | `}` |
| 191 |  |  |
| 192 |  | *`#' Record completed file transfers in a download plan`* |
| 193 |  | *`#'`* |
| 194 |  | *``#' Checks transfer responses in the original `plan$ready` job order.``* |
| 195 |  | *`#' Verifies HTTP 200 status and that a non-empty regular file exists at each`* |
| 196 |  | *``#' job's planned destination `path`.``* |
| 197 |  | *`#'`* |
| 198 |  | *``#' @param plan An `m2m_download_plan` object.``* |
| 199 |  | *``#' @param responses List of transfer results matching `plan$ready` in order.``* |
| 200 |  | *`#'`* |
| 201 |  | *``#' @return An updated `m2m_download_plan` object.``* |
| 202 |  | *`#' @export`* |
| 203 |  | `m2m_plan_complete <- function(plan, responses) {` |
| 204 | 1x | `validate_download_plan(plan)` |
| 205 | 1x | `jobs <- plan$ready` |
| 206 |  |  |
| 207 | 1x | `if (length(responses) != length(jobs)) {` |
| **208** | **!** | **`stop(`** |
| **209** | **!** | **`"Supply one result per ready job, in the original job order.",`** |
| **210** | **!** | **`call. = FALSE`** |
| 211 |  | `)` |
| 212 |  | `}` |
| 213 | 1x | `if (length(jobs) == 0L) {` |
| **214** | **!** | **`return(plan)`** |
| 215 |  | `}` |
| 216 |  |  |
| 217 | 1x | `file_ok <- verify_job_files(jobs)` |
| 218 |  |  |
| 219 | 1x | `succeeded <- purrr::map_lgl(seq_along(jobs), function(i) {` |
| 220 | 2x | `resp <- responses[[i]]` |
| 221 | 2x | `inherits(resp, "httr2_response") &&` |
| 222 | 2x | `httr2::resp_status(resp) == 200L &&` |
| 223 | 2x | `file_ok[[i]]` |
| 224 |  | `})` |
| 225 |  |  |
| 226 | 1x | `completed <- purrr::map(which(succeeded), function(i) {` |
| 227 | 1x | `job <- jobs[[i]]` |
| 228 | 1x | `job[["response"]] <- responses[[i]]` |
| 229 | 1x | `job` |
| 230 |  | `})` |
| 231 |  |  |
| 232 | 1x | `plan$completed <- c(plan$completed, completed)` |
| 233 | 1x | `plan$ready <- jobs[!succeeded]` |
| 234 | 1x | `validate_download_plan(plan)` |
| 235 |  | `}` |
| 236 |  |  |
| 237 |  | *`#' Reconcile a download plan against existing files on disk`* |
| 238 |  | *`#'`* |
| 239 |  | *``#' Inspects the target `path` of each job in `plan$ready` and moves jobs to``* |
| 240 |  | *``#' `completed` (with `reconciled = TRUE`) when a non-empty regular file is``* |
| 241 |  | *`#' already present at the planned destination path.`* |
| 242 |  | *`#'`* |
| 243 |  | *``#' @param plan An `m2m_download_plan` object.``* |
| 244 |  | *`#'`* |
| 245 |  | *``#' @return An updated `m2m_download_plan` object.``* |
| 246 |  | *`#' @export`* |
| 247 |  | `m2m_plan_reconcile <- function(plan) {` |
| 248 | 1x | `validate_download_plan(plan)` |
| 249 | 1x | `jobs <- plan$ready` |
| 250 |  |  |
| 251 | 1x | `if (length(jobs) == 0L) {` |
| **252** | **!** | **`return(plan)`** |
| 253 |  | `}` |
| 254 |  |  |
| 255 | 1x | `move <- verify_job_files(jobs)` |
| 256 | 1x | `if (!any(move)) {` |
| **257** | **!** | **`return(plan)`** |
| 258 |  | `}` |
| 259 |  |  |
| 260 | 1x | `completed <- purrr::map(which(move), function(i) {` |
| 261 | 1x | `job <- jobs[[i]]` |
| 262 | 1x | `job[["response"]] <- NULL` |
| 263 | 1x | `job[["reconciled"]] <- TRUE` |
| 264 | 1x | `job` |
| 265 |  | `})` |
| 266 |  |  |
| 267 | 1x | `plan$completed <- c(plan$completed, completed)` |
| 268 | 1x | `plan$ready <- jobs[!move]` |
| 269 | 1x | `validate_download_plan(plan)` |
| 270 |  | `}` |

## R/m2m-cloud.r

| Line | Coverage | Source |
| ---: | :--- | :--- |
| 1 |  | *`#' Build an M2M download request for secondary band assets (COGs)`* |
| 2 |  | *`#'`* |
| 3 |  | *``#' Extracts individual band file records from the `secondaryDownloads` arrays``* |
| 4 |  | *``#' of an M2M download-options response and constructs a `download-request`.``* |
| 5 |  | *`#'`* |
| 6 |  | *`#' @inheritParams m2m_request`* |
| 7 |  | *``#' @param options_resp An `httr2_response` from [m2m_download_options()]``* |
| 8 |  | *``#'   called with `include_secondary = TRUE`.``* |
| 9 |  | *`#' @param bands Optional character vector of regex patterns to match against`* |
| 10 |  | *``#'   the secondary product titles (e.g., `c("Band 3", "Band 5")` or``* |
| 11 |  | *``#'   `c("SR_B3", "SR_B5")`). If `NULL` (default), all secondary band products``* |
| 12 |  | *`#'   are requested.`* |
| 13 |  | *`#' @param label Character scalar download label.`* |
| 14 |  | *`#'`* |
| 15 |  | *`#' @return An [httr2::request()] object.`* |
| 16 |  | *`#' @export`* |
| 17 |  | `m2m_cloud_request <- function(` |
| 18 |  | `session,` |
| 19 |  | `options_resp,` |
| 20 |  | `bands = NULL,` |
| 21 |  | `label = "cloud-bands",` |
| 22 |  | `config = m2m_config()` |
| 23 |  | `) {` |
| 24 | 2x | `options_data <- m2m_data(options_resp)` |
| 25 |  |  |
| 26 |  | *`# Support both single-scene list and multi-scene list envelopes`* |
| 27 | 2x | `if (!is.null(options_data[["secondaryDownloads"]])) {` |
| **28** | **!** | **`options_data <- list(options_data)`** |
| 29 |  | `}` |
| 30 |  |  |
| 31 |  | *`# Extract and collect secondaryDownloads across all scenes`* |
| 32 | 2x | `secondary_items <- purrr::map(options_data, function(opt) {` |
| 33 | 3x | `sec <- opt[["secondaryDownloads"]]` |
| 34 | 3x | `if (is.null(sec) \|\| !is.list(sec) \|\| length(sec) == 0L) {` |
| 35 | 1x | `return(list())` |
| 36 |  | `}` |
| 37 | 2x | `sec` |
| 38 |  | `})` |
| 39 | 2x | `secondary_items <- unlist(secondary_items, recursive = FALSE)` |
| 40 |  |  |
| 41 | 2x | `if (length(secondary_items) == 0L) {` |
| 42 | 1x | `stop(` |
| 43 | 1x | `"No secondaryDownloads found in the response. ",` |
| 44 | 1x | `"Did you call m2m_download_options(..., include_secondary = TRUE)?",` |
| 45 | 1x | `call. = FALSE` |
| 46 |  | `)` |
| 47 |  | `}` |
| 48 |  |  |
| 49 |  | *`# Filter by band name/pattern if provided`* |
| 50 | 1x | `if (!is.null(bands) && length(bands) > 0L) {` |
| **51** | **!** | **`pattern <- paste(bands, collapse = "\|")`** |
| **52** | **!** | **`secondary_items <- purrr::keep(secondary_items, function(item) {`** |
| **53** | **!** | **`prod_name <- item[["productName"]] %\|\|% ""`** |
| **54** | **!** | **`grepl(pattern, prod_name, ignore.case = TRUE)`** |
| 55 |  | `})` |
| 56 |  | `}` |
| 57 |  |  |
| 58 | 1x | `if (length(secondary_items) == 0L) {` |
| **59** | **!** | **`stop(`** |
| **60** | **!** | **`"No secondary band products matched the requested bands pattern: '",`** |
| **61** | **!** | **`paste(bands, collapse = ", "),`** |
| 62 |  | `"'.",` |
| **63** | **!** | **`call. = FALSE`** |
| 64 |  | `)` |
| 65 |  | `}` |
| 66 |  |  |
| 67 |  | *`# Build the download request payload`* |
| 68 | 1x | `downloads <- purrr::map(secondary_items, function(item) {` |
| 69 | 4x | `list(` |
| 70 | 4x | `entityId = nonempty_string(` |
| 71 | 4x | `item[["entityId"]],` |
| 72 | 4x | `"secondary entityId"` |
| 73 |  | `),` |
| 74 | 4x | `productId = nonempty_string(item[["id"]], "secondary productId")` |
| 75 |  | `)` |
| 76 |  | `})` |
| 77 |  |  |
| 78 |  | *`# De-duplicate any identical product requests`* |
| 79 | 1x | `downloads <- downloads[!duplicated(downloads)]` |
| 80 |  |  |
| 81 | 1x | `m2m_request(` |
| 82 | 1x | `endpoint = "download-request",` |
| 83 | 1x | `body = list(` |
| 84 | 1x | `downloads = downloads,` |
| 85 | 1x | `label = nonempty_string(label, "label")` |
| 86 |  | `),` |
| 87 | 1x | `session = session,` |
| 88 | 1x | `config = config` |
| 89 |  | `)` |
| 90 |  | `}` |
| 91 |  |  |
| 92 |  | *`#' Derive a parent scene identifier from a secondary download record`* |
| 93 |  | *`#'`* |
| 94 |  | *`#' Supports Landsat Collection 2 product IDs across all missions (Landsat 1-9)`* |
| 95 |  | *`#' as well as general USGS datasets by stripping secondary band/file suffixes.`* |
| 96 |  | *`#'`* |
| 97 |  | *`#' @param filename Clean basename extracted from the download URL.`* |
| 98 |  | *``#' @param entity_id Optional `entityId` from the download record.``* |
| 99 |  | *`#' @return Character scalar parent scene identifier.`* |
| 100 |  | *`#' @noRd`* |
| 101 |  | `derive_parent_scene_id <- function(filename, entity_id = NULL) {` |
| 102 |  | *`# 1. Standard Landsat Collection 1 / 2 Product ID pattern (Landsat 1-9: LC, LE, LT, LM)`* |
| 103 | 4x | `landsat_regex <- "^.*(L[CETM]0[1-9]_L[12][A-Z]{2}_[0-9]{6}_[0-9]{8}_[0-9]{8}_0[12]_T[12]\|L[CETM]0[1-9]_L[12][A-Z]{2}_[0-9]{6}_[0-9]{8}_[0-9]{8}_0[12]_RT).*$"` |
| 104 |  |  |
| 105 | 4x | `if (grepl(landsat_regex, filename)) {` |
| 106 | 2x | `return(sub(landsat_regex, "\\1", filename))` |
| 107 |  | `}` |
| 108 |  | `if (` |
| 109 | 2x | `!is.null(entity_id) &&` |
| 110 | 2x | `nzchar(entity_id) &&` |
| 111 | 2x | `grepl(landsat_regex, entity_id)` |
| 112 |  | `) {` |
| **113** | **!** | **`return(sub(landsat_regex, "\\1", entity_id))`** |
| 114 |  | `}` |
| 115 |  |  |
| 116 |  | *`# 2. Generic secondary asset stripping on entityId (if present)`* |
| 117 | 2x | `if (!is.null(entity_id) && nzchar(entity_id)) {` |
| 118 | 2x | `cleaned_entity <- entity_id` |
| 119 |  | *`# Strip known M2M secondary prefixes (e.g., L2SR_, L2ST_, L1TP_)`* |
| 120 | 2x | `cleaned_entity <- sub("^(L[12][A-Z]{2}_)", "", cleaned_entity)` |
| 121 |  | *`# Strip trailing band/asset suffixes and format tokens (e.g., _SR_B3_TIF, _B10_TIF, _MTL_TXT)`* |
| 122 | 2x | `cleaned_entity <- sub(` |
| 123 | 2x | `"_(SR_B[0-9A-Z]+\|ST_B[0-9A-Z]+\|QA_[A-Z0-9]+\|B[0-9A-Z]+\|MTL\|ANG\|MD5\|THUMB)_[A-Z0-9]+$",` |
| 124 |  | `"",` |
| 125 | 2x | `cleaned_entity,` |
| 126 | 2x | `ignore.case = TRUE` |
| 127 |  | `)` |
| 128 | 2x | `if (nzchar(cleaned_entity)) {` |
| 129 | 2x | `return(cleaned_entity)` |
| 130 |  | `}` |
| 131 |  | `}` |
| 132 |  |  |
| 133 |  | *`# 3. Fallback: strip extension and common band suffixes from filename`* |
| **134** | **!** | **`base_no_ext <- sub("\\.[A-Za-z0-9]+(\\.gz)?$", "", filename)`** |
| **135** | **!** | **`sub(`** |
| **136** | **!** | **`"_(SR_B[0-9A-Z]+\|ST_B[0-9A-Z]+\|QA_[A-Z0-9]+\|B[0-9A-Z]+\|MTL\|ANG)$",`** |
| 137 |  | `"",` |
| **138** | **!** | **`base_no_ext,`** |
| **139** | **!** | **`ignore.case = TRUE`** |
| 140 |  | `)` |
| 141 |  | `}` |
| 142 |  |  |
| 143 |  | *`#' Extract streaming COG URLs from an M2M download response`* |
| 144 |  | *`#'`* |
| 145 |  | *`#' Extracts individual band file URLs from an M2M download-request or`* |
| 146 |  | *``#' download-retrieve response and formats them with the `/vsicurl/` prefix,``* |
| 147 |  | *`#' grouped by parent scene ID.`* |
| 148 |  | *`#'`* |
| 149 |  | *``#' @param resp An `httr2_response` from performing a request built by``* |
| 150 |  | *`#'   [m2m_cloud_request()].`* |
| 151 |  | *`#' @param bands Optional character vector of band suffixes/patterns to keep`* |
| 152 |  | *``#'   (e.g., `c("SR_B3", "SR_B5")`). If `NULL`, returns all available band files.``* |
| 153 |  | *`#'`* |
| 154 |  | *`#' @return A named list of character vectors grouped by scene identifier, where`* |
| 155 |  | *``#'   each element contains `/vsicurl/` prefix-adjusted URLs for that scene.``* |
| 156 |  | *`#' @export`* |
| 157 |  | `m2m_cloud_urls <- function(resp, bands = NULL) {` |
| 158 | 1x | `data <- m2m_data(resp)` |
| 159 | 1x | `downloads <- data[["availableDownloads"]]` |
| 160 |  |  |
| 161 | 1x | `if (is.null(downloads) \|\| length(downloads) == 0L) {` |
| **162** | **!** | **`return(list())`** |
| 163 |  | `}` |
| 164 |  |  |
| 165 |  | *`# Extract raw URLs and clean filenames`* |
| 166 | 1x | `records <- purrr::map(downloads, function(dl) {` |
| 167 | 4x | `url <- nonempty_string(dl[["url"]], "download URL")` |
| 168 | 4x | `filename <- basename(sub("[?#].*$", "", url))` |
| 169 | 4x | `scene_id <- derive_parent_scene_id(filename, dl[["entityId"]])` |
| 170 |  |  |
| 171 | 4x | `list(` |
| 172 | 4x | `scene_id = scene_id,` |
| 173 | 4x | `filename = filename,` |
| 174 | 4x | `url = paste0("/vsicurl/", url)` |
| 175 |  | `)` |
| 176 |  | `})` |
| 177 |  |  |
| 178 |  | *`# Optional filtering by band pattern in the filename (e.g. "SR_B3", "SR_B5")`* |
| 179 | 1x | `if (!is.null(bands) && length(bands) > 0L) {` |
| **180** | **!** | **`pattern <- paste(bands, collapse = "\|")`** |
| **181** | **!** | **`records <- purrr::keep(records, function(rec) {`** |
| **182** | **!** | **`grepl(pattern, rec$filename, ignore.case = TRUE)`** |
| 183 |  | `})` |
| 184 |  | `}` |
| 185 |  |  |
| 186 | 1x | `if (length(records) == 0L) {` |
| **187** | **!** | **`return(list())`** |
| 188 |  | `}` |
| 189 |  |  |
| 190 |  | *`# Group by scene_id`* |
| 191 | 1x | `group_keys <- purrr::map_chr(records, "scene_id")` |
| 192 | 1x | `split(records, group_keys) \|>` |
| 193 | 1x | `purrr::map(function(scene_records) {` |
| 194 | 2x | `urls <- purrr::map_chr(scene_records, "url")` |
| 195 | 2x | `names(urls) <- purrr::map_chr(scene_records, "filename")` |
| 196 | 2x | `urls` |
| 197 |  | `})` |
| 198 |  | `}` |

## R/m2m-core.r

| Line | Coverage | Source |
| ---: | :--- | :--- |
| 1 |  | *`#' Apply configuration settings to an M2M request`* |
| 2 |  | *`#'`* |
| 3 |  | *``#' @param req An `httr2_request` object.``* |
| 4 |  | *`#' @param config Configuration object.`* |
| 5 |  | *`#' @param endpoint Character scalar API endpoint.`* |
| 6 |  | *`#'`* |
| 7 |  | *``#' @return An updated `httr2_request` object.``* |
| 8 |  | *`#' @noRd`* |
| 9 |  | `m2m_config_apply <- function(req, config, endpoint = NULL) {` |
| 10 |  | *`# Apply general httr2 request settings`* |
| 11 | 18x | `req <- req \|>` |
| 12 | 18x | `httr2::req_user_agent(config$user_agent) \|>` |
| 13 | 18x | `httr2::req_timeout(config$timeout_seconds) \|>` |
| 14 | 18x | `httr2::req_retry(` |
| 15 | 18x | `max_tries = config$max_api_tries,` |
| 16 | 18x | `max_seconds = config$max_api_wait_seconds` |
| 17 |  | `)` |
| 18 |  |  |
| 19 |  | *`# Apply body parameters based on the endpoint`* |
| 20 | 17x | `if (!is.null(endpoint)) {` |
| 21 | 8x | `if (endpoint == "login-token") {` |
| **22** | **!** | **`req <- httr2::req_body_json_modify(`** |
| **23** | **!** | **`req,`** |
| **24** | **!** | **`catalogId = config$catalog_id`** |
| 25 |  | `)` |
| 26 | 8x | `} else if (endpoint == "dataset-search") {` |
| **27** | **!** | **`req <- httr2::req_body_json_modify(`** |
| **28** | **!** | **`req,`** |
| **29** | **!** | **`catalog = config$catalog_id`** |
| 30 |  | `)` |
| 31 |  | `}` |
| 32 |  | `}` |
| 33 |  |  |
| 34 | 17x | `req` |
| 35 |  | `}` |
| 36 |  |  |
| 37 |  | *`#' Build a USGS M2M API request`* |
| 38 |  | *`#'`* |
| 39 |  | *`#' @param endpoint Relative M2M API endpoint path (no leading slash).`* |
| 40 |  | *`#' @param body Named list serialized as a JSON request body.`* |
| 41 |  | *`#' @param session Optional M2M session token from [m2m_login()].`* |
| 42 |  | *`#' @param config Configuration object from [m2m_config()].`* |
| 43 |  | *`#'`* |
| 44 |  | *`#' @return An [httr2::request()] object.`* |
| 45 |  | *`#' @export`* |
| 46 |  | `m2m_request <- function(` |
| 47 |  | `endpoint,` |
| 48 |  | `body,` |
| 49 |  | `session = NULL,` |
| 50 |  | `config = m2m_config()` |
| 51 |  | `) {` |
| 52 | 9x | `req <- httr2::request(api_endpoint_url(` |
| 53 | 9x | `endpoint,` |
| 54 | 9x | `config,` |
| 55 | 9x | `"m2m.cr.usgs.gov"` |
| 56 |  | `)) \|>` |
| 57 | 9x | `httr2::req_body_json(body, auto_unbox = TRUE) \|>` |
| 58 | 9x | `m2m_config_apply(config, endpoint)` |
| 59 |  |  |
| 60 | 8x | `if (!is.null(session)) {` |
| 61 | 7x | `req <- httr2::req_headers_redacted(req, "X-Auth-Token" = session)` |
| 62 |  | `}` |
| 63 |  |  |
| 64 | 8x | `req` |
| 65 |  | `}` |
| 66 |  |  |
| 67 |  | *`#' Extract data from an M2M API response`* |
| 68 |  | *`#'`* |
| 69 |  | *``#' Validates HTTP status and checks the M2M response envelope for `errorCode`.``* |
| 70 |  | *``#' A successful M2M response may return `NULL` data (for example, `logout`).``* |
| 71 |  | *`#'`* |
| 72 |  | *``#' @param resp An `httr2_response` object returned by performing an M2M request.``* |
| 73 |  | *`#'`* |
| 74 |  | *``#' @return The `data` element of the decoded JSON response envelope.``* |
| 75 |  | *`#' @export`* |
| 76 |  | `m2m_data <- function(resp) {` |
| 77 | 18x | `httr2::resp_check_status(resp)` |
| 78 | 18x | `envelope <- httr2::resp_body_json(resp, simplifyVector = FALSE)` |
| 79 |  |  |
| 80 | 18x | `if (!is.null(envelope[["errorCode"]])) {` |
| 81 | 1x | `detail <- envelope[["errorMessage"]]` |
| 82 | 1x | `if (is.null(detail)) {` |
| **83** | **!** | **`detail <- "No error message supplied."`** |
| 84 |  | `}` |
| 85 | 1x | `stop(` |
| 86 | 1x | `"M2M error ",` |
| 87 | 1x | `envelope[["errorCode"]],` |
| 88 |  | `": ",` |
| 89 | 1x | `detail,` |
| 90 | 1x | `call. = FALSE` |
| 91 |  | `)` |
| 92 |  | `}` |
| 93 |  |  |
| 94 | 17x | `envelope[["data"]]` |
| 95 |  | `}` |
| 96 |  |  |
| 97 |  | *`#' Build an M2M login-token request`* |
| 98 |  | *`#'`* |
| 99 |  | *``#' Reads credentials from the `USGS_M2M_USERNAME` and `USGS_M2M_TOKEN```* |
| 100 |  | *`#' environment variables. Do not serialize the returned request to disk.`* |
| 101 |  | *`#'`* |
| 102 |  | *`#' @inheritParams m2m_request`* |
| 103 |  | *`#'`* |
| 104 |  | *`#' @return An [httr2::request()] object.`* |
| 105 |  | *`#' @export`* |
| 106 |  | `m2m_login <- function(config = m2m_config()) {` |
| **107** | **!** | **`m2m_request(`** |
| **108** | **!** | **`endpoint = "login-token",`** |
| **109** | **!** | **`body = list(`** |
| **110** | **!** | **`username = m2m_username(),`** |
| **111** | **!** | **`token = m2m_token()`** |
| 112 |  | `),` |
| **113** | **!** | **`config = config`** |
| 114 |  | `)` |
| 115 |  | `}` |
| 116 |  |  |
| 117 |  | *`#' Build an M2M logout request`* |
| 118 |  | *`#'`* |
| 119 |  | *`#' @inheritParams m2m_request`* |
| 120 |  | *`#'`* |
| 121 |  | *`#' @return An [httr2::request()] object.`* |
| 122 |  | *`#' @export`* |
| 123 |  | `m2m_logout <- function(session, config = m2m_config()) {` |
| **124** | **!** | **`m2m_request("logout", list(), session = session, config = config)`** |
| 125 |  | `}` |
| 126 |  |  |
| 127 |  | *`#' Build an M2M dataset-search request`* |
| 128 |  | *`#'`* |
| 129 |  | *`#' @inheritParams m2m_request`* |
| 130 |  | *`#'`* |
| 131 |  | *`#' @return An [httr2::request()] object.`* |
| 132 |  | *`#' @export`* |
| 133 |  | `m2m_search_datasets <- function(session, config = m2m_config()) {` |
| **134** | **!** | **`m2m_request(`** |
| **135** | **!** | **`endpoint = "dataset-search",`** |
| **136** | **!** | **`body = list(),`** |
| **137** | **!** | **`session = session,`** |
| **138** | **!** | **`config = config`** |
| 139 |  | `)` |
| 140 |  | `}` |

## R/m2m-downloads.r

| Line | Coverage | Source |
| ---: | :--- | :--- |
| 1 |  | *`#' Build an M2M download-options request`* |
| 2 |  | *`#'`* |
| 3 |  | *`#' @inheritParams m2m_request`* |
| 4 |  | *``#' @param scene_responses A single `httr2_response` from `scene-search` or a``* |
| 5 |  | *`#'   list of page responses from [httr2::req_perform_iterative()].`* |
| 6 |  | *`#' @param dataset_name M2M dataset identifier.`* |
| 7 |  | *``#' @param include_secondary Logical scalar. If `TRUE`, includes individual band``* |
| 8 |  | *``#'   files in the `secondaryDownloads` array. Default is `FALSE`.``* |
| 9 |  | *`#'`* |
| 10 |  | *`#' @return An [httr2::request()] object.`* |
| 11 |  | *`#' @export`* |
| 12 |  | `m2m_download_options <- function(` |
| 13 |  | `session,` |
| 14 |  | `scene_responses,` |
| 15 |  | `dataset_name,` |
| 16 |  | `include_secondary = FALSE,` |
| 17 |  | `config = m2m_config()` |
| 18 |  | `) {` |
| 19 | 1x | `if (inherits(scene_responses, "httr2_response")) {` |
| 20 | 1x | `scene_responses <- list(scene_responses)` |
| 21 |  | `}` |
| 22 |  |  |
| 23 | 1x | `entity_ids <- unique(unlist(` |
| 24 | 1x | `purrr::map(scene_responses, function(resp) {` |
| 25 | 1x | `purrr::map_chr(m2m_scene_records(resp), "entityId")` |
| 26 |  | `}),` |
| 27 | 1x | `use.names = FALSE` |
| 28 |  | `))` |
| 29 |  |  |
| 30 | 1x | `if (length(entity_ids) == 0L) {` |
| **31** | **!** | **`stop("No scenes found in the supplied responses.", call. = FALSE)`** |
| 32 |  | `}` |
| 33 |  |  |
| 34 | 1x | `body <- list(` |
| 35 | 1x | `datasetName = nonempty_string(dataset_name, "dataset_name"),` |
| 36 | 1x | `entityIds = I(entity_ids)` |
| 37 |  | `)` |
| 38 |  |  |
| 39 | 1x | `if (isTRUE(include_secondary)) {` |
| 40 | 1x | `body$includeSecondaryFileGroups <- TRUE` |
| 41 |  | `}` |
| 42 |  |  |
| 43 | 1x | `m2m_request(` |
| 44 | 1x | `endpoint = "download-options",` |
| 45 | 1x | `body = body,` |
| 46 | 1x | `session = session,` |
| 47 | 1x | `config = config` |
| 48 |  | `)` |
| 49 |  | `}` |
| 50 |  |  |
| 51 |  |  |
| 52 |  | *`#' Select available products from an M2M download-options response`* |
| 53 |  | *`#'`* |
| 54 |  | *``#' Filters for available options matching `product_name` and/or `product_id` and``* |
| 55 |  | *``#' requires at most one nonidentical matching option per `entityId`.``* |
| 56 |  | *`#'`* |
| 57 |  | *``#' @param resp An `httr2_response` from `download-options`.``* |
| 58 |  | *`#' @param product_name Optional product name filter.`* |
| 59 |  | *`#' @param product_id Optional product ID filter.`* |
| 60 |  | *`#'`* |
| 61 |  | *`#' @return A list of selected product option records.`* |
| 62 |  | *`#' @export`* |
| 63 |  | `m2m_select_products <- function(` |
| 64 |  | `resp,` |
| 65 |  | `product_name = NULL,` |
| 66 |  | `product_id = NULL` |
| 67 |  | `) {` |
| 68 | 2x | `if (is.null(product_name) && is.null(product_id)) {` |
| **69** | **!** | **`stop("Supply product_name or product_id.", call. = FALSE)`** |
| 70 |  | `}` |
| 71 |  |  |
| 72 | 2x | `if (!is.null(product_name)) {` |
| 73 | 1x | `product_name <- nonempty_string(product_name, "product_name")` |
| 74 |  | `}` |
| 75 | 2x | `if (!is.null(product_id)) {` |
| 76 | 1x | `product_id <- nonempty_string(product_id, "product_id")` |
| 77 |  | `}` |
| 78 |  |  |
| 79 | 2x | `products <- purrr::keep(m2m_data(resp), function(option) {` |
| 80 | 4x | `isTRUE(option[["available"]]) &&` |
| 81 | 4x | `(is.null(product_name) \|\|` |
| 82 | 4x | `identical(option[["productName"]], product_name)) &&` |
| 83 | 4x | `(is.null(product_id) \|\| identical(option[["id"]], product_id))` |
| 84 |  | `})` |
| 85 |  |  |
| 86 | 2x | `products <- products[!duplicated(products)]` |
| 87 |  |  |
| 88 | 2x | `entity_ids <- purrr::map_chr(products, function(product) {` |
| 89 | 3x | `nonempty_string(product[["entityId"]], "Selected product entityId")` |
| 90 |  | `})` |
| 91 | 2x | `purrr::walk(products, function(product) {` |
| 92 | 3x | `nonempty_string(product[["id"]], "Selected product id")` |
| 93 |  | `})` |
| 94 |  |  |
| 95 | 2x | `ambiguous <- unique(entity_ids[duplicated(entity_ids)])` |
| 96 | 2x | `if (length(ambiguous) > 0L) {` |
| 97 | 1x | `stop(` |
| 98 | 1x | `"Multiple nonidentical product options matched entityId(s): ",` |
| 99 | 1x | `paste(ambiguous, collapse = ", "),` |
| 100 | 1x | `". Use product_id to disambiguate different products; ",` |
| 101 | 1x | `"inspect the response if records for the same product disagree.",` |
| 102 | 1x | `call. = FALSE` |
| 103 |  | `)` |
| 104 |  | `}` |
| 105 |  |  |
| 106 | 1x | `products` |
| 107 |  | `}` |
| 108 |  |  |
| 109 |  | *`#' Build an M2M download-request call`* |
| 110 |  | *`#'`* |
| 111 |  | *`#' @inheritParams m2m_request`* |
| 112 |  | *`#' @param products Selected product records from [m2m_select_products()].`* |
| 113 |  | *`#' @param label Download label used to group and later retrieve pending items.`* |
| 114 |  | *`#'`* |
| 115 |  | *`#' @return An [httr2::request()] object.`* |
| 116 |  | *`#' @export`* |
| 117 |  | `m2m_request_downloads <- function(` |
| 118 |  | `session,` |
| 119 |  | `products,` |
| 120 |  | `label,` |
| 121 |  | `config = m2m_config()` |
| 122 |  | `) {` |
| **123** | **!** | **`if (length(products) == 0L) {`** |
| **124** | **!** | **`stop("No products selected.", call. = FALSE)`** |
| 125 |  | `}` |
| 126 |  |  |
| **127** | **!** | **`downloads <- purrr::map(unname(products), function(product) {`** |
| **128** | **!** | **`list(entityId = product$entityId, productId = product$id)`** |
| 129 |  | `})` |
| 130 |  |  |
| **131** | **!** | **`m2m_request(`** |
| **132** | **!** | **`endpoint = "download-request",`** |
| **133** | **!** | **`body = list(`** |
| **134** | **!** | **`downloads = downloads,`** |
| **135** | **!** | **`label = nonempty_string(label, "label")`** |
| 136 |  | `),` |
| **137** | **!** | **`session = session,`** |
| **138** | **!** | **`config = config`** |
| 139 |  | `)` |
| 140 |  | `}` |
| 141 |  |  |
| 142 |  | *`#' Build an M2M download-retrieve request for pending downloads`* |
| 143 |  | *`#'`* |
| 144 |  | *`#' @inheritParams m2m_request_downloads`* |
| 145 |  | *`#' @inheritParams m2m_plan_update`* |
| 146 |  | *`#'`* |
| 147 |  | *`#' @return An [httr2::request()] object.`* |
| 148 |  | *`#' @export`* |
| 149 |  | `m2m_retrieve_downloads <- function(` |
| 150 |  | `session,` |
| 151 |  | `plan,` |
| 152 |  | `config = m2m_config()` |
| 153 |  | `) {` |
| 154 |  | *`# Strict type validation`* |
| **155** | **!** | **`if (!inherits(plan, "m2m_download_plan")) {`** |
| **156** | **!** | **`stop(`** |
| **157** | **!** | **`"'plan' must be a valid m2m_download_plan object.",`** |
| **158** | **!** | **`call. = FALSE`** |
| 159 |  | `)` |
| 160 |  | `}` |
| **161** | **!** | **`label <- plan$label`** |
| **162** | **!** | **`m2m_request(`** |
| **163** | **!** | **`endpoint = "download-retrieve",`** |
| **164** | **!** | **`body = list(label = nonempty_string(label, "label")),`** |
| **165** | **!** | **`session = session,`** |
| **166** | **!** | **`config = config`** |
| 167 |  | `)` |
| 168 |  | `}` |
| 169 |  |  |
| 170 |  | *`#' Initialize a download plan from an M2M download-request response`* |
| 171 |  | *`#'`* |
| 172 |  | *`#' Parses the response without performing any file or network I/O.`* |
| 173 |  | *`#'`* |
| 174 |  | *``#' @param resp An `httr2_response` from `download-request`.``* |
| 175 |  | *`#' @param products Selected product records from [m2m_select_products()].`* |
| 176 |  | *`#' @param config Configuration object from [m2m_config()].`* |
| 177 |  | *`#'`* |
| 178 |  | *``#' @return A `m2m_download_plan` object with `service = "m2m"`.``* |
| 179 |  | *`#' @export`* |
| 180 |  | `m2m_download_plan <- function(` |
| 181 |  | `resp,` |
| 182 |  | `products,` |
| 183 |  | `config = m2m_config()` |
| 184 |  | `) {` |
| 185 | 2x | `data <- m2m_data(resp)` |
| 186 |  |  |
| 187 |  | *`# Extract label from original request body if present`* |
| 188 | 2x | `req_body_data <- resp[["request"]][["body"]][["data"]]` |
| 189 | 2x | `if (!is.list(req_body_data) \|\| !("label" %in% names(req_body_data))) {` |
| **190** | **!** | **`stop(`** |
| **191** | **!** | **`"Failed to extract transaction label from the download response. ",`** |
| **192** | **!** | **`"Ensure the response was generated by m2m_request_downloads().",`** |
| **193** | **!** | **`call. = FALSE`** |
| 194 |  | `)` |
| 195 |  | `}` |
| 196 | 2x | `server_label <- nonempty_string(req_body_data[["label"]], "label")` |
| 197 |  |  |
| 198 | 2x | `pending <- data[["preparingDownloads"]]` |
| 199 | 2x | `if (is.null(pending)) {` |
| **200** | **!** | **`pending <- list()`** |
| 201 |  | `}` |
| 202 |  |  |
| 203 | 2x | `new_download_plan(` |
| 204 | 2x | `ready = plan_ready_downloads(` |
| 205 | 2x | `data[["availableDownloads"]],` |
| 206 | 2x | `products,` |
| 207 | 2x | `config` |
| 208 |  | `),` |
| 209 | 2x | `pending = pending,` |
| 210 | 2x | `completed = list(),` |
| 211 | 2x | `label = server_label` |
| 212 |  | `)` |
| 213 |  | `}` |
| 214 |  |  |
| 215 |  | *`#' Apply an M2M download-retrieve response to a download plan`* |
| 216 |  | *`#'`* |
| 217 |  | *``#' Moves newly available downloads from `pending` to `ready`.``* |
| 218 |  | *`#'`* |
| 219 |  | *``#' @param plan A `m2m_download_plan` object created by [m2m_download_plan()].``* |
| 220 |  | *``#' @param resp An `httr2_response` from `download-retrieve`.``* |
| 221 |  | *`#' @param products Selected product records from [m2m_select_products()].`* |
| 222 |  | *`#' @param config Configuration object from [m2m_config()].`* |
| 223 |  | *`#'`* |
| 224 |  | *``#' @return An updated `m2m_download_plan` object.``* |
| 225 |  | *`#' @export`* |
| 226 |  | `m2m_plan_update <- function(` |
| 227 |  | `plan,` |
| 228 |  | `resp,` |
| 229 |  | `products,` |
| 230 |  | `config = m2m_config()` |
| 231 |  | `) {` |
| 232 | 1x | `validate_download_plan(plan)` |
| 233 |  |  |
| 234 | 1x | `available <- m2m_data(resp)[["available"]]` |
| 235 | 1x | `if (length(plan$pending) == 0L \|\| length(available) == 0L) {` |
| **236** | **!** | **`return(plan)`** |
| 237 |  | `}` |
| 238 |  |  |
| 239 | 1x | `extract_download_ids <- function(records) {` |
| 240 | 2x | `purrr::map_chr(records, function(record) {` |
| 241 | 2x | `id <- record[["downloadId"]]` |
| 242 | 2x | `if (is.numeric(id) && length(id) == 1L && is.finite(id)) {` |
| **243** | **!** | **`id <- as.character(id)`** |
| 244 |  | `}` |
| 245 | 2x | `nonempty_string(id, "downloadId")` |
| 246 |  | `})` |
| 247 |  | `}` |
| 248 |  |  |
| 249 | 1x | `pending_ids <- extract_download_ids(plan$pending)` |
| 250 | 1x | `available_ids <- extract_download_ids(available)` |
| 251 |  |  |
| 252 |  | `if (` |
| 253 | 1x | `anyDuplicated(pending_ids) \|\|` |
| 254 | 1x | `anyDuplicated(available_ids[available_ids %in% pending_ids])` |
| 255 |  | `) {` |
| **256** | **!** | **`stop(`** |
| **257** | **!** | **`"Duplicate downloadId in pending or matching ready records.",`** |
| **258** | **!** | **`call. = FALSE`** |
| 259 |  | `)` |
| 260 |  | `}` |
| 261 |  |  |
| 262 | 1x | `indices <- match(pending_ids, available_ids)` |
| 263 | 1x | `is_ready <- !is.na(indices)` |
| 264 | 1x | `if (!any(is_ready)) {` |
| **265** | **!** | **`return(plan)`** |
| 266 |  | `}` |
| 267 |  |  |
| 268 | 1x | `ready_records <- purrr::map(which(is_ready), function(i) {` |
| 269 | 1x | `record <- available[[indices[[i]]]]` |
| 270 | 1x | `original <- plan$pending[[i]]` |
| 271 |  |  |
| 272 | 1x | `for (field in c("entityId", "productId")) {` |
| 273 | 2x | `old <- original[[field]]` |
| 274 | 2x | `new <- record[[field]]` |
| 275 | 2x | `if (!is.null(old) && !is.null(new) && !identical(old, new)) {` |
| **276** | **!** | **`stop(`** |
| **277** | **!** | **`"Conflicting ",`** |
| **278** | **!** | **`field,`** |
| **279** | **!** | **`" for downloadId ",`** |
| **280** | **!** | **`pending_ids[[i]],`** |
| **281** | **!** | **`call. = FALSE`** |
| 282 |  | `)` |
| 283 |  | `}` |
| 284 | 2x | `if (!(field %in% names(record)) && !is.null(old)) {` |
| 285 | 1x | `record[[field]] <- old` |
| 286 |  | `}` |
| 287 |  | `}` |
| 288 |  |  |
| 289 | 1x | `record` |
| 290 |  | `})` |
| 291 |  |  |
| 292 | 1x | `added <- plan_ready_downloads(ready_records, products, config)` |
| 293 | 1x | `assert_unique_paths(` |
| 294 | 1x | `c(plan$ready, added, plan$completed),` |
| 295 | 1x | `"Download paths collide with ready or completed jobs."` |
| 296 |  | `)` |
| 297 |  |  |
| 298 | 1x | `plan$ready <- c(plan$ready, added)` |
| 299 | 1x | `plan$pending <- plan$pending[!is_ready]` |
| 300 | 1x | `plan` |
| 301 |  | `}` |
| 302 |  |  |
| 303 |  | *`#' Derive a filename extension from a download URL or product downloadSystem`* |
| 304 |  | *`#'`* |
| 305 |  | *`#' Attempts to extract a known archive/raster extension from the signed URL path`* |
| 306 |  | *``#' first, then falls back to mapping `product$downloadSystem`.``* |
| 307 |  | *`#'`* |
| 308 |  | *`#' @param product Selected product option record.`* |
| 309 |  | *`#' @param url Optional download URL string.`* |
| 310 |  | *``#' @return Character scalar file extension including leading dot (e.g. `".zip"`).``* |
| 311 |  | *`#' @noRd`* |
| 312 |  | `get_download_extension <- function(product, url = NULL) {` |
| 313 |  | *`# 1. Try extracting an explicit file extension from the URL path (before ? or #)`* |
| 314 |  | `if (` |
| 315 | 4x | `!is.null(url) &&` |
| 316 | 4x | `is.character(url) &&` |
| 317 | 4x | `length(url) == 1L &&` |
| 318 | 4x | `nzchar(url)` |
| 319 |  | `) {` |
| 320 | 4x | `clean_path <- sub("[?#].*$", "", url)` |
| 321 | 4x | `url_base <- basename(clean_path)` |
| 322 | 4x | `ext_match <- regmatches(` |
| 323 | 4x | `url_base,` |
| 324 | 4x | `regexpr(` |
| 325 | 4x | `"\\.(tar\\.gz\|tgz\|tar\\.bz2\|tar\|zip\|tif\|tiff\|nc\|hdf\|h5\|jp2)$",` |
| 326 | 4x | `url_base,` |
| 327 | 4x | `ignore.case = TRUE` |
| 328 |  | `)` |
| 329 |  | `)` |
| 330 | 4x | `if (length(ext_match) == 1L && nzchar(ext_match)) {` |
| 331 | 3x | `return(tolower(ext_match))` |
| 332 |  | `}` |
| 333 |  | `}` |
| 334 |  |  |
| 335 |  | *`# 2. Fall back to product$downloadSystem mapping across USGS collections`* |
| 336 | 1x | `system <- tolower(trimws(product$downloadSystem %\|\|% ""))` |
| 337 |  |  |
| 338 | 1x | `if (system %in% c("ls_zip", "dds", "dds_ms", "zip")) {` |
| **339** | **!** | **`return(".zip")`** |
| 340 |  | `}` |
| 341 | 1x | `if (system %in% c("tgz", "tar.gz", "ls_tar", "dds_tar")) {` |
| **342** | **!** | **`return(".tar.gz")`** |
| 343 |  | `}` |
| 344 | 1x | `if (system %in% c("tar", "folder")) {` |
| 345 | 1x | `return(".tar")` |
| 346 |  | `}` |
| **347** | **!** | **`if (system %in% c("tif", "tiff", "geotiff", "cog")) {`** |
| **348** | **!** | **`return(".tif")`** |
| 349 |  | `}` |
| 350 |  |  |
| **351** | **!** | **`stop(`** |
| **352** | **!** | **`"No filename extension defined for download system: '",`** |
| **353** | **!** | **`product$downloadSystem %\|\|% "NULL",`** |
| 354 |  | `"'.",` |
| **355** | **!** | **`call. = FALSE`** |
| 356 |  | `)` |
| 357 |  | `}` |
| 358 |  |  |
| 359 |  | *`#' Derive and validate unique filenames for ready M2M downloads`* |
| 360 |  | *`#' @noRd`* |
| 361 |  | `build_download_filenames <- function(downloads, products) {` |
| 362 | 3x | `if (length(downloads) == 0L) {` |
| **363** | **!** | **`return(character())`** |
| 364 |  | `}` |
| 365 |  |  |
| 366 | 3x | `product_entity_ids <- purrr::map_chr(products, function(product) {` |
| 367 | 5x | `nonempty_string(product[["entityId"]], "Selected product entityId")` |
| 368 |  | `})` |
| 369 | 3x | `if (anyDuplicated(product_entity_ids)) {` |
| **370** | **!** | **`stop("Selected products must have unique entityIds.", call. = FALSE)`** |
| 371 |  | `}` |
| 372 |  |  |
| 373 | 3x | `product_ids <- purrr::map_chr(products, function(product) {` |
| 374 | 5x | `nonempty_string(product[["id"]], "Selected product id")` |
| 375 |  | `})` |
| 376 | 3x | `download_entity_ids <- purrr::map_chr(downloads, function(download) {` |
| 377 | 4x | `nonempty_string(download[["entityId"]], "Download entityId")` |
| 378 |  | `})` |
| 379 | 3x | `if (anyDuplicated(download_entity_ids)) {` |
| **380** | **!** | **`stop(`** |
| **381** | **!** | **`"Ready download records must have unique entityIds.",`** |
| **382** | **!** | **`call. = FALSE`** |
| 383 |  | `)` |
| 384 |  | `}` |
| 385 |  |  |
| 386 | 3x | `indices <- match(download_entity_ids, product_entity_ids)` |
| 387 | 3x | `if (anyNA(indices)) {` |
| **388** | **!** | **`stop(`** |
| **389** | **!** | **`"No selected product for download entityId(s): ",`** |
| **390** | **!** | **`paste(download_entity_ids[is.na(indices)], collapse = ", "),`** |
| **391** | **!** | **`call. = FALSE`** |
| 392 |  | `)` |
| 393 |  | `}` |
| 394 |  |  |
| 395 | 3x | `filenames <- purrr::map_chr(seq_along(downloads), function(i) {` |
| 396 | 4x | `download <- downloads[[i]]` |
| 397 | 4x | `product <- products[[indices[[i]]]]` |
| 398 |  |  |
| 399 | 4x | `if ("productId" %in% names(download)) {` |
| 400 | 4x | `returned_id <- nonempty_string(` |
| 401 | 4x | `download[["productId"]],` |
| 402 | 4x | `"Download productId"` |
| 403 |  | `)` |
| 404 | 4x | `if (!identical(returned_id, product_ids[[indices[[i]]]])) {` |
| **405** | **!** | **`stop(`** |
| **406** | **!** | **`"Download productId does not match selected product for entityId: ",`** |
| **407** | **!** | **`download_entity_ids[[i]],`** |
| **408** | **!** | **`call. = FALSE`** |
| 409 |  | `)` |
| 410 |  | `}` |
| 411 |  | `}` |
| 412 |  |  |
| 413 | 4x | `if (!is.null(product[["downloadName"]])) {` |
| **414** | **!** | **`return(nonempty_string(product[["downloadName"]], "downloadName"))`** |
| 415 |  | `}` |
| 416 |  |  |
| 417 | 4x | `display_id <- nonempty_string(product[["displayId"]], "displayId")` |
| 418 | 4x | `ext <- get_download_extension(product, url = download[["url"]])` |
| 419 |  |  |
| 420 |  | *`# Avoid doubling the extension if displayId already ends with it`* |
| 421 | 4x | `if (endsWith(tolower(display_id), tolower(ext))) {` |
| **422** | **!** | **`display_id`** |
| 423 |  | `} else {` |
| 424 | 4x | `paste0(display_id, ext)` |
| 425 |  | `}` |
| 426 |  | `})` |
| 427 |  |  |
| 428 | 3x | `if (anyDuplicated(tolower(filenames))) {` |
| **429** | **!** | **`stop(`** |
| **430** | **!** | **`"Download filenames collide when compared case-insensitively.",`** |
| **431** | **!** | **`call. = FALSE`** |
| 432 |  | `)` |
| 433 |  | `}` |
| 434 |  |  |
| 435 | 3x | `filenames` |
| 436 |  | `}` |
| 437 |  |  |
| 438 |  | *`#' Convert ready M2M download records into m2m_download_job() entries`* |
| 439 |  | *`#' @noRd`* |
| 440 |  | `plan_ready_downloads <- function(downloads, products, config) {` |
| 441 | 3x | `if (length(downloads) == 0L) {` |
| **442** | **!** | **`return(list())`** |
| 443 |  | `}` |
| 444 | 3x | `if (!is.null(downloads[["url"]])) {` |
| **445** | **!** | **`downloads <- list(downloads)`** |
| 446 |  | `}` |
| 447 |  |  |
| 448 | 3x | `filenames <- build_download_filenames(downloads, products)` |
| 449 |  |  |
| 450 | 3x | `purrr::map2(downloads, filenames, function(download, filename) {` |
| 451 | 4x | `m2m_download_job(` |
| 452 | 4x | `url = download[["url"]],` |
| 453 | 4x | `filename = filename,` |
| 454 | 4x | `config = config,` |
| 455 | 4x | `download_id = download[["downloadId"]],` |
| 456 | 4x | `entity_id = download[["entityId"]],` |
| 457 | 4x | `product_id = download[["productId"]]` |
| 458 |  | `)` |
| 459 |  | `})` |
| 460 |  | `}` |

## R/m2m-scenes.r

| Line | Coverage | Source |
| ---: | :--- | :--- |
| 1 |  | *`#' Convert an AOI input into an M2M spatialFilter`* |
| 2 |  | *`#'`* |
| 3 |  | *``#' Accepts a `terra::SpatVector`, an `sf`/`sfc` object, a native GeoJSON``* |
| 4 |  | *``#' geometry list, or `NULL`.``* |
| 5 |  | *`#'`* |
| 6 |  | *``#' @param aoi Spatial object, GeoJSON geometry list, or `NULL`.``* |
| 7 |  | *`#'`* |
| 8 |  | *``#' @return An M2M spatialFilter list, or `NULL`.``* |
| 9 |  | *`#' @noRd`* |
| 10 |  | `to_spatial_filter <- function(aoi) {` |
| 11 | 3x | `if (is.null(aoi)) {` |
| **12** | **!** | **`return(NULL)`** |
| 13 |  | `}` |
| 14 |  |  |
| 15 |  | *`# 1. Native GeoJSON geometry list: list(type = "Polygon", coordinates = ...)`* |
| 16 | 3x | `if (is.list(aoi) && "type" %in% names(aoi)) {` |
| 17 | 3x | `return(list(` |
| 18 | 3x | `filterType = "geojson",` |
| 19 | 3x | `geoJson = aoi` |
| 20 |  | `))` |
| 21 |  | `}` |
| 22 |  |  |
| 23 |  | *`# 2. sf / sfc: convert to terra SpatVector for uniform handling`* |
| **24** | **!** | **`if (inherits(aoi, c("sf", "sfc"))) {`** |
| **25** | **!** | **`aoi <- terra::vect(aoi)`** |
| 26 |  | `}` |
| 27 |  |  |
| 28 |  | *`# 3. SpatVector: reproject to WGS84 if needed and extract coordinates`* |
| **29** | **!** | **`if (inherits(aoi, "SpatVector")) {`** |
| **30** | **!** | **`if (!terra::is.lonlat(aoi)) {`** |
| **31** | **!** | **`aoi <- terra::project(aoi, "EPSG:4326")`** |
| 32 |  | `}` |
| **33** | **!** | **`coords <- terra::crds(aoi)`** |
| **34** | **!** | **`return(list(`** |
| **35** | **!** | **`filterType = "geojson",`** |
| **36** | **!** | **`geoJson = list(type = "Polygon", coordinates = list(coords))`** |
| 37 |  | `))` |
| 38 |  | `}` |
| 39 |  |  |
| **40** | **!** | **`stop(`** |
| **41** | **!** | **`"'aoi' must be a SpatVector, sf object, GeoJSON list, or NULL.",`** |
| **42** | **!** | **`call. = FALSE`** |
| 43 |  | `)` |
| 44 |  | `}` |
| 45 |  |  |
| 46 |  | *`#' Build a paginated M2M scene-search request`* |
| 47 |  | *`#'`* |
| 48 |  | *`#' Constructs a request for one page of scene discovery results.`* |
| 49 |  | *``#' Pass [m2m_next_scene_req()] as `next_req` to [httr2::req_perform_iterative()]``* |
| 50 |  | *`#' to fetch all pages.`* |
| 51 |  | *`#'`* |
| 52 |  | *`#' @inheritParams m2m_request`* |
| 53 |  | *``#' @param aoi Optional Area of Interest. Can be a `terra::SpatVector`, an `sf```* |
| 54 |  | *``#'   polygon, a GeoJSON geometry list, or `NULL` (for attribute-only search).``* |
| 55 |  | *``#' @param dataset_name M2M dataset identifier (e.g., `"landsat_ot_c2_l2"`).``* |
| 56 |  | *``#' @param start_date,end_date Acquisition date bounds formatted as `"YYYY-MM-DD"`.``* |
| 57 |  | *``#' @param max_cloud Optional maximum cloud cover percentage (`0` to `100`).``* |
| 58 |  | *`#' @param page_size Maximum number of scenes per page.`* |
| 59 |  | *`#' @param starting_number One-based starting record offset.`* |
| 60 |  | *`#'`* |
| 61 |  | *``#' @return An [httr2::request()] object carrying an `m2m_starting_number` attribute.``* |
| 62 |  | *`#' @export`* |
| 63 |  | `m2m_search_scenes <- function(` |
| 64 |  | `session,` |
| 65 |  | `aoi = NULL,` |
| 66 |  | `dataset_name,` |
| 67 |  | `start_date,` |
| 68 |  | `end_date,` |
| 69 |  | `max_cloud = NULL,` |
| 70 |  | `page_size = 100L,` |
| 71 |  | `starting_number = 1L,` |
| 72 |  | `config = m2m_config()` |
| 73 |  | `) {` |
| 74 | 3x | `scene_filter <- list(` |
| 75 | 3x | `acquisitionFilter = list(` |
| 76 | 3x | `start = nonempty_string(start_date, "start_date"),` |
| 77 | 3x | `end = nonempty_string(end_date, "end_date")` |
| 78 |  | `)` |
| 79 |  | `)` |
| 80 |  |  |
| 81 | 3x | `spatial_filter <- to_spatial_filter(aoi)` |
| 82 | 3x | `if (!is.null(spatial_filter)) {` |
| 83 | 3x | `scene_filter$spatialFilter <- spatial_filter` |
| 84 |  | `}` |
| 85 |  |  |
| 86 | 3x | `if (!is.null(max_cloud)) {` |
| **87** | **!** | **`scene_filter$cloudCoverFilter <- list(min = 0, max = max_cloud)`** |
| 88 |  | `}` |
| 89 |  |  |
| 90 | 3x | `req <- m2m_request(` |
| 91 | 3x | `endpoint = "scene-search",` |
| 92 | 3x | `body = list(` |
| 93 | 3x | `datasetName = nonempty_string(dataset_name, "dataset_name"),` |
| 94 | 3x | `maxResults = page_size,` |
| 95 | 3x | `startingNumber = starting_number,` |
| 96 | 3x | `sceneFilter = scene_filter` |
| 97 |  | `),` |
| 98 | 3x | `session = session,` |
| 99 | 3x | `config = config` |
| 100 |  | `)` |
| 101 |  |  |
| 102 | 3x | `attr(req, "m2m_starting_number") <- starting_number` |
| 103 | 3x | `req` |
| 104 |  | `}` |
| 105 |  |  |
| 106 |  | *`#' Build the next page request for M2M scene search`* |
| 107 |  | *`#'`* |
| 108 |  | *``#' Intended to be passed directly as `next_req` to``* |
| 109 |  | *`#' [httr2::req_perform_iterative()].`* |
| 110 |  | *`#'`* |
| 111 |  | *``#' @param resp Previous `httr2_response` from `scene-search`.``* |
| 112 |  | *``#' @param req Previous `httr2_request` created by [m2m_search_scenes()].``* |
| 113 |  | *`#'`* |
| 114 |  | *``#' @return An updated [httr2::request()] for the next page, or `NULL` when``* |
| 115 |  | *`#'   pagination is complete.`* |
| 116 |  | *`#' @export`* |
| 117 |  | `m2m_next_scene_req <- function(resp, req) {` |
| 118 | 4x | `starting_number <- attr(req, "m2m_starting_number", exact = TRUE)` |
| 119 |  |  |
| 120 | 4x | `if (is.null(starting_number)) {` |
| **121** | **!** | **`stop(`** |
| **122** | **!** | **`"Build the initial request with m2m_search_scenes().",`** |
| **123** | **!** | **`call. = FALSE`** |
| 124 |  | `)` |
| 125 |  | `}` |
| 126 |  |  |
| 127 | 4x | `next_start <- next_scene_start(resp, starting_number)` |
| 128 | 4x | `if (is.null(next_start)) {` |
| 129 | 2x | `return(NULL)` |
| 130 |  | `}` |
| 131 |  |  |
| 132 | 2x | `req <- httr2::req_body_json_modify(req, startingNumber = next_start)` |
| 133 | 2x | `attr(req, "m2m_starting_number") <- next_start` |
| 134 | 2x | `req` |
| 135 |  | `}` |
| 136 |  |  |
| 137 |  |  |
| 138 |  | *`#' Compute the next one-based offset, or NULL on the last page`* |
| 139 |  | *`#' @noRd`* |
| 140 |  | `next_scene_start <- function(resp, starting_number) {` |
| 141 | 4x | `page <- m2m_data(resp)` |
| 142 | 4x | `returned <- page[["recordsReturned"]]` |
| 143 | 4x | `total <- page[["totalHits"]]` |
| 144 |  |  |
| 145 | 4x | `if (!is_nonneg_int(returned) \|\| !is_nonneg_int(total)) {` |
| **146** | **!** | **`stop(`** |
| **147** | **!** | **`"Scene response has invalid or missing pagination counts.",`** |
| **148** | **!** | **`call. = FALSE`** |
| 149 |  | `)` |
| 150 |  | `}` |
| 151 |  |  |
| 152 | 4x | `next_start <- as.double(starting_number) + returned` |
| 153 | 2x | `if (returned == 0 \|\| next_start > total) NULL else next_start` |
| 154 |  | `}` |
| 155 |  |  |
| 156 |  |  |
| 157 |  | *`#' Extract scene records from an M2M response`* |
| 158 |  | *`#'`* |
| 159 |  | *``#' Extracts the list of scene records from either a paginated `scene-search```* |
| 160 |  | *``#' response or a single-record `scene-metadata` response.``* |
| 161 |  | *`#'`* |
| 162 |  | *``#' @param resp An `httr2_response` object returned by an M2M request.``* |
| 163 |  | *`#'`* |
| 164 |  | *`#' @return A list of scene record lists.`* |
| 165 |  | *`#' @export`* |
| 166 |  | `m2m_scene_records <- function(resp) {` |
| 167 | 4x | `data <- m2m_data(resp)` |
| 168 |  |  |
| 169 | 4x | `if ("results" %in% names(data)) {` |
| 170 |  | *`# Case 1: scene-search response`* |
| **171** | **!** | **`if (is.null(data$results)) list() else data$results`** |
| 172 | 2x | `} else if ("entityId" %in% names(data)) {` |
| 173 |  | *`# Case 2: scene-metadata response`* |
| 174 | 2x | `list(data)` |
| 175 |  | `} else {` |
| 176 |  | *`# Case 3: Unrecognized payload structure`* |
| **177** | **!** | **`stop(`** |
| **178** | **!** | **`"Unrecognized M2M response payload structure. ",`** |
| **179** | **!** | **`"Expected fields 'results' (search) or 'entityId' (metadata). ",`** |
| **180** | **!** | **`"Found fields: ",`** |
| **181** | **!** | **`paste(encodeString(names(data)), collapse = ", "),`** |
| **182** | **!** | **`call. = FALSE`** |
| 183 |  | `)` |
| 184 |  | `}` |
| 185 |  | `}` |
| 186 |  |  |
| 187 |  |  |
| 188 |  | *`#' Build an M2M scene-metadata request`* |
| 189 |  | *`#'`* |
| 190 |  | *`#' @inheritParams m2m_request`* |
| 191 |  | *`#' @param dataset_name M2M dataset identifier (e.g., "landsat_ot_c2_l2").`* |
| 192 |  | *`#' @param entity_id Character scalar USGS entity ID.`* |
| 193 |  | *`#'`* |
| 194 |  | *`#' @return An [httr2::request()] object.`* |
| 195 |  | *`#' @export`* |
| 196 |  | `m2m_scene_metadata <- function(` |
| 197 |  | `session,` |
| 198 |  | `dataset_name,` |
| 199 |  | `entity_id,` |
| 200 |  | `config = m2m_config()` |
| 201 |  | `) {` |
| 202 | 2x | `m2m_request(` |
| 203 | 2x | `endpoint = "scene-metadata",` |
| 204 | 2x | `body = list(` |
| 205 | 2x | `datasetName = nonempty_string(dataset_name, "dataset_name"),` |
| 206 | 2x | `entityId = nonempty_string(entity_id, "entity_id")` |
| 207 |  | `),` |
| 208 | 2x | `session = session,` |
| 209 | 2x | `config = config` |
| 210 |  | `)` |
| 211 |  | `}` |

## R/utils.r

| Line | Coverage | Source |
| ---: | :--- | :--- |
| 1 |  | *`#' Assert a nonblank character scalar`* |
| 2 |  | *`#' @noRd`* |
| 3 |  | `nonempty_string <- function(x, field) {` |
| 4 |  | `if (` |
| 5 | 169x | `!is.character(x) \|\|` |
| 6 | 169x | `length(x) != 1L \|\|` |
| 7 | 169x | `is.na(x) \|\|` |
| 8 | 169x | `!nzchar(trimws(x))` |
| 9 |  | `) {` |
| 10 | 2x | `stop(field, " must be a nonblank character scalar.", call. = FALSE)` |
| 11 |  | `}` |
| 12 | 167x | `x` |
| 13 |  | `}` |
| 14 |  |  |
| 15 |  | *`#' Assert a nonnegative integer-valued numeric scalar`* |
| 16 |  | *`#' @noRd`* |
| 17 |  | `is_nonneg_int <- function(x) {` |
| 18 | 8x | `is.numeric(x) &&` |
| 19 | 8x | `length(x) == 1L &&` |
| 20 | 8x | `is.finite(x) &&` |
| 21 | 8x | `x >= 0 &&` |
| 22 | 8x | `x == floor(x)` |
| 23 |  | `}` |
| 24 |  |  |
| 25 |  | *`#' Read the USGS ERS username from the environment`* |
| 26 |  | *`#' @noRd`* |
| 27 |  | `m2m_username <- function() {` |
| **28** | **!** | **`nonempty_string(Sys.getenv("USGS_M2M_USERNAME"), "USGS_M2M_USERNAME")`** |
| 29 |  | `}` |
| 30 |  |  |
| 31 |  | *`#' Read the USGS M2M token from the environment`* |
| 32 |  | *`#' @noRd`* |
| 33 |  | `m2m_token <- function() {` |
| **34** | **!** | **`nonempty_string(Sys.getenv("USGS_M2M_TOKEN"), "USGS_M2M_TOKEN")`** |
| 35 |  | `}` |
| 36 |  |  |
| 37 |  |  |
| 38 |  | *`#' Validate API base origin and join a relative endpoint`* |
| 39 |  | *`#'`* |
| 40 |  | *`#' Checks the origin before constructing any request that will carry`* |
| 41 |  | *`#' credentials.`* |
| 42 |  | *`#' @noRd`* |
| 43 |  | `api_endpoint_url <- function(endpoint, config, host) {` |
| 44 | 9x | `base <- nonempty_string(config[["api_base"]], "config$api_base")` |
| 45 | 9x | `endpoint <- nonempty_string(endpoint, "API endpoint")` |
| 46 | 9x | `origin <- paste0("https://", host)` |
| 47 | 9x | `base <- paste0(sub("/+$", "", base), "/")` |
| 48 |  |  |
| 49 |  | `if (` |
| 50 | 9x | `!startsWith(tolower(base), paste0(origin, "/")) \|\|` |
| 51 | 9x | `grepl("[[:space:]?#]", base) \|\|` |
| 52 | 9x | `grepl("\\", base, fixed = TRUE)` |
| 53 |  | `) {` |
| 54 | 1x | `stop(` |
| 55 | 1x | `"config$api_base must be an API base URL under ",` |
| 56 | 1x | `origin,` |
| 57 |  | `".",` |
| 58 | 1x | `call. = FALSE` |
| 59 |  | `)` |
| 60 |  | `}` |
| 61 |  | `if (` |
| 62 | 8x | `startsWith(endpoint, "/") \|\| grepl("\\", endpoint, fixed = TRUE)` |
| 63 |  | `) {` |
| **64** | **!** | **`stop(`** |
| **65** | **!** | **`"API endpoint must be a relative path without a leading slash.",`** |
| **66** | **!** | **`call. = FALSE`** |
| 67 |  | `)` |
| 68 |  | `}` |
| 69 |  |  |
| 70 | 8x | `paste0(base, endpoint)` |
| 71 |  | `}` |
| 72 |  |  |
| 73 |  | *`#' Check that download paths do not collide case-insensitively`* |
| 74 |  | *`#' @noRd`* |
| 75 |  | `assert_unique_paths <- function(jobs, msg) {` |
| 76 | 1x | `paths <- purrr::map_chr(jobs, "path")` |
| 77 | 1x | `if (anyDuplicated(tolower(paths))) {` |
| **78** | **!** | **`stop(msg, call. = FALSE)`** |
| 79 |  | `}` |
| 80 | 1x | `invisible(paths)` |
| 81 |  | `}` |
