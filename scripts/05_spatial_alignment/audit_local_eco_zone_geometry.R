library(sf)

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

classification <- readRDS(
  file.path(
    project,
    "data/interim/plot_biomass_ecological_classification.rds"
  )
)

classified <- classification$classified_plots

eco <- st_read(
  file.path(project, "data/working_inputs/eco_zone.shp"),
  quiet = TRUE
)

plots <- st_as_sf(
  classified,
  coords = c("POINT_X", "POINT_Y"),
  crs = 4326,
  remove = FALSE
)

# Extract numeric bounding-box coordinates without inherited names.
plot_bbox <- st_bbox(plots)

buffer_degrees <- 0.25

local_bbox <- st_bbox(
  c(
    xmin = unname(plot_bbox["xmin"]) - buffer_degrees,
    ymin = unname(plot_bbox["ymin"]) - buffer_degrees,
    xmax = unname(plot_bbox["xmax"]) + buffer_degrees,
    ymax = unname(plot_bbox["ymax"]) + buffer_degrees
  ),
  crs = st_crs(eco)
)

cat("\n========== LOCAL STUDY EXTENT ==========\n")
print(local_bbox)

if (anyNA(local_bbox)) {
  stop("Local bounding box contains missing coordinates.")
}

# Crop using the original geographic CRS.
old_s2 <- sf_use_s2(FALSE)

eco_local <- st_crop(
  eco,
  local_bbox
)

sf_use_s2(old_s2)

cat("\n========== LOCAL ECOLOGICAL FEATURES ==========\n")

print(
  data.frame(
    feature = seq_len(nrow(eco_local)),
    GEZ_TERM = eco_local$GEZ_TERM
  ),
  row.names = FALSE
)

cat("\nLocal features:", nrow(eco_local), "\n")

if (nrow(eco_local) == 0) {
  stop("No ecological-zone features intersect the local extent.")
}

# Validate local geometries in their original CRS.
valid_original <- st_is_valid(
  eco_local,
  reason = TRUE
)

original_audit <- data.frame(
  feature = seq_len(nrow(eco_local)),
  GEZ_TERM = eco_local$GEZ_TERM,
  validity = valid_original
)

cat("\n========== LOCAL VALIDITY IN EPSG:4326 ==========\n")
print(original_audit, row.names = FALSE)

# Transform only the local features.
eco_local_projected <- st_transform(
  eco_local,
  32643
)

valid_projected <- st_is_valid(
  eco_local_projected,
  reason = TRUE
)

projected_audit <- data.frame(
  feature = seq_len(nrow(eco_local_projected)),
  GEZ_TERM = eco_local_projected$GEZ_TERM,
  validity = valid_projected
)

cat("\n========== LOCAL VALIDITY IN EPSG:32643 ==========\n")
print(projected_audit, row.names = FALSE)

cat("\n========== LOCAL VALIDITY COMPARISON ==========\n")

comparison <- data.frame(
  GEZ_TERM = eco_local$GEZ_TERM,
  original = as.character(valid_original),
  projected = as.character(valid_projected)
)

print(comparison, row.names = FALSE)

cat("\n========== AUDIT COMPLETE ==========\n")