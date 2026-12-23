# Build an M2M download-request call

Build an M2M download-request call

## Usage

``` r
m2m_request_downloads(session, products, label, config = m2m_config())
```

## Arguments

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- products:

  Selected product records from
  [`m2m_select_products()`](https://hydroecology.net/erosinr/reference/m2m_select_products.md).

- label:

  Download label used to group and later retrieve pending items.

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
