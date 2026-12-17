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

if (is.na(st_crs(eco))) {
  stop("Ecological-zone shapefile has no defined CRS.")
}

plots <- st_as_sf(
  classified,
  coords = c("POINT_X", "POINT_Y"),
  crs = 4326,
  remove = FALSE
)

# Project both datasets into metres.
plots_projected <- st_transform(plots, 32643)
eco_projected <- st_transform(eco, 32643)

# Check polygon validity.
polygon_validity <- st_is_valid(eco_projected)

if (any(is.na(polygon_validity) | !polygon_validity)) {
  stop("Invalid ecological-zone geometries detected.")
}

# Identify all ecological-zone classes intersecting each plot.
intersections <- st_intersects(
  plots_projected,
  eco_projected
)

intersecting_classes <- vapply(
  intersections,
  function(index) {
    if (length(index) == 0) {
      return(NA_character_)
    }

    paste(
      sort(unique(eco_projected$GEZ_TERM[index])),
      collapse = "; "
    )
  },
  character(1)
)

# Test membership in the polygon class assigned to each plot.
assigned_membership <- logical(nrow(plots_projected))
boundary_distance_km <- numeric(nrow(plots_projected))

for (i in seq_len(nrow(plots_projected))) {

  assigned_class <- classified$FAO.ecozone[i]

  class_polygons <- eco_projected[
    eco_projected$GEZ_TERM == assigned_class,
  ]

  if (nrow(class_polygons) == 0) {
    stop(
      paste("No source polygon found for:", assigned_class)
    )
  }

  class_geometry <- st_union(
    st_geometry(class_polygons)
  )

  assigned_membership[i] <- length(
    st_intersects(
      plots_projected[i, ],
      class_geometry
    )[[1]]
  ) > 0

  boundary_distance_km[i] <- as.numeric(
    st_distance(
      plots_projected[i, ],
      st_boundary(class_geometry)
    )
  ) / 1000
}

diagnostic <- data.frame(
  pltID = classified$pltID,
  POINT_X = classified$POINT_X,
  POINT_Y = classified$POINT_Y,
  polygon_FEZ = classified$FAO.ecozone,
  inventory_FEZ = classified$reference_fez,
  assigned_polygon_intersects = assigned_membership,
  intersecting_polygon_classes = intersecting_classes,
  distance_to_assigned_boundary_km = boundary_distance_km
)

# Save the plot-level diagnostic.
output_dir <- file.path(project, "results/tables")

dir.create(
  output_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

output_file <- file.path(
  output_dir,
  "ecological_polygon_membership_diagnostic.csv"
)

write.csv(
  diagnostic,
  output_file,
  row.names = FALSE
)

cat("\n========== POLYGON MEMBERSHIP ==========\n")
print(table(
  diagnostic$polygon_FEZ,
  diagnostic$assigned_polygon_intersects
))

cat("\n========== BOUNDARY DISTANCE SUMMARY (KM) ==========\n")
print(
  aggregate(
    distance_to_assigned_boundary_km ~ polygon_FEZ,
    data = diagnostic,
    FUN = function(x) {
      c(
        minimum = min(x),
        median = median(x),
        maximum = max(x)
      )
    }
  )
)

cat("\n========== PLOTS INTERSECTING MULTIPLE CLASSES ==========\n")

multiple <- diagnostic[
  grepl(";", diagnostic$intersecting_polygon_classes),
]

print(
  multiple[
    ,
    c(
      "pltID",
      "polygon_FEZ",
      "intersecting_polygon_classes",
      "distance_to_assigned_boundary_km"
    )
  ],
  row.names = FALSE
)

cat("\n========== OUTPUT ==========\n")
cat(output_file, "\n")
cat("Total plots:", nrow(diagnostic), "\n")
cat(
  "Assigned polygon intersections:",
  sum(diagnostic$assigned_polygon_intersects),
  "\n"
)