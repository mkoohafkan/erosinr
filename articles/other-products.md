# Support for Other Datasets

The core `erosinr` workflow is demonstrated using Landsat in
[`vignette("scene-discovery")`](https://hydroecology.net/erosinr/articles/scene-discovery.md).
Because the USGS Machine-to-Machine (M2M) API standardizes discovery and
download orchestration across the EarthExplorer catalog, the same
Sans-I/O pipeline applies to aerial imagery and digital elevation
models.

## Dataset Parameter Mapping

To target different USGS M2M collections, adjust the dataset-specific
arguments passed to
[`m2m_search_scenes()`](https://hydroecology.net/erosinr/reference/m2m_search_scenes.md),
[`m2m_download_options()`](https://hydroecology.net/erosinr/reference/m2m_download_options.md),
and
[`m2m_select_products()`](https://hydroecology.net/erosinr/reference/m2m_select_products.md):

| Dataset / Product | `dataset_name` | Temporal Windows | `max_cloud` | Target `product_name` | Primary Format |
|----|----|----|----|----|----|
| **Landsat 8-9 (C2 L2)** | `"landsat_ot_c2_l2"` | Days to weeks | `0` to `100` | `"Landsat Collection 2 Level-2 Product Bundle"` | COG (`.tif`) |
| **SRTM 1 Arc-Second** | `"srtm_v3"` | Fixed (Feb 2000) | `NULL` | `"GeoTIFF 1 Arc-second"` | GeoTIFF |
| **NAIP (Agriculture)** | `"naip"` | 2 to 3 year cycles | `0` to `100` | `"Full Resolution"` | GeoTIFF |
| **High Resolution Ortho (HRO)** | `"high_res_ortho"` | Multi-year campaigns | `NULL` | `"Standard ZIP"` | GeoTIFF (`.zip`) |

### Key Differences from Landsat

- **Cloud Cover Filtering:** Landsat and NAIP support numeric
  `max_cloud` thresholds. SRTM and HRO do not carry cloud-cover metadata
  (`max_cloud = NULL`).
- **Temporal Windows:** Unlike satellite platforms with rapid global
  orbital cycles, aerial surveys (NAIP and HRO) occur years apart, and
  SRTM represents a static mission. Use multi-year or mission-specific
  temporal bounds.
- **Staged Downloads:** Cloud-hosted Landsat and SRTM bundles typically
  return immediately in `plan$ready`. Collections backed by the USGS
  Data Distribution System (DDS), such as NAIP and HRO, often initialize
  in `plan$pending` and require polling via
  [`m2m_retrieve_downloads()`](https://hydroecology.net/erosinr/reference/m2m_retrieve_downloads.md).

## Shared Setup

Load `erosinr` and its core dependencies:

Initialize configuration, authenticate, and define the spatial extent as
covered in
[`vignette("scene-discovery")`](https://hydroecology.net/erosinr/articles/scene-discovery.md):

``` r

cfg <- m2m_config(
  download_dir = file.path(tempdir(), "erosinr_multi_dataset"),
  user_agent = "erosinr-multi-dataset-vignette"
)

session <- m2m_login(cfg) |>
  req_perform() |>
  m2m_data()

aoi_vect <- terra::as.polygons(
  terra::ext(-121.515, -121.498, 45.711, 45.724),
  crs = "EPSG:4326"
)
```

## Dataset-Specific Discovery Examples

### Shuttle Radar Topography Mission (SRTM)

``` r

srtm_pages <- m2m_search_scenes(
  session = session,
  aoi = aoi_vect,
  dataset_name = "srtm_v3",
  start_date = "2000-02-01",
  end_date = "2000-03-01",
  page_size = 3L,
  config = cfg
) |>
  req_perform_iterative(next_req = m2m_next_scene_req, max_reqs = 1L)

srtm_opts <- m2m_download_options(
  session = session,
  scene_responses = srtm_pages,
  dataset_name = "srtm_v3",
  config = cfg
) |>
  req_perform()

srtm_products <- m2m_select_products(
  srtm_opts,
  product_name = "GeoTIFF 1 Arc-second"
)
```

### National Agriculture Imagery Program (NAIP)

``` r

naip_pages <- m2m_search_scenes(
  session = session,
  aoi = aoi_vect,
  dataset_name = "naip",
  start_date = "2006-01-01",
  end_date = "2025-12-31",
  max_cloud = 20,
  page_size = 3L,
  config = cfg
) |>
  req_perform_iterative(next_req = m2m_next_scene_req, max_reqs = 1L)

naip_opts <- m2m_download_options(
  session = session,
  scene_responses = naip_pages,
  dataset_name = "naip",
  config = cfg
) |>
  req_perform()

naip_products <- m2m_select_products(
  naip_opts,
  product_name = "Full Resolution"
)
```

### High Resolution Orthoimagery (HRO)

``` r

hro_pages <- m2m_search_scenes(
  session = session,
  aoi = aoi_vect,
  dataset_name = "high_res_ortho",
  start_date = "2006-01-01",
  end_date = "2025-12-31",
  page_size = 3L,
  config = cfg
) |>
  req_perform_iterative(next_req = m2m_next_scene_req, max_reqs = 1L)

hro_opts <- m2m_download_options(
  session = session,
  scene_responses = hro_pages,
  dataset_name = "high_res_ortho",
  config = cfg
) |>
  req_perform()

hro_products <- m2m_select_products(
  hro_opts,
  product_name = "Standard ZIP"
)
```

## Polling Staged Downloads

For DDS-backed collections that initialize in `plan$pending`, poll
[`m2m_retrieve_downloads()`](https://hydroecology.net/erosinr/reference/m2m_retrieve_downloads.md)
with the `plan` object until staged items move to `plan$ready`:

``` r

dl_resp <- m2m_request_downloads(
  session = session,
  products = hro_products,
  label = "hood-river-hro",
  config = cfg
) |>
  req_perform()

plan <- m2m_download_plan(dl_resp, hro_products, config = cfg)
print(plan)
#> <m2m_download_plan [hood-river-hro]>
#>   ready: 0 | pending: 3 | completed: 0

attempts <- 0L
while (length(plan$pending) > 0L && attempts < 10L) {
  attempts <- attempts + 1L
  Sys.sleep(5)

  retrieve_resp <- m2m_retrieve_downloads(
    session = session,
    plan = plan,
    config = cfg
  ) |>
    req_perform()

  plan <- m2m_plan_update(plan, retrieve_resp, hro_products, config = cfg)
}
print(plan)
#> <m2m_download_plan [hood-river-hro]>
#>   ready: 3 | pending: 0 | completed: 0
```

Once items transition to `plan$ready`, file download, verification
([`m2m_plan_complete()`](https://hydroecology.net/erosinr/reference/m2m_plan_complete.md)),
and local reconciliation
([`m2m_plan_reconcile()`](https://hydroecology.net/erosinr/reference/m2m_plan_reconcile.md))
proceed identically to
[`vignette("scene-discovery")`](https://hydroecology.net/erosinr/articles/scene-discovery.md).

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
