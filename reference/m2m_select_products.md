# Select available products from an M2M download-options response

Filters for available options matching `product_name` and/or
`product_id` and requires at most one nonidentical matching option per
`entityId`.

## Usage

``` r
m2m_select_products(resp, product_name = NULL, product_id = NULL)
```

## Arguments

- resp:

  An `httr2_response` from `download-options`.

- product_name:

  Optional product name filter.

- product_id:

  Optional product ID filter.

## Value

A list of selected product option records.
