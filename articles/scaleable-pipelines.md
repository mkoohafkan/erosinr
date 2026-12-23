# Large-Scale Acquisition Pipelines with targets and erosinr

## Introduction

Acquiring satellite imagery across multi-year time series or regional
spatial extents introduces several operational challenges:

- **Transient Network Errors:** Intermittent socket timeouts and gateway
  drops occur frequently over long acquisition runs. An error on scene
  85 should not discard data or restart the pipeline from scene 1.
- **Large Query Payloads:** Querying years of metadata in a single API
  call creates large pagination chains prone to gateway timeouts.
- **Credential Protection:** Authentication tokens must remain strictly
  in memory and should not be serialized to disk inside cached workflow
  objects.
- **URL Signature Expiry:** Pre-signed cloud storage download URLs carry
  cryptographic signatures that expire within hours. Branching on
  temporary URLs causes stale-link errors when resuming a pipeline
  later.
- **Spatial Tracking:** Spatial raster files on disk must be verified
  and tracked so downstream calculations rerun only when upstream data
  changes.

The [`targets`](https://cran.r-project.org/package=targets) package (see
the [User Manual](https://books.ropensci.org/targets/)) coordinates
these concerns through dependency tracking and dynamic branching. Paired
with [`geotargets`](https://cran.r-project.org/package=geotargets) for
native spatial raster caching and
[`crew`](https://cran.r-project.org/package=crew) for background worker
management, `erosinr` functions can be composed into resilient,
automated data acquisition and analysis pipelines.

------------------------------------------------------------------------

## Pipeline Architecture

To balance API load and support reliable recovery, the pipeline
separates **stable metadata discovery** from **on-demand raster
ingestion**:

1.  **Temporal Partitioning (Branch Level 1):** Divides the multi-year
    study period into yearly or seasonal intervals to keep search
    payloads small and bounded.
2.  **Stable Scene Extraction:** Collapses discovered scene records into
    a list of permanent Landsat Product IDs (`scene_ids`).
3.  **On-Demand Band Ingestion (Branch Level 2):** Branches dynamically
    across each `scene_id`. Each branch requests fresh download URLs for
    that scene and streams the band rasters directly into a local,
    tracked `geotargets` cube.
4.  **Downstream Analysis (Branch Level 3):** Standard `targets`
    branches execute local analytical operations (such as NDWI
    calculation) directly against the cached raster cubes without
    triggering network calls.

&nbsp;

                      ┌───────────────────────┐
                      │       aoi_vect        │  (Study area polygon)
                      └──────────┬────────────┘
                                 │
                                 ▼
                      ┌───────────────────────┐
                      │    date_intervals     │  (e.g., 2021, 2022, 2023, 2024)
                      └──────────┬────────────┘
                                 │
                                 ▼  Branch Level 1 (pattern = map(date_intervals))
      ┌─────────────────────────────────────────────────────────────────────────┐
      │                            interval_scenes                              │
      │                                                                         │
      │  Branch 1 (2021) ──► Query M2M scenes ──► Extract scene IDs             │
      │  Branch 2 (2022) ──► Query M2M scenes ──► Extract scene IDs             │
      │  Branch 3 (2023) ──► Query M2M scenes ──► Extract scene IDs             │
      │  Branch 4 (2024) ──► Query M2M scenes ──► Extract scene IDs             │
      └──────────────────────────┬──────────────────────────────────────────────┘
                                 │
                                 ▼  Combine unique IDs (all_scene_ids)
                                 │
                                 ▼  Branch Level 2 (pattern = map(all_scene_ids))
      ┌─────────────────────────────────────────────────────────────────────────┐
      │                               scene_cubes                               │
      │                                                                         │
      │   Branch 1 (Scene 1) ──► Fetch fresh URLs ──► Stream & Crop             │
      │   Branch 2 (Scene 2) ──► Fetch fresh URLs ──► Stream & Crop             │
      │   Branch 3 (Scene 3) ──► Fetch fresh URLs ──► Stream & Crop             │
      │   Branch 4 (Scene 4) ──► Fetch fresh URLs ──► Stream & Crop             │
      │   ...                                                                   │
      └──────────────────────────┬──────────────────────────────────────────────┘
                                 │
                                 ▼  Branch Level 3 (pattern = map(scene_cubes))
      ┌─────────────────────────────────────────────────────────────────────────┐
      │                               ndwi_cubes                                │
      │                                                                         │
      │   Branch 1 (Scene 1) ──► Compute NDWI locally                           │
      │   Branch 2 (Scene 2) ──► Compute NDWI locally                           │
      │   Branch 3 (Scene 3) ──► Compute NDWI locally                           │
      │   Branch 4 (Scene 4) ──► Compute NDWI locally                           │
      │   ...                                                                   │
      └─────────────────────────────────────────────────────────────────────────┘

------------------------------------------------------------------------

## 1. Defining Pipeline Functions (`R/pipeline_functions.R`)

In `targets`, execution logic is organized into modular functions saved
in the `R/` directory.

### Interval Scene Discovery

This function searches the M2M catalog for a specific temporal window.
Credentials and session tokens are scoped strictly inside the function
call:

``` r

#' Discover scenes for a specific temporal interval
#'
#' Scopes authentication in memory and returns a list of scene records.
fetch_interval_scenes <- function(aoi_vect, start_date, end_date, max_cloud = 15) {
  cfg <- erosinr::m2m_config(user_agent = "erosinr-pipeline")

  # 1. Authenticate (session token remains strictly in memory)
  session <- erosinr::m2m_login(cfg) |> 
    httr2::req_perform() |> 
    erosinr::m2m_data()

  on.exit(
    try(erosinr::m2m_logout(session, cfg) |> httr2::req_perform(), silent = TRUE),
    add = TRUE
  )

  # 2. Query scenes for this interval
  scene_pages <- erosinr::m2m_search_scenes(
    session = session,
    aoi = aoi_vect,
    dataset_name = "landsat_ot_c2_l2",
    start_date = start_date,
    end_date = end_date,
    max_cloud = max_cloud,
    page_size = 50L,
    config = cfg
  ) |>
    httr2::req_perform_iterative(next_req = erosinr::m2m_next_scene_req, max_reqs = Inf)

  if (length(scene_pages) == 0L) {
    return(character())
  }

  # 3. Extract unique scene display IDs
  records <- purrr::list_flatten(purrr::map(scene_pages, erosinr::m2m_scene_records))
  purrr::map_chr(records, "displayId")
}
```

### On-Demand Band Ingestion

This function executes inside each branch during Level 2 dynamic
branching. It receives a stable `scene_id`, requests current download
URLs, streams bounding-box pixels across all bands, and returns an
in-memory
[`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html).
The [`geotargets`](https://cran.r-project.org/package=geotargets)
package manages saving and tracking the resulting raster cube on disk:

``` r

#' Acquire fresh signed URLs and stream all bands for a single scene
#'
#' Requests current signed URLs for a scene ID, crops each band to the AOI
#' via /vsicurl/, and returns a multi-band SpatRaster.
download_scene_bands <- function(scene_id, aoi_vect) {
  cfg <- erosinr::m2m_config(user_agent = "erosinr-pipeline")

  # 1. Obtain temporary signed URLs on-demand
  session <- erosinr::m2m_login(cfg) |> 
    httr2::req_perform() |> 
    erosinr::m2m_data()

  on.exit(
    try(erosinr::m2m_logout(session, cfg) |> httr2::req_perform(), silent = TRUE),
    add = TRUE
  )

  # 2. Retrieve secondary download options for this scene ID
  opts_req <- erosinr::m2m_request(
    endpoint = "download-options",
    body = list(
      datasetName = "landsat_ot_c2_l2",
      entityIds = I(scene_id),
      includeSecondaryFileGroups = TRUE
    ),
    session = session,
    config = cfg
  )
  opts_resp <- httr2::req_perform(opts_req)

  # 3. Request unbundled band assets (bands = NULL requests all available bands)
  cloud_req <- erosinr::m2m_cloud_request(
    session = session,
    options_resp = opts_resp,
    bands = NULL,
    label = paste0("stream-", scene_id),
    config = cfg
  )
  cloud_resp <- httr2::req_perform(cloud_req)
  scene_urls <- erosinr::m2m_cloud_urls(cloud_resp, bands = NULL)[[1L]]

  # 4. Stream and crop bands using GDAL HTTP range requests
  terra::setGDALconfig("GDAL_DISABLE_READDIR_ON_OPEN", "EMPTY_DIR")
  terra::setGDALconfig("VSI_CACHE", "TRUE")

  band_labels <- sub("^.*_(SR_B[0-9]|ST_B[0-9]+|QA_PIXEL|QA_RADSAT).*$", "\\1", names(scene_urls))

  r_list <- lapply(unname(scene_urls), terra::rast)
  aoi_proj <- terra::project(aoi_vect, terra::crs(r_list[[1L]]))
  cropped_bands <- lapply(r_list, function(r) terra::crop(r, aoi_proj))

  scene_cube <- terra::rast(cropped_bands)
  names(scene_cube) <- band_labels

  scene_cube
}
```

### Downstream Index Calculation

This function operates entirely on a local cached raster cube without
making network calls:

``` r

#' Compute Normalized Difference Water Index (NDWI) from a cached scene cube
#'
#' Evaluates (Green - NIR) / (Green + NIR) using local raster bands.
compute_scene_ndwi <- function(cube) {
  green <- cube[["SR_B3"]]
  nir   <- cube[["SR_B5"]]
  (green - nir) / (green + nir)
}
```

------------------------------------------------------------------------

## 2. Pipeline Specification (`_targets.R`)

The `_targets.R` file defines the pipeline DAG, configures worker
parallelism with `crew`, and specifies the dynamic branching rules:

``` r

# _targets.R
library(targets)
library(tarchetypes)
library(geotargets)
library(crew)
library(tibble)

# 1. Parallel execution and package environment
tar_option_set(
  packages = c("erosinr", "httr2", "terra", "geotargets", "purrr", "tibble"),
  controller = crew_controller_local(workers = 4)
)

# 2. Load modular pipeline functions
tar_source()

list(
  # Define spatial study area
  tar_target(
    aoi_vect,
    terra::as.polygons(
      terra::ext(-121.515, -121.498, 45.711, 45.724),
      crs = "EPSG:4326"
    )
  ),

  # Define temporal query intervals (Branch Level 1)
  tar_target(
    date_intervals,
    tibble(
      start_date = c("2021-06-01", "2022-06-01", "2023-06-01", "2024-06-01"),
      end_date   = c("2021-08-31", "2022-08-31", "2023-08-31", "2024-08-31")
    )
  ),

  # Discover scene IDs per interval (branches over date_intervals)
  tar_target(
    interval_scenes,
    fetch_interval_scenes(
      aoi_vect = aoi_vect,
      start_date = date_intervals$start_date,
      end_date = date_intervals$end_date,
      max_cloud = 15
    ),
    pattern = map(date_intervals),
    iteration = "list"
  ),

  # Aggregate and deduplicate discovered scene IDs
  tar_target(
    all_scene_ids,
    unique(unlist(interval_scenes, use.names = FALSE))
  ),

  # Stream, crop, and cache multi-band raster cubes (Branch Level 2)
  # - pattern = map(all_scene_ids) generates one dynamic branch per scene ID.
  # - tar_terra_rast() manages on-disk SpatRaster hashing and persistence.
  # - error = "continue" allows remaining branches to finish if a single scene fails.
  tar_terra_rast(
    scene_cubes,
    download_scene_bands(all_scene_ids, aoi_vect),
    pattern = map(all_scene_ids),
    iteration = "list",
    error = "continue"
  ),

  # Compute NDWI on each cached raster cube (Branch Level 3)
  # Operates entirely on disk-cached rasters without network access.
  tar_terra_rast(
    ndwi_cubes,
    compute_scene_ndwi(scene_cubes),
    pattern = map(scene_cubes),
    iteration = "list"
  )
)
```

------------------------------------------------------------------------

## 3. Resilience, Resumption, and Load Balancing

### Resuming After Failures

Transient network errors can occur during large downloads. Setting
`error = "continue"` on `scene_cubes` ensures that a failure in one
branch does not terminate the remaining tasks:

1.  **Failure Isolation:** If Scene 14 fails due to an HTTP timeout,
    `targets` marks Branch 14 as failed while continuing Branches 15
    through 80 across the worker pool.

2.  **Identifying Errors:** Failed branches can be queried after
    execution:

    ``` r

    targets::tar_errored()
    ```

3.  **Targeted Resumption:** Re-running the pipeline:

    ``` r

    targets::tar_make()
    ```

    skips completed branches (verified by `geotargets` hashes) and
    attempts only those that failed or were skipped. Because branching
    relies on static `scene_ids`, valid cached rasters remain intact.

### Parallel Load Balancing

Setting `controller = crew_controller_local(workers = 4)` coordinates
execution across 4 local worker processes:

- Dynamic branches are queued and assigned to workers as previous tasks
  complete.
- Because each worker obtains and streams from its own endpoint
  connections, transfers run in parallel without competing for shared
  locks.

------------------------------------------------------------------------

## 4. Downstream Analysis in the Pipeline

Downstream targets follow standard `targets` patterns. Because
`ndwi_cubes` branches directly over `scene_cubes`, the index calculation
executes locally without any network overhead:

``` r

library(targets)
library(terra)

# Inspect pipeline execution status
tar_progress()

# Read the completed NDWI raster cubes
ndwi_rasters <- tar_read(ndwi_cubes)

# Visualize the first completed scene result
plot(ndwi_rasters[[1L]], main = "Hood River NDWI (Pipeline Output)", range = c(-0.45, 0.20))
```

Because `targets` tracks dependencies at each step:

- Modifying index formulas or adding new analytical targets (e.g., NDVI
  or land surface temperature) executes **only** the calculation step.
- The upstream `scene_cubes` targets remain cached on disk and will not
  trigger repeated remote data transfers.
