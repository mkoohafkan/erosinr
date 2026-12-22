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
  controller = crew::crew_controller_group(
    # Primary controller for standard targets (named "default")
    crew::crew_controller_local(name = "default", workers = 4),
    # Dedicated single-worker controller for USGS requests
    crew::crew_controller_local(name = "usgs_api", workers = 1)
  ),
  workspace_on_error = TRUE
)


# 2. Load modular pipeline functions
tar_source()

# 3. Target list definition (Pipeline DAG)
list(
  # Spatial study area boundary
  tar_terra_vect(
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
      start_date = seq.Date(
        as.Date("2021-01-01"),
        as.Date("2024-10-01"),
        by = "3 months"
      ),
      end_date = seq.Date(
        as.Date("2021-04-01"),
        as.Date("2025-01-01"),
        by = "3 months"
      ) -
        1
    )
  ),
  # Discover scene IDs per interval (branches over date_intervals)
  tar_target(
    interval_scenes,
    fetch_interval_scenes(
      aoi_vect = aoi_vect,
      start_date = date_intervals$start_date,
      end_date = date_intervals$end_date,
      max_cloud = 15L
    ),
    pattern = map(date_intervals),
    iteration = "list",
    resources = tar_resources(
      crew = tar_resources_crew(controller = "usgs_api")
    )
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
    resources = tar_resources(
      crew = tar_resources_crew(controller = "usgs_api")
    )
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
