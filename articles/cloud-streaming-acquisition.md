# Cloud-Native Landsat Acquisition: Streaming Cloud-Optimized GeoTIFFs

``` r

knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  eval = TRUE
)
```

## Introduction

USGS distributes Landsat Collection 2 Level-2 science products as
**Cloud-Optimized GeoTIFFs (COGs)** stored on Amazon Web Services (AWS).
Because COGs support internal tiling and overview pyramids, you do not
need to download multi-gigabyte scene archives to disk. Instead, you can
stream **only the pixels covering your study area** and **only the
spectral bands you need** directly into R using GDAL’s `/vsicurl/`
virtual file system.

`erosinr` follows a **Sans-I/O** design philosophy: functions construct
pure `httr2` request objects and parse `httr2` response objects, leaving
the actual execution
([`req_perform()`](https://httr2.r-lib.org/reference/req_perform.html),
[`req_perform_iterative()`](https://httr2.r-lib.org/reference/req_perform_iterative.html))
up to you. This keeps the package modular, script-friendly, and simple
to embed into custom workflows.

    [Search Scenes] ➔ [Fetch Secondary Options] ➔ [Extract Cloud URLs] ➔ [terra::rast()]

------------------------------------------------------------------------

## Prerequisites

To interact with the USGS Machine-to-Machine (M2M) API, store your Earth
Resources Observation and Science (EROS) Registration System credentials
in your `~/.Renviron` file:

``` bash
USGS_M2M_USERNAME=your_username
USGS_M2M_TOKEN=your_64_character_application_token
```

> **Note:** Generate an Application Token from your ERS profile under
> **Access / Application Tokens**. Do not use your account password.

Load the required libraries:

``` r

library(erosinr)
library(httr2)
library(terra)
library(purrr)
```

------------------------------------------------------------------------

## Step 1: Define the Study Area

Define the spatial bounding box for your study area (for example, Hood
River, OR) as a
[`terra::SpatVector`](https://rspatial.github.io/terra/reference/SpatVector-class.html),
and extract its coordinates as a GeoJSON geometry for the M2M query:

``` r

# Study area bounding polygon
aoi_vect <- terra::as.polygons(
  terra::ext(-121.515, -121.498, 45.711, 45.724),
  crs = "EPSG:4326"
)
```

------------------------------------------------------------------------

## Step 2: Discover Scenes with M2M

Landsat Collection 2 Level-2 Surface Reflectance products are cataloged
under dataset identifier `landsat_ot_c2_l2`.

Configure your client settings, authenticate and search for low-cloud
acquisitions matching the study area and date range:

``` r

# Configure M2M client settings
cfg <- m2m_config(user_agent = "erosinr-demo")

# Authenticate
session <- m2m_login(cfg) |> 
  req_perform() |> 
  m2m_data()

# Search for summer scenes with low cloud cover over the AOI
scene_pages <- m2m_search_scenes(
  session = session,
  aoi = aoi_vect,
  dataset_name = "landsat_ot_c2_l2",
  start_date = "2024-06-01",
  end_date = "2024-08-31",
  max_cloud = 15,
  page_size = 10L,
  config = cfg
) |> 
  req_perform_iterative(next_req = m2m_next_scene_req, max_reqs = 1L)

# Inspect discovered scene identifiers
scene_records <- purrr::list_flatten(map(scene_pages, m2m_scene_records))
purrr::map_chr(scene_records, "displayId")
#>  [1] "LC09_L2SP_046028_20240826_20240827_02_T1"
#>  [2] "LC08_L2SP_045028_20240811_20240815_02_T1"
#>  [3] "LC09_L2SP_046028_20240810_20240811_02_T1"
#>  [4] "LC08_L2SP_045028_20240726_20240801_02_T1"
#>  [5] "LC09_L2SP_045028_20240718_20240719_02_T1"
#>  [6] "LC08_L2SP_045028_20240710_20240719_02_T1"
#>  [7] "LC09_L2SP_046028_20240709_20240710_02_T1"
#>  [8] "LC09_L2SP_045028_20240702_20240703_02_T1"
#>  [9] "LC08_L2SP_045028_20240624_20240708_02_T1"
#> [10] "LC09_L2SP_046028_20240607_20240612_02_T1"
```

------------------------------------------------------------------------

## Step 3: Retrieve Streaming Cloud URLs

In the USGS M2M catalog, individual Cloud-Optimized GeoTIFF bands belong
to **secondary file groups**. Setting `include_secondary = TRUE` in
[`m2m_download_options()`](https://hydroecology.net/erosinr/reference/m2m_download_options.md)
returns the individual band assets for all discovered scenes:

``` r

# 1. Discover secondary band assets across all matching scenes
opts_resp <- m2m_download_options(
  session = session,
  scene_responses = scene_pages,
  dataset_name = "landsat_ot_c2_l2",
  include_secondary = TRUE,
  config = cfg
) |> 
  req_perform()

# 2. Request direct download URLs for the secondary assets
cloud_req <- m2m_cloud_request(
  session = session,
  options_resp = opts_resp,
  label = "hood-river-demo",
  config = cfg
)
cloud_resp <- req_perform(cloud_req)

# 3. Extract and filter for Green (SR_B3) and NIR (SR_B5) streaming URLs
cog_urls <- m2m_cloud_urls(cloud_resp, bands = c("SR_B3", "SR_B5"))
```

`cog_urls` is a named list grouped by Landsat scene product identifier.
Each entry contains the `/vsicurl/`-prefixed URLs for the requested
bands:

``` r

length(cog_urls)
#> [1] 10

names(cog_urls)
#>  [1] "LC08_L2SP_045028_20240624_20240708_02_T1"
#>  [2] "LC08_L2SP_045028_20240710_20240719_02_T1"
#>  [3] "LC08_L2SP_045028_20240726_20240801_02_T1"
#>  [4] "LC08_L2SP_045028_20240811_20240815_02_T1"
#>  [5] "LC09_L2SP_045028_20240702_20240703_02_T1"
#>  [6] "LC09_L2SP_045028_20240718_20240719_02_T1"
#>  [7] "LC09_L2SP_046028_20240607_20240612_02_T1"
#>  [8] "LC09_L2SP_046028_20240709_20240710_02_T1"
#>  [9] "LC09_L2SP_046028_20240810_20240811_02_T1"
#> [10] "LC09_L2SP_046028_20240826_20240827_02_T1"

cog_urls[[1L]]
#>                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 LC08_L2SP_045028_20240624_20240708_02_T1_SR_B3.TIF 
#> "/vsicurl/https://landsatlook.usgs.gov/data/collection02/level-2/standard/oli-tirs/2024/045/028/LC08_L2SP_045028_20240624_20240708_02_T1/LC08_L2SP_045028_20240624_20240708_02_T1_SR_B3.TIF?requestSignature=eyJkb3dubG9hZEFwcCI6Ik0yTSIsImNvbnRhY3RJZCI6MjgxNDc2MzYsImRvd25sb2FkSWQiOjEwNzM1NjYyMTUsImRhdGVHZW5lcmF0ZWQiOiIyMDI2LTEyLTE4VDE0OjIwOjM2LTA2OjAwIiwiaWQiOiJMQzA4X0wyU1BfMDQ1MDI4XzIwMjQwNjI0XzIwMjQwNzA4XzAyX1QxX1NSX0IzLlRJRiIsInNpZ25hdHVyZSI6IiQ1JCROSlJlakRZNllEanB4cGh4TG5DbEZTV2g4ZUlHOUNtXC9CMG1PVllMQ3V0MCJ9" 
#>                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 LC08_L2SP_045028_20240624_20240708_02_T1_SR_B5.TIF 
#> "/vsicurl/https://landsatlook.usgs.gov/data/collection02/level-2/standard/oli-tirs/2024/045/028/LC08_L2SP_045028_20240624_20240708_02_T1/LC08_L2SP_045028_20240624_20240708_02_T1_SR_B5.TIF?requestSignature=eyJkb3dubG9hZEFwcCI6Ik0yTSIsImNvbnRhY3RJZCI6MjgxNDc2MzYsImRvd25sb2FkSWQiOjEwNzM1NjYyMjQsImRhdGVHZW5lcmF0ZWQiOiIyMDI2LTEyLTE4VDE0OjIwOjM3LTA2OjAwIiwiaWQiOiJMQzA4X0wyU1BfMDQ1MDI4XzIwMjQwNjI0XzIwMjQwNzA4XzAyX1QxX1NSX0I1LlRJRiIsInNpZ25hdHVyZSI6IiQ1JCRrRFlkTmRpUTV5M3F1eW1Xc0dVZHRnXC9NbEVsVzZXUkx0TkFrQkdKcFFBQiJ9"
```

------------------------------------------------------------------------

## Step 4: Stream and Calculate an NDWI Time Series

Once you have the `/vsicurl/` URLs, pass them directly to
[`terra::rast()`](https://rspatial.github.io/terra/reference/rast.html).
GDAL issues HTTP range requests to read only the metadata and the
specific pixel blocks within your study area.

Here, we stream the Green and NIR bands for three acquisitions to
calculate a **Normalized Difference Water Index (NDWI)** stack:

``` math
\text{NDWI} = \frac{\text{Green} - \text{NIR}}{\text{Green} + \text{NIR}} = \frac{\text{SR\_B3} - \text{SR\_B5}}{\text{SR\_B3} + \text{SR\_B5}}
```

``` r

# Optimize GDAL cache settings for remote byte-range streaming
setGDALconfig("GDAL_DISABLE_READDIR_ON_OPEN", "EMPTY_DIR")
setGDALconfig("VSI_CACHE", "TRUE")

# Function to stream and calculate NDWI for a single scene
stream_scene_ndwi <- function(band_urls, aoi_poly) {
  # Open remote rasters (reads headers only, no pixel I/O yet)
  r_green <- terra::rast(band_urls[grep("SR_B3", names(band_urls))][[1L]])
  r_nir   <- terra::rast(band_urls[grep("SR_B5", names(band_urls))][[1L]])

  # Project vector boundary to match scene CRS
  aoi_proj <- terra::project(aoi_poly, terra::crs(r_green))

  # Crop rasters: GDAL streams only the pixels intersecting the AOI
  b3 <- terra::crop(r_green, aoi_proj)
  b5 <- terra::crop(r_nir, aoi_proj)

  # Compute NDWI
  ndwi <- (b3 - b5) / (b3 + b5)

  # Extract acquisition date from filename for layer naming
  acq_date <- sub("^.*_([0-9]{8})_[0-9]{8}_.*$", "\\1", names(band_urls)[[1L]])
  names(ndwi) <- as.character(as.Date(acq_date, format = "%Y%m%d"))

  ndwi
}

# Stream across 3 sample acquisitions
sample_scenes <- head(cog_urls, 4)
ndwi_layers <- purrr::map(sample_scenes, stream_scene_ndwi, aoi_poly = aoi_vect)

# Combine into a multi-temporal raster stack
ndwi_stack <- terra::rast(ndwi_layers)
print(ndwi_stack)
#> class       : SpatRaster
#> size        : 48, 45, 4  (nrow, ncol, nlyr)
#> resolution  : 30, 30  (x, y)
#> extent      : 615555, 616905, 5063025, 5064465  (xmin, xmax, ymin, ymax)
#> coord. ref. : WGS 84 / UTM zone 10N (EPSG:32610)
#> source(s)   : memory
#> varnames    : LC08_L2SP_045028_20240624_20240708_02_T1_SR_B3
#>               LC08_L2SP_045028_20240710_20240719_02_T1_SR_B3
#>               LC08_L2SP_045028_20240726_20240801_02_T1_SR_B3
#>               LC08_L2SP_045028_20240811_20240815_02_T1_SR_B3
#> names       : LC08_L2~8_02_T1, LC08_L2~9_02_T1, LC08_L2~1_02_T1, LC08_L2~5_02_T1
#> min values  :       -0.422962,       -0.408824,       -0.388584,       -0.303039
#> max values  :        0.088601,        0.134478,        0.075998,        0.042521

# Plot the time-series stack
water_pal <- colorRampPalette(c("#8c510a", "#f6e8c3", "#c7eae5", "#01665e"))(50)
plot(ndwi_stack, col = water_pal, range = c(-0.45, 0.2))
```

![plot of chunk ndwi-stream](figure/ndwi-stream-1.png)

plot of chunk ndwi-stream

------------------------------------------------------------------------

## Step 5: Close the Session

When your data queries are complete, log out to invalidate the session
token on the USGS gateway:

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

## Best Practices

- **Always project vector bounds to raster CRS:** Reprojecting your
  vector bounding box (`terra::project(aoi_vect, terra::crs(r_green))`)
  is instantaneous. Reprojecting the remote raster on-the-fly forces
  GDAL to read multiple blocks over the network.
- **Keep GDAL caching enabled:** Setting
  `GDAL_DISABLE_READDIR_ON_OPEN = "EMPTY_DIR"` prevents GDAL from
  attempting to list remote cloud directories, speeding up file access.
