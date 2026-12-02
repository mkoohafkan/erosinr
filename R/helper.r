#' Read a GeoJSON geometry for use in an M2M spatial filter
#'
#' Reads a GeoJSON geometry, Feature, or single-feature FeatureCollection.
#' M2M expects the geometry object itself rather than a GeoJSON Feature or
#' FeatureCollection wrapper.
#'
#' @param geojson_file Character scalar. Path to a GeoJSON file.
#'
#' @return A GeoJSON geometry represented as an R list.
#'
read_aoi_geometry = function(geojson_file) {
  aoi = read_json(geojson_file, simplifyVector = FALSE)

  if (aoi$type == "FeatureCollection") {
    if (length(aoi$features) != 1L) {
      stop(
        "GeoJSON FeatureCollections must contain only one feature.",
        call. = FALSE
      )
    }

    aoi = aoi$features[[1]]
  }

  switch(aoi$type,
    Feature = aoi$geometry,
    Polygon = aoi,
    MultiPolygon = aoi,
    stop(
      "AOI must be a GeoJSON Polygon or MultiPolygon.",
      call. = FALSE
    )
  )
}
