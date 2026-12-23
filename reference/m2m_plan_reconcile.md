# Reconcile independently verified files already on disk

Moves ready jobs to `completed` when the caller has independently
verified the final file paths.

## Usage

``` r
m2m_plan_reconcile(plan, verified_paths)
```

## Arguments

- plan:

  An `m2m_download_plan` object.

- verified_paths:

  Character vector of existing, verified file paths.

## Value

An updated `m2m_download_plan` object.
