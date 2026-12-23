# Build an M2M login-token request

Reads credentials from the `USGS_M2M_USERNAME` and `USGS_M2M_TOKEN`
environment variables. Do not serialize the returned request to disk.

## Usage

``` r
m2m_login(config = m2m_config())
```

## Arguments

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
