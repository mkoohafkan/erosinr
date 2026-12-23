# Configure USGS M2M API requests

Constructs a configuration object containing service endpoints,
credentials, retry parameters, and default download directories for the
USGS Machine-to-Machine (M2M) API.

## Usage

``` r
m2m_config(
  api_base = "https://m2m.cr.usgs.gov/api/api/json/stable/",
  user_agent = "erosinr",
  download_dir = ".",
  catalog_id = "EE",
  max_api_tries = 5L,
  max_api_wait_seconds = 60,
  timeout_seconds = 60
)
```

## Arguments

- api_base:

  Base URL under `https://m2m.cr.usgs.gov`.

- user_agent:

  User-Agent string sent with API requests.

- download_dir:

  Default destination directory for planned file transfers.

- catalog_id:

  USGS catalog identifier (defaults to `"EE"` for EarthExplorer).

- max_api_tries:

  Maximum retry attempts passed to
  [`httr2::req_retry()`](https://httr2.r-lib.org/reference/req_retry.html).

- max_api_wait_seconds:

  Maximum total retry wait time in seconds.

- timeout_seconds:

  Request timeout in seconds passed to
  [`httr2::req_timeout()`](https://httr2.r-lib.org/reference/req_timeout.html).

## Value

An object of class `m2m_config`.
