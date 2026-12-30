# Reconcile a download plan against existing files on disk

Inspects the target `path` of each job in `plan$ready` and moves jobs to
`completed` (with `reconciled = TRUE`) when a non-empty regular file is
already present at the planned destination path.

## Usage

``` r
m2m_plan_reconcile(plan)
```

## Arguments

- plan:

  An `m2m_download_plan` object.

## Value

An updated `m2m_download_plan` object.
