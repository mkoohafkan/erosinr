# Extract streaming COG URLs from an M2M download response

Extracts individual band file URLs from an M2M download-request or
download-retrieve response and formats them with the `/vsicurl/` prefix,
grouped by parent scene ID.

## Usage

``` r
m2m_cloud_urls(resp, bands = NULL)
```

## Arguments

- resp:

  An `httr2_response` from performing a request built by
  [`m2m_cloud_request()`](https://hydroecology.net/erosinr/reference/m2m_cloud_request.md)
  or
  [`m2m_retrieve_downloads()`](https://hydroecology.net/erosinr/reference/m2m_retrieve_downloads.md).

- bands:

  Optional character vector of band suffixes/patterns to keep (e.g.,
  `c("SR_B3", "SR_B5")`). If `NULL`, returns all available band files.

## Value

A named list of character vectors grouped by scene identifier, where
each element contains `/vsicurl/` prefix-adjusted URLs for that scene.
