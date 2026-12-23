# EROS in R

<!-- badges: start -->
[![R-CMD-check](https://github.com/mkoohafkan/erosinr/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/mkoohafkan/erosinr/actions/workflows/R-CMD-check.yaml)
[![Test Coverage](https://raw.githubusercontent.com/mkoohafkan/erosinr/refs/heads/gh-test-coverage/coverage.svg)](https://github.com/mkoohafkan/erosinr/blob/gh-test-coverage/coverage.md)
<!-- badges: end -->

**erosinr** provides sans-I/O request builders and response parsers for the USGS Machine-to-Machine (M2M) API using [httr2](https://cran.r-project.org/package=httr2).

Functions in **erosinr** construct `httr2` request objects and parse `httr2` response objects, leaving the execution (such as `req_perform()`, iteration, throttling, and parallelism) entirely up to the caller. This architecture makes it straightforward to integrate USGS discovery and download pipelines into custom scripts and workflow managers like [targets](https://cran.r-project.org/package=targets).


## Prerequisites

Access to the USGS M2M API requires credentials from the [USGS Earth Resources Observation and Science (EROS) Registration System (ERS)](https://ers.cr.usgs.gov/).

Set the following environment variables in your `.Renviron` file (`usethis::edit_r_environ()`):

```sh
USGS_M2M_USERNAME="your_m2m_username"
USGS_M2M_TOKEN="your_64_character_application_token"
```

> **Note:** `USGS_M2M_TOKEN` is an **Application Token** generated in your ERS profile under **Access / Application Tokens**, not your account login password.


## Quick Example

Here is a minimal workflow that logs in, searches for Landsat Collection 2 Level-2 scenes over an Area of Interest (AOI), and extracts streaming Cloud-Optimized GeoTIFF (COG) URLs:

```r
library(erosinr)
library(httr2)
library(terra)

# 1. Configure and authenticate
cfg <- m2m_config(user_agent = "my-project")
session <- m2m_login(cfg) |> req_perform() |> m2m_data()

# 2. Define AOI and search for scenes
aoi <- as.polygons(ext(-121.515, -121.498, 45.711, 45.724), crs = "EPSG:4326")

scene_pages <- m2m_search_scenes(
  session = session,
  aoi = aoi,
  dataset_name = "landsat_ot_c2_l2",
  start_date = "2024-06-01",
  end_date = "2024-08-31",
  max_cloud = 15,
  page_size = 5L,
  config = cfg
) |>
  req_perform_iterative(next_req = m2m_next_scene_req, max_reqs = 1L)

# 3. Retrieve available band files
opts_resp <- m2m_download_options(
  session = session,
  scene_responses = scene_pages,
  dataset_name = "landsat_ot_c2_l2",
  include_secondary = TRUE,
  config = cfg
) |>
  req_perform()

# 4. Request download URLs and extract /vsicurl/ COG streaming paths
cloud_req <- m2m_cloud_request(session, opts_resp, config = cfg)
cloud_resp <- req_perform(cloud_req)

cog_urls <- m2m_cloud_urls(cloud_resp, bands = c("SR_B3", "SR_B5"))

# Close the M2M session
m2m_logout(session, cfg) |> req_perform()

# 5. Stream directly into terra without saving full scenes to disk
scene_1_urls <- cog_urls[[1L]]
b3 <- rast(scene_1_urls[grepl("SR_B3", names(scene_1_urls))])
b3_cropped <- crop(b3, project(aoi, crs(b3)))

plot(b3_cropped)
```


## Documentation and Vignettes

For comprehensive tutorials, see the package vignettes:

- **Scene Discovery and Bulk Downloads:** `vignette("scene-discovery")`  
  Covers discrete product bundles, lifecycle management with `m2m_download_plan()`, polling queues, and verifying completed transfers. The workflow is demonstrated for Landsat products.
- **Support for Other Datasets:** `vignette("other-products")`
  Demonstrates workflows for querying other products such as NAIP and orthoimagery.
- **Cloud-Native COG Streaming:** `vignette("cloud-native-landsat")`  
  A detailed guide on querying individual Landsat band assets and streaming subset rasters directly into `terra` using GDAL `/vsicurl/` byte-range requests.
- **Reproducible Pipelines with targets:** `vignette("scaleable-pipelines")`  
  Demonstrates how to build scalable, fault-tolerant satellite ingestion pipelines with [targets](https://cran.r-project.org/package=targets) and [geotargets](https://cran.r-project.org/package=geotargets).
