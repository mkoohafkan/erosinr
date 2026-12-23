# Apply an M2M download-retrieve response to a download plan

Moves newly available downloads from `pending` to `ready`.

## Usage

``` r
m2m_plan_update(plan, resp, products, config = m2m_config())
```

## Arguments

- plan:

  A `m2m_download_plan` object created by
  [`m2m_download_plan()`](https://hydroecology.net/erosinr/reference/m2m_download_plan.md).

- resp:

  An `httr2_response` from `download-retrieve`.

- products:

  Selected product records from
  [`m2m_select_products()`](https://hydroecology.net/erosinr/reference/m2m_select_products.md).

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An updated `m2m_download_plan` object.
