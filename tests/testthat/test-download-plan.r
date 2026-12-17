test_that("print.usgs_download_plan outputs standard metrics", {
  plan <- new_download_plan(service = "m2m", order_id = "label-1")
  expect_output(print(plan), "<usgs_download_plan \\[m2m\\]> order_id: label-1")
})

test_that("check_completed_downloads separates active file transfers from failures", {
  cfg <- m2m_config(download_dir = tempdir())
  
  # Write one mock file to disk to pass size and path verification
  tmp_file <- tempfile(tmpdir = tempdir())
  writeChar("data_content", tmp_file)
  filename <- basename(tmp_file)
  
  job_ok <- download_job("https://example.com/ok.zip", filename, cfg)
  job_failed <- download_job("https://example.com/failed.zip", "not_on_disk.zip", cfg)
  
  plan <- new_download_plan(
    service = "m2m",
    ready = list(job_ok, job_failed),
    pending = list(),
    completed = list()
  )
  
  # First response represents successful transfer; second represents an HTTP failure
  responses <- list(
    httr2::response_json(body = list(), status = 200L),
    httr2::response_json(body = list(), status = 404L)
  )
  
  updated_plan <- check_completed_downloads(plan, responses)
  expect_length(updated_plan$completed, 1L)
  expect_length(updated_plan$ready, 1L)
  expect_equal(updated_plan$ready[[1]][["path"]], file.path(tempdir(), "not_on_disk.zip"))
  
  # Clean up
  unlink(tmp_file)
})

test_that("reconcile_existing_downloads moves verified paths to completed", {
  cfg <- m2m_config(download_dir = tempdir())
  
  # Create a real file on disk to simulate pre-existing data
  tmp_file <- tempfile(tmpdir = tempdir())
  file.create(tmp_file)
  filename <- basename(tmp_file)
  
  job <- download_job("https://example.com/file.zip", filename, cfg)
  plan <- new_download_plan(
    service = "m2m",
    ready = list(job),
    pending = list(),
    completed = list()
  )
  
  # Reconcile plan against the verified path list
  updated_plan <- reconcile_existing_downloads(plan, tmp_file)
  expect_length(updated_plan$ready, 0L)
  expect_length(updated_plan$completed, 1L)
  expect_true(updated_plan$completed[[1]][["reconciled"]])
  
  # Clean up
  unlink(tmp_file)
})
