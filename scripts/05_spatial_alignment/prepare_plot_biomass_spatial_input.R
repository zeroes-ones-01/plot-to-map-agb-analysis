project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

biomass_path <- file.path(
  project, "data/interim/plot_level_biomass.rds"
)

coordinates_path <- file.path(
  project, "data/working_inputs/SampleTreeXY.csv"
)

output_rds <- file.path(
  project, "data/interim/plot_biomass_spatial_input.rds"
)

output_csv <- file.path(
  project, "data/interim/plot_biomass_spatial_input.csv"
)

# ------------------------------------------------------------
# 1. Protect existing outputs
# ------------------------------------------------------------

if (file.exists(output_rds) || file.exists(output_csv)) {
  stop("An output file already exists. Inspect it before proceeding.")
}

# ------------------------------------------------------------
# 2. Load validated biomass estimates and source coordinates
# ------------------------------------------------------------

biomass_object <- readRDS(biomass_path)
biomass <- biomass_object$plot_biomass

coordinates <- read.csv(
  coordinates_path,
  stringsAsFactors = FALSE
)

required_biomass <- c(
  "pltID", "tree_count", "SIZE_HA", "AVG_YEAR",
  "AGB_Mg_plot", "AGB_median_Mg_plot",
  "sdAGB_Mg_plot", "CI_lower_Mg_plot",
  "CI_upper_Mg_plot", "AGB_Mg_ha",
  "sdAGB_Mg_ha", "CI_lower_Mg_ha",
  "CI_upper_Mg_ha"
)

required_coordinates <- c("id", "x", "y")

if (!all(required_biomass %in% names(biomass))) {
  stop("Required biomass columns are missing.")
}

if (!all(required_coordinates %in% names(coordinates))) {
  stop("Required coordinate columns are missing.")
}

# ------------------------------------------------------------
# 3. Validate source coordinates
# ------------------------------------------------------------

if (anyNA(coordinates$id) ||
    anyNA(coordinates$x) ||
    anyNA(coordinates$y)) {
  stop("Missing plot IDs or coordinates detected.")
}

if (any(!is.finite(coordinates$x)) ||
    any(!is.finite(coordinates$y))) {
  stop("Non-finite coordinates detected.")
}

# Retain one unique coordinate pair per plot.
plot_coordinates <- unique(
  coordinates[, c("id", "x", "y")]
)

if (anyDuplicated(plot_coordinates$id)) {
  stop("At least one plot ID has multiple coordinate pairs.")
}

if (!setequal(biomass$pltID, plot_coordinates$id)) {
  stop("Biomass and coordinate plot IDs do not match.")
}

# ------------------------------------------------------------
# 4. Attach coordinates without expanding plot records
# ------------------------------------------------------------

coordinate_index <- match(
  biomass$pltID,
  plot_coordinates$id
)

if (anyNA(coordinate_index)) {
  stop("Coordinate matching failed.")
}

spatial_input <- biomass

spatial_input$POINT_X <- plot_coordinates$x[coordinate_index]
spatial_input$POINT_Y <- plot_coordinates$y[coordinate_index]

# Place coordinates immediately after plot ID.
spatial_input <- spatial_input[
  , c(
    "pltID", "POINT_X", "POINT_Y",
    setdiff(names(spatial_input), c("pltID", "POINT_X", "POINT_Y"))
  )
]

rownames(spatial_input) <- NULL

# ------------------------------------------------------------
# 5. Final integrity checks
# ------------------------------------------------------------

stopifnot(
  nrow(spatial_input) == nrow(biomass),
  !anyDuplicated(spatial_input$pltID),
  !anyNA(spatial_input$POINT_X),
  !anyNA(spatial_input$POINT_Y),
  all(is.finite(spatial_input$POINT_X)),
  all(is.finite(spatial_input$POINT_Y)),
  identical(spatial_input$pltID, biomass$pltID)
)

# Geographic coordinate range checks for WGS84.
if (any(spatial_input$POINT_X < -180 |
        spatial_input$POINT_X > 180)) {
  stop("Longitude values fall outside valid geographic bounds.")
}

if (any(spatial_input$POINT_Y < -90 |
        spatial_input$POINT_Y > 90)) {
  stop("Latitude values fall outside valid geographic bounds.")
}

# ------------------------------------------------------------
# 6. Save outputs
# ------------------------------------------------------------

metadata <- list(
  processing_date = Sys.time(),
  biomass_source = biomass_path,
  coordinate_source = coordinates_path,
  input_plot_count = nrow(biomass),
  unique_coordinate_count = nrow(plot_coordinates),
  output_plot_count = nrow(spatial_input),
  coordinate_reference_system = "EPSG:4326",
  coordinate_order = "Longitude (X), Latitude (Y)",
  joining_method = "One-to-one plot ID matching"
)

saveRDS(
  list(
    spatial_input = spatial_input,
    metadata = metadata
  ),
  output_rds
)

write.csv(
  spatial_input,
  output_csv,
  row.names = FALSE,
  na = ""
)

cat("\n========== SPATIAL INPUT PREPARATION ==========\n")
cat("Biomass plots:", nrow(biomass), "\n")
cat("Unique coordinate pairs:", nrow(plot_coordinates), "\n")
cat("Output records:", nrow(spatial_input), "\n")
cat("Unique output plot IDs:", length(unique(spatial_input$pltID)), "\n")
cat("CRS: EPSG:4326\n")
cat("Longitude and latitude: validated\n")
cat("Biomass estimates retained unchanged: TRUE\n")
cat("Output RDS:", output_rds, "\n")
cat("Output CSV:", output_csv, "\n")
cat("\nSpatial input preparation completed.\n")