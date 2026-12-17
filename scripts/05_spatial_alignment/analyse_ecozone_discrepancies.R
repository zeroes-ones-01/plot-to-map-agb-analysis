library(sf)

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

# ------------------------------------------------------------
# 1. Load existing project outputs
# ------------------------------------------------------------

classification <- readRDS(
  file.path(
    project,
    "data/interim/plot_biomass_ecological_classification.rds"
  )
)

classified <- classification$classified_plots

tree_data <- readRDS(
  file.path(
    project,
    "data/interim/plot_trees_with_wood_density.rds"
  )
)

trees <- tree_data$trees

eco <- st_read(
  file.path(project, "data/working_inputs/eco_zone.shp"),
  quiet = TRUE
)

# ------------------------------------------------------------
# 2. Recover original inventory FEZ labels
# ------------------------------------------------------------

required_tree_columns <- c("id", "fez")

if (!all(required_tree_columns %in% names(trees))) {
  stop("Required inventory columns are missing.")
}

inventory_labels <- unique(
  data.frame(
    pltID = as.character(trees$id),
    inventory_FEZ = trimws(as.character(trees$fez)),
    stringsAsFactors = FALSE
  )
)

if (anyDuplicated(inventory_labels$pltID)) {
  stop("Some inventory plots have multiple FEZ labels.")
}

classified$pltID <- as.character(classified$pltID)

inventory_index <- match(
  classified$pltID,
  inventory_labels$pltID
)

if (anyNA(inventory_index)) {
  stop("Some classified plots have no matching inventory FEZ label.")
}

classified$inventory_FEZ <-
  inventory_labels$inventory_FEZ[inventory_index]

# ------------------------------------------------------------
# 3. Identify the fine-scale classification disagreements
# ------------------------------------------------------------

classified$inventory_FEZ_normalised <- tolower(
  trimws(classified$inventory_FEZ)
)

classified$polygon_FEZ_normalised <- tolower(
  trimws(classified$FAO.ecozone)
)

discrepancies <- classified[
  classified$inventory_FEZ_normalised !=
    classified$polygon_FEZ_normalised,
]

cat("\n========== DISCREPANCY IDENTIFICATION ==========\n")

cat("Total classified plots:", nrow(classified), "\n")
cat("Matching classifications:",
    sum(classified$inventory_FEZ_normalised ==
          classified$polygon_FEZ_normalised), "\n")
cat("Discrepant classifications:", nrow(discrepancies), "\n")

if (nrow(discrepancies) == 0) {
  stop("No classification discrepancies were identified.")
}

# ------------------------------------------------------------
# 4. Prepare local projected ecological geometries
# ------------------------------------------------------------

plots <- st_as_sf(
  classified,
  coords = c("POINT_X", "POINT_Y"),
  crs = 4326,
  remove = FALSE
)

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

old_s2 <- sf_use_s2(FALSE)

on.exit(sf_use_s2(old_s2), add = TRUE)

eco_local <- st_crop(eco, local_bbox)

eco_projected <- st_transform(
  eco_local,
  32643
)

discrepant_points <- st_as_sf(
  discrepancies,
  coords = c("POINT_X", "POINT_Y"),
  crs = 4326,
  remove = FALSE
)

discrepant_points <- st_transform(
  discrepant_points,
  32643
)

if (any(!st_is_valid(eco_projected))) {
  stop("Invalid local ecological geometries detected.")
}

# ------------------------------------------------------------
# 5. Extract Tropical rainforest geometry
# ------------------------------------------------------------

rainforest_features <- which(
  eco_projected$GEZ_TERM == "Tropical rainforest"
)

if (length(rainforest_features) == 0) {
  stop("Tropical rainforest geometry was not found.")
}

rainforest_geometry <- st_union(
  st_geometry(eco_projected[rainforest_features, ])
)

rainforest_boundary <- st_boundary(
  rainforest_geometry
)

# ------------------------------------------------------------
# 6. Calculate distances to both relevant boundaries
# ------------------------------------------------------------

rainforest_distance <- as.numeric(
  st_distance(
    st_geometry(discrepant_points),
    rainforest_boundary
  )
)

result <- data.frame(
  pltID = discrepancies$pltID,
  POINT_X = discrepancies$POINT_X,
  POINT_Y = discrepancies$POINT_Y,
  inventory_FEZ = discrepancies$inventory_FEZ,
  polygon_FEZ = discrepancies$FAO.ecozone,
  distance_to_rainforest_boundary_m = rainforest_distance,
  distance_to_assigned_boundary_m = NA_real_,
  inside_rainforest = FALSE,
  inside_assigned_zone = FALSE,
  stringsAsFactors = FALSE
)

rainforest_membership <- st_within(
  discrepant_points,
  rainforest_geometry
)

result$inside_rainforest <-
  lengths(rainforest_membership) > 0

for (zone in unique(result$polygon_FEZ)) {

  rows <- which(result$polygon_FEZ == zone)

  zone_features <- which(
    eco_projected$GEZ_TERM == zone
  )

  if (length(zone_features) == 0) {
    stop(paste("Missing polygon geometry for:", zone))
  }

  zone_geometry <- st_union(
    st_geometry(eco_projected[zone_features, ])
  )

  zone_boundary <- st_boundary(zone_geometry)

  result$distance_to_assigned_boundary_m[rows] <-
    as.numeric(
      st_distance(
        st_geometry(discrepant_points[rows, ]),
        zone_boundary
      )
    )

  membership <- st_within(
    discrepant_points[rows, ],
    zone_geometry
  )

  result$inside_assigned_zone[rows] <-
    lengths(membership) > 0
}

# Positive values indicate the point is farther from the
# rainforest boundary than from its alternative assigned boundary.
result$boundary_distance_difference_m <-
  result$distance_to_rainforest_boundary_m -
  result$distance_to_assigned_boundary_m

# ------------------------------------------------------------
# 7. Summarise discrepancies
# ------------------------------------------------------------

cat("\n========== DISCREPANCY COUNTS BY POLYGON CLASS ==========\n")

print(
  as.data.frame(
    table(result$polygon_FEZ),
    stringsAsFactors = FALSE
  ),
  row.names = FALSE
)

cat("\n========== SPATIAL MEMBERSHIP ==========\n")

cat(
  "Inside Tropical rainforest:",
  sum(result$inside_rainforest),
  "\n"
)

cat(
  "Inside alternative assigned zone:",
  sum(result$inside_assigned_zone),
  "\n"
)

cat("\n========== DISTANCE TO RAINFOREST BOUNDARY (METRES) ==========\n")

print(
  summary(result$distance_to_rainforest_boundary_m)
)

cat("\n========== DISTANCE TO ALTERNATIVE ZONE BOUNDARY (METRES) ==========\n")

print(
  summary(result$distance_to_assigned_boundary_m)
)

cat("\n========== DISTANCE DIFFERENCE (METRES) ==========\n")

print(
  summary(result$boundary_distance_difference_m)
)

cat("\n========== DISTANCE THRESHOLD COUNTS ==========\n")

thresholds <- c(1000, 5000, 10000)

for (threshold in thresholds) {

  cat(
    "Within",
    threshold,
    "m of rainforest boundary:",
    sum(
      result$distance_to_rainforest_boundary_m <= threshold
    ),
    "\n"
  )
}

cat("\n========== RESULTS BY ALTERNATIVE ECOZONE ==========\n")

zone_summary <- do.call(
  rbind,
  lapply(
    split(result, result$polygon_FEZ),
    function(x) {
      data.frame(
        polygon_FEZ = x$polygon_FEZ[1],
        plots = nrow(x),
        median_rainforest_boundary_distance_m =
          median(x$distance_to_rainforest_boundary_m),
        median_assigned_boundary_distance_m =
          median(x$distance_to_assigned_boundary_m),
        median_distance_difference_m =
          median(x$boundary_distance_difference_m),
        stringsAsFactors = FALSE
      )
    }
  )
)

print(zone_summary, row.names = FALSE)

# ------------------------------------------------------------
# 8. Save separate diagnostic outputs
# ------------------------------------------------------------

table_dir <- file.path(project, "results/tables")

dir.create(
  table_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  result,
  file.path(
    table_dir,
    "ecozone_discrepancy_boundary_distances.csv"
  ),
  row.names = FALSE
)

write.csv(
  zone_summary,
  file.path(
    table_dir,
    "ecozone_discrepancy_summary.csv"
  ),
  row.names = FALSE
)

cat("\n========== OUTPUT FILES ==========\n")

cat(
  file.path(
    table_dir,
    "ecozone_discrepancy_boundary_distances.csv"
  ),
  "\n"
)

cat(
  file.path(
    table_dir,
    "ecozone_discrepancy_summary.csv"
  ),
  "\n"
)

cat("\n========== ANALYSIS COMPLETE ==========\n")