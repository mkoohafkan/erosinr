# Build an M2M logout request

Build an M2M logout request

## Usage

``` r
m2m_logout(session, config = m2m_config())
```

## Arguments

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
