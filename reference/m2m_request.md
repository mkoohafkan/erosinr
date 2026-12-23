# Build a USGS M2M API request

Build a USGS M2M API request

## Usage

``` r
m2m_request(endpoint, body, session = NULL, config = m2m_config())
```

## Arguments

- endpoint:

  Relative M2M API endpoint path (no leading slash).

- body:

  Named list serialized as a JSON request body.

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
