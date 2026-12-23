devtools::load_all()

withr::with_dir("vignettes", {
  knitr::knit(
    "_cloud-streaming-acquisition.rmd",
    "cloud-streaming-acquisition.rmd"
  )

  knitr::knit(
    "_scaleable-pipelines.rmd",
    "scaleable-pipelines.rmd"
  )

  knitr::knit(
    "_scene-discovery.rmd",
    "scene-discovery.rmd"
  )

  knitr::knit(
    "_other-products.rmd",
    "other-products.rmd"
  )
})
