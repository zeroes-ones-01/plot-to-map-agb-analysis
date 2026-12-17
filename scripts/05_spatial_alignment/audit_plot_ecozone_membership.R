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

# Preserve the existing s2 setting.
old_s2 <- sf_use_s2(FALSE)

# Restore the original setting when the script exits.
on.exit(sf_use_s2(old_s2), add = TRUE)

# Construct plot geometries.
plots <- st_as_sf(
  classified,
  coords = c("POINT_X", "POINT_Y"),
  crs = 4326,
  remove = FALSE
)

# Recreate the local study extent.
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

# Crop and project only the local ecological features.
eco_local <- st_crop(eco, local_bbox)

eco_projected <- st_transform(eco_local, 32643)
plots_projected <- st_transform(plots, 32643)

# Confirm local geometries remain valid.
if (any(!st_is_valid(eco_projected))) {
  stop("Invalid local ecological geometries detected.")
}

# Identify all intersecting and strictly containing polygons.
intersections <- st_intersects(
  plots_projected,
  eco_projected
)

within <- st_within(
  plots_projected,
  eco_projected
)

# Prepare diagnostic records.
audit <- data.frame(
  pltID = classified$pltID,
  assigned_ecozone = classified$FAO.ecozone,
  intersecting_ecozones = NA_character_,
  containing_ecozones = NA_character_,
  assigned_zone_intersects = FALSE,
  assigned_zone_contains = FALSE,
  distance_to_assigned_boundary_m = NA_real_,
  stringsAsFactors = FALSE
)

for (i in seq_len(nrow(audit))) {

  intersect_ids <- intersections[[i]]
  within_ids <- within[[i]]

  intersect_names <- eco_projected$GEZ_TERM[intersect_ids]
  within_names <- eco_projected$GEZ_TERM[within_ids]

  audit$intersecting_ecozones[i] <- paste(
    intersect_names,
    collapse = "; "
  )

  audit$containing_ecozones[i] <- paste(
    within_names,
    collapse = "; "
  )

  assigned <- audit$assigned_ecozone[i]

  assigned_feature <- which(
    eco_projected$GEZ_TERM == assigned
  )

  if (length(assigned_feature) == 1) {

    audit$assigned_zone_intersects[i] <-
      assigned_feature %in% intersect_ids

    audit$assigned_zone_contains[i] <-
      assigned_feature %in% within_ids

    assigned_boundary <- st_boundary(
      st_geometry(eco_projected[assigned_feature, ])
    )

    audit$distance_to_assigned_boundary_m[i] <-
      as.numeric(
        st_distance(
          st_geometry(plots_projected[i, ]),
          assigned_boundary
        )
      )
  }
}

# Identify boundary-only or potentially ambiguous memberships.
audit$boundary_only <- (
  lengths(intersections) > 0 &
  lengths(within) == 0
)

audit$multiple_intersections <- lengths(intersections) > 1

# Summary.
cat("\n========== MEMBERSHIP SUMMARY ==========\n")

cat("Plots audited:", nrow(audit), "\n")

cat(
  "Assigned zone intersects:",
  sum(audit$assigned_zone_intersects),
  "\n"
)

cat(
  "Assigned zone contains:",
  sum(audit$assigned_zone_contains),
  "\n"
)

cat(
  "Boundary-only plots:",
  sum(audit$boundary_only),
  "\n"
)

cat(
  "Plots intersecting multiple ecological features:",
  sum(audit$multiple_intersections),
  "\n"
)

cat(
  "Plots not intersecting any local ecological feature:",
  sum(lengths(intersections) == 0),
  "\n"
)

cat("\n========== MEMBERSHIP BY ASSIGNED ECOZONE ==========\n")

print(
  aggregate(
    cbind(
      assigned_zone_intersects,
      assigned_zone_contains
    ) ~ assigned_ecozone,
    data = audit,
    FUN = sum
  ),
  row.names = FALSE
)

cat("\n========== BOUNDARY DISTANCE SUMMARY (METRES) ==========\n")

print(
  summary(audit$distance_to_assigned_boundary_m)
)

cat("\n========== CLOSEST PLOTS TO ASSIGNED BOUNDARIES ==========\n")

print(
  audit[
    order(audit$distance_to_assigned_boundary_m),
    c(
      "pltID",
      "assigned_ecozone",
      "distance_to_assigned_boundary_m",
      "assigned_zone_contains"
    )
  ][1:min(10, nrow(audit)), ],
  row.names = FALSE
)

# Save a separate diagnostic table.
output_file <- file.path(
  project,
  "results/tables/plot_ecozone_membership_audit.csv"
)

dir.create(
  dirname(output_file),
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  audit,
  output_file,
  row.names = FALSE
)

cat("\nDiagnostic table:", output_file, "\n")
cat("\n========== AUDIT COMPLETE ==========\n")