# Build an M2M download request for secondary band assets (COGs)

Extracts individual band file records from the `secondaryDownloads`
arrays of an M2M download-options response and constructs a
`download-request`.

## Usage

``` r
m2m_cloud_request(
  session,
  options_resp,
  bands = NULL,
  label = "cloud-bands",
  config = m2m_config()
)
```

## Arguments

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- options_resp:

  An `httr2_response` from
  [`m2m_download_options()`](https://hydroecology.net/erosinr/reference/m2m_download_options.md)
  called with `include_secondary = TRUE`.

- bands:

  Optional character vector of regex patterns to match against the
  secondary product titles (e.g., `c("Band 3", "Band 5")` or
  `c("SR_B3", "SR_B5")`). If `NULL` (default), all secondary band
  products are requested.

- label:

  Character scalar download label.

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
