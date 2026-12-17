# Modern sf implementation of the original Plot-to-Map BiomePair function.
# Original source: PlotToMap/scripts/BiomePair.R
# Spatial operations retain the original two-stage intersection approach.

BiomePair_sf <- function(df, data_dir) {

  required_columns <- c("POINT_X", "POINT_Y")

  missing_columns <- setdiff(required_columns, names(df))

  if (length(missing_columns) > 0) {
    stop(
      "Missing required plot coordinate columns: ",
      paste(missing_columns, collapse = ", ")
    )
  }

  if (!all(c("sf", "stringr") %in% rownames(installed.packages()))) {
    stop("Required packages sf and stringr must be installed.")
  }

  if (!dir.exists(data_dir)) {
    stop("The supplied data directory does not exist: ", data_dir)
  }

  # Read the original polygon datasets.
  fez <- sf::st_read(
    dsn = data_dir,
    layer = "eco_zone",
    quiet = TRUE
  )

  zone <- sf::st_read(
    dsn = data_dir,
    layer = "world_region",
    quiet = TRUE
  )

  # Validate coordinate reference systems.
  if (is.na(sf::st_crs(fez))) {
    stop("eco_zone has no defined CRS.")
  }

  if (is.na(sf::st_crs(zone))) {
    stop("world_region has no defined CRS.")
  }

  # Convert plot records into spatial points.
  plots <- sf::st_as_sf(
    df,
    coords = c("POINT_X", "POINT_Y"),
    crs = 4326,
    remove = FALSE
  )

  # Transform polygon layers to the plot CRS if necessary.
  fez <- sf::st_transform(fez, sf::st_crs(plots))
  zone <- sf::st_transform(zone, sf::st_crs(plots))

  # Preserve the original function's two-stage intersection.
  old_s2 <- sf::sf_use_s2(FALSE)
  on.exit(sf::sf_use_s2(old_s2), add = TRUE)

  intFez0 <- sf::st_intersection(plots, fez)
  result <- sf::st_intersection(zone, intFez0)

  # Derive geographical classification fields.
  result$ZONE <- as.character(result$SUBREGION)
  result$FAO.ecozone <- as.character(result$GEZ_TERM)
  result$GEZ <- stringr::word(result$FAO.ecozone, 1)

  # Remove intermediate polygon attributes.
  remove_columns <- intersect(
    c("SUBREGION", "GEZ_TERM", "FEZ", "ORIG_FID"),
    names(result)
  )

  result <- result[
    ,
    !names(result) %in% remove_columns
  ]

  # Original ecological-zone cleaning.
  result$GEZ <- ifelse(
    result$GEZ == "Polar",
    "Boreal",
    result$GEZ
  )

  result$FAO.ecozone <- ifelse(
    result$FAO.ecozone == "Polar",
    "Boreal coniferous forest",
    result$FAO.ecozone
  )

  # Exclude water-classified plots.
  result <- subset(result, GEZ != "Water")

  # Original world-region grouping logic.
  result$ZONE <- ifelse(
    stringr::word(result$ZONE, 1) == "Australia",
    "Australia",
    result$ZONE
  )

  result$ZONE <- ifelse(
    stringr::word(result$ZONE, 1) == "South" |
      stringr::word(result$ZONE, 1) == "America",
    "S.America",
    result$ZONE
  )

  result$ZONE <- ifelse(
    stringr::word(result$ZONE, 1) == "Central" |
      stringr::word(result$ZONE, 1) == "America",
    "C.America",
    result$ZONE
  )

  result$ZONE <- ifelse(
    stringr::word(result$ZONE, 2) == "Asia" &
      !is.na(stringr::word(result$ZONE, 2)),
    "Asia",
    result$ZONE
  )

  result$ZONE <- ifelse(
    stringr::word(result$ZONE, 2) == "Africa" &
      !is.na(stringr::word(result$ZONE, 2)),
    "Africa",
    result$ZONE
  )

  result$ZONE <- ifelse(
    stringr::word(result$ZONE, 2) == "Europe" &
      !is.na(stringr::word(result$ZONE, 2)),
    "Europe",
    result$ZONE
  )

  # Return a non-spatial data frame with plot coordinates.
  output <- sf::st_drop_geometry(result)

  coordinates <- sf::st_coordinates(result)

  output$POINT_X <- coordinates[, 1]
  output$POINT_Y <- coordinates[, 2]

  rownames(output) <- NULL

  return(output)
}
