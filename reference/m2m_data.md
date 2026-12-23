# Extract data from an M2M API response

Validates HTTP status and checks the M2M response envelope for
`errorCode`. A successful M2M response may return `NULL` data (for
example, `logout`).

## Usage

``` r
m2m_data(resp)
```

## Arguments

- resp:

  An `httr2_response` object returned by performing an M2M request.

## Value

The `data` element of the decoded JSON response envelope.
