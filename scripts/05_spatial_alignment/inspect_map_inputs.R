project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

cat("\n========== CLASSIFICATION RDS ==========\n")

classification <- readRDS(
  file.path(
    project,
    "data/interim/plot_biomass_ecological_classification.rds"
  )
)

cat("Objects:\n")
print(names(classification))

cat("\nClassified plot columns:\n")
print(names(classification$classified_plots))

cat("\nFirst records:\n")
print(head(classification$classified_plots, 3))

cat("\n========== DISCREPANCY CSV ==========\n")

discrepancies <- read.csv(
  file.path(
    project,
    "results/tables/ecozone_discrepancy_boundary_distances.csv"
  ),
  stringsAsFactors = FALSE
)

cat("Dimensions:\n")
print(dim(discrepancies))

cat("\nColumn names:\n")
print(names(discrepancies))

cat("\nFirst records:\n")
print(head(discrepancies, 3))

cat("\n========== ECOLOGICAL ZONE SHAPEFILE ==========\n")

library(sf)

eco <- st_read(
  file.path(project, "data/working_inputs/eco_zone.shp"),
  quiet = TRUE
)

cat("Columns:\n")
print(names(eco))

cat("\nZone names:\n")
print(sort(unique(eco$GEZ_TERM)))

cat("\n========== INSPECTION COMPLETE ==========\n")