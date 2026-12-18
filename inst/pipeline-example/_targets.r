library(targets)
library(tarchetypes)
library(geotargets)
library(crew)
library(tibble)

# 1. Parallel execution and package environment
tar_option_set(
  packages = c(
    "erosinr",
    "httr2",
    "terra",
    "geotargets",
    "purrr",
    "tibble"
  ),
  controller = crew_controller_local(workers = 4)
)


# 2. Load modular pipeline functions
tar_source()

# 3. Target list definition (Pipeline DAG)
list(
  # Spatial study area boundary
  tar_target(
    aoi_vect,
    terra::as.polygons(
      terra::ext(-121.515, -121.498, 45.711, 45.724),
      crs = "EPSG:4326"
    )
  ),

  # Temporal intervals for query batching (Branch Level 1)
  tar_target(
    date_intervals,
    tibble(
      start_date = c(
        "2021-06-01",
        "2022-06-01",
        "2023-06-01",
        "2024-06-01"
      ),
      end_date = c(
        "2021-08-31",
        "2022-08-31",
        "2023-08-31",
        "2024-08-31"
      )
    )
  ),

  # Discover scene IDs per interval (branches over date_intervals)
  tar_target(
    interval_scenes,
    fetch_interval_scenes(
      aoi_vect = aoi_vect,
      start_date = date_intervals$start_date,
      end_date = date_intervals$end_date,
      max_cloud = 15
    ),
    pattern = map(date_intervals),
    iteration = "list"
  ),

  # Aggregate and deduplicate discovered scene IDs across intervals
  tar_target(
    all_scene_ids,
    unique(unlist(interval_scenes, use.names = FALSE))
  ),

  # Stream, crop, and cache multi-band raster cubes (Branch Level 2)
  # - pattern = map(all_scene_ids) creates one branch per scene ID.
  # - tar_terra_rast() handles on-disk SpatRaster hashing and caching.
  # - error = "continue" isolates transient network failures to the failing branch.
  tar_terra_rast(
    scene_cubes,
    download_scene_bands(all_scene_ids, aoi_vect),
    pattern = map(all_scene_ids),
    iteration = "list",
    error = "continue"
  ),

  # Compute NDWI locally on each cached raster cube (Branch Level 3)
  # Operates strictly on disk-cached rasters without network access.
  tar_terra_rast(
    ndwi_cubes,
    compute_scene_ndwi(scene_cubes),
    pattern = map(scene_cubes),
    iteration = "list"
  )
)
