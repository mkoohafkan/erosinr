# Extract scene records from an M2M response

Extracts the list of scene records from either a paginated
`scene-search` response or a single-record `scene-metadata` response.

## Usage

``` r
m2m_scene_records(resp)
```

## Arguments

- resp:

  An `httr2_response` object returned by an M2M request.

## Value

A list of scene record lists.
