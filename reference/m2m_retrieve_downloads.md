# Build an M2M download-retrieve request for pending downloads

Build an M2M download-retrieve request for pending downloads

## Usage

``` r
m2m_retrieve_downloads(session, plan, config = m2m_config())
```

## Arguments

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- plan:

  A `m2m_download_plan` object created by
  [`m2m_download_plan()`](https://hydroecology.net/erosinr/reference/m2m_download_plan.md).

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
