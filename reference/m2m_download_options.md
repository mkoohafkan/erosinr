# Build an M2M download-options request

Build an M2M download-options request

## Usage

``` r
m2m_download_options(
  session,
  scene_responses,
  dataset_name,
  include_secondary = FALSE,
  config = m2m_config()
)
```

## Arguments

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- scene_responses:

  A single `httr2_response` from `scene-search` or a list of page
  responses from
  [`httr2::req_perform_iterative()`](https://httr2.r-lib.org/reference/req_perform_iterative.html).

- dataset_name:

  M2M dataset identifier.

- include_secondary:

  Logical scalar. If `TRUE`, includes individual band files in the
  `secondaryDownloads` array. Default is `FALSE`.

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
