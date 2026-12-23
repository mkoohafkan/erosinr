# Initialize a download plan from an M2M download-request response

Parses the response without performing any file or network I/O.

## Usage

``` r
m2m_download_plan(resp, products, config = m2m_config())
```

## Arguments

- resp:

  An `httr2_response` from `download-request`.

- products:

  Selected product records from
  [`m2m_select_products()`](https://hydroecology.net/erosinr/reference/m2m_select_products.md).

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

A `m2m_download_plan` object with `service = "m2m"`.
