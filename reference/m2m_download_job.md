# Build an unauthenticated file download job

Creates a plain file download request without reusing any authenticated
API request headers.

## Usage

``` r
m2m_download_job(
  url,
  filename,
  config,
  download_id = NULL,
  entity_id = NULL,
  product_id = NULL
)
```

## Arguments

- url:

  Direct download URL.

- filename:

  Plain destination filename (no directory separators).

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

- download_id:

  Optional download identifier.

- entity_id:

  Optional USGS scene entity identifier.

- product_id:

  Optional USGS product identifier.

## Value

A list with elements `download_id`, `entity_id`, `product_id`,
`request`, and `path`.
