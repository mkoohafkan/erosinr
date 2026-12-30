# Record completed file transfers in a download plan

Checks transfer responses in the original `plan$ready` job order.
Verifies HTTP 200 status and that a non-empty regular file exists at
each job's planned destination `path`.

## Usage

``` r
m2m_plan_complete(plan, responses)
```

## Arguments

- plan:

  An `m2m_download_plan` object.

- responses:

  List of transfer results matching `plan$ready` in order.

## Value

An updated `m2m_download_plan` object.
