# Scene Discovery and Download Planning with erosinr

This vignette demonstrates the core workflow for discovering satellite
scenes and managing product downloads using `erosinr` and the USGS
Machine-to-Machine (M2M) API.

The workflow follows a Sans-I/O pattern: functions construct `httr2`
request objects and parse response structures, leaving execution
([`req_perform()`](https://httr2.r-lib.org/reference/req_perform.html))
in the user’s control.

------------------------------------------------------------------------

## 1. Prerequisites and Authentication

Load `erosinr` and its core dependencies:

``` r

library(erosinr)
library(httr2)
library(terra)
```

Authentication relies on credentials stored in your environment
(typically set in your `.Renviron` file):

``` bash
USGS_M2M_USERNAME=your_username
USGS_M2M_TOKEN=your_64_character_application_token
```

Initialize your configuration object and obtain a session token:

``` r

# Define configuration with project-specific settings using a temporary directory
cfg <- m2m_config(
  download_dir = file.path(tempdir(), "landsat_bundles"),
  user_agent = "erosinr-quickstart"
)

# Authenticate against the login-token endpoint
session <- m2m_login(cfg) |>
  req_perform() |>
  m2m_data()
```

The resulting `session` token is retained in memory and passed
explicitly to downstream request builders.

------------------------------------------------------------------------

## 2. Defining an Area of Interest and Searching Scenes

Define your spatial extent using `terra` and extract the coordinates
required by the M2M search schema:

``` r

# Bounding polygon for Hood River, OR
aoi_vect <- terra::as.polygons(
  terra::ext(-121.515, -121.498, 45.711, 45.724),
  crs = "EPSG:4326"
)

# Build and execute a paginated scene search
# For this demo, we constrain to a narrow two-week window and page_size = 3
scene_pages <- m2m_search_scenes(
  session = session,
  aoi = aoi_vect,
  dataset_name = "landsat_ot_c2_l2",
  start_date = "2024-08-01",
  end_date = "2024-08-15",
  max_cloud = 10,
  page_size = 3L,
  config = cfg
) |>
  req_perform_iterative(next_req = m2m_next_scene_req, max_reqs = 1L)

# Extract discovered scene records
records <- purrr::list_flatten(purrr::map(scene_pages, m2m_scene_records))
scene_ids <- purrr::map_chr(records, "displayId")
print(scene_ids)
#> [1] "LC08_L2SP_045028_20240811_20240815_02_T1"
#> [2] "LC09_L2SP_046028_20240810_20240811_02_T1"
```

------------------------------------------------------------------------

## 3. Product Selection

After discovering candidate scenes, query M2M for available download
packages and select the desired product:

``` r

# Query available download options for all discovered scenes
opts_resp <- m2m_download_options(
  session = session,
  scene_responses = scene_pages,
  dataset_name = "landsat_ot_c2_l2",
  config = cfg
) |>
  req_perform()

# Select the complete Level-2 Product Bundle
selected_products <- m2m_select_products(
  opts_resp,
  product_name = "Landsat Collection 2 Level-2 Product Bundle"
)
```

[`m2m_select_products()`](https://hydroecology.net/erosinr/reference/m2m_select_products.md)
ensures exactly one unique product entry per scene entity ID and
validates that each selected product is marked available by the server.

------------------------------------------------------------------------

## 4. Managing the Download Plan

`erosinr` uses an S3 class, `m2m_download_plan`, to track files across
three lifecycle states:

- `ready`: Items with direct URLs and destination file paths prepared
  for transfer.
- `pending`: Items queued by USGS (`preparingDownloads`) that require
  polling before URLs become available.
- `completed`: Verified files present on disk.

### Initializing the Plan

Submit the download request and parse the response into a plan:

``` r

dl_req <- m2m_request_downloads(
  session = session,
  products = selected_products,
  label = "hood-river-quickstart",
  config = cfg
)
dl_resp <- req_perform(dl_req)

plan <- m2m_download_plan(dl_resp, selected_products, config = cfg)
print(plan)
#> <m2m_download_plan [hood-river-quickstart]>
#>   ready: 2 | pending: 0 | completed: 0
```

### Inspecting Download Jobs

Each entry in `plan$ready` contains an unauthenticated `httr2_request`,
destination file path, and product identifier:

``` r

str(plan$ready[[1L]])
#> List of 3
#>  $ download_id: int 1075360817
#>  $ request    :List of 8
#>   ..$ url     : chr "https://landsatlook.usgs.gov/gen-bundle?landsat_product_id=LC08_L2SP_045028_20240811_20240815_02_T1&requestSign"| __truncated__
#>   ..$ method  : NULL
#>   ..$ headers : list()
#>   ..$ body    : NULL
#>   ..$ fields  : list()
#>   ..$ options :List of 1
#>   .. ..$ useragent: chr "erosinr-quickstart"
#>   ..$ policies: list()
#>   ..$ state   :<environment: 0x0000019f42c4ff58> 
#>   ..- attr(*, "class")= chr "httr2_request"
#>  $ path       : chr "C:\\Users\\G2ECHMCK\\AppData\\Local\\Temp\\1\\RtmpA7NSH5/landsat_bundles/LC08_L2SP_045028_20240811_20240815_02_T1.zip"
```

Because these job requests are unauthenticated file requests (separate
from M2M API requests), they can be passed directly to standard transfer
utilities (such as
[`req_perform()`](https://httr2.r-lib.org/reference/req_perform.html) or
[`req_perform_parallel()`](https://httr2.r-lib.org/reference/req_perform_parallel.html))
in any downstream workflow or workflow management framework.

### Reconciling Existing Local Files

To avoid redundant downloads, reconcile the plan against any matching
files already verified on disk:

``` r

existing_files <- list.files(
  cfg$download_dir,
  pattern = "\\.(tar|zip)$",
  full.names = TRUE
)

if (length(existing_files) > 0L) {
  plan <- m2m_plan_reconcile(plan, existing_files)
  print(plan)
}
```

Verified files are automatically moved from `ready` to `completed`.

### Polling Pending Downloads

If any products return in `plan$pending`, poll using
[`m2m_retrieve_downloads()`](https://hydroecology.net/erosinr/reference/m2m_retrieve_downloads.md)
until they become ready:

``` r

if (length(plan$pending) > 0L) {
  retrieve_resp <- m2m_retrieve_downloads(
    session = session,
    plan = plan,
    config = cfg
  ) |>
    req_perform()

  plan <- m2m_plan_update(plan, retrieve_resp, selected_products, config = cfg)
}
```

### Executing and Verifying Downloads

Execute the ready requests to download the files to disk, then verify
the transfers:

``` r

dir.create(cfg$download_dir, recursive = TRUE, showWarnings = FALSE)

# Execute each ready download job to its destination path
responses <- purrr::map(plan$ready, function(job) {
  req_perform(job$request, path = job$path)
})

# m2m_plan_complete() validates HTTP 200 status and non-empty file size
plan <- m2m_plan_complete(plan, responses)
print(plan)
#> <m2m_download_plan [hood-river-quickstart]>
#>   ready: 0 | pending: 0 | completed: 2
```

Successful downloads transition to `completed`, while any failed jobs
remain in `ready` for subsequent retries.

------------------------------------------------------------------------

## 5. Ending the Session

Close the authenticated session when tasks are complete:

``` r

m2m_logout(session, cfg) |>
  req_perform()
#> <httr2_response>
#> POST https://m2m.cr.usgs.gov/api/api/json/stable/logout
#> Status: 200 OK
#> Content-Type: application/json
#> Body: In memory (125 bytes)
```

------------------------------------------------------------------------

## Summary of Core Functions

| Function | Role |
|:---|:---|
| [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md) | Defines API base URLs, local download paths, and client headers. |
| [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md) / [`m2m_logout()`](https://hydroecology.net/erosinr/reference/m2m_logout.md) | Manages session lifecycle. |
| [`m2m_search_scenes()`](https://hydroecology.net/erosinr/reference/m2m_search_scenes.md) / [`m2m_next_scene_req()`](https://hydroecology.net/erosinr/reference/m2m_next_scene_req.md) | Handles paginated scene discovery over spatial and temporal filters. |
| [`m2m_download_options()`](https://hydroecology.net/erosinr/reference/m2m_download_options.md) / [`m2m_select_products()`](https://hydroecology.net/erosinr/reference/m2m_select_products.md) | Discovers and filters available product archives. |
| [`m2m_download_plan()`](https://hydroecology.net/erosinr/reference/m2m_download_plan.md) | Initializes the download tracking plan (`ready`, `pending`, `completed`). |
| [`m2m_plan_reconcile()`](https://hydroecology.net/erosinr/reference/m2m_plan_reconcile.md) | Updates plan status using verified files already present on disk. |
| [`m2m_retrieve_downloads()`](https://hydroecology.net/erosinr/reference/m2m_retrieve_downloads.md) / [`m2m_plan_update()`](https://hydroecology.net/erosinr/reference/m2m_plan_update.md) | Polls and updates queued or preparing items. |
| [`m2m_plan_complete()`](https://hydroecology.net/erosinr/reference/m2m_plan_complete.md) | Validates completed downloads and updates queue states. |
