test_that("print.m2m_download_plan outputs standard metrics", {
  plan <- new_download_plan(label = "test")
  expect_output(
    print(plan),
    "<m2m_download_plan \\[test\\]>"
  )
})

test_that("m2m_plan_complete separates active file transfers from failures", {
  cfg <- m2m_config(download_dir = tempdir())

  # Write one mock file to disk to pass size and path verification
  tmp_file <- tempfile(tmpdir = tempdir())
  writeChar("data_content", tmp_file)
  filename <- basename(tmp_file)

  job_ok <- m2m_download_job(
    "https://example.com/ok.zip",
    filename,
    cfg
  )
  job_failed <- m2m_download_job(
    "https://example.com/failed.zip",
    "not_on_disk.zip",
    cfg
  )

  plan <- new_download_plan(
    ready = list(job_ok, job_failed),
    pending = list(),
    completed = list()
  )

  # First response represents successful transfer; second represents an HTTP failure
  responses <- list(
    httr2::response_json(body = list(), status = 200L),
    httr2::response_json(body = list(), status = 404L)
  )

  updated_plan <- m2m_plan_complete(plan, responses)
  expect_length(updated_plan$completed, 1L)
  expect_length(updated_plan$ready, 1L)
  expect_equal(
    updated_plan$ready[[1]][["path"]],
    file.path(tempdir(), "not_on_disk.zip")
  )

  # Clean up
  unlink(tmp_file)
})

test_that("m2m_plan_reconcile autonomously moves existing non-empty files to completed", {
  cfg <- m2m_config(download_dir = tempdir())

  # 1. Create a non-empty file on disk
  tmp_existing <- tempfile(tmpdir = tempdir(), fileext = ".zip")
  writeChar("verified_archive_bytes", tmp_existing)

  # 2. Create an empty (0-byte) file on disk (should NOT reconcile)
  tmp_empty <- tempfile(tmpdir = tempdir(), fileext = ".zip")
  file.create(tmp_empty)

  job_existing <- m2m_download_job(
    "https://example.com/1.zip",
    basename(tmp_existing),
    cfg
  )
  job_empty <- m2m_download_job(
    "https://example.com/2.zip",
    basename(tmp_empty),
    cfg
  )
  job_missing <- m2m_download_job(
    "https://example.com/3.zip",
    "missing_file.zip",
    cfg
  )

  plan <- new_download_plan(
    ready = list(job_existing, job_empty, job_missing),
    pending = list(),
    completed = list()
  )

  # Reconcile using only the plan itself
  updated_plan <- m2m_plan_reconcile(plan)
  expect_length(updated_plan$completed, 1L)
  expect_true(updated_plan$completed[[1L]][["reconciled"]])
  expect_equal(
    updated_plan$completed[[1L]][["path"]],
    job_existing$path
  )

  # Empty and missing files remain in ready
  expect_length(updated_plan$ready, 2L)

  unlink(c(tmp_existing, tmp_empty))
})
