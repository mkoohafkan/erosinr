# Build the next page request for M2M scene search

Intended to be passed directly as `next_req` to
[`httr2::req_perform_iterative()`](https://httr2.r-lib.org/reference/req_perform_iterative.html).

## Usage

``` r
m2m_next_scene_req(resp, req)
```

## Arguments

- resp:

  Previous `httr2_response` from `scene-search`.

- req:

  Previous `httr2_request` created by
  [`m2m_search_scenes()`](https://hydroecology.net/erosinr/reference/m2m_search_scenes.md).

## Value

An updated
[`httr2::request()`](https://httr2.r-lib.org/reference/request.html) for
the next page, or `NULL` when pagination is complete.
