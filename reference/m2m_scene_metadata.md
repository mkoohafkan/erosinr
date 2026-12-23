# Build an M2M scene-metadata request

Build an M2M scene-metadata request

## Usage

``` r
m2m_scene_metadata(session, dataset_name, entity_id, config = m2m_config())
```

## Arguments

- session:

  Optional M2M session token from
  [`m2m_login()`](https://hydroecology.net/erosinr/reference/m2m_login.md).

- dataset_name:

  M2M dataset identifier (e.g., "landsat_ot_c2_l2").

- entity_id:

  Character scalar USGS entity ID.

- config:

  Configuration object from
  [`m2m_config()`](https://hydroecology.net/erosinr/reference/m2m_config.md).

## Value

An [`httr2::request()`](https://httr2.r-lib.org/reference/request.html)
object.
