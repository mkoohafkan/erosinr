# Build a paginated M2M scene-search request

Constructs a request for one page of scene discovery results. Pass
[`m2m_next_scene_req()`](https://hydroecology.net/erosinr/reference/m2m_next_scene_req.md)
as `next_req` to
[`httr2::req_perform_iterative()`](https://httr2.r-lib.org/reference/req_perform_iterative.html)
to fetch all pages.

## Usage

``` r
m2m_search_scenes(
  session,
  aoi = NULL,
  dataset_name,
  start_date,
  end_date,
  max_cloud = NULL,
  page_size = 100L,
  starting_number = 1L,
  config = m2m_config()
)
```

## Arguments

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- aoi:

  Optional Area of Interest. Can be a
  [`terra::SpatVector`](https://rspatial.github.io/terra/reference/SpatVector-class.html),
  an `sf` polygon, a GeoJSON geometry list, or `NULL` (for
  attribute-only search).

- dataset_name:

  M2M dataset identifier (e.g., `"landsat_ot_c2_l2"`).

- start_date, end_date:

  Acquisition date bounds formatted as `"YYYY-MM-DD"`.

- max_cloud:

  Optional maximum cloud cover percentage (`0` to `100`).

- page_size:

  Maximum number of scenes per page.

- starting_number:

  One-based starting record offset.

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object carrying an `m2m_starting_number` attribute.
